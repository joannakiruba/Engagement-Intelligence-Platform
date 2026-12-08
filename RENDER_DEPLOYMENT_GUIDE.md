# 🚀 HOPE Platform - Render Free Tier Deployment Guide

## 📦 Architecture Overview

Your platform consists of **5 components**:

```
┌─────────────────────────────────────────────────────────────┐
│                     HOPE Platform                            │
├─────────────────────────────────────────────────────────────┤
│  1. Frontend (React/Vite)        → Static Site              │
│  2. Backend API (Node.js/Express)→ Web Service              │
│  3. ML Service (Python/FastAPI)  → Web Service              │
│  4. PostgreSQL Database          → Render Postgres (90d)    │
│  5. Redis (BullMQ)               → Upstash Redis (External) │
└─────────────────────────────────────────────────────────────┘
```

---

## ⚠️ Free Tier Limitations

| Service | Free Tier | Limitation |
|---------|-----------|------------|
| **PostgreSQL** | 90 days free, then $7/mo | 1 GB storage, auto-suspend after 90min |
| **Web Services** | 750 hrs/month | Auto-sleeps after 15min inactivity, cold start ~30s |
| **Static Sites** | Unlimited | No backend logic |
| **Redis** | Not on Render | Use Upstash (10k commands/day free) |

**Important:** With 3 web services (Backend API, ML Service, Frontend), you'll use ~2250 hrs/month. The free tier gives 750 hrs per service, so each service gets ~25 days of uptime. Services will sleep after inactivity.

---

## 📋 Deployment Steps

### **PHASE 1: Setup External Services**

#### Step 1.1: Create Upstash Redis (Required for Email Queue)

1. Visit [upstash.com](https://upstash.com) and sign up
2. Create a new Redis database:
   - **Name**: `hope-platform-redis`
   - **Type**: Regional (choose closest region)
   - **Plan**: Free (10k commands/day)
3. **Copy the connection details:**
   - Click on your database
   - Scroll to "REST API" section
   - Copy the full **REDIS URL** (format: `rediss://default:xxx@xxx.upstash.io:6379`)
   - Alternative: Use TLS connection string

#### Step 1.2: Setup Gmail App Password (For Email Notifications)

1. Go to [Google Account Security](https://myaccount.google.com/security)
2. Enable **2-Step Verification** if not already enabled
3. Go to **App Passwords** (search for it)
4. Generate password for "Mail" app
5. **Save these values:**
   ```
   SMTP_HOST=smtp.gmail.com
   SMTP_PORT=587
   SMTP_SECURE=false
   SMTP_USER=your-email@gmail.com
   SMTP_PASS=<generated-app-password>
   EMAIL_FROM=HOPE Platform <your-email@gmail.com>
   ```

---

### **PHASE 2: Deploy Database**

#### Step 2.1: Create PostgreSQL Database on Render

1. Go to [render.com/dashboard](https://dashboard.render.com)
2. Click **"New +"** → **"PostgreSQL"**
3. Configure:
   - **Name**: `hope-platform-db`
   - **Database**: `hope_platform`
   - **User**: (auto-generated)
   - **Region**: US West (Oregon) or closest to you
   - **PostgreSQL Version**: 15 or 16
   - **Plan**: Free
4. Click **"Create Database"**
5. **Wait 2-3 minutes** for provisioning

#### Step 2.2: Save Database Credentials

After creation, go to database dashboard and copy:

```bash
# Internal Database URL (use this for services on Render)
postgresql://hope_platform_db_user:XXX@dpg-XXX-a/hope_platform_db

# External Database URL (use this for local migrations)
postgresql://hope_platform_db_user:XXX@dpg-XXX-a.oregon-postgres.render.com/hope_platform_db
```

---

### **PHASE 3: Deploy Backend API**

#### Step 3.1: Prepare Repository

Ensure your backend has these files:

**File: `backend-api/.gitignore`** (verify these are excluded)
```
node_modules/
dist/
.env
.env.local
*.log
```

**File: `backend-api/package.json`** (already updated)
- Verify `"build": "prisma generate && tsc"` exists
- Verify `"postinstall": "prisma generate"` exists
- Verify `"migrate:deploy": "prisma migrate deploy"` exists

#### Step 3.2: Create Backend Web Service on Render

1. Go to Render Dashboard → **"New +"** → **"Web Service"**
2. Connect your GitHub repository
3. Configure:
   - **Name**: `hope-backend-api`
   - **Region**: Same as database (e.g., Oregon)
   - **Branch**: `main` or `ticket-11` (your current branch)
   - **Root Directory**: `backend-api`
   - **Environment**: `Node`
   - **Build Command**: 
     ```bash
     npm install && npm run build && npm run migrate:deploy
     ```
   - **Start Command**: 
     ```bash
     npm start
     ```
   - **Plan**: Free

#### Step 3.3: Add Environment Variables

In the "Environment" tab, add these variables:

```bash
# Database (use Internal URL from Step 2.2)
DATABASE_URL=<Internal Database URL from Render>

# JWT Secrets (generate strong random strings)
JWT_SECRET=<generate-32-char-random-string>
JWT_ACCESS_EXPIRY=15m
JWT_REFRESH_EXPIRY_DAYS=7
JWT_REFRESH_ABSOLUTE_CEILING_DAYS=30
JWT_REFRESH_GRACE_WINDOW_SECONDS=10

# Token Hashing
TOKEN_HASH_SECRET=<generate-another-32-char-random-string>

# Server
PORT=3000
NODE_ENV=production

# Frontend URL (we'll update this after deploying frontend)
FRONTEND_URL=https://hope-platform-frontend.onrender.com

# Redis (from Upstash - Step 1.1)
REDIS_URL=<Your Upstash Redis URL>

# SMTP (from Step 1.2)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=<your-email@gmail.com>
SMTP_PASS=<your-app-password>
EMAIL_FROM=HOPE Platform <your-email@gmail.com>
```

**To generate random secrets:**
```bash
# Run this in your local terminal (Git Bash)
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

4. Click **"Create Web Service"**
5. **Wait 5-10 minutes** for initial deployment
6. **Watch the logs** for any errors

#### Step 3.4: Run Database Seed (Optional)

After successful deployment:

1. Go to your backend service → **"Shell"** tab
2. Run:
   ```bash
   npm run seed
   ```
3. This will create test users and initial data

---

### **PHASE 4: Deploy ML Service**

#### Step 4.1: Create ML Web Service

1. Go to Render Dashboard → **"New +"** → **"Web Service"**
2. Connect the same repository
3. Configure:
   - **Name**: `hope-ml-service`
   - **Region**: Same as backend (Oregon)
   - **Branch**: `main`
   - **Root Directory**: `ml-service`
   - **Environment**: `Python 3`
   - **Build Command**: 
     ```bash
     pip install -r requirements.txt
     ```
   - **Start Command**: 
     ```bash
     uvicorn app.main:app --host 0.0.0.0 --port 8000
     ```
   - **Plan**: Free

#### Step 4.2: Add Environment Variables

```bash
# Server
HOST=0.0.0.0
PORT=8000

# Database (same as backend - use Internal URL)
DATABASE_URL=<Internal Database URL from Render>

# Backend API URL (update after backend is deployed)
NODE_API_URL=https://hope-backend-api.onrender.com

# Model Directory
MODEL_DIR=./models
```

4. Click **"Create Web Service"**
5. Wait for deployment

---

### **PHASE 5: Deploy Frontend**

#### Step 5.1: Create Frontend Environment Variables File

Since frontend needs the backend URL at build time, we need to configure it:

**Check if `frontend/.env.example` exists and what format it uses:**

Option A: If using `VITE_` prefix (Vite standard):
```bash
VITE_API_URL=https://hope-backend-api.onrender.com
```

Option B: If using `REACT_APP_` prefix:
```bash
REACT_APP_API_URL=https://hope-backend-api.onrender.com
```

#### Step 5.2: Create Static Site on Render

1. Go to Render Dashboard → **"New +"** → **"Static Site"**
2. Connect the same repository
3. Configure:
   - **Name**: `hope-platform-frontend`
   - **Branch**: `main`
   - **Root Directory**: `frontend`
   - **Build Command**: 
     ```bash
     npm install && npm run build
     ```
   - **Publish Directory**: `dist` (Vite default output)

#### Step 5.3: Add Environment Variables

```bash
# API URL (use your backend URL from Phase 3)
VITE_API_URL=https://hope-backend-api.onrender.com
```

4. Click **"Create Static Site"**
5. Wait for deployment

---

### **PHASE 6: Update Cross-Service URLs**

After all services are deployed, update the environment variables with actual URLs:

#### Update Backend API:
1. Go to Backend service → **Environment** tab
2. Update `FRONTEND_URL` to your actual frontend URL:
   ```
   FRONTEND_URL=https://hope-platform-frontend.onrender.com
   ```
3. Click **"Save Changes"** (this will trigger a redeploy)

#### Update ML Service:
1. Go to ML service → **Environment** tab
2. Verify `NODE_API_URL` points to your backend:
   ```
   NODE_API_URL=https://hope-backend-api.onrender.com
   ```

---

## ✅ Verification Checklist

### 1. Check Backend API
```bash
# Health check
curl https://hope-backend-api.onrender.com/health

# Or visit in browser
https://hope-backend-api.onrender.com/api-docs
```

### 2. Check ML Service
```bash
# Health check
curl https://hope-ml-service.onrender.com/health

# Or visit in browser
https://hope-ml-service.onrender.com/docs
```

### 3. Check Frontend
Visit: `https://hope-platform-frontend.onrender.com`

Try logging in with seeded credentials (if you ran seed):
- **Admin**: Check your seed file for credentials
- **Student**: Check your seed file for credentials

### 4. Check Database
```bash
# From your local machine (use External Database URL)
psql "<External Database URL>"

# Then run:
\dt  # List tables
SELECT COUNT(*) FROM "User";  # Check if data exists
```

### 5. Check Redis (Email Queue)
- Send a test email from the platform
- Check Upstash dashboard for command count

---

## 🔧 Troubleshooting

### Issue 1: "Service unavailable" (Cold Start)
**Cause**: Free tier services sleep after 15 minutes of inactivity  
**Solution**: First request after sleep takes ~30 seconds. Just wait and retry.

### Issue 2: Database connection fails
**Causes**:
- Using External URL instead of Internal URL
- Database suspended (90-day limit reached)

**Solution**:
- Verify you're using **Internal Database URL** in services
- Check database status in Render dashboard

### Issue 3: Prisma migration fails
**Error**: `Migration engine not found`

**Solution**:
Add this to `backend-api/package.json`:
```json
"prisma": {
  "schema": "src/prisma/schema.prisma",
  "seed": "tsx src/prisma/seed.ts"
}
```

### Issue 4: Redis connection fails
**Causes**:
- Wrong Redis URL format
- Upstash daily limit exceeded (10k commands)

**Solution**:
- Verify Redis URL includes `rediss://` (with TLS)
- Check Upstash dashboard for usage

### Issue 5: CORS errors in frontend
**Cause**: Backend not allowing frontend origin

**Solution**:
Verify `FRONTEND_URL` in backend matches your frontend URL exactly (no trailing slash)

### Issue 6: Build fails with TypeScript errors
**Solution**:
Run locally first:
```bash
cd backend-api
npm run typecheck
npm run build
```
Fix any errors before deploying.

---

## 💰 Cost Summary

| Service | Free Tier | When You Pay |
|---------|-----------|--------------|
| PostgreSQL | 90 days | $7/month after 90 days |
| Backend API | 750 hrs/month | ~$7/month for always-on |
| ML Service | 750 hrs/month | ~$7/month for always-on |
| Frontend | Unlimited | Never (static site) |
| Redis (Upstash) | 10k commands/day | $0.20/100k commands |

**Total for 90 days**: $0  
**After 90 days**: ~$7/month (database only, services sleep when idle)  
**For production (always-on)**: ~$21/month

---

## 🚀 Next Steps

### Option A: Partial Deployment (Backend + Frontend Only)
If you want to save on ML service costs:
1. Deploy Backend + Frontend only
2. Comment out ML-dependent features
3. Add ML service later when needed

### Option B: Full Deployment (All Services)
Continue with all 5 components as outlined above.

### Option C: Alternative Free Options
- **Railway**: 500 hrs/month per service, includes Redis
- **Fly.io**: Better free tier for always-on services
- **Vercel** (Frontend only) + **Railway** (Backend + DB + Redis)

---

## 📚 Additional Resources

- [Render Docs](https://render.com/docs)
- [Prisma Deployment Guide](https://www.prisma.io/docs/guides/deployment)
- [Upstash Redis Docs](https://docs.upstash.com/redis)
- [Vite Deployment](https://vitejs.dev/guide/static-deploy.html)

---

## 🆘 Need Help?

**Common Issues**:
1. Services sleeping → Expected on free tier
2. Cold starts (~30s) → Expected on free tier
3. Database suspended after 90 min → Free tier limitation
4. 750hr limit reached → Upgrade or use multiple accounts

**Logs Access**:
- Render Dashboard → Service → "Logs" tab
- Real-time streaming
- Filter by severity

---

**Created**: 2026-12-08  
**Last Updated**: 2026-12-08  
**Author**: Claude (Sonnet 4.5)
