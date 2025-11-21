# 🔧 DAFTAR PERBAIKAN BACKEND YANG DIPERLUKAN

## 📋 RINGKASAN EXECUTIVE

Website ini memiliki struktur dasar yang baik, tetapi memerlukan beberapa perbaikan penting untuk menjadi profesional dan production-ready. Perbaikan ini dapat dibagi menjadi: **Urgent**, **Important**, dan **Nice to Have**.

---

## 🔴 URGENT FIXES (HARUS DIPERBAIKI)

### 1. **Response Format Consistency**

**Current Issue:** Response API tidak konsisten antara endpoint

- Beberapa endpoint mengembalikan `{ data: [...] }`
- Beberapa mengembalikan `{ success: true, data: [...] }`
- Beberapa tidak memiliki wrapper object

**Solution:**

```javascript
// Standard Response Format - SEMUA endpoint harus mengikuti ini:
{
  success: true,
  data: {...},
  message: "Optional message"
}

// Error Response:
{
  success: false,
  message: "Error description",
  code: "ERROR_CODE"  // Untuk error handling yang better
}
```

**Affected Endpoints:**

- `/auth/login` - Fix response structure
- `/auth/register` - Fix response structure
- `/auth/profile` - Fix response structure
- `/absensi` - Fix response structure
- `/absensi/:id/status` - Implement & standardize
- `/guru` - Already good format

---

### 2. **Missing Endpoints yang Diperlukan Frontend**

#### A. `PUT /auth/profile/update` - Update User Profile

```javascript
// Request
{
  name?: string,
  email?: string,
  kelas?: string,
  password?: string  // optional, untuk change password
}

// Response
{
  success: true,
  data: {
    _id: "...",
    name: "...",
    email: "...",
    role: "...",
    kelas: "...",
    updatedAt: "..."
  },
  message: "Profil berhasil diperbarui"
}
```

#### B. `GET /absensi/:id/pdf` - Generate & Download PDF

```javascript
// Response: Binary PDF file
// Header: Content-Type: application/pdf
// Header: Content-Disposition: attachment; filename="absensi_[date].pdf"
```

#### C. `DELETE /absensi/:id` - Delete absensi (Soft/Hard Delete)

```javascript
// Rules:
// - Siswa hanya bisa delete absensi miliknya dengan status pending
// - Guru/Admin bisa delete semua absensi

// Response:
{
  success: true,
  message: "absensi berhasil dihapus"
}
```

#### D. `GET /guru/:id` - Get Single Guru Detail (Optional)

```javascript
// Response:
{
  success: true,
  data: {
    _id: "...",
    name: "...",
    email: "...",
    mapel: "...",
    createdAt: "..."
  }
}
```

---

### 3. **Input Validation di Backend**

**Current Issue:** Tidak ada validation yang jelas untuk input data

**Add Validation untuk:**

#### Auth Routes:

```javascript
// Register validation
- name: required, string, min 3, max 100
- email: required, valid email, unique
- password: required, min 6 char, not common passwords
- role: enum ['siswi', 'guru'], default 'siswi'
- kelas: optional, string, max 50

// Login validation
- email: required, valid email
- password: required, min 6

// Update Profile validation
- name: optional, string, min 3, max 100
- email: optional, valid email, unique (if changed)
- kelas: optional, string, max 50
```

#### absensi Routes:

```javascript
// Create absensi validation
- alasan: required, string, min 5, max 500
- tanggalMulai: required, date, not in past
- tanggalSelesai: required, date, >= tanggalMulai
- guruPembimbing: optional, valid ObjectId if provided

// Update Status validation
- status: required, enum ['pending', 'approved', 'rejected']
- notes: optional, string, max 500
- Only guru/admin can update status
- Cannot update approved/rejected absensi
```

**Implementation:**

```javascript
// Use express-validator middleware
const { body, validationResult } = require("express-validator");

// Example:
router.post(
  "/register",
  body("name").trim().isLength({ min: 3, max: 100 }),
  body("email").isEmail().normalizeEmail(),
  body("password").isLength({ min: 6 }),
  body("role").isIn(["siswi", "guru"]),
  (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        success: false,
        message: "Validation failed",
        errors: errors.array(),
      });
    }
    // Continue...
  }
);
```

---

### 4. **Better Error Handling & Logging**

**Current Issue:** Error handling tidak standardized

**Implementation:**

```javascript
// Create centralized error handler
class AppError extends Error {
  constructor(message, statusCode, code) {
    super(message);
    this.statusCode = statusCode;
    this.code = code;
  }
}

// Usage:
if (!user) {
  throw new AppError("User tidak ditemukan", 404, "USER_NOT_FOUND");
}

// Global error middleware:
app.use((err, req, res, next) => {
  const statusCode = err.statusCode || 500;
  const message = err.message || "Terjadi kesalahan server";
  const code = err.code || "INTERNAL_SERVER_ERROR";

  res.status(statusCode).json({
    success: false,
    message,
    code,
    ...(process.env.NODE_ENV === "development" && { stack: err.stack }),
  });
});
```

---

### 5. **Authentication Token Expiry Handling**

**Current Issue:** Tidak ada refresh token mechanism

**Options:**

1. **Simple Fix:** Extend token expiry dari 7 hari ke 30 hari
2. **Better:** Implement refresh token:
   - Access token: 1 jam expiry
   - Refresh token: 7 hari expiry, di-store di localStorage/cookie

```javascript
// Login response (dengan refresh token):
{
  success: true,
  token: "access_token",           // Expires in 1 hour
  refreshToken: "refresh_token",   // Expires in 7 days
  user: {...}
}

// Frontend: When access token expires, use refresh token untuk get new access token
// POST /auth/refresh-token dengan refresh token
```

---

## 🟠 IMPORTANT FIXES (SANGAT PENTING)

### 6. **absensi Status Workflow Validation**

**Current Issue:** Tidak ada validasi alur status absensi

**Rules yang harus divalidasi:**

```javascript
- absensi dibuat dengan status = 'pending'
- Hanya pending absensi yang bisa di-approve/reject
- Tidak boleh update absensi yang sudah approved/rejected
- Approved absensi tidak boleh di-edit
- Hanya guru/admin yang bisa approve/reject
- Siswa yang membuat absensi tidak bisa approve/reject miliknya sendiri

// Implementasi di controller:
async function updateabsensiStatus(req, res) {
  const { id } = req.params;
  const { status, notes } = req.body;
  const userId = req.user.id;

  // Validasi status
  if (!['approved', 'rejected'].includes(status)) {
    throw new AppError('Status tidak valid', 400, 'INVALID_STATUS');
  }

  const absensi = await absensi.findById(id);

  // Validasi: hanya pending absensi yang bisa diupdate
  if (absensi.status !== 'pending') {
    throw new AppError('Hanya absensi pending yang bisa diperbarui', 400, 'INVALID_OPERATION');
  }

  // Validasi: hanya guru/admin
  if (req.user.role !== 'guru' && req.user.role !== 'admin') {
    throw new AppError('Hanya guru yang bisa approve absensi', 403, 'FORBIDDEN');
  }

  // Validasi: tidak bisa approve absensi milik sendiri
  if (absensi.siswi.toString() === userId) {
    throw new AppError('Tidak bisa approve absensi milik sendiri', 403, 'FORBIDDEN');
  }

  absensi.status = status;
  absensi.notes = notes;
  await absensi.save();

  res.json({ success: true, data: absensi });
}
```

---

### 7. **Role-Based Access Control (RBAC) Improvements**

**Current:** Role checking ada, tapi tidak comprehensive

**Add these checks:**

```javascript
// absensi access control:
- GET /absensi:
  - Admin: Lihat semua absensi
  - Guru: Lihat semua absensi
  - Siswa: Hanya lihat absensi miliknya sendiri

- POST /absensi:
  - Admin: Boleh
  - Guru: Boleh
  - Siswa: Boleh (hanya untuk dirinya sendiri)

- PATCH/PUT /absensi/:id/status:
  - Admin: Boleh untuk semua
  - Guru: Boleh untuk semua
  - Siswa: TIDAK boleh

- DELETE /absensi/:id:
  - Admin: Boleh untuk semua
  - Guru: Boleh untuk semua
  - Siswa: Hanya absensi pending miliknya sendiri

// Implementasi helper middleware:
function authorize(...roles) {
  return (req, res, next) => {
    if (!roles.includes(req.user.role)) {
      throw new AppError('Tidak punya akses', 403, 'FORBIDDEN');
    }
    next();
  };
}

// Usage:
router.patch('/absensi/:id/status', authorize('guru', 'admin'), updateabsensiStatus);
```

---

### 8. **Email Verification & Notifications (Optional tapi Recommended)**

**Current:** Tidak ada email verification

**Add:**

```javascript
// 1. Email Verification pada register:
- Generate 6-digit code
- Send ke email
- User harus verify code sebelum bisa login

// 2. Email Notifications untuk absensi:
- Kirim email ketika siswi membuat absensi
- Kirim email ketika guru approve/reject absensi
- Kirim reminder sehari sebelum absensi dimulai

// Library: nodemailer + Gmail/SendGrid
```

---

## 🟡 NICE TO HAVE (Untuk Production)

### 9. **Pagination untuk absensi List**

```javascript
// GET /absensi?page=1&limit=10&sort=-createdAt&status=pending
// Response dengan metadata:
{
  success: true,
  data: [...],
  pagination: {
    current: 1,
    total: 5,
    limit: 10,
    totalItems: 45
  }
}
```

### 10. **Advanced Filtering & Search**

```javascript
// GET /absensi?status=pending&kelas=XII-IPA-1&from=2025-11-01&to=2025-11-30
// Support: filtering by status, kelas, date range, siswi name
```

### 11. **Statistics Endpoints untuk Dashboard**

```javascript
// GET /stats/dashboard (hanya untuk guru/admin)
// Response:
{
  totalabsensi: 150,
  bulanIni: 45,
  hariIni: 5,
  kelasTerbanyak: "XII-IPA-1",
  statusBreakdown: {
    pending: 10,
    approved: 100,
    rejected: 40
  },
  chartData: {
    labels: ["Nov 1", "Nov 2", ...],
    values: [5, 8, 3, ...]
  }
}
```

### 12. **Audit Log**

Track semua perubahan untuk compliance:

```javascript
// Log siapa yang approve absensi, kapan, alasannya
// Berguna untuk audit trail
```

---

## 📊 SUMMARY TABLE

| No  | Fix                         | Priority     | Effort | Est. Time |
| --- | --------------------------- | ------------ | ------ | --------- |
| 1   | Response Format Consistency | 🔴 Urgent    | Medium | 2-3 hours |
| 2   | Missing Endpoints           | 🔴 Urgent    | Medium | 2-3 hours |
| 3   | Input Validation            | 🔴 Urgent    | Medium | 2-3 hours |
| 4   | Error Handling              | 🔴 Urgent    | Low    | 1-2 hours |
| 5   | Token Expiry                | 🔴 Urgent    | Low    | 1 hour    |
| 6   | absensi Status Workflow     | 🟠 Important | Medium | 2 hours   |
| 7   | RBAC Improvements           | 🟠 Important | Low    | 1-2 hours |
| 8   | Email Verification          | 🟠 Important | High   | 3-4 hours |
| 9   | Pagination                  | 🟡 Nice      | Low    | 1 hour    |
| 10  | Advanced Filtering          | 🟡 Nice      | Medium | 2 hours   |
| 11  | Statistics Endpoints        | 🟡 Nice      | Low    | 1 hour    |
| 12  | Audit Log                   | 🟡 Nice      | Medium | 2 hours   |

**Total Urgent Fixes: ~8-10 hours**
**Total Important Fixes: ~6-7 hours**

---

## 🎯 RECOMMENDED IMPLEMENTATION ORDER

1. **Phase 1 (Immediate - Make it work):**

   - Standardize response format
   - Add missing endpoints (update profile, delete absensi, PDF)
   - Implement input validation
   - Fix error handling

2. **Phase 2 (Make it robust):**

   - absensi status workflow validation
   - Better RBAC
   - Token refresh mechanism

3. **Phase 3 (Make it professional):**
   - Email notifications
   - Pagination & filtering
   - Statistics dashboard
   - Audit logging

---

## ✅ CHECKLIST UNTUK TESTING SETELAH PERBAIKAN

- [ ] Register new user (siswi & guru)
- [ ] Login dengan credentials yang benar
- [ ] Login dengan credentials yang salah (error handling)
- [ ] Create absensi sebagai siswi
- [ ] View absensi list sebagai guru
- [ ] Approve absensi sebagai guru
- [ ] Reject absensi sebagai guru
- [ ] Update profile
- [ ] Download PDF absensi
- [ ] Delete absensi (pending only)
- [ ] Access control tests (siswi tidak bisa approve, dll)
- [ ] Invalid input tests (missing fields, wrong format)
- [ ] Token expiry handling
- [ ] Network error handling
