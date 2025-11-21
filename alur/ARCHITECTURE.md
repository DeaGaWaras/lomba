# System Architecture - SMAN1KE Izin Management

## 📊 System Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                         BROWSER / FRONTEND                          │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │                   Single Page App (SPA)                      │   │
│  │                                                               │   │
│  │  ├─ pages/                                                    │   │
│  │  │  ├─ index.html          (Landing)                         │   │
│  │  │  ├─ login.html          (Auth Entry)                      │   │
│  │  │  ├─ register.html       (User Signup)                     │   │
│  │  │  ├─ home.html           (Main Dashboard)                  │   │
│  │  │  │  └─ 4 Tabs:                                            │   │
│  │  │  │     ├─ Dashboard    (Stats - Guru only)               │   │
│  │  │  │     ├─ Izin        (Izin List)                        │   │
│  │  │  │     ├─ Guru        (Guru List)                        │   │
│  │  │  │     └─ Profil      (User Profile)                     │   │
│  │  │                                                            │   │
│  │  ├─ assets/js/                                                │   │
│  │  │  ├─ auth-consolidated.js    (Auth & Notifications)        │   │
│  │  │  ├─ api-consolidated.js     (API Wrapper Layer)          │   │
│  │  │  └─ utils-consolidated.js   (Utilities)                  │   │
│  │  │                                                            │   │
│  │  ├─ assets/css/                                               │   │
│  │  │  └─ styles.css              (Custom Styles)              │   │
│  │  │                                                            │   │
│  │  └─ assets/                                                   │   │
│  │     └─ Tailwind CDN + Font Awesome                           │   │
│  │                                                               │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                                                                      │
│                         localStorage                               │
│          ┌──────────────────────────────────────────────┐          │
│          │ token: "eyJ..."                              │          │
│          │ user: {id, name, email, role, kelas}        │          │
│          │ userId: "507f1f77bcf86cd799439011"          │          │
│          └──────────────────────────────────────────────┘          │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              │ HTTP/JSON
                              │ Bearer Token in Header
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    BACKEND SERVER (Port 3000)                       │
│                      Express.js + MongoDB                           │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │                    API ROUTES LAYER                          │   │
│  │                                                               │   │
│  │  /api/auth/          [authController]                        │   │
│  │  ├─ POST   /register        → register()                     │   │
│  │  ├─ POST   /login           → login()                        │   │
│  │  └─ GET    /profile         → profile() [auth required]      │   │
│  │                                                               │   │
│  │  /api/izin/          [izinController]                        │   │
│  │  ├─ POST   /                → createIzin() [auto-approve]    │   │
│  │  ├─ GET    /                → getAll()                       │   │
│  │  ├─ GET    /:id             → getOne()                       │   │
│  │  ├─ DELETE /:id             → deleteIzin()                   │   │
│  │  └─ GET    /:id/pdf         → generatePdf()                  │   │
│  │                                                               │   │
│  │  /api/guru/          [guruController]                        │   │
│  │  └─ GET    /                → listGurus()                    │   │
│  │                                                               │   │
│  │  /api/dashboard/     [dashboardController] ✨ NEW             │   │
│  │  └─ GET    /stats           → getStats() [guru/admin only]   │   │
│  │                                                               │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                              │                                       │
│                              ▼                                       │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │              MIDDLEWARE LAYER                                │   │
│  │                                                               │   │
│  │  ├─ CORS          (origin: '*', methods: GET/POST/PUT/DEL)  │   │
│  │  ├─ Body Parser   (express.json, urlencoded)                │   │
│  │  ├─ Morgan        (HTTP request logging)                    │   │
│  │  ├─ Helmet        (Security headers)                        │   │
│  │  ├─ Auth Middleware  (JWT token verification)              │   │
│  │  └─ Role Middleware  (Access control)                       │   │
│  │                                                               │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                              │                                       │
│                              ▼                                       │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │              DATA LAYER (Mongoose Models)                    │   │
│  │                                                               │   │
│  │  User                    Izin                                │   │
│  │  ├─ _id                 ├─ _id                              │   │
│  │  ├─ name                ├─ siswa (ref: User) [FK]           │   │
│  │  ├─ email               ├─ alasan                           │   │
│  │  ├─ password            ├─ tanggalMulai                     │   │
│  │  ├─ role                ├─ tanggalSelesai                   │   │
│  │  ├─ kelas               ├─ status ✨ [NEW]                  │   │
│  │  └─ createdAt           │  enum: [pending, approved, reject]│   │
│  │                         │  default: "approved"              │   │
│  │                         ├─ createdAt                        │   │
│  │                         ├─ notes                            │   │
│  │                         └─ guruPembimbing                   │   │
│  │                                                               │   │
│  │                                                               │   │
│  │  Utils                   Config                              │   │
│  │  ├─ pdfGenerator.js      ├─ db.js (MongoDB)                │   │
│  │  └─ (more as needed)     └─ jwt.js (7-day expiry)          │   │
│  │                                                               │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                              │                                       │
│                              ▼                                       │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │         ERROR HANDLER (Centralized Error Handling)           │   │
│  │                                                               │   │
│  │  Try-Catch in Controllers                                   │   │
│    └─> next(err) ──────────────┬─────────────────────────────┐ │   │
│                                 │                             │ │   │
│                                 ▼                             ▼ │   │
│                    res.status(...).json({      Browser sees: │ │   │
│                      success: false,           {            │ │   │
│                      message: "error desc"       success: false │   │
│                    })                          message: "..."  │   │
│                                               }                │ │   │
│  └──────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                        DATABASE (MongoDB)                           │
│                      mongodb+srv://SMANIKE...                       │
│                                                                      │
│   Cluster0 → smanike_db → Collections:                             │
│                           ├─ users       (Student/Guru accounts)   │
│                           ├─ izins       (Permission records)       │
│                           └─ (more as needed)                       │
│                                                                      │
│   Documents Example:                                               │
│   {                                                                 │
│     "_id": ObjectId("..."),                                        │
│     "siswa": ObjectId("..."),                                      │
│     "alasan": "Sakit",                                             │
│     "tanggalMulai": ISODate("2024-01-15"),                         │
│     "tanggalSelesai": ISODate("2024-01-17"),                       │
│     "status": "approved",  ✨ [NEW, default set]                  │
│     "createdAt": ISODate("2024-01-15T10:00:00Z")                  │
│   }                                                                 │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 🔐 Authentication Flow

```
REGISTER/LOGIN FLOW:

  User Input              Backend                 LocalStorage
  (email, pwd)
      │                    │                           │
      ├──────────────────→ POST /auth/register/login   │
      │                    │                           │
      │                    ├─ Hash password (bcryptjs) │
      │                    ├─ Find/Create user         │
      │                    ├─ Generate JWT token       │
      │                    └─ Return {token, user}     │
      │                    │                           │
      │  ←──────────────────                           │
      │ {token, user}                                  │
      │                    │                    ┌──────┘
      │                    │                    │
      └─────────────────────────────────────→  localStorage.setItem("token", token)
                           │                    localStorage.setItem("user", user)
                           │
                           ▼
              Subsequent API Requests:

              fetch("/api/izin", {
                headers: {
                  "Authorization": "Bearer {token}"
                }
              })
                           │
                           ├─ JWT Verified by auth.middleware
                           ├─ User populated in req.user
                           ├─ Response returned with data
                           └─ Client uses localStorage data


TOKEN EXPIRY (7 days):

  JWT Payload: { id, role, exp: 1234567890 }
                                      └─ Unix timestamp

  On each request:
  ├─ Frontend checks if token expired
  ├─ If expired: clear localStorage & redirect to login
  └─ If valid: include in Authorization header
```

---

## 📊 Data Flow Diagram

```
SISWA CREATES IZIN:

  Siswa                Frontend              Backend             Database
  (Fill form)
      │                   │                    │                    │
      │─ Input data ─────→│                    │                    │
      │                   │                    │                    │
      │                   │─ Validate ─────────│                    │
      │                   │                    │                    │
      │                   │ POST /api/izin     │                    │
      │                   │ with token ────────→                    │
      │                   │                    │                    │
      │                   │                    ├─ Verify token      │
      │                   │                    │                    │
      │                   │                    ├─ Create izin       │
      │                   │                    │ {status: "approved"}
      │                   │                    │                    │
      │                   │                    ├──────────────────→ │
      │                   │                    │    save()         │
      │                   │                    │                    │
      │                   │                    │ ←────────────────── │
      │                   │                    │ Document saved      │
      │                   │                    │                    │
      │ ←─ Success toast ─│ ← {success, data}  │                    │
      │                   │                    │                    │
      │                   ├─ Refresh list ────→│ GET /api/izin      │
      │                   │                    │                    │
      │                   │                    │ ←────────────────── │
      │                   │                    │  All izins with     │
      │                   │ ← {data: []}  ←────│  status: approved  │
      │                   │                    │                    │
      └─ Show "Approved"  │                    │                    │
         in list          │                    │                    │


GURU VIEWS DASHBOARD:

  Guru                Frontend              Backend             Database
      │                   │                    │                    │
      │─ Click Dashboard→ │                    │                    │
      │                   │                    │                    │
      │                   │ GET /api/dashboard/stats                │
      │                   │ with token ────────→                    │
      │                   │                    │                    │
      │                   │                    ├─ Verify token      │
      │                   │                    ├─ Check role = guru │
      │                   │                    │                    │
      │                   │                    ├──────────────────→ │
      │                   │                    │ Izin.find() ← all   │
      │                   │                    │                    │
      │                   │                    │ ←────────────────── │
      │                   │                    │ Array of all izins  │
      │                   │                    │                    │
      │                   │                    ├─ Count total        │
      │                   │                    ├─ Filter this month  │
      │                   │                    ├─ Filter today       │
      │                   │                    ├─ Find max kelas     │
      │                   │                    │                    │
      │ ← Display stats ─ │ ← {data: stats} ← │                    │
      │                   │                    │                    │
      ├─ Total: 25        │                    │                    │
      ├─ Month: 5         │                    │                    │
      ├─ Today: 1         │                    │                    │
      └─ Class: X IPA 1   │                    │                    │
```

---

## 🔄 Request Response Cycle

```
REQUEST HEADERS:
  GET /api/dashboard/stats HTTP/1.1
  Host: localhost:3000
  Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
  Content-Type: application/json

RESPONSE HEADERS:
  HTTP/1.1 200 OK
  Content-Type: application/json
  Access-Control-Allow-Origin: *
  X-Content-Type-Options: nosniff
  ...

RESPONSE BODY:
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

---

## 🎯 Access Control Matrix

```
Endpoint                  Siswa    Guru    Admin   NoAuth
─────────────────────────────────────────────────────────
POST /auth/register       ✅       ✅      ✅      ✅
POST /auth/login          ✅       ✅      ✅      ✅
GET  /auth/profile        ✅       ✅      ✅      ❌

POST /izin                ✅       ✅      ✅      ❌
GET  /izin                ✅*      ✅*     ✅      ❌
(* Siswa sees own, Guru sees all)
GET  /izin/:id            ✅*      ✅      ✅      ❌
(* Siswa can only see own)
DELETE /izin/:id          ✅*      ✅      ✅      ❌
(* Siswa can only delete own)
GET  /izin/:id/pdf        ✅*      ✅      ✅      ❌

GET  /guru                ✅       ✅      ✅      ❌

GET  /dashboard/stats     ❌       ✅      ✅      ❌
```

---

## 📱 Frontend Page Navigation

```
/pages/
├─ index.html  (/)
│  └─ Click "Masuk" → /pages/login.html
│  └─ Click "Daftar" → /pages/register.html
│
├─ login.html
│  ├─ Success → Redirect to /pages/home.html#dashboard
│  ├─ "Belum punya akun?" → /pages/register.html
│  └─ Auto-redirect if logged in
│
├─ register.html
│  ├─ Success → Redirect to /pages/home.html#dashboard
│  ├─ "Sudah punya akun?" → /pages/login.html
│  └─ Auto-redirect if logged in
│
└─ home.html (Main Dashboard)
   ├─ Hash routing: #dashboard, #izin, #guru, #profile
   │  └─ Use window.location.hash to determine active tab
   │
   ├─ Tab: Dashboard (Guru/Admin only)
   │  ├─ API: GET /api/dashboard/stats
   │  └─ Display: Stats cards (total, month, day, class)
   │
   ├─ Tab: Izin
   │  ├─ API: GET /api/izin
   │  ├─ Display: List of izins with status
   │  ├─ Siswa: Shows own only + "Create" button
   │  └─ Guru: Shows all izins
   │
   ├─ Tab: Guru
   │  ├─ API: GET /api/guru
   │  └─ Display: Grid of guru names/emails
   │
   └─ Tab: Profile
      ├─ API: GET /auth/profile
      └─ Display: User info (name, email, role, kelas)
```

---

## 🔌 API Integration Points

```
Frontend JS Module            Calls                Backend Endpoint
─────────────────────────────────────────────────────────────────
auth-consolidated.js
  ├─ loginUser()            → POST /api/auth/login
  ├─ registerUser()          → POST /api/auth/register
  ├─ getProfile()            → GET /api/auth/profile
  └─ logout()                → (Clear localStorage)

api-consolidated.js
  ├─ getIzinList()           → GET /api/izin
  ├─ getMyIzin()             → GET /api/izin (siswa=me)
  ├─ createIzin()            → POST /api/izin
  ├─ updateIzinStatus()      → PUT /api/izin/:id/status [NOT USED]
  ├─ deleteIzin()            → DELETE /api/izin/:id
  ├─ getGuruList()           → GET /api/guru
  ├─ getDashboardStats()     → GET /api/dashboard/stats ✨ [NEW]
  ├─ getChartData()          → GET /api/dashboard/chart [Optional]
  ├─ exportPDF()             → GET /api/dashboard/export/pdf [Optional]
  └─ exportExcel()           → GET /api/dashboard/export/excel [Optional]

home.html
  ├─ setupRoleUI()           → GET /api/auth/profile
  ├─ showDashboard()         → GET /api/dashboard/stats ✨ [NEW]
  ├─ showIzin()              → GET /api/izin
  ├─ showGuru()              → GET /api/guru
  ├─ showProfile()            → GET /auth/profile
  └─ createIzin form submit  → POST /api/izin
```

---

## 📈 Database Schema Relationships

```
┌──────────────────────┐
│      User            │
├──────────────────────┤
│ _id (PK)            │
│ name                │
│ email (unique)      │
│ password (hashed)   │
│ role (enum)         │
│ kelas               │
│ createdAt           │
└──────────────────────┘
         ▲
         │ 1:N
         │
         └──→ ┌──────────────────────┐
              │      Izin            │
              ├──────────────────────┤
              │ _id (PK)            │
              │ siswa (FK→User._id) │ ◄─ Points to student
              │ alasan              │
              │ tanggalMulai        │
              │ tanggalSelesai      │
              │ status ✨ [NEW]     │
              │ guruPembimbing (FK) │ ◄─ Optional: teacher reference
              │ createdAt           │
              │ notes               │
              └──────────────────────┘
```

---

## ✅ Testing Checklist Matrix

```
Feature              Siswa    Guru    Frontend    Backend
────────────────────────────────────────────────────────
Register             ✅       ✅      ✅          ✅
Login                ✅       ✅      ✅          ✅
View Profile         ✅       ✅      ✅          ✅
Create Izin          ✅       ✅      ✅          ✅*
Auto-approval        ✅       ✅      ✅          ✅*
View Own Izin        ✅       ❌      ✅          ✅
View All Izin        ❌       ✅      ❌          ✅
View Dashboard       ❌       ✅      ❌          ✅
View Guru List       ✅       ✅      ✅          ✅
Delete Own Izin      ✅       ❌      ✅          ✅
Logout               ✅       ✅      ✅          ✅

* = Shows status: "approved" (auto)
```

---

**Architecture Document Prepared: November 18, 2025**  
**Status**: ✅ Ready for Implementation & Testing
