# 📚 Documentation Index

Panduan navigasi untuk semua dokumentasi backend.

---

## 📖 Main Documentation Files

### 1. **README.md** — Start Here! 🚀

- Overview project
- Quick start (setup dalam 5 menit)
- Feature overview
- Project structure
- **Best for**: Developers yang baru, quick overview

### 2. **API_DOCUMENTATION.md** — API Details 🔌

- Setup & installation lengkap
- Authentication & JWT
- Semua endpoint dengan request/response examples
- Error handling
- Complete workflow examples
- Database schema
- **Best for**: API integration, troubleshooting

### 3. **QUICK_REFERENCE.md** — Cheat Sheet ⚡

- Semua endpoint dalam format ringkas
- cURL & PowerShell commands
- Error codes & solutions
- **Best for**: Quick lookup saat development

### 4. **DEPLOYMENT_GUIDE.md** — Production Setup 🚀

- Environment variables setup
- MongoDB Atlas configuration
- Email (Nodemailer) setup
- Docker deployment
- Heroku/AWS/DigitalOcean deployment
- Monitoring & logging
- Pre-production checklist
- **Best for**: DevOps, deployment, production setup

### 5. **SPEC_ABSENSI_HAID.md** — Feature Specification 📋

- Detailed specification untuk fitur Absensi Haid/Menstruasi
- Endpoint aggregation detail
- Database schema recommendations
- Backend implementation examples
- Frontend integration notes
- **Best for**: Understanding haid feature, implementation detail

---

## 🗂️ File Structure

```
backend/
├── README.md                      ← START HERE
├── QUICK_REFERENCE.md             ← Quick lookup
├── API_DOCUMENTATION.md           ← Full API docs
├── DEPLOYMENT_GUIDE.md            ← Production deployment
├── SPEC_ABSENSI_HAID.md          ← Feature specification
├── DOCUMENTATION_INDEX.md         ← Ini file (navigation)
│
├── src/
│   ├── app.js
│   ├── controllers/
│   │   └── absen.controller.js    (contains getHaidAggregate)
│   ├── routes/
│   │   └── absen.routes.js        (contains /haid/aggregate route)
│   ├── models/
│   │   └── Absen.js               (updated with haid fields)
│   └── ...
│
├── .env                           ← Create from template
├── package.json
└── test-api.ps1                   ← PowerShell test script
```

---

## 🎯 How to Use Documentation

### Scenario 1: I'm New to This Project

1. Read **README.md** (5 min)
2. Follow Quick Start section
3. Read **SPEC_ABSENSI_HAID.md** untuk understand haid feature

### Scenario 2: I Need to Use an API

1. Go to **QUICK_REFERENCE.md** untuk quick lookup
2. Copy curl command
3. Adjust parameters
4. Run!
5. If error, check **API_DOCUMENTATION.md** troubleshooting section

### Scenario 3: I'm Integrating Frontend

1. Read **SPEC_ABSENSI_HAID.md** section 7 (Frontend integration)
2. Read **API_DOCUMENTATION.md** untuk complete endpoint details
3. Use **QUICK_REFERENCE.md** untuk quick command reference

### Scenario 4: I Need to Deploy to Production

1. Read **README.md** section "Pre-Production Checklist"
2. Follow **DEPLOYMENT_GUIDE.md** step-by-step
3. Check environment variables setup
4. Run pre-production tests

### Scenario 5: Something is Broken

1. Check error message
2. Go to **API_DOCUMENTATION.md** → Error Handling section
3. Check troubleshooting in **DEPLOYMENT_GUIDE.md**
4. Check logs: `pm2 logs` atau `docker logs`

---

## 📊 Feature Documentation by Endpoint

### Authentication

- **Docs**: API_DOCUMENTATION.md → Endpoint API → 1. Authentication Endpoints
- **Reference**: QUICK_REFERENCE.md → 🔑 Authentication

### Absensi

- **Docs**: API_DOCUMENTATION.md → Endpoint API → 2. Absensi Endpoints
- **Reference**: QUICK_REFERENCE.md → 📋 Absensi
- **Spec**: SPEC_ABSENSI_HAID.md

### Absensi Haid (New Feature) ⭐

- **Docs**: API_DOCUMENTATION.md → Endpoint API → 2. Absensi Endpoints → Get Aggregated Haid Data
- **Reference**: QUICK_REFERENCE.md → 📋 Absensi → Get Aggregated Haid Data
- **Spec**: SPEC_ABSENSI_HAID.md (full detail)

### Users, Guru, Dashboard, Reports

- **Docs**: API_DOCUMENTATION.md → Endpoint API → 3-6. (sesuai section)
- **Reference**: QUICK_REFERENCE.md → (sesuai section)

---

## 🔍 Search Tips

### Jika ingin tahu...

**"Bagaimana cara register user?"**
→ QUICK_REFERENCE.md → 🔑 Authentication → Register

**"Apa format response aggregate haid?"**
→ API_DOCUMENTATION.md → Get Aggregated Haid Data OR SPEC_ABSENSI_HAID.md → Endpoint agregasi

**"Bagaimana cara deploy ke Heroku?"**
→ DEPLOYMENT_GUIDE.md → Option 1: Heroku

**"Error 401 Unauthorized apa artinya?"**
→ API_DOCUMENTATION.md → Error Handling → Common HTTP Status Codes

**"Bagaimana setup MongoDB Atlas?"**
→ DEPLOYMENT_GUIDE.md → MongoDB Atlas Setup

**"Apa saja field di Absen model?"**
→ API_DOCUMENTATION.md → Database Schema → Collection: absens

---

## 🚀 Getting Started (3 Steps)

### Step 1: Setup Environment (5 min)

```bash
# Copy dari README.md → Quick Start → Installation
npm install
# Create .env file (see DEPLOYMENT_GUIDE.md)
```

### Step 2: Start Server (1 min)

```bash
npm start
# Server running di http://localhost:3000
```

### Step 3: Test Endpoint (2 min)

```bash
# Use commands dari QUICK_REFERENCE.md
curl -X POST http://localhost:3000/api/auth/register ...
```

---

## 📝 Documentation Maintenance

### Last Update: 2025-11-19

| File                 | Status     | Last Updated | By           |
| -------------------- | ---------- | ------------ | ------------ |
| README.md            | ✅ Current | 2025-11-19   | Backend Team |
| API_DOCUMENTATION.md | ✅ Current | 2025-11-19   | Backend Team |
| QUICK_REFERENCE.md   | ✅ Current | 2025-11-19   | Backend Team |
| DEPLOYMENT_GUIDE.md  | ✅ Current | 2025-11-19   | DevOps Team  |
| SPEC_ABSENSI_HAID.md | ✅ Current | 2025-11-19   | Backend Team |

### How to Update

1. Make changes to relevant `.md` file
2. Test changes (run examples, verify links)
3. Commit dengan message: "docs: update [filename]"
4. Update this index file jika ada file baru

---

## 💬 Documentation Guidelines

### When Adding New Feature

1. Add endpoint detail to API_DOCUMENTATION.md
2. Add curl example to QUICK_REFERENCE.md
3. Create detailed spec file if feature is complex (like SPEC_ABSENSI_HAID.md)
4. Update README.md features list

### When Fixing Bug

1. Document the issue & solution in relevant doc
2. Add troubleshooting entry in DEPLOYMENT_GUIDE.md if operational

### Code Comments

```javascript
// Good
exports.getHaidAggregate = async (req, res, next) => {
  // Aggregate absensi dengan reason=haid per-siswi
  // Query params: month (YYYY-MM), classId (optional)
  // Return: array of {studentId, name, classId, days: [1,2,3...]}
  ...
}

// Bad
exports.getHaidAggregate = async (req, res, next) => {
  // function for haid
  ...
}
```

---

## 🎓 Learning Path

### Beginner (Baru mulai)

1. README.md - Overview & Setup
2. QUICK_REFERENCE.md - Basic endpoint
3. Coba register & login
4. Coba POST /api/absensi

### Intermediate (Sudah familiar)

1. API_DOCUMENTATION.md - Detail semua endpoint
2. SPEC_ABSENSI_HAID.md - Feature deep-dive
3. Integrate ke frontend

### Advanced (Production ready)

1. DEPLOYMENT_GUIDE.md - Production setup
2. Monitoring & logging setup
3. Database optimization
4. Security hardening

---

## 🆘 Support Resources

### For Developers

- 📧 Email: backend-dev@school.com
- 💬 Slack: #backend-dev
- 🐛 Issues: GitHub Issues

### For DevOps

- 📧 Email: backend-ops@school.com
- 🔧 Runbook: (link to internal wiki)

### For Frontend Team

- 📧 Email: frontend@school.com
- 📚 Use API_DOCUMENTATION.md + SPEC_ABSENSI_HAID.md

---

## ✅ Checklist for Documentation Quality

- [ ] Semua endpoint ter-dokumentasi
- [ ] Semua example ter-test
- [ ] Troubleshooting lengkap
- [ ] Links antar docs working
- [ ] Code examples runnable
- [ ] Environment variables documented
- [ ] Deployment procedure clear
- [ ] Up-to-date date di setiap file

---

**Version**: 1.0  
**Last Updated**: 2025-11-19  
**Maintained By**: Backend Team  
**Status**: ✅ Complete
