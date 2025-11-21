# Spesifikasi API — Absensi Haid (Menstruasi)

Dokumen ini menjelaskan endpoint yang direkomendasikan untuk mendukung halaman `pages/absensi-haid.html` dan `assets/js/absensi-haid.js` pada frontend.

Tujuan: endpoint yang mudah difilter per-bulan/per-kelas dan menyediakan dua bentuk respons:

- Raw entries (per-absensi) — cocok bila backend menyimpan setiap absen sebagai baris.
- Aggregated per-siswi (opsional, direkomendasikan) — mengembalikan array tanggal per siswi untuk performa.

---

1. Endpoint dasar (raw entries)

GET /api/absensi?classId=CLASS&month=YYYY-MM&type=haid

Query parameters (opsional):

- `classId` — id kelas untuk filter.
- `month` — format `YYYY-MM`. Jika tidak diberikan, gunakan bulan sekarang.
- `type` — mis. `haid`, `sakit`, dsb. Jika diberikan, filter berdasarkan kolom `reason/type`.

Response (200):
[
{
"id": 123,
"studentId": "S001",
"name": "Alya S.",
"date": "2025-09-04",
"reason": "haid",
"classId": "X.A"
},
...
]

Catatan: format ini cocok dengan `getabsensiList()` pada frontend saat frontend meng-aggregate sendiri.

---

2. Endpoint agregasi (direkomendasikan untuk performa)

GET /api/absensi/haid/aggregate?classId=CLASS&month=YYYY-MM

Response (200):
[
{
"studentId": "S001",
"name": "Alya S.",
"days": [1,2,3,6,7]
},
{
"studentId": "S002",
"name": "Bunga A.",
"days": [5,6,7,8]
}
]

Keterangan: `days` adalah array angka hari (1..31) di bulan yang diminta. Frontend akan menampilkan `X` pada hari yang ada di array, `-` jika tidak.

---

3. Contoh skema database sederhana

a) SQL (Postgres / MySQL)

Table `absensi`:

- id (PK)
- student_id (FK ke students.id)
- class_id
- tanggal (DATE)
- reason (VARCHAR) — contoh: 'haid', 'sakit', 'ijin'
- created_at, updated_at

Table `students`:

- id
- name
- nis / other

b) MongoDB
Collection `absensi` documents:
{
\_id,
studentId: "S001",
name: "Alya S.",
classId: "X.A",
date: ISODate("2025-09-04T00:00:00Z"),
reason: "haid"
}

---

4. Contoh implementasi backend

a) Node / Express + Postgres (raw SQL aggregation)

```js
// controller.js
const db = require("./db"); // your DB client

async function getHaidAggregate(req, res) {
  const { month, classId } = req.query; // month = '2025-09'
  const [year, mon] = (month || "").split("-");
  const start = `${year}-${mon}-01`;
  const end = `${year}-${mon}-31`;

  const rows = await db.query(
    `SELECT a.student_id, s.name, EXTRACT(DAY FROM a.tanggal) as day
     FROM absensi a
     JOIN students s ON s.id = a.student_id
     WHERE a.tanggal BETWEEN $1::date AND $2::date
       AND (a.reason IS NULL OR LOWER(a.reason) LIKE '%haid%')
       AND ($3::text IS NULL OR a.class_id = $3)
     ORDER BY s.name, day`,
    [start, end, classId || null]
  );

  const map = new Map();
  rows.rows.forEach((r) => {
    if (!map.has(r.student_id))
      map.set(r.student_id, {
        studentId: r.student_id,
        name: r.name,
        days: [],
      });
    map.get(r.student_id).days.push(Number(r.day));
  });
  res.json(Array.from(map.values()));
}

module.exports = { getHaidAggregate };
```

b) MongoDB aggregation example

```js
// using mongoose or native driver
const pipeline = [
  {
    $match: {
      date: {
        $gte: new Date(`${year}-${mon}-01`),
        $lte: new Date(`${year}-${mon}-31`),
      },
      $or: [{ reason: { $exists: false } }, { reason: /haid/i }],
    },
  },
  { $project: { studentId: 1, name: 1, day: { $dayOfMonth: "$date" } } },
  {
    $group: {
      _id: "$studentId",
      name: { $first: "$name" },
      days: { $addToSet: "$day" },
    },
  },
  { $project: { studentId: "$_id", name: 1, days: 1, _id: 0 } },
];

const result = await db.collection("absensi").aggregate(pipeline).toArray();
```

---

5. Keamanan & performance

- Batasi akses endpoint hanya untuk role guru/admin.
- Tambahkan pagination atau limit jika endpoint raw entries bisa mengembalikan banyak baris.
- Endpoint agregasi mengurangi payload dan beban frontend.

---

6. Contoh curl untuk test

Raw:

```
curl "http://localhost:3000/api/absensi?classId=X.A&month=2025-09&type=haid" \
  -H "Authorization: Bearer <token>"
```

Aggregate:

```
curl "http://localhost:3000/api/absensi/haid/aggregate?classId=X.A&month=2025-09" \
  -H "Authorization: Bearer <token>"
```

---

7. Catatan untuk frontend integrasi

- Jika backend menyediakan endpoint aggregate (per-siswi days array), ubah `getabsensiList()` di frontend atau tambahkan `getHaidAggregate()` yang memanggil `/api/absensi/haid/aggregate` sehingga rendering lebih efisien.
- Jika backend hanya mengembalikan raw entries, frontend yang sudah dibuat mampu menormalisasi dan meng-aggregate.

---

Jika Anda mau, saya bisa membuat patch frontend untuk memanggil endpoint aggregate (jika tersedia) dan menyesuaikan `api-consolidated.js` dengan fungsi `getHaidAggregate()`.
