# 🚀 Deployment & Environment Guide

Panduan lengkap untuk setup environment dan deploy backend ke production.

---

## 📋 Environment Variables Reference

Buat file `.env` di root folder backend dengan konfigurasi berikut:

### Template .env

```env
################################
# SERVER CONFIGURATION
################################
PORT=3000
NODE_ENV=production
LOG_LEVEL=info

################################
# DATABASE CONFIGURATION
################################
# MongoDB Atlas (Cloud) - RECOMMENDED
MONGO_URI=mongodb+srv://username:password@cluster0.xxxx.mongodb.net/database_name?retryWrites=true&w=majority

# Atau MongoDB Local
# MONGO_URI=mongodb://localhost:27017/smanike_db

################################
# JWT AUTHENTICATION
################################
JWT_SECRET=your-super-secret-key-minimum-32-characters-long
JWT_EXPIRES_IN=7d

################################
# EMAIL CONFIGURATION (Nodemailer)
################################
# Untuk Gmail:
# 1. Aktifkan 2FA di https://myaccount.google.com/
# 2. Buat App Password di https://myaccount.google.com/apppasswords
# 3. Gunakan 16-digit password di MAIL_PASSWORD

MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_SECURE=false
MAIL_USER=your-email@gmail.com
MAIL_PASSWORD=xxxx xxxx xxxx xxxx
MAIL_FROM=noreply@smanike.sch.id

# Atau gunakan SMTP lain (Outlook, SendGrid, etc)
# MAIL_HOST=smtp-mail.outlook.com
# MAIL_PORT=587
# MAIL_USER=your-outlook@outlook.com

################################
# FRONTEND CONFIGURATION
################################
FRONTEND_URL=http://localhost:3000
CORS_ORIGIN=http://localhost:3000,https://yourdomain.com

################################
# OPTIONAL - MONITORING
################################
SENTRY_DSN=https://your-sentry-dsn
DATADOG_API_KEY=your-datadog-api-key
```

---

## 🔐 Security Setup

### 1. Generate Secure JWT Secret

```bash
# Linux/Mac
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# Windows PowerShell
[Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes((New-Guid).ToString() + (New-Guid).ToString()))
```

**Hasil contoh:**

```
a7f3e9d2b1c8f4e6a2d5b9c1e3f7a4d8b6c2e5f1a9d3b7c1e4f8a2d6b9c3e5
```

Gunakan ini sebagai `JWT_SECRET` di `.env`

### 2. MongoDB Atlas Setup

#### Step 1: Create Cluster

1. Go to [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
2. Sign up / Login
3. Click "Create Deployment"
4. Choose Shared (Free) or Dedicated cluster
5. Select region (pilih terdekat dengan server)
6. Click "Create Cluster" (tunggu ~3 menit)

#### Step 2: Create Database User

1. Click "Database Access" di sidebar
2. Click "Add new database user"
3. Username: `smanike_user`
4. Password: Generate secure password
5. Database user privileges: "Read and write to any database"
6. Click "Add User"

#### Step 3: Whitelist IP Address

1. Click "Network Access" di sidebar
2. Click "Add IP Address"
3. Pilih "Allow Access from Anywhere" (untuk development)
4. Atau specify IP address (untuk production)
5. Click "Confirm"

#### Step 4: Get Connection String

1. Click "Clusters" di sidebar
2. Click "Connect" pada cluster Anda
3. Click "Connect your application"
4. Copy connection string:
   ```
   mongodb+srv://<username>:<password>@cluster0.xxx.mongodb.net/<dbname>?retryWrites=true&w=majority
   ```
5. Replace `<username>`, `<password>`, `<dbname>` dengan nilai actual
6. Paste ke `MONGO_URI` di `.env`

---

## 📧 Email Setup (Nodemailer)

### Gmail Configuration

1. **Enable 2-Factor Authentication**

   - Go to [myaccount.google.com](https://myaccount.google.com)
   - Click "Security"
   - Enable "2-Step Verification"

2. **Generate App Password**

   - Go to [myaccount.google.com/apppasswords](https://myaccount.google.com/apppasswords)
   - Select "Mail" & "Windows Computer" (atau pilihan lain)
   - Click "Generate"
   - Copy 16-digit password

3. **Setup .env**

   ```env
   MAIL_HOST=smtp.gmail.com
   MAIL_PORT=587
   MAIL_USER=your-email@gmail.com
   MAIL_PASSWORD=xxxx xxxx xxxx xxxx  # 16-digit password dari step 2
   MAIL_FROM=noreply@smanike.sch.id
   ```

4. **Test**
   ```bash
   node -e "
   const nodemailer = require('nodemailer');
   const transporter = nodemailer.createTransport({
     host: 'smtp.gmail.com',
     port: 587,
     secure: false,
     auth: {
       user: 'your-email@gmail.com',
       pass: 'xxxx xxxx xxxx xxxx'
     }
   });
   transporter.sendMail({
     from: 'noreply@smanike.sch.id',
     to: 'recipient@example.com',
     subject: 'Test',
     text: 'Email works!'
   }, (err, info) => {
     console.log(err || 'Email sent!');
   });
   "
   ```

---

## 🐳 Docker Deployment (Optional)

### Dockerfile

```dockerfile
FROM node:16-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install --production

COPY . .

EXPOSE 3000

CMD ["npm", "start"]
```

### .dockerignore

```
node_modules
npm-debug.log
.env
.git
.gitignore
README.md
```

### Build & Run

```bash
# Build image
docker build -t smanike-backend:1.0 .

# Run container
docker run -p 3000:3000 \
  -e MONGO_URI=mongodb+srv://... \
  -e JWT_SECRET=... \
  smanike-backend:1.0

# Run dengan .env file
docker run -p 3000:3000 \
  --env-file .env \
  smanike-backend:1.0
```

---

## 🌐 Production Deployment

### Option 1: Heroku

```bash
# 1. Install Heroku CLI
# https://devcenter.heroku.com/articles/heroku-cli

# 2. Login
heroku login

# 3. Create app
heroku create smanike-backend

# 4. Set environment variables
heroku config:set MONGO_URI="mongodb+srv://..."
heroku config:set JWT_SECRET="..."

# 5. Deploy
git push heroku main

# 6. View logs
heroku logs --tail
```

### Option 2: AWS EC2

```bash
# 1. SSH ke instance
ssh -i your-key.pem ubuntu@your-instance-ip

# 2. Install Node.js
curl -fsSL https://deb.nodesource.com/setup_16.x | sudo -E bash -
sudo apt-get install -y nodejs

# 3. Clone repository
git clone <repo-url>
cd backend

# 4. Install dependencies
npm install

# 5. Create .env
sudo nano .env
# Paste environment variables

# 6. Start dengan PM2
sudo npm install -g pm2
pm2 start src/app.js --name "smanike-backend"
pm2 startup
pm2 save

# 7. Setup Nginx as reverse proxy
sudo apt-get install nginx
sudo nano /etc/nginx/sites-available/default

# Paste config:
server {
  listen 80;
  server_name your-domain.com;

  location / {
    proxy_pass http://localhost:3000;
    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection 'upgrade';
  }
}

sudo systemctl restart nginx
```

### Option 3: DigitalOcean App Platform

```bash
# 1. Push code to GitHub
# 2. Go to DigitalOcean console
# 3. Click "Apps" → "Create App"
# 4. Connect GitHub repository
# 5. Configure:
  - Build command: `npm install`
  - Run command: `npm start`
  - Env vars: MONGO_URI, JWT_SECRET, etc
# 6. Click "Deploy"
```

---

## 📊 Monitoring & Logging

### Sentry (Error Tracking)

```bash
# 1. Create account at https://sentry.io
# 2. Create new project (select Node.js)
# 3. Copy DSN
# 4. Setup in .env
SENTRY_DSN=https://your-dsn@sentry.io/project-id

# 5. Initialize in code (app.js)
const Sentry = require("@sentry/node");
Sentry.init({ dsn: process.env.SENTRY_DSN });
app.use(Sentry.Handlers.errorHandler());
```

### PM2 Monitoring

```bash
# Install PM2
npm install -g pm2

# Start app
pm2 start src/app.js --name "backend"

# Save
pm2 save

# Monitor
pm2 monit

# View logs
pm2 logs backend
```

---

## ✅ Pre-Production Checklist

### Security

- [ ] `JWT_SECRET` adalah random string 32+ characters
- [ ] Environment variables di `.env` (tidak di-commit)
- [ ] `.env` di `.gitignore`
- [ ] Password tidak di-hardcode
- [ ] CORS di-restrict ke domain frontend saja
- [ ] Rate limiting di-setup

### Performance

- [ ] Database indexes di-create
- [ ] CDN setup (jika ada static files)
- [ ] Caching strategy implemented
- [ ] API monitoring active

### Reliability

- [ ] Error logging configured (Sentry/DataDog)
- [ ] Database backup automated
- [ ] Process manager (PM2/Systemd) running
- [ ] Health check endpoint tested

### Documentation

- [ ] API documentation updated
- [ ] Deployment procedure documented
- [ ] Troubleshooting guide created
- [ ] Team trained

---

## 🔄 Update & Maintenance

### Update Node.js

```bash
# Check current version
node --version

# Update (via nvm recommended)
nvm list-remote
nvm install 18.0.0
nvm use 18.0.0
```

### Update Dependencies

```bash
# Check outdated packages
npm outdated

# Update all packages
npm update

# Update specific package
npm install express@latest
```

### Database Backup

```bash
# Mongodump (local MongoDB)
mongodump --uri "mongodb://localhost:27017/smanike_db" --out ./backup

# MongoDB Atlas automatic backup
# Lihat Atlas console → "Backups" tab
```

---

## 🆘 Troubleshooting

### "Cannot find module" Error

```bash
# Clear cache
npm cache clean --force

# Reinstall
rm -rf node_modules package-lock.json
npm install
```

### "ENOENT: no such file or directory .env"

```bash
# Create .env file
touch .env

# Add content
cat > .env << EOF
PORT=3000
MONGO_URI=...
EOF
```

### Database Connection Timeout

```bash
# Check MongoDB status
# 1. Verify IP whitelist at MongoDB Atlas
# 2. Check MONGO_URI format
# 3. Test connection: mongosh <connection-string>
```

### High Memory Usage

```bash
# Monitor
node --max-old-space-size=2048 src/app.js

# Check for memory leaks
npm install clinic
clinic doctor -- node src/app.js
```

---

## 📞 Support

- 📧 backend-ops@school.com
- 🐛 GitHub Issues: [Link]
- 📚 Monitoring Dashboard: [Link]

---

**Version**: 1.0  
**Last Updated**: 2025-11-19
