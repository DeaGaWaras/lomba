# ⚡ API Quick Reference

Panduan cepat untuk semua endpoint API.

---

## 🔑 Authentication

### Register

```bash
POST /api/auth/register
Content-Type: application/json

{
  "name": "string",
  "email": "string",
  "password": "string",
  "role": "siswi|guru|admin"
}

Response: 201
{
  "success": true,
  "token": "jwt-token",
  "user": { "_id", "name", "email", "role" }
}
```

### Login

```bash
POST /api/auth/login
Content-Type: application/json

{
  "email": "string",
  "password": "string"
}

Response: 200
{
  "success": true,
  "token": "jwt-token",
  "user": { "_id", "name", "email", "role" }
}
```

### Get Profile

```bash
GET /api/auth/profile
Authorization: Bearer <token>

Response: 200
{
  "success": true,
  "data": { "_id", "name", "email", "role", "kelas" }
}
```

---

## 👥 Users

### List Users

```bash
GET /api/users?siswi=true
Authorization: Bearer <token>
Roles: guru, admin

Response: 200
[
  { "_id", "name", "email", "role", "kelas" }
]
```

---

## 📋 Absensi

### Create Absensi

```bash
POST /api/absensi/
Authorization: Bearer <token>
Roles: siswi, guru, admin

{
  "alasan": "string",
  "tanggalMulai": "YYYY-MM-DD",
  "reason": "haid|sakit|ijin",
  "date": "YYYY-MM-DD",
  "classId": "string"
}

Response: 201
{
  "success": true,
  "data": { "_id", "studentId", "name", "date", "reason", "status" }
}
```

### Get All Absensi

```bash
GET /api/absensi/?month=YYYY-MM&classId=X.A&reason=haid
Authorization: Bearer <token>

Response: 200
{
  "success": true,
  "data": [
    { "_id", "studentId", "name", "date", "reason", "status" }
  ]
}
```

### Get Aggregated Haid Data ⭐

```bash
GET /api/absensi/haid/aggregate?month=2025-11&classId=X.A
Authorization: Bearer <token>
Roles: guru, admin

Response: 200
{
  "success": true,
  "data": [
    {
      "studentId": "string",
      "name": "string",
      "classId": "string",
      "days": [1, 2, 3, ...]
    }
  ]
}
```

### Get Single Absensi

```bash
GET /api/absensi/:id
Authorization: Bearer <token>

Response: 200
{
  "success": true,
  "data": { "_id", "studentId", "name", "date", "reason" }
}
```

### Delete Absensi

```bash
DELETE /api/absensi/:id
Authorization: Bearer <token>
Roles: siswi, admin, guru

Response: 200
{
  "success": true,
  "message": "Deleted"
}
```

### Generate PDF

```bash
GET /api/absensi/:id/pdf
Authorization: Bearer <token>
Roles: siswi, guru, admin

Response: 200 (PDF file)
Content-Type: application/pdf
```

---

## 👨‍🏫 Guru

### List Gurus

```bash
GET /api/guru/
Authorization: Bearer <token>

Response: 200
{
  "success": true,
  "data": [
    { "_id", "name", "email", "role" }
  ]
}
```

---

## 📊 Dashboard

### Get Stats

```bash
GET /api/dashboard/stats
Authorization: Bearer <token>

Response: 200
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

## 📈 Reports

### Daily Report

```bash
GET /api/report/daily
Authorization: Bearer <token>
Roles: guru, admin

Response: 200
{
  "success": true,
  "data": { ... }
}
```

### Weekly Report

```bash
GET /api/report/weekly
Authorization: Bearer <token>
Roles: guru, admin

Response: 200
{
  "success": true,
  "data": { ... }
}
```

### Per-Class Report

```bash
GET /api/report/per-class
Authorization: Bearer <token>
Roles: guru, admin

Response: 200
{
  "success": true,
  "data": { ... }
}
```

---

## 🆘 Error Codes

| Code | Message      | Solution                            |
| ---- | ------------ | ----------------------------------- |
| 400  | Bad Request  | Check request body format           |
| 401  | Unauthorized | Add token di Authorization header   |
| 403  | Forbidden    | User tidak punya role yang required |
| 404  | Not Found    | Resource dengan ID tidak ada        |
| 500  | Server Error | Check server logs                   |

---

## 💡 Tips

### Token Header Format

```
Authorization: Bearer eyJhbGc...
                      ↑ spasi wajib
```

### Default Values

- Month: current month (YYYY-MM)
- Status absensi: "approved"
- Token expiry: 7 days

### Rate Limiting (jika aktif)

- Auth endpoints: 5 requests/minute
- Other endpoints: 100 requests/minute

---

## 🧪 Test Commands

### PowerShell

```powershell
# Register
$body = @{name="test"; email="test@test.com"; password="123"; role="guru"} | ConvertTo-Json
Invoke-WebRequest -Uri "http://localhost:3000/api/auth/register" -Method POST -ContentType "application/json" -Body $body

# Login
$login = @{email="test@test.com"; password="123"} | ConvertTo-Json
$resp = Invoke-WebRequest -Uri "http://localhost:3000/api/auth/login" -Method POST -ContentType "application/json" -Body $login
$token = ($resp.Content | ConvertFrom-Json).token

# Get aggregate
$headers = @{Authorization="Bearer $token"}
Invoke-WebRequest -Uri "http://localhost:3000/api/absensi/haid/aggregate?month=2025-11" -Headers $headers
```

### Bash

```bash
# Register
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"name":"test","email":"test@test.com","password":"123","role":"guru"}'

# Login
TOKEN=$(curl -s -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"123"}' | jq -r '.token')

# Get aggregate
curl -X GET "http://localhost:3000/api/absensi/haid/aggregate?month=2025-11" \
  -H "Authorization: Bearer $TOKEN"
```

---

## 📞 Need Help?

- 📖 Full docs: [API_DOCUMENTATION.md](./API_DOCUMENTATION.md)
- 🔧 Deployment: [DEPLOYMENT_GUIDE.md](./DEPLOYMENT_GUIDE.md)
- 📋 Spec haid: [SPEC_ABSENSI_HAID.md](./SPEC_ABSENSI_HAID.md)
- 🚀 Readme: [README.md](./README.md)

---

**Last Updated**: 2025-11-19
