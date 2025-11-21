# 📚 Dokumentasi API Backend — Sekolah Management System

## 📖 Daftar Isi

1. [Overview](#overview)
2. [Setup & Installation](#setup--installation)
3. [Authentikasi](#authentikasi)
4. [Endpoint API](#endpoint-api)
5. [Error Handling](#error-handling)
6. [Contoh Request/Response](#contoh-requestresponse)
7. [Database Schema](#database-schema)

---

## Overview

Backend ini adalah REST API untuk Sistem Management Sekolah dibangun dengan:

- **Framework**: Express.js
- **Database**: MongoDB (Mongoose ODM)
- **Authentication**: JWT (JSON Web Token)
- **Server Port**: 3000 (default)

### Features

- ✅ Authentikasi dengan JWT
- ✅ Role-based access control (siswi, guru, admin)
- ✅ Manajemen Absensi (termasuk Absensi Haid/Menstruasi)
- ✅ Laporan & Dashboard
- ✅ PDF Generation
- ✅ Scheduled Reports

---

## Setup & Installation

### Prerequisites

- Node.js v14+
- npm atau yarn
- MongoDB Account (Atlas / Local)
- Environment variables configured

### Installation Steps

```bash
# 1. Clone repository
git clone <repo-url>
cd backend

# 2. Install dependencies
npm install

# 3. Setup .env file
cp .env.example .env
# Edit .env dengan konfigurasi MongoDB & JWT Secret

# 4. Start server
npm start

# Development (dengan auto-reload)
npm run dev
```

### Environment Variables (.env)

```env
# Server
PORT=3000

# Database
MONGO_URI=mongodb+srv://<user>:<password>@<cluster>.mongodb.net/<db>?retryWrites=true&w=majority

# JWT Auth
JWT_SECRET=your-secret-key-min-32-chars
JWT_EXPIRES_IN=7d

# Email Configuration (untuk laporan otomatis)
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USER=your-email@gmail.com
MAIL_PASSWORD=your-app-password
MAIL_FROM=noreply@smanike.sch.id
```

---

## Authentikasi

Semua endpoint (kecuali `/api/auth/register` dan `/api/auth/login`) memerlukan JWT token.

### Header Requirement

```
Authorization: Bearer <jwt-token>
Content-Type: application/json
```

### Token Format

```
Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6IjY3MzQ1NjI4ZTEyMzQ1Njc4OTBhYmNkZWYiLCJyb2xlIjoiZ3VydSIsImlhdCI6MTczMTk5NDgwMH0.abcdefg...
```

---

## Endpoint API

### 1. Authentication Endpoints

#### Register User

```
POST /api/auth/register
```

**Request Body:**

```json
{
  "name": "Budi Santoso",
  "email": "budi@example.com",
  "password": "securepassword123",
  "role": "siswi" // siswi | guru | admin
}
```

**Response (201):**

```json
{
  "success": true,
  "message": "User registered successfully",
  "token": "eyJhbGc...",
  "user": {
    "_id": "507f1f77bcf86cd799439011",
    "name": "Budi Santoso",
    "email": "budi@example.com",
    "role": "siswi"
  }
}
```

---

#### Login

```
POST /api/auth/login
```

**Request Body:**

```json
{
  "email": "budi@example.com",
  "password": "securepassword123"
}
```

**Response (200):**

```json
{
  "success": true,
  "message": "Login successful",
  "token": "eyJhbGc...",
  "user": {
    "_id": "507f1f77bcf86cd799439011",
    "name": "Budi Santoso",
    "email": "budi@example.com",
    "role": "siswi"
  }
}
```

---

#### Get Profile

```
GET /api/auth/profile
Authorization: Bearer <token>
```

**Response (200):**

```json
{
  "success": true,
  "data": {
    "_id": "507f1f77bcf86cd799439011",
    "name": "Budi Santoso",
    "email": "budi@example.com",
    "role": "siswi",
    "kelas": "12A"
  }
}
```

---

### 2. Absensi Endpoints

#### Create Absensi

```
POST /api/absensi/
Authorization: Bearer <token>
Roles: siswi, guru, admin
```

**Request Body:**

```json
{
  "alasan": "Sakit",
  "tanggalMulai": "2025-11-19",
  "reason": "sakit",
  "date": "2025-11-19",
  "classId": "X.A"
}
```

**Response (201):**

```json
{
  "success": true,
  "data": {
    "_id": "507f1f77bcf86cd799439011",
    "studentId": "507f1f77bcf86cd799439012",
    "name": "Budi Santoso",
    "classId": "X.A",
    "date": "2025-11-19T00:00:00.000Z",
    "reason": "sakit",
    "status": "approved",
    "createdAt": "2025-11-19T10:30:00.000Z"
  }
}
```

---

#### Get All Absensi

```
GET /api/absensi/
Authorization: Bearer <token>
```

**Query Parameters (opsional):**

- `classId` - Filter by class
- `month` - Filter by month (YYYY-MM)
- `reason` - Filter by reason (haid, sakit, ijin)

**Response (200):**

```json
{
  "success": true,
  "data": [
    {
      "_id": "507f1f77bcf86cd799439011",
      "studentId": "507f1f77bcf86cd799439012",
      "name": "Budi Santoso",
      "classId": "X.A",
      "date": "2025-11-19T00:00:00.000Z",
      "reason": "sakit",
      "status": "approved",
      "createdAt": "2025-11-19T10:30:00.000Z"
    }
  ]
}
```

---

#### Get Aggregated Haid Data ⭐

```
GET /api/absensi/haid/aggregate
Authorization: Bearer <token>
Roles: guru, admin
```

**Query Parameters (opsional):**

- `month` - Format YYYY-MM (default: current month)
- `classId` - Class ID untuk filter

**Example:**

```
GET /api/absensi/haid/aggregate?month=2025-11&classId=X.A
```

**Response (200):**

```json
{
  "success": true,
  "data": [
    {
      "studentId": "507f1f77bcf86cd799439012",
      "name": "Alya S.",
      "classId": "X.A",
      "days": [1, 2, 3, 6, 7, 14, 15]
    },
    {
      "studentId": "507f1f77bcf86cd799439013",
      "name": "Bunga A.",
      "classId": "X.A",
      "days": [5, 6, 7, 8, 20, 21]
    }
  ]
}
```

**Penjelasan:** Array `days` berisi tanggal (1-31) di bulan yang diminta ketika siswi memiliki `reason: "haid"`.

---

#### Get Single Absensi

```
GET /api/absensi/:id
Authorization: Bearer <token>
```

**Response (200):**

```json
{
  "success": true,
  "data": {
    "_id": "507f1f77bcf86cd799439011",
    "studentId": "507f1f77bcf86cd799439012",
    "name": "Budi Santoso",
    "date": "2025-11-19T00:00:00.000Z",
    "reason": "sakit"
  }
}
```

---

#### Delete Absensi

```
DELETE /api/absensi/:id
Authorization: Bearer <token>
Roles: siswi, admin, guru
```

**Response (200):**

```json
{
  "success": true,
  "message": "Deleted"
}
```

---

#### Generate PDF

```
GET /api/absensi/:id/pdf
Authorization: Bearer <token>
Roles: siswi, guru, admin
```

**Response:** PDF file (application/pdf)

---

### 3. User Endpoints

#### Get Users List

```
GET /api/users
Authorization: Bearer <token>
Roles: guru, admin
```

**Query Parameters:**

- `siswi=true` - Filter untuk user dengan role siswi

**Response (200):**

```json
[
  {
    "_id": "507f1f77bcf86cd799439012",
    "name": "Budi Santoso",
    "email": "budi@example.com",
    "role": "siswi",
    "kelas": "X.A"
  }
]
```

---

### 4. Guru Endpoints

#### List Gurus

```
GET /api/guru/
Authorization: Bearer <token>
```

**Response (200):**

```json
{
  "success": true,
  "data": [
    {
      "_id": "507f1f77bcf86cd799439010",
      "name": "Ibu Siti",
      "email": "siti@example.com",
      "role": "guru"
    }
  ]
}
```

---

### 5. Dashboard Endpoints

#### Get Dashboard Stats

```
GET /api/dashboard/stats
Authorization: Bearer <token>
```

**Response (200):**

```json
{
  "success": true,
  "data": {
    "totalStudents": 450,
    "totalClasses": 15,
    "attendanceRate": 92.5,
    "totalAbsent": 35
  }
}
```

---

### 6. Report Endpoints

#### Daily Report

```
GET /api/report/daily
Authorization: Bearer <token>
Roles: guru, admin
```

---

#### Weekly Report

```
GET /api/report/weekly
Authorization: Bearer <token>
Roles: guru, admin
```

---

#### Per-Class Report

```
GET /api/report/per-class
Authorization: Bearer <token>
Roles: guru, admin
```

---

## Error Handling

### Error Response Format

Semua error response mengikuti format:

```json
{
  "success": false,
  "message": "Error description"
}
```

### Common HTTP Status Codes

| Code | Meaning      | Contoh                               |
| ---- | ------------ | ------------------------------------ |
| 200  | OK           | Request berhasil                     |
| 201  | Created      | Resource berhasil dibuat             |
| 400  | Bad Request  | Input invalid                        |
| 401  | Unauthorized | Token tidak valid/expired            |
| 403  | Forbidden    | Tidak punya akses (role tidak cocok) |
| 404  | Not Found    | Resource tidak ditemukan             |
| 500  | Server Error | Error di server                      |

### Contoh Error Response

**401 - Token Invalid:**

```json
{
  "success": false,
  "message": "Invalid or expired token"
}
```

**403 - Forbidden:**

```json
{
  "success": false,
  "message": "Forbidden - guru role required"
}
```

**404 - Not Found:**

```json
{
  "success": false,
  "message": "Absensi not found"
}
```

---

## Contoh Request/Response

### Workflow Lengkap: Register → Login → Create Absensi → Get Aggregate

#### 1️⃣ Register siswi

```bash
curl -X POST "http://localhost:3000/api/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Alya Susanti",
    "email": "alya@school.com",
    "password": "secure123",
    "role": "siswi"
  }'
```

**Response:**

```json
{
  "success": true,
  "token": "eyJhbGc...",
  "user": { "name": "Alya Susanti", "role": "siswi" }
}
```

#### 2️⃣ Register Guru

```bash
curl -X POST "http://localhost:3000/api/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Ibu Siti",
    "email": "siti@school.com",
    "password": "secure123",
    "role": "guru"
  }'
```

#### 3️⃣ Login Guru

```bash
curl -X POST "http://localhost:3000/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "siti@school.com",
    "password": "secure123"
  }'
```

**Response:**

```json
{
  "success": true,
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": { "name": "Ibu Siti", "role": "guru" }
}
```

Simpan token ini untuk request selanjutnya.

#### 4️⃣ Create Absensi Haid (sebagai siswi)

```bash
STUDENT_TOKEN="eyJhbGc..."  # dari step 1
curl -X POST "http://localhost:3000/api/absensi/" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $STUDENT_TOKEN" \
  -d '{
    "reason": "haid",
    "date": "2025-11-19",
    "classId": "X.A"
  }'
```

**Response:**

```json
{
  "success": true,
  "data": {
    "_id": "507f...",
    "studentId": "507f...",
    "name": "Alya Susanti",
    "classId": "X.A",
    "date": "2025-11-19T00:00:00.000Z",
    "reason": "haid",
    "status": "approved"
  }
}
```

#### 5️⃣ Get Aggregated Haid Data (sebagai Guru)

```bash
GURU_TOKEN="eyJhbGc..."  # dari step 3
curl -X GET "http://localhost:3000/api/absensi/haid/aggregate?month=2025-11&classId=X.A" \
  -H "Authorization: Bearer $GURU_TOKEN"
```

**Response:**

```json
{
  "success": true,
  "data": [
    {
      "studentId": "507f...",
      "name": "Alya Susanti",
      "classId": "X.A",
      "days": [19, 20, 21]
    }
  ]
}
```

---

## Database Schema

### Collection: `users`

```javascript
{
  _id: ObjectId,
  name: String,
  email: String (unique),
  password: String (hashed),
  role: String enum ['siswi', 'guru', 'admin'],
  kelas: String,          // khusus siswi
  createdAt: Date,
  updatedAt: Date
}
```

### Collection: `absens` (Absensi)

```javascript
{
  _id: ObjectId,
  studentId: ObjectId (ref: users),
  name: String,           // denormalized
  classId: String,
  date: Date,
  reason: String enum ['haid', 'sakit', 'ijin', null],
  status: String enum ['pending', 'approved', 'rejected'],
  notes: String,
  createdAt: Date,
  updatedAt: Date,

  // Legacy fields (backward compatibility)
  siswi: ObjectId,
  alasan: String,
  tanggalMulai: Date
}
```

---

## Tips & Best Practices

### 1. Token Management

- Simpan token di localStorage (secure) atau sessionStorage
- Refresh token sebelum expire (7 hari)
- Hapus token saat logout

### 2. Error Handling di Frontend

```javascript
const handleApiError = (error) => {
  if (error.response?.status === 401) {
    // Token invalid → redirect to login
  } else if (error.response?.status === 403) {
    // Tidak punya akses → show permission denied
  } else {
    // Handle error lainnya
  }
};
```

### 3. Request Optimization

- Gunakan query parameters untuk filter (jangan fetch semua data)
- Implement pagination untuk list endpoints
- Cache response yang jarang berubah

### 4. Security

- ✅ Jangan hardcode token
- ✅ Gunakan HTTPS di production
- ✅ Validate input di frontend dan backend
- ✅ Rate limiting untuk auth endpoints

---

## Troubleshooting

### Port 3000 already in use

```bash
# Find process using port 3000
lsof -i :3000

# Kill process
kill -9 <PID>

# Or use different port
PORT=3001 npm start
```

### MongoDB Connection Error

```
Error: connect ECONNREFUSED 127.0.0.1:27017
```

**Solution:**

- Pastikan MongoDB running locally atau check MONGO_URI di .env
- Test connection dengan MongoDB Compass

### JWT Token Invalid

```
Error: Invalid or expired token
```

**Solution:**

- Ensure token included di Authorization header
- Format: `Bearer <token>` (ada spasi)
- Check token expiry: `JWT_EXPIRES_IN=7d`

---

## Support & Contact

- 📧 Email: backend-support@school.com
- 📝 Issues: [GitHub Issues]
- 📚 Docs: [Full Documentation]

---

**Version**: 1.0  
**Last Updated**: 2025-11-19  
**Status**: ✅ Production Ready
