# Test API endpoints

$baseUrl = "http://localhost:3000/api"

# 1. Register guru
Write-Host "=== Register Guru ===" -ForegroundColor Cyan
$registerBody = @{
    name = "testguru"
    email = "guru123@test.com"
    password = "123456"
    role = "guru"
} | ConvertTo-Json

$registerResp = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -ContentType "application/json" -Body $registerBody -ErrorAction SilentlyContinue
$registerData = $registerResp.Content | ConvertFrom-Json
Write-Host ($registerResp.Content | ConvertFrom-Json | ConvertTo-Json) -ForegroundColor Green
$token = $registerData.token
Write-Host "Token: $token`n" -ForegroundColor Yellow

# 2. Test GET /absensi/haid/aggregate (without data)
Write-Host "=== Test GET /absensi/haid/aggregate ===" -ForegroundColor Cyan
$headers = @{ Authorization = "Bearer $token" }
try {
    $aggregateResp = Invoke-WebRequest -Uri "$baseUrl/absensi/haid/aggregate?month=2025-11" -Method GET -Headers $headers -ErrorAction SilentlyContinue
    Write-Host ($aggregateResp.Content | ConvertFrom-Json | ConvertTo-Json) -ForegroundColor Green
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n✅ API Test Complete" -ForegroundColor Green
