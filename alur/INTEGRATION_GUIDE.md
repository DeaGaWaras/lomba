# SMAN1KEBULU - Frontend & Backend Integration Guide

## 🎯 Ringkasan Integrasi

Sistem izin dan dashboard telah diintegrasikan dengan:

- **Frontend**: SPA (Single Page Application) dengan Vanilla JS + Tailwind CSS
- **Backend**: Express.js + MongoDB + JWT Authentication
- **Flow**: Auto-approved izin (status langsung "approved" saat dibuat)

---

## ✅ Perubahan yang Dilakukan

### Backend (`d:\belajar website\lomba\backend`)

#### 1. **Izin Model** - Tambah status field

**File**: `src/models/Izin.js`

- **Sebelum**: Tidak ada field `status`
- **Sesudah**: `status: { enum: ['pending', 'approved', 'rejected'], default: 'approved' }`
- **Alasan**: Frontend membutuhkan status untuk menampilkan izin di dashboard

#### 2. **Auth Controller** - Tambah kelas di response

**File**: `src/controllers/auth.controller.js`

- **Login Response**:
  ```json
  {
    "token": "jwt_token_here",
    "user": {
      "id": "user_id",
      "name": "Nama Pengguna",
      "email": "user@example.com",
      "role": "siswa",
      "kelas": "X IPA 1"
    }
  }
  ```
- **Register Response**: Format sama seperti login

#### 3. **Dashboard Controller** - Endpoint baru

**File**: `src/controllers/dashboard.controller.js` (BARU)

- **Endpoint**: `GET /api/dashboard/stats`
- **Auth**: Hanya guru/admin
- **Response**:
  ```json
  {
    "success": true,
    "data": {
      "totalIzin": 25,
      "bulanIni": 5,
      "hariIni": 1,
      "kelasTerbanyak": "X IPA 1"
    }
  }
  ```
- **Logic**:
  - `totalIzin`: Jumlah semua izin di database
  - `bulanIni`: Izin yang dibuat bulan ini
  - `hariIni`: Izin yang dibuat hari ini
  - `kelasTerbanyak`: Kelas dengan izin terbanyak

#### 4. **Dashboard Routes** - Routes baru

**File**: `src/routes/dashboard.routes.js` (BARU)

- Mount endpoint `/api/dashboard/stats`

#### 5. **App.js** - Register dashboard routes

**File**: `src/app.js`

- Tambah: `const dashboardRoutes = require('./routes/dashboard.routes');`
- Tambah: `app.use('/api/dashboard', dashboardRoutes);`
- Pindahkan `app.use(helmet())` ke posisi sebelum error handler

---

## 🚀 Cara Menjalankan Sistem

### Step 1: Backend Setup

```bash
cd "d:\belajar website\lomba\backend"
npm install  # Jika belum
```

**Verifikasi `.env`**:

```
PORT=3000
MONGO_URI=mongodb+srv://SMANIKE:SyahAnakBaik123@cluster0.er1pin0.mongodb.net/smanike_db?retryWrites=true&w=majority
JWT_SECRET=SMAN1KEBULU12345
JWT_EXPIRES_IN=7d
```

**Jalankan backend**:

```bash
npm run dev  # Untuk development dengan auto-reload
# atau
npm start   # Untuk production
```

**Expected output**:

```
🚀 Server berjalan di http://localhost:3000
🟢 MongoDB terhubung ke: mongodb+srv://...
```

### Step 2: Frontend Setup

```bash
cd "d:\belajar website\lomba\frontend"
npm install  # Jika belum
npm run dev  # Jalankan dengan live server
```

Frontend akan berjalan di `http://localhost:5173` (atau port lain jika 5173 sudah terpakai).

### Step 3: Testing Complete Workflow

#### A. User Registration (Guru)

1. Buka frontend: `http://localhost:5173/pages/register.html`
2. **Data:**
   - Nama: `Pak Ahmad`
   - Email: `ahmad@example.com`
   - Password: `password123`
   - Role: Pilih `Guru`
   - Kelas: `X IPA 1` (opsional untuk guru)
3. Click "Daftar"
4. **Expected**: Login otomatis, redirect ke dashboard

#### B. User Registration (Siswa)

1. Buka: `http://localhost:5173/pages/register.html`
2. **Data:**
   - Nama: `Budi Santoso`
   - Email: `budi@example.com`
   - Password: `password123`
   - Role: Pilih `Siswa`
   - Kelas: `X IPA 1`
3. Click "Daftar"
4. **Expected**: Login otomatis, masuk ke dashboard siswa

#### C. Siswa Buat Izin

1. Di dashboard siswa, klik tab "Izin"
2. Click tombol "Buat Izin Baru"
3. **Data:**
   - Alasan: `Sakit`
   - Tanggal Mulai: `2024-01-15`
   - Tanggal Selesai: `2024-01-17`
4. Click "Kirim"
5. **Expected**:
   - Toast success: "Izin berhasil dibuat"
   - Izin muncul di list dengan status "Approved" (auto-approve)
   - ✅ Tidak ada tombol Approve/Reject (sudah dihapus)

#### D. Guru Lihat Dashboard

1. Logout (klik profile → logout)
2. Login dengan akun guru:
   - Email: `ahmad@example.com`
   - Password: `password123`
3. Tab "Dashboard" akan visible untuk guru
4. Klik tab "Dashboard"
5. **Expected**: Statistik ditampilkan:
   - Total Izin: 1
   - Bulan Ini: 1 (jika izin dibuat bulan ini)
   - Hari Ini: 1 (jika izin dibuat hari ini)
   - Kelas Terbanyak: X IPA 1

#### E. Guru Lihat Semua Izin

1. Di dashboard guru, klik tab "Izin"
2. **Expected**: Menampilkan semua izin siswa (tidak hanya miliknya)
3. Setiap izin menampilkan:
   - Nama siswa
   - Kelas
   - Tanggal mulai
   - Tanggal selesai
   - Alasan
   - Status: "Approved"
   - ✅ Tidak ada tombol Approve/Reject

---

## 📊 API Endpoints Summary

### Authentication (`/api/auth`)

| Method | Endpoint    | Auth | Body                                     | Response        |
| ------ | ----------- | ---- | ---------------------------------------- | --------------- |
| POST   | `/register` | ❌   | `{name, email, password, role?, kelas?}` | `{token, user}` |
| POST   | `/login`    | ❌   | `{email, password}`                      | `{token, user}` |
| GET    | `/profile`  | ✅   | -                                        | `{user}`        |

### Izin Management (`/api/izin`)

| Method | Endpoint   | Auth | Body                                     | Response             | Notes                              |
| ------ | ---------- | ---- | ---------------------------------------- | -------------------- | ---------------------------------- |
| POST   | `/`        | ✅   | `{alasan, tanggalMulai, tanggalSelesai}` | `{data: izin}`       | Auto-approved (status: "approved") |
| GET    | `/`        | ✅   | -                                        | `{data: [izins]}`    | Guru: all, Siswa: own only         |
| GET    | `/:id`     | ✅   | -                                        | `{data: izin}`       | Single izin detail                 |
| DELETE | `/:id`     | ✅   | -                                        | `{success, message}` | Hanya pending izin                 |
| GET    | `/:id/pdf` | ✅   | -                                        | PDF file             | Download izin as PDF               |

### Guru (`/api/guru`)

| Method | Endpoint | Auth | Body | Response          |
| ------ | -------- | ---- | ---- | ----------------- | -------------- |
| GET    | `/`      | ✅   | -    | `{data: [gurus]}` | List all gurus |

### Dashboard (`/api/dashboard`)

| Method | Endpoint | Auth | Body | Response                                                 | Restriction     |
| ------ | -------- | ---- | ---- | -------------------------------------------------------- | --------------- |
| GET    | `/stats` | ✅   | -    | `{data: {totalIzin, bulanIni, hariIni, kelasTerbanyak}}` | Guru/Admin only |

---

## 🔒 Authentication Flow

### Token Storage

```javascript
// Di localStorage browser:
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "507f1f77bcf86cd799439011",
    "name": "Budi Santoso",
    "email": "budi@example.com",
    "role": "siswa",
    "kelas": "X IPA 1"
  },
  "userId": "507f1f77bcf86cd799439011"
}
```

### Token Expiry

- **Durasi**: 7 hari (JWT_EXPIRES_IN=7d)
- **Otomatis logout**: Jika token expired, user akan logout
- **Header**: Semua request menggunakan `Authorization: Bearer {token}`

---

## 🐛 Troubleshooting

### Backend tidak konek MongoDB

**Error**: `❌ MONGO_URI tidak ditemukan`

- **Solusi**: Update `.env` dengan MongoDB URI yang benar
- Verifikasi koneksi: Buka MongoDB Atlas, pastikan IP whitelist includes your IP

### Frontend tidak konek Backend

**Error**: `Failed to fetch from http://localhost:3000/api`

- **Solusi**:
  - Pastikan backend running di port 3000
  - Check CORS: Backend app.js sudah set `origin: '*'`
  - Buka DevTools → Network → check request headers

### Izin tidak muncul di dashboard guru

**Error**: Dashboard kosong, "Data tidak tersedia"

- **Solusi**:
  - Cek di DevTools → Network → GET `/api/dashboard/stats`
  - Response harus `{success: true, data: {...}}`
  - Jika error, check backend console untuk detail error

### Tidak bisa login

**Error**: "Invalid credentials"

- **Solusi**:
  - Pastikan email dan password benar
  - Cek di MongoDB: Database `smanike_db`, Collection `users`
  - Password di-hash dengan bcryptjs, jangan dicek manual

### Role access denied

**Error**: "Access denied. Only guru/admin can view dashboard."

- **Solusi**:
  - Pastikan user registered dengan role: "guru" atau "admin"
  - Check localStorage: `JSON.parse(localStorage.getItem('user')).role`

---

## 📝 File Structure Changes

### Backend

```
src/
├── controllers/
│   ├── auth.controller.js       ✏️ UPDATED (tambah kelas di response)
│   ├── dashboard.controller.js  ✨ NEW (getStats)
│   ├── guru.controller.js       (no change)
│   └── izin.controller.js       (no change)
├── routes/
│   ├── auth.routes.js           (no change)
│   ├── dashboard.routes.js      ✨ NEW
│   ├── guru.routes.js           (no change)
│   └── izin.routes.js           (no change)
├── models/
│   ├── Izin.js                  ✏️ UPDATED (tambah status field)
│   └── User.js                  (no change)
├── middlewares/
│   ├── auth.middleware.js       (no change)
│   └── role.middleware.js       (no change)
├── config/
│   ├── db.js                    (no change)
│   └── jwt.js                   (no change)
└── app.js                       ✏️ UPDATED (register dashboard routes)
```

### Frontend

```
pages/
├── login.html                   (no change)
├── register.html                (no change)
├── home.html                    (no change)
└── ...
assets/
├── js/
│   ├── api-consolidated.js      (no change, sudah punya getDashboardStats)
│   ├── auth-consolidated.js     (no change)
│   └── utils-consolidated.js    (no change)
├── css/
│   └── styles.css               (no change)
└── ...
```

---

## ✨ Key Features

### For Siswa

- ✅ Registrasi dan login
- ✅ Lihat profil dengan info kelas
- ✅ Buat izin (auto-approved)
- ✅ Lihat daftar izin pribadi
- ✅ Delete izin (hanya pending)
- ✅ Download izin as PDF

### For Guru/Admin

- ✅ Lihat dashboard dengan statistik:
  - Total izin
  - Izin bulan ini
  - Izin hari ini
  - Kelas dengan izin terbanyak
- ✅ Lihat semua izin dari semua siswa
- ✅ Lihat detail izin
- ✅ Lihat daftar guru
- ✅ Download izin as PDF

### Removed Features

- ❌ Approval flow (no more approve/reject buttons)
- ❌ Pending status (otomatis approved)
- ❌ Manual status change (status locked to "approved")

---

## 🎓 Learning Points

1. **Auto-Approval**: Izin langsung approved saat dibuat, bukan perlu approval manual
2. **Role-Based Access**: Guru bisa lihat semua izin, siswa hanya milik sendiri
3. **Dashboard Stats**: Aggregasi data dari MongoDB untuk statistik
4. **Token-Based Auth**: JWT untuk authentication, disimpan di localStorage
5. **CORS**: Backend allow request dari frontend (origin: '\*')

---

## 📞 Support

Jika ada error atau pertanyaan:

1. Check DevTools Console (Frontend) atau Terminal (Backend)
2. Lihat section **Troubleshooting** di atas
3. Verify file changes sudah applied dengan correct

---

**Last Updated**: 2024
**Status**: ✅ Ready for Testing & Deployment
