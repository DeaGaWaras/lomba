# Spesifikasi API — Absensi Haid (Menstruasi)

Dokumen ini menjelaskan endpoint yang direkomendasikan untuk mendukung halaman `pages/absensi-haid.html` dan `assets/js/absensi-haid.js` pada frontend.

**Tujuan**: endpoint yang mudah difilter per-bulan/per-kelas dan menyediakan dua bentuk respons:

- **Raw entries** (per-absensi) — cocok bila backend menyimpan setiap absen sebagai baris.
- **Aggregated per-siswi** (opsional, direkomendasikan) — mengembalikan array tanggal per siswi untuk performa.

---

## 1. Endpoint dasar (raw entries)

```
GET /api/absensi?classId=CLASS&month=YYYY-MM&type=haid
```

### Query parameters (opsional):

- `classId` — id kelas untuk filter.
- `month` — format `YYYY-MM`. Jika tidak diberikan, gunakan bulan sekarang.
- `type` — mis. `haid`, `sakit`, dsb. Jika diberikan, filter berdasarkan kolom `reason/type`.

### Response (200):

```json
[
  {
    "id": 123,
    "studentId": "S001",
    "name": "Alya S.",
    "date": "2025-09-04",
    "reason": "haid",
    "classId": "X.A"
  },
  {
    "id": 124,
    "studentId": "S002",
    "name": "Bunga A.",
    "date": "2025-09-05",
    "reason": "haid",
    "classId": "X.A"
  }
]
```

**Catatan**: format ini cocok dengan `getabsensiList()` pada frontend saat frontend meng-aggregate sendiri.

---

## 2. Endpoint agregasi (direkomendasikan untuk performa)

```
GET /api/absensi/haid/aggregate?classId=CLASS&month=YYYY-MM
```

### Response (200):

```json
[
  {
    "studentId": "S001",
    "name": "Alya S.",
    "days": [1, 2, 3, 6, 7]
  },
  {
    "studentId": "S002",
    "name": "Bunga A.",
    "days": [5, 6, 7, 8]
  }
]
```

**Keterangan**: `days` adalah array angka hari (1..31) di bulan yang diminta. Frontend akan menampilkan `X` pada hari yang ada di array, `-` jika tidak.

---

## 3. Contoh skema database sederhana

### a) SQL (Postgres / MySQL)

**Table `absensi`:**

```sql
CREATE TABLE absensi (
  id INT PRIMARY KEY AUTO_INCREMENT,
  student_id VARCHAR(50) NOT NULL,
  class_id VARCHAR(10),
  tanggal DATE NOT NULL,
  reason VARCHAR(50) DEFAULT NULL, -- 'haid', 'sakit', 'ijin', NULL
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id) REFERENCES students(id)
);
```

**Table `students`:**

```sql
CREATE TABLE students (
  id VARCHAR(50) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  nis VARCHAR(20),
  class_id VARCHAR(10)
);
```

### b) MongoDB

**Collection `absensi` documents:**

```json
{
  "_id": ObjectId("..."),
  "studentId": "S001",
  "name": "Alya S.",
  "classId": "X.A",
  "date": ISODate("2025-09-04T00:00:00Z"),
  "reason": "haid",
  "createdAt": ISODate("2025-09-04T10:30:00Z")
}
```

---

## 4. Contoh implementasi backend

### a) Node / Express + Postgres (raw SQL aggregation)

```javascript
// controller.js
const db = require("./db"); // your DB client

async function getHaidAggregate(req, res) {
  try {
    const { month, classId } = req.query; // month = '2025-09'

    // Default to current month if not provided
    let targetMonth = month;
    if (!targetMonth) {
      const now = new Date();
      targetMonth = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(
        2,
        "0"
      )}`;
    }

    const [year, mon] = targetMonth.split("-");
    const start = `${year}-${mon}-01`;
    const daysInMonth = new Date(year, mon, 0).getDate();
    const end = `${year}-${mon}-${daysInMonth}`;

    const query = `
      SELECT a.student_id, s.name, EXTRACT(DAY FROM a.tanggal) as day
      FROM absensi a
      JOIN students s ON s.id = a.student_id
      WHERE a.tanggal BETWEEN $1::date AND $2::date
        AND (a.reason IS NULL OR LOWER(a.reason) LIKE '%haid%')
        AND ($3::text IS NULL OR a.class_id = $3)
      ORDER BY s.name, day
    `;

    const rows = await db.query(query, [start, end, classId || null]);

    const map = new Map();
    rows.rows.forEach((r) => {
      if (!map.has(r.student_id)) {
        map.set(r.student_id, {
          studentId: r.student_id,
          name: r.name,
          days: [],
        });
      }
      map.get(r.student_id).days.push(Number(r.day));
    });

    res.json(Array.from(map.values()));
  } catch (err) {
    console.error("[getHaidAggregate]", err);
    res.status(500).json({ message: "Server error", error: err.message });
  }
}

module.exports = { getHaidAggregate };
```

### b) MongoDB aggregation example

```javascript
// using mongoose
const Absensi = require("../models/Absensi");

async function getHaidAggregate(req, res) {
  try {
    const { month, classId } = req.query;

    let targetMonth = month;
    if (!targetMonth) {
      const now = new Date();
      targetMonth = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(
        2,
        "0"
      )}`;
    }

    const [year, mon] = targetMonth.split("-");
    const startDate = new Date(`${year}-${mon}-01`);
    const endDate = new Date(year, mon, 0); // last day of month

    const matchStage = {
      date: {
        $gte: startDate,
        $lte: endDate,
      },
      $or: [{ reason: { $exists: false } }, { reason: /haid/i }],
    };

    if (classId) {
      matchStage.classId = classId;
    }

    const pipeline = [
      { $match: matchStage },
      {
        $project: {
          studentId: 1,
          name: 1,
          day: { $dayOfMonth: "$date" },
        },
      },
      {
        $group: {
          _id: "$studentId",
          name: { $first: "$name" },
          days: { $addToSet: "$day" },
        },
      },
      {
        $project: {
          studentId: "$_id",
          name: 1,
          days: { $sort: "$days" },
          _id: 0,
        },
      },
      { $sort: { name: 1 } },
    ];

    const result = await Absensi.aggregate(pipeline);
    res.json(result);
  } catch (err) {
    console.error("[getHaidAggregate]", err);
    res.status(500).json({ message: "Server error", error: err.message });
  }
}

module.exports = { getHaidAggregate };
```

---

## 5. Keamanan & performance

- **Akses**: Batasi akses endpoint hanya untuk role `guru`/`admin` menggunakan middleware `permit('guru', 'admin')`.
- **Pagination**: Tambahkan pagination atau limit jika endpoint raw entries bisa mengembalikan banyak baris.
  - Contoh: `GET /api/absensi?page=1&limit=100&classId=X.A&month=2025-09&type=haid`
- **Caching**: Endpoint agregasi mengurangi payload dan beban frontend. Pertimbangkan caching jika data tidak berubah setiap detik.
- **Indeks database**: Buat indeks pada `(classId, date, reason)` untuk query performa optimal.

---

## 6. Contoh curl untuk test

### Raw entries:

```bash
curl "http://localhost:3000/api/absensi?classId=X.A&month=2025-09&type=haid" \
  -H "Authorization: Bearer <token>"
```

### Aggregate:

```bash
curl "http://localhost:3000/api/absensi/haid/aggregate?classId=X.A&month=2025-09" \
  -H "Authorization: Bearer <token>"
```

### Without filters (current month):

```bash
curl "http://localhost:3000/api/absensi/haid/aggregate" \
  -H "Authorization: Bearer <token>"
```

---

## 7. Catatan untuk frontend integrasi

- Jika backend menyediakan endpoint aggregate (per-siswi days array), ubah `getabsensiList()` di frontend atau tambahkan `getHaidAggregate()` yang memanggil `/api/absensi/haid/aggregate` sehingga rendering lebih efisien.
- Jika backend hanya mengembalikan raw entries, frontend yang sudah dibuat mampu menormalisasi dan meng-aggregate.
- Response time untuk aggregate endpoint biasanya **< 200ms** untuk dataset kecil (< 1000 records/bulan).

---

## 8. Route registration (Express example)

Tambahkan ke `src/routes/absensi.routes.js`:

```javascript
const express = require("express");
const router = express.Router();
const absenController = require("../controllers/absen.controller");
const auth = require("../middlewares/auth.middleware");
const permit = require("../middlewares/role.middleware");

// Existing endpoints
router.post(
  "/",
  auth,
  permit("siswi", "guru", "admin"),
  absenController.createAbsen
);
router.get("/", auth, absenController.getAll);
router.get("/:id", auth, absenController.getOne);
router.delete(
  "/:id",
  auth,
  permit("siswi", "admin", "guru"),
  absenController.deleteAbsen
);
router.get(
  "/:id/pdf",
  auth,
  permit("siswi", "guru", "admin"),
  absenController.generatePdf
);

// NEW: Aggregate endpoint untuk Absensi Haid
router.get(
  "/haid/aggregate",
  auth,
  permit("guru", "admin"),
  absenController.getHaidAggregate
);

module.exports = router;
```

**Catatan**: Path `/haid/aggregate` harus **sebelum** `/:id` agar routing bekerja dengan benar (Express mencocokkan top-to-bottom).

---

## 9. Testing checklist

- [ ] Backend menyimpan `reason` = 'haid' untuk record tertentu
- [ ] Query `/api/absensi/haid/aggregate?month=2025-09` mengembalikan aggregate yang benar
- [ ] Filter `classId` berfungsi dengan benar
- [ ] Middleware `permit('guru', 'admin')` mencegah akses dari role `siswi`
- [ ] Response time < 200ms untuk dataset normal
- [ ] Frontend mampu render tabel dengan `days` array dari backend

---

**Versi**: 1.0  
**Last Updated**: 2025-11-19
