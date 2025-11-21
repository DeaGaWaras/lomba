# ⚡ QUICK START GUIDE - SMAN1KEBULU Sistem

## 🚀 Start Backend (3 langkah)

```bash
# 1. Buka terminal di backend folder
cd "d:\belajar website\lomba\backend"

# 2. Jalankan server dengan nodemon (auto-reload saat ada perubahan)
npm run dev

# Expected output:
# 🚀 Server berjalan di http://localhost:3000
# 🟢 MongoDB terhubung ke: mongodb+srv://...
```

**Backend ready ✅** Jangan close terminal ini.

---

## 🎨 Start Frontend (2 langkah)

```bash
# 1. Buka terminal baru (jangan close backend terminal)
cd "d:\belajar website\lomba\frontend"

# 2. Jalankan dev server
npm run dev

# Expected output:
# Local: http://localhost:5173
```

**Frontend ready ✅** Buka browser ke `http://localhost:5173`

---

## 🧪 Test Workflow (5 menit)

### 1️⃣ Register Guru

- Buka: `http://localhost:5173/pages/register.html`
- **Role**: Guru
- **Nama**: Pak Ahmad
- **Email**: ahmad@example.com
- **Password**: pass123
- Click "Daftar" → Auto login ke dashboard guru

### 2️⃣ Register Siswa

- Click "Sudah punya akun? Masuk" → Click "Daftar di sini"
- **Role**: Siswa
- **Nama**: Budi
- **Email**: budi@example.com
- **Password**: pass123
- **Kelas**: X IPA 1
- Click "Daftar" → Auto login ke dashboard siswa

### 3️⃣ Buat Izin (Siswa)

- Tab "Izin" → Click "Buat Izin Baru"
- **Alasan**: Sakit
- **Tgl Mulai**: Pilih tanggal hari ini atau kemarin
- **Tgl Selesai**: Pilih tanggal 2-3 hari dari sekarang
- Click "Kirim" ✅
- **Result**: Izin langsung approved (tidak perlu approval)

### 4️⃣ Lihat Dashboard (Guru)

- Logout (profile → logout)
- Login dengan: ahmad@example.com / pass123
- **Guru bisa lihat**: Dashboard tab dengan statistik:
  - Total Izin: 1
  - Bulan Ini: 1
  - Hari Ini: 1
  - Kelas Terbanyak: X IPA 1

### 5️⃣ Lihat Semua Izin (Guru)

- Tab "Izin" → Lihat izin dari Budi dengan status "Approved"
- Tidak ada tombol Approve/Reject (otomatis approved)

---

## ✅ Checklist Integrasi

- [x] Backend: Izin model punya status field (default: "approved")
- [x] Backend: Auth response include kelas field
- [x] Backend: Dashboard endpoint GET /api/dashboard/stats tersedia
- [x] Backend: Auto-approve izin saat dibuat (status: "approved")
- [x] Frontend: getDashboardStats() calling correct endpoint
- [x] Frontend: Login/Register storing user dengan kelas
- [x] Frontend: Dashboard showing stats untuk guru
- [x] Frontend: No approve/reject buttons
- [x] CORS: Backend allow request dari frontend

---

## 📁 File Changes Summary

### Backend ✏️

1. `src/models/Izin.js` - Added status field
2. `src/controllers/auth.controller.js` - Added kelas to responses
3. `src/controllers/dashboard.controller.js` - NEW (stats aggregation)
4. `src/routes/dashboard.routes.js` - NEW
5. `src/app.js` - Register dashboard routes

### Frontend ✅

- No changes needed (already had correct setup)

---

## 🆘 If Something Goes Wrong

### Backend not starting?

```bash
# Check port 3000 not in use
netstat -ano | findstr :3000

# Clear node_modules and reinstall
rm -r node_modules
npm install
npm run dev
```

### MongoDB connection error?

```
❌ MONGO_URI tidak ditemukan
```

→ Check `.env` file has correct MongoDB URI

### Frontend can't reach backend?

→ Make sure backend running at `http://localhost:3000`
→ Check DevTools → Network tab → check request to `/api/*`

### Dashboard showing "Data Tidak Tersedia"?

→ Check backend console for error messages
→ Verify `/api/dashboard/stats` returning valid JSON
→ Make sure logged in as guru, not siswa

---

## 📊 What's Different from Before?

| Feature       | Before                | After                       |
| ------------- | --------------------- | --------------------------- |
| Izin Status   | None                  | Auto-approved ✅            |
| Approval Flow | Manual approve/reject | Removed ✅                  |
| User Data     | name, email, role     | + kelas field ✅            |
| Dashboard     | Not available         | GET /api/dashboard/stats ✅ |
| Guru Access   | Can't see all izin    | Can see all + stats ✅      |

---

## 🎯 Next Steps

After testing works:

1. Integrate dengan kebutuhan real (UI refinement)
2. Deploy ke production (e.g., Vercel/Railway)
3. Setup database backup
4. Add email notifications untuk izin
5. Add export report (PDF/Excel)

---

**Integration Complete! 🎉**
Ready untuk production testing.

For detailed guide: Lihat `INTEGRATION_GUIDE.md`
