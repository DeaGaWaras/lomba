# Test API - Absensi Haid Feature

Panduan testing lengkap untuk fitur Absensi Haid yang baru.

---

## 1️⃣ Test Register & Login

### Register Siswa

```bash
curl -X POST "http://localhost:3000/api/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Alya Susanti",
    "email": "alya@test.com",
    "password": "123456",
    "role": "siswi"
  }'
```

**Response:**

```json
{
  "success": true,
  "token": "eyJhbGc...",
  "user": {
    "_id": "...",
    "name": "Alya Susanti",
    "role": "siswi"
  }
}
```

**Simpan token** dari response untuk request selanjutnya.

---

### Register Guru

```bash
curl -X POST "http://localhost:3000/api/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Ibu Siti",
    "email": "siti@test.com",
    "password": "123456",
    "role": "guru"
  }'
```

---

### Login Guru

```bash
curl -X POST "http://localhost:3000/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "siti@test.com",
    "password": "123456"
  }'
```

**Simpan token ini juga untuk test aggregate endpoint.**

---

## 2️⃣ Test Create Absensi (dengan Haid)

### Create Absensi Haid sebagai Siswa

```bash
# Format:
SISWA_TOKEN="<token dari register siswa>"

curl -X POST "http://localhost:3000/api/absensi/" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $SISWA_TOKEN" \
  -d '{
    "alasan": "Menstruasi",
    "tanggalMulai": "2025-11-19",
    "reason": "haid",
    "date": "2025-11-19",
    "classId": "X.A"
  }'
```

**Response (201):**

```json
{
  "success": true,
  "data": {
    "_id": "...",
    "studentId": "...",
    "name": "Alya Susanti",
    "classId": "X.A",
    "date": "2025-11-19T00:00:00.000Z",
    "reason": "haid",
    "status": "approved",
    "createdAt": "2025-11-19T..."
  }
}
```

### Create Multiple Haid Records (Untuk testing aggregate)

```bash
SISWA_TOKEN="<token>"

# Hari ke-19
curl -X POST "http://localhost:3000/api/absensi/" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $SISWA_TOKEN" \
  -d '{"alasan":"Haid","tanggalMulai":"2025-11-19","reason":"haid","date":"2025-11-19","classId":"X.A"}'

# Hari ke-20
curl -X POST "http://localhost:3000/api/absensi/" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $SISWA_TOKEN" \
  -d '{"alasan":"Haid","tanggalMulai":"2025-11-20","reason":"haid","date":"2025-11-20","classId":"X.A"}'

# Hari ke-21
curl -X POST "http://localhost:3000/api/absensi/" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $SISWA_TOKEN" \
  -d '{"alasan":"Haid","tanggalMulai":"2025-11-21","reason":"haid","date":"2025-11-21","classId":"X.A"}'
```

---

## 3️⃣ Test Get All Absensi

### List Semua Absensi (Siswa: lihat sendiri, Guru: lihat semua)

```bash
SISWA_TOKEN="<token>"

curl -X GET "http://localhost:3000/api/absensi/" \
  -H "Authorization: Bearer $SISWA_TOKEN"
```

**Response:**

```json
{
  "success": true,
  "data": [
    {
      "_id": "...",
      "studentId": "...",
      "name": "Alya Susanti",
      "classId": "X.A",
      "date": "2025-11-19T00:00:00.000Z",
      "reason": "haid",
      "status": "approved"
    }
  ]
}
```

---

## 4️⃣ Test Aggregate Haid Endpoint ⭐

### Get Aggregated Haid Data (Guru Only)

```bash
GURU_TOKEN="<token dari login guru>"

curl -X GET "http://localhost:3000/api/absensi/haid/aggregate?month=2025-11&classId=X.A" \
  -H "Authorization: Bearer $GURU_TOKEN"
```

**Response (200):**

```json
{
  "success": true,
  "data": [
    {
      "studentId": "...",
      "name": "Alya Susanti",
      "classId": "X.A",
      "days": [19, 20, 21]
    }
  ]
}
```

**Penjelasan:**

- Array `days` berisi tanggal (1-31) dimana siswa memiliki `reason: "haid"` di November 2025
- Jika ada siswa lain dengan haid di bulan yang sama, akan muncul baris terpisah

### Test Tanpa Filter Class

```bash
GURU_TOKEN="<token>"

curl -X GET "http://localhost:3000/api/absensi/haid/aggregate?month=2025-11" \
  -H "Authorization: Bearer $GURU_TOKEN"
```

### Test Tanpa Filter Month (Gunakan bulan sekarang)

```bash
GURU_TOKEN="<token>"

curl -X GET "http://localhost:3000/api/absensi/haid/aggregate" \
  -H "Authorization: Bearer $GURU_TOKEN"
```

---

## 5️⃣ Test Error Cases

### Test 401 - Unauthorized (Tanpa token)

```bash
curl -X GET "http://localhost:3000/api/absensi/"
```

**Response (401):**

```json
{
  "message": "No token provided"
}
```

### Test 403 - Forbidden (Siswi tidak boleh akses aggregate)

```bash
SISWI_TOKEN="<token>"

curl -X GET "http://localhost:3000/api/absensi/haid/aggregate" \
  -H "Authorization: Bearer $SISWI_TOKEN"
```

**Response (403):**

```json
{
  "success": false,
  "message": "Forbidden - guru role required"
}
```

### Test 404 - Not Found (ID tidak ada)

```bash
SISWI_TOKEN="<token>"

curl -X GET "http://localhost:3000/api/absensi/999999999999999999999999" \
  -H "Authorization: Bearer $SISWI_TOKEN"
```

**Response (404):**

```json
{
  "success": false,
  "message": "Absen not found"
}
```

---

## 🧪 PowerShell Test Script

Buat file `test-haid.ps1`:

```powershell
# Configuration
$baseUrl = "http://localhost:3000/api"
$siwiEmail = "alya@test.com"
$siwiPwd = "123456"
$guruEmail = "siti@test.com"
$guruPwd = "123456"
$classId = "X.A"

# 1. Register Siswi
Write-Host "=== Register Siswi ===" -ForegroundColor Cyan
$regBody = @{
    name = "Alya Susanti"
    email = $siwiEmail
    password = $siwiPwd
    role = "siswi"
} | ConvertTo-Json

try {
    $regResp = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -ContentType "application/json" -Body $regBody
    $siwiData = $regResp.Content | ConvertFrom-Json
    $siwiToken = $siwiData.token
    Write-Host "✅ Siswi registered. Token: $($siwiToken.Substring(0, 20))..." -ForegroundColor Green
} catch {
    Write-Host "❌ Register siswi failed: $($_.Exception.Message)" -ForegroundColor Red
}

# 2. Register Guru
Write-Host "`n=== Register Guru ===" -ForegroundColor Cyan
$guruRegBody = @{
    name = "Ibu Siti"
    email = $guruEmail
    password = $guruPwd
    role = "guru"
} | ConvertTo-Json

try {
    $guruRegResp = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -ContentType "application/json" -Body $guruRegBody
    Write-Host "✅ Guru registered" -ForegroundColor Green
} catch {
    Write-Host "⚠️  Guru mungkin sudah ada" -ForegroundColor Yellow
}

# 3. Login Guru
Write-Host "`n=== Login Guru ===" -ForegroundColor Cyan
$loginBody = @{
    email = $guruEmail
    password = $guruPwd
} | ConvertTo-Json

try {
    $loginResp = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -ContentType "application/json" -Body $loginBody
    $guruData = $loginResp.Content | ConvertFrom-Json
    $guruToken = $guruData.token
    Write-Host "✅ Guru logged in" -ForegroundColor Green
} catch {
    Write-Host "❌ Guru login failed" -ForegroundColor Red
}

# 4. Create 3 Haid Records
Write-Host "`n=== Create Haid Records ===" -ForegroundColor Cyan
$headers = @{ Authorization = "Bearer $siwiToken" }

for ($day = 19; $day -le 21; $day++) {
    $absenBody = @{
        alasan = "Menstruasi"
        tanggalMulai = "2025-11-$day"
        reason = "haid"
        date = "2025-11-$day"
        classId = $classId
    } | ConvertTo-Json

    try {
        $absenResp = Invoke-WebRequest -Uri "$baseUrl/absensi/" -Method POST -ContentType "application/json" -Body $absenBody -Headers $headers
        Write-Host "✅ Haid record created for day $day" -ForegroundColor Green
    } catch {
        Write-Host "❌ Failed to create haid record: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# 5. Test Aggregate Endpoint
Write-Host "`n=== Test Aggregate Endpoint ⭐ ===" -ForegroundColor Cyan
$guruHeaders = @{ Authorization = "Bearer $guruToken" }

try {
    $aggResp = Invoke-WebRequest -Uri "$baseUrl/absensi/haid/aggregate?month=2025-11&classId=$classId" -Method GET -Headers $guruHeaders
    $aggData = $aggResp.Content | ConvertFrom-Json

    Write-Host "✅ Aggregate data retrieved:" -ForegroundColor Green
    $aggData.data | ForEach-Object {
        Write-Host "  - $($_.name) ($($_.classId)): days $($_.days -join ', ')" -ForegroundColor Cyan
    }
} catch {
    Write-Host "❌ Aggregate failed: $($_.Exception.Message)" -ForegroundColor Red
}

# 6. Test Permission (Siswi not allowed)
Write-Host "`n=== Test Permission (Siswi should be forbidden) ===" -ForegroundColor Cyan
try {
    $forbiddenResp = Invoke-WebRequest -Uri "$baseUrl/absensi/haid/aggregate" -Method GET -Headers $headers
    Write-Host "⚠️  Siswa was able to access (should be forbidden)" -ForegroundColor Yellow
} catch {
    if ($_.Exception.Message -like "*403*") {
        Write-Host "✅ Correctly forbidden" -ForegroundColor Green
    } else {
        Write-Host "❌ Unexpected error: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`n=== Test Complete ===" -ForegroundColor Green
```

**Jalankan:**

```bash
powershell -File test-haid.ps1
```

---

## ✅ Expected Results

| Test              | Expected         | Status |
| ----------------- | ---------------- | ------ |
| Register Siswi    | 201, token       | ✅     |
| Register Guru     | 201, token       | ✅     |
| Create Haid       | 201, record      | ✅     |
| Get All (Siswi)   | 200, own records | ✅     |
| Aggregate (Guru)  | 200, days array  | ✅     |
| Aggregate (Siswi) | 403 Forbidden    | ✅     |
| Invalid token     | 401 Unauthorized | ✅     |

---

## 📝 Notes

- Semua test response ada di bagian Response di atas
- Token berlaku 7 hari
- Aggregate mengembalikan array `days` berisi tanggal (1-31)
- Default month = bulan sekarang jika tidak di-specify

---

**Status**: ✅ Ready to Test
