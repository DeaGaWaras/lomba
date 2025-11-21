# Frontend-Backend Integration Guide

## Overview

This document provides a complete integration guide for the SMAN1KE Sistem absensi & Dashboard system.

**Current Status**:

- Frontend: ✅ Fully consolidated and configured
- Backend: ⚠️ Needs verification and API endpoint completion
- Integration: ⚠️ Ready for testing

---

## Architecture

### Frontend Stack

- **HTML**: 7 pages (index, login, register, dashboard, home, absensi, guru, profile)
- **CSS**: Consolidated in `assets/css/styles.css` (Tailwind + custom styles)
- **JavaScript**: 3 ES6 modules in `assets/js/`:
  - `api-consolidated.js` - API calls
  - `auth-consolidated.js` - Authentication & guards
  - `utils-consolidated.js` - Utilities

### Backend Requirements

- **Base URL**: `http://localhost:3000/api`
- **Authentication**: JWT Bearer tokens in Authorization header
- **Port**: 3000
- **Framework**: Node.js/Express recommended

---

## API Endpoints Required

### 1. Authentication (/auth)

#### POST /auth/login

```javascript
Request:
{
  "email": "user@example.com",
  "password": "password123"
}

Response (Success 200):
{
  "success": true,
  "message": "Login berhasil",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "_id": "user_id",
    "name": "User Name",
    "email": "user@example.com",
    "role": "siswi" | "guru",
    "kelas": "10A"
  }
}

Response (Error 401):
{
  "success": false,
  "message": "Email atau password salah"
}
```

#### POST /auth/register

```javascript
Request:
{
  "name": "User Name",
  "email": "user@example.com",
  "password": "password123",
  "role": "siswi",
  "kelas": "10A" // optional for guru
}

Response (Success 201):
{
  "success": true,
  "message": "Registrasi berhasil, silahkan login",
  "user": { ...user data }
}
```

#### GET /auth/profile

```
Headers: Authorization: Bearer {token}

Response (Success 200):
{
  "success": true,
  "user": {
    "_id": "user_id",
    "name": "User Name",
    "email": "user@example.com",
    "role": "siswi" | "guru",
    "kelas": "10A"
  }
}
```

#### PUT /auth/profile/update

```javascript
Headers: Authorization: Bearer {token}

Request:
{
  "name": "New Name",
  "kelas": "10B" // optional
}

Response (Success 200):
{
  "success": true,
  "message": "Profil berhasil diperbarui",
  "user": { ...updated user data }
}
```

---

### 2. absensi (Permissions) (/absensi)

#### GET /absensi

**Purpose**: Get all absensi records
**Access**: Both siswi and guru (guru sees all, siswi sees own)

```
Headers: Authorization: Bearer {token}

Response (Success 200):
{
  "success": true,
  "data": [
    {
      "_id": "absensi_id",
      "siswi": {
        "_id": "student_id",
        "name": "Student Name",
        "kelas": "10A"
      } | null,
      "nama": "Student Name", // fallback if siswi not populated
      "kelas": "10A",
      "alasan": "Menstruasi",
      "tanggalMulai": "2025-01-15",
      "tanggalSelesai": "2025-01-17",
      "status": "approved" | "rejected" | "pending",
      "createdAt": "2025-01-15T10:00:00Z",
      "updatedAt": "2025-01-15T10:00:00Z"
    }
  ]
}
```

#### GET /absensi/my

**Purpose**: Get current user's absensi records
**Access**: Authenticated users only

```
Headers: Authorization: Bearer {token}

Response: Same as /absensi but filtered to current user
```

#### POST /absensi

**Purpose**: Create new absensi request
**Important**: Automatically set status to "approved" (no approval flow needed)

```javascript
Headers: Authorization: Bearer {token}

Request:
{
  "alasan": "Menstruasi",
  "tanggalMulai": "2025-01-15",
  "tanggalSelesai": "2025-01-17"
}

Response (Success 201):
{
  "success": true,
  "message": "absensi berhasil dibuat",
  "data": {
    "_id": "absensi_id",
    "siswi": "student_id",
    "nama": "Student Name",
    "kelas": "10A",
    "alasan": "Menstruasi",
    "tanggalMulai": "2025-01-15",
    "tanggalSelesai": "2025-01-17",
    "status": "approved", // ← ALWAYS "approved"
    "createdAt": "2025-01-15T10:00:00Z"
  }
}
```

#### PUT /absensi/:id/status

**Purpose**: Update absensi status (for guru approval - currently not used but keep for future)

```javascript
Headers: Authorization: Bearer {token}

Request:
{
  "status": "approved" | "rejected"
}

Response (Success 200):
{
  "success": true,
  "message": "Status absensi berhasil diubah",
  "data": { ...updated absensi }
}
```

#### DELETE /absensi/:id

**Purpose**: Delete absensi record

```
Headers: Authorization: Bearer {token}

Response (Success 200):
{
  "success": true,
  "message": "absensi berhasil dihapus"
}
```

---

### 3. Guru (Teachers) (/guru)

#### GET /guru

**Purpose**: Get list of all guru (teachers)

```
Headers: Authorization: Bearer {token}

Response (Success 200):
{
  "success": true,
  "data": [
    {
      "_id": "guru_id",
      "name": "Guru Name",
      "nama": "Guru Name", // fallback
      "email": "guru@example.com",
      "kelas": "10A",
      "role": "guru"
    }
  ]
}
```

#### GET /guru/stats

**Purpose**: Get guru statistics

```
Response (Success 200):
{
  "success": true,
  "data": {
    "totalGuru": 5,
    "guruByKelas": { "10A": 1, "10B": 1, "11A": 3 }
  }
}
```

---

### 4. Dashboard Stats (/dashboard)

#### GET /dashboard/stats

**Purpose**: Get dashboard statistics for guru
**Access**: Guru only
**Critical**: Frontend will fall back gracefully if this endpoint fails

```
Headers: Authorization: Bearer {token}

Response (Success 200):
{
  "success": true,
  "data": {
    "totalabsensi": 45,
    "bulanIni": 12,
    "hariIni": 3,
    "kelasTerbanyak": "10A"
  }

  // OR direct structure:
  // "totalabsensi": 45,
  // "bulanIni": 12,
  // etc.
}
```

#### GET /dashboard/chart?filter=monthly|weekly|daily

**Purpose**: Get chart data for dashboard

```
Response (Success 200):
{
  "success": true,
  "data": [
    {
      "label": "January 2025",
      "value": 45
    }
  ]
}
```

#### GET /dashboard/export/pdf

**Purpose**: Export absensi data as PDF

```
Response: PDF file binary
Content-Type: application/pdf
```

#### GET /dashboard/export/excel

**Purpose**: Export absensi data as Excel

```
Response: Excel file binary
Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet
```

---

## Frontend API Usage

### JavaScript Module Structure

#### api-consolidated.js

```javascript
// These functions are imported in home.html:
import {
  getDashboardStats,
  getabsensiList,
  getGuruList,
  getProfile,
  createabsensi,
  updateabsensiStatus,
} from "../assets/js/api-consolidated.js";
```

#### auth-consolidated.js

```javascript
// These functions are imported:
import { pageGuard, logout, notify } from "../assets/js/auth-consolidated.js";
```

#### utils-consolidated.js

```javascript
import { formatDate } from "../assets/js/utils-consolidated.js";
```

---

## Frontend Flow

### 1. Home Page (index.html)

- Static landing page
- Links to login/register
- Shows feature overview

### 2. Login (pages/login.html)

```
Flow:
1. User enters email & password
2. POST /auth/login
3. Store token + user data in localStorage
4. Redirect to home.html
```

### 3. Register (pages/register.html)

```
Flow:
1. User fills form (name, email, password, role, kelas)
2. POST /auth/register
3. Auto login or redirect to login
4. Redirect to home.html
```

### 4. Home Dashboard (pages/home.html)

**Note**: This page shows different content based on user role

#### For GURU (Teachers):

```
Navigation Tabs:
├─ Dashboard (default)
│  └─ Shows stats: Total absensi, Bulan Ini, Hari Ini, Kelas Terbanyak
├─ absensi
│  └─ Shows all absensi records in the school
├─ Guru
│  └─ Shows list of all teachers
└─ Profil
   └─ Shows current user's profile
```

#### For SISWA (Students):

```
Navigation Tabs:
├─ Dashboard
│  └─ Shows "Akses Terbatas" message
├─ absensi
│  └─ Shows own absensi records
│  └─ Button: "Buat absensi" (opens modal form)
├─ Guru (hidden)
└─ Profil
   └─ Shows current user's profile

Form: Create absensi
├─ Alasan (reason)
├─ Tanggal Mulai (start date)
├─ Tanggal Selesai (end date)
└─ Buttons: Kirim absensi, Batal
```

---

## Error Handling

### Frontend Error Handling Strategy

1. **API Errors**: Caught in try-catch blocks
2. **Network Errors**: Show user-friendly messages
3. **Dashboard Stats Failure**: Shows fallback message instead of breaking
4. **Missing Data**: Uses optional chaining (?.) and default values

### Expected Error Responses

```javascript
{
  "success": false,
  "message": "Error description",
  "code": "ERROR_CODE"
}
```

### Notification System

```javascript
// Toast notifications automatically shown:
notify("Pesan sukses", "success"); // Green
notify("Pesan info", "info"); // Blue
notify("Pesan error", "error"); // Red

// Auto-dismiss after 3 seconds
```

---

## localStorage Keys

| Key      | Value            | Set By         | Cleared On |
| -------- | ---------------- | -------------- | ---------- |
| `token`  | JWT token string | login/register | logout     |
| `user`   | User object JSON | login/register | logout     |
| `userId` | User ID string   | login/register | logout     |

---

## CORS Configuration

Backend needs to allow requests from frontend:

```javascript
// Express CORS example:
const cors = require("cors");
app.use(
  cors({
    origin: ["http://localhost:5173", "http://localhost:3000", "file://"],
    credentials: true,
  })
);
```

---

## Testing Checklist

### Setup

- [ ] Backend running on `http://localhost:3000`
- [ ] All API endpoints implemented
- [ ] CORS enabled
- [ ] Database connected

### Authentication

- [ ] User can register (POST /auth/register)
- [ ] User can login (POST /auth/login)
- [ ] Token stored in localStorage
- [ ] User can logout (clears localStorage)

### Guru Features

- [ ] Guru can see dashboard stats
- [ ] Guru can see all absensi records
- [ ] Guru can see list of all teachers
- [ ] Guru can view own profile

### Siswa Features

- [ ] Student dashboard shows "Akses Terbatas"
- [ ] Student can see own absensi records
- [ ] Student can create new absensi
- [ ] New absensi status is "approved" immediately
- [ ] Student can view own profile

### Data Display

- [ ] absensi data shows: nama, kelas, alasan, tanggal, status
- [ ] Dates formatted correctly (formatDate function)
- [ ] Status badges show correct colors (green/red/yellow)
- [ ] Empty states show proper messages

### Error Cases

- [ ] Invalid login shows error message
- [ ] Network error handled gracefully
- [ ] Dashboard stats missing shows fallback UI
- [ ] API errors trigger notifications

---

## Development Tips

### Debug Mode

Open browser DevTools (F12) and check:

1. Network tab: API request/response
2. Console tab: Error messages
3. Application tab: localStorage values

### Common Issues

#### Dashboard not loading

- Check browser console for errors
- Verify `getDashboardStats()` endpoint exists
- Check token in localStorage
- Verify guru role in user data

#### absensi not appearing

- Check `getabsensiList()` response structure
- Verify data is under `.data` property or root
- Check status field name consistency

#### Login not working

- Check `/auth/login` endpoint response
- Verify user data stored in localStorage
- Check token format (should be JWT)

#### Styles not loading

- Clear browser cache
- Check CSS file path (should be `../assets/css/styles.css`)
- Verify Tailwind CDN loaded

---

## File Structure

```
frontend/
├── index.html (landing page)
├── pages/
│   ├── login.html
│   ├── register.html
│   ├── home.html (main dashboard)
│   ├── dashboard.html (redirect)
│   ├── absensi.html (redirect)
│   ├── guru.html (redirect)
│   └── profile.html (redirect)
├── assets/
│   ├── css/
│   │   └── styles.css (consolidated)
│   ├── js/
│   │   ├── api-consolidated.js
│   │   ├── auth-consolidated.js
│   │   └── utils-consolidated.js
│   └── images/
└── components/ (optional)
```

---

## Next Steps

1. **Backend Implementation**: Implement all endpoints listed above
2. **Testing**: Run through testing checklist
3. **Deployment**: Deploy to production server
4. **Monitoring**: Monitor API logs and user feedback

---

## Support

For issues or questions:

1. Check browser console for error messages
2. Verify API endpoints are working
3. Check localStorage for token/user data
4. Review this integration guide
