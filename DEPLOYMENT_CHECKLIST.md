# 🚀 HOPE Platform - Quick Deployment Checklist

## ✅ Pre-Deployment Setup (15 minutes)

### 1. External Services
- [ ] **Upstash Redis** - [upstash.com](https://upstash.com)
  - Create database
  - Copy `REDIS_URL` (format: `rediss://...`)
  
- [ ] **Gmail App Password** - [Google Account Security](https://myaccount.google.com/security)
  - Enable 2-Step Verification
  - Generate App Password for "Mail"
  - Save `SMTP_USER` and `SMTP_PASS`

### 2. Generate Secrets
Run in terminal:
```bash
# JWT Secret (32 chars)
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# Token Hash Secret (32 chars)
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

---

## 🏗️ Render Deployment (30 minutes)

### Phase 1: Database (5 min)
- [ ] Create PostgreSQL database on Render
  - Name: `hope-platform-db`
  - Plan: Free
  - Region: Oregon (or closest)
- [ ] Copy **Internal Database URL**
- [ ] Copy **External Database URL** (for local testing)

### Phase 2: Backend API (10 min)
- [ ] Create Web Service: `hope-backend-api`
  - Root Directory: `backend-api`
  - Build: `npm install && npm run build && npm run migrate:deploy`
  - Start: `npm start`
- [ ] Add Environment Variables:
  ```
  DATABASE_URL=<Internal URL>
  JWT_SECRET=<generated>
  TOKEN_HASH_SECRET=<generated>
  JWT_ACCESS_EXPIRY=15m
  JWT_REFRESH_EXPIRY_DAYS=7
  JWT_REFRESH_ABSOLUTE_CEILING_DAYS=30
  JWT_REFRESH_GRACE_WINDOW_SECONDS=10
  NODE_ENV=production
  PORT=3000
  FRONTEND_URL=<will update later>
  REDIS_URL=<from Upstash>
  SMTP_HOST=smtp.gmail.com
  SMTP_PORT=587
  SMTP_SECURE=false
  SMTP_USER=<your email>
  SMTP_PASS=<app password>
  EMAIL_FROM=HOPE Platform <your email>
  ```
- [ ] Wait for deployment to complete
- [ ] Test: Visit `https://hope-backend-api.onrender.com/health`
- [ ] Run seed (optional): Go to Shell tab → `npm run seed`

### Phase 3: ML Service (10 min)
- [ ] Create Web Service: `hope-ml-service`
  - Root Directory: `ml-service`
  - Build: `pip install -r requirements.txt`
  - Start: `uvicorn app.main:app --host 0.0.0.0 --port 8000`
- [ ] Add Environment Variables:
  ```
  DATABASE_URL=<Internal URL>
  HOST=0.0.0.0
  PORT=8000
  MODEL_DIR=./models
  NODE_API_URL=https://hope-backend-api.onrender.com
  ```
- [ ] Wait for deployment
- [ ] Test: Visit `https://hope-ml-service.onrender.com/health`

### Phase 4: Frontend (5 min)
- [ ] Create Static Site: `hope-platform-frontend`
  - Root Directory: `frontend`
  - Build: `npm install && npm run build`
  - Publish: `dist`
- [ ] Add Environment Variables:
  ```
  VITE_API_URL=https://hope-backend-api.onrender.com
  ```
- [ ] Wait for deployment
- [ ] Test: Visit `https://hope-platform-frontend.onrender.com`

### Phase 5: Update Cross-References (5 min)
- [ ] Update Backend API → `FRONTEND_URL`:
  ```
  FRONTEND_URL=https://hope-platform-frontend.onrender.com
  ```
  (Save changes - will trigger redeploy)

---

## 🧪 Testing & Verification (10 minutes)

### Backend API Tests
- [ ] Health Check: `https://hope-backend-api.onrender.com/health`
- [ ] API Docs: `https://hope-backend-api.onrender.com/api-docs`
- [ ] Test Login: Use seeded credentials

### ML Service Tests
- [ ] Health Check: `https://hope-ml-service.onrender.com/health`
- [ ] API Docs: `https://hope-ml-service.onrender.com/docs`

### Frontend Tests
- [ ] Visit: `https://hope-platform-frontend.onrender.com`
- [ ] Try Login
- [ ] Check Dashboard
- [ ] Check Network tab for CORS errors

### Database Tests
```bash
# From local machine (use External URL)
psql "<External Database URL>"

# In psql:
\dt                          # List tables
SELECT COUNT(*) FROM "User"; # Check data
\q                           # Quit
```

### Redis Tests
- [ ] Check Upstash dashboard for connection count
- [ ] Trigger an email notification from platform
- [ ] Verify email received

---

## ⚠️ Common Issues & Fixes

| Issue | Cause | Fix |
|-------|-------|-----|
| **Cold start (30s delay)** | Service sleeping | Normal - wait for first request |
| **CORS errors** | Wrong FRONTEND_URL | Update backend env var |
| **Database connection fails** | Using External URL | Use Internal URL in services |
| **Prisma migration fails** | Build command issue | Verify `npm run migrate:deploy` runs |
| **Redis connection fails** | Wrong URL format | Must use `rediss://` (TLS) |
| **Email not sending** | SMTP config | Check Gmail App Password |

---

## 📊 Service URLs Reference

Fill in after deployment:

```bash
# Frontend
https://hope-platform-frontend.onrender.com

# Backend API
https://hope-backend-api.onrender.com

# ML Service  
https://hope-ml-service.onrender.com

# Database (External)
postgresql://...@...oregon-postgres.render.com/hope_platform_db

# Redis (Upstash)
rediss://...@...upstash.io:6379
```

---

## 💡 Tips

1. **First load is slow** - Free tier services sleep after 15min inactivity
2. **Keep services awake** - Use a cron job to ping `/health` every 10 minutes
3. **Monitor logs** - Check Render dashboard → Logs tab for errors
4. **Database backups** - Free tier has no automatic backups, export manually
5. **Cost tracking** - Free tier is 90 days for database, then $7/month

---

## 🎯 Success Criteria

- [ ] All 3 services deployed and running
- [ ] Frontend loads without errors
- [ ] Can login with seeded user
- [ ] Dashboard displays data
- [ ] Email notifications working
- [ ] No CORS errors in browser console
- [ ] All health checks returning 200 OK

---

## 📞 Support

**Render Documentation**: https://render.com/docs  
**Upstash Support**: https://upstash.com/docs  
**GitHub Issues**: Report deployment issues in your repository

---

**Total Deployment Time**: ~1 hour (including verification)  
**Cost**: $0 for 90 days, then $7/month for database  
**Last Updated**: 2026-12-08
