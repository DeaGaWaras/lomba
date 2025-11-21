# Backend API Requirements - Quick Reference

## Critical Endpoints (Must Have)

### 1. Authentication

```
POST /api/auth/login
POST /api/auth/register
GET /api/auth/profile
PUT /api/auth/profile/update
```

### 2. absensi Management

```
GET /api/absensi                 → Return { data: [...] }
POST /api/absensi                → Auto-set status to "approved"
PUT /api/absensi/:id/status      → Update status
DELETE /api/absensi/:id
```

### 3. Guru List

```
GET /api/guru                 → Return { data: [...] }
GET /api/guru/stats
```

### 4. Dashboard

```
GET /api/dashboard/stats      → Return { data: {...} } or { totalabsensi, bulanIni, hariIni, kelasTerbanyak }
```

---

## Response Data Structure

### absensi Object

```json
{
  "_id": "id123",
  "siswi": {
    "_id": "student_id",
    "name": "Student Name",
    "kelas": "10A"
  },
  "nama": "Student Name",
  "kelas": "10A",
  "alasan": "Menstruasi",
  "tanggalMulai": "2025-01-15",
  "tanggalSelesai": "2025-01-17",
  "status": "approved",
  "createdAt": "2025-01-15T10:00:00Z"
}
```

### Guru Object

```json
{
  "_id": "guru123",
  "name": "Teacher Name",
  "email": "teacher@school.com",
  "kelas": "10A",
  "role": "guru"
}
```

### Dashboard Stats

```json
{
  "totalabsensi": 45,
  "bulanIni": 12,
  "hariIni": 3,
  "kelasTerbanyak": "10A"
}
```

---

## Key Implementation Notes

1. **absensi Status**: When POST /api/absensi, always set status to "approved" (no approval flow)
2. **JWT Token**: Include in response on login/register
3. **User Role**: Must be "guru" or "siswi"
4. **Error Handling**: Return `{ success: false, message: "error text" }`
5. **CORS**: Enable for frontend domain
6. **Database**: Track siswi.kelas, guru.kelas for display

---

## Frontend Status

✅ **Fully Ready**:

- All pages created
- API structure defined
- Error handling implemented
- UI/UX complete
- Responsive design done
- Authentication flow coded
- absensi management coded
- Dashboard statistics coded

⚠️ **Waiting On**:

- Backend API server running
- All endpoints implemented
- Database connected
- Token authentication working
- Data validation

---

## Testing Flow

1. **Start Backend**

   ```bash
   npm start  # or your server command
   ```

2. **Open Frontend**

   ```
   http://localhost:5173  # or your frontend port
   ```

3. **Test Steps**

   - Register new account
   - Login with credentials
   - Navigate dashboard (guru) or absensi (siswi)
   - Create absensi record
   - Check data appears

4. **Debug**
   - Open DevTools (F12)
   - Check Network tab for API calls
   - Check Console for errors
   - Check Application > localStorage for token

---

## Common Backend Stack Examples

### Node.js + Express + MongoDB

```javascript
const express = require("express");
const mongoose = require("mongoose");
const jwt = require("jsonwebtoken");
const cors = require("cors");

const app = express();
app.use(cors());
app.use(express.json());

// Auth endpoints
app.post("/api/auth/login", async (req, res) => {
  // Verify user, create token
  // Return { token, user }
});

app.get("/api/auth/profile", authenticateToken, async (req, res) => {
  // Return logged-in user profile
});

// absensi endpoints
app.get("/api/absensi", authenticateToken, async (req, res) => {
  // Return absensi list filtered by role
  // res.json({ data: [...] })
});

app.post("/api/absensi", authenticateToken, async (req, res) => {
  // Create absensi with status: "approved"
  // res.json({ success: true, data: {...} })
});

// Guru endpoints
app.get("/api/guru", authenticateToken, async (req, res) => {
  // Return all gurus
  // res.json({ data: [...] })
});

// Dashboard endpoints
app.get("/api/dashboard/stats", authenticateToken, async (req, res) => {
  // Calculate stats and return
  // res.json({ data: {...} }) OR direct structure
});

app.listen(3000);
```

### Django + DRF + PostgreSQL

```python
from rest_framework import viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

class absensiViewSet(viewsets.ModelViewSet):
    def get_queryset(self):
        if self.request.user.role == 'guru':
            return absensi.objects.all()
        return absensi.objects.filter(siswi=self.request.user)

    def create(self, request):
        # Set status to "approved" automatically
        serializer = absensiSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save(status='approved', siswi=request.user)
            return Response(serializer.data, status=201)
```

---

## Support Resources

- Frontend Code: `/pages/home.html` - Main dashboard logic
- API Module: `/assets/js/api-consolidated.js` - API calls
- Auth Module: `/assets/js/auth-consolidated.js` - Authentication logic
- Integration Doc: `/FRONTEND_BACKEND_INTEGRATION.md` - Full guide
