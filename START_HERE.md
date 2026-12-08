# 🎯 HOPE Platform - Deployment Guide Index

**Welcome!** This directory now contains everything you need to deploy the HOPE Engagement Intelligence Platform to the cloud.

---

## 📚 Documentation Created

### 🚀 **Main Guides**

1. **[RENDER_DEPLOYMENT_GUIDE.md](./RENDER_DEPLOYMENT_GUIDE.md)** ⭐ **START HERE**
   - Complete step-by-step deployment guide for Render.com
   - Includes architecture overview, limitations, and troubleshooting
   - Estimated time: 1 hour
   - Cost: $0 for 90 days

2. **[DEPLOYMENT_CHECKLIST.md](./DEPLOYMENT_CHECKLIST.md)**
   - Quick reference checklist for deployment
   - Use this alongside the main guide
   - Track your progress with checkboxes

3. **[DEPLOYMENT_OPTIONS.md](./DEPLOYMENT_OPTIONS.md)**
   - Comparison of 5 hosting platforms (Render, Railway, Fly.io, AWS, Hybrid)
   - Pros/cons for each option
   - Cost analysis and recommendations

### 🔧 **Configuration Files**

4. **[render.yaml](./render.yaml)**
   - Render Blueprint for one-click deployment
   - Defines all services and their relationships
   - Use this for faster deployment (optional)

5. **[scripts/generate-secrets.sh](./scripts/generate-secrets.sh)**
   - Helper script to generate secure JWT secrets
   - Run: `bash scripts/generate-secrets.sh`

### 📝 **Code Changes Made**

6. **backend-api/package.json**
   - ✅ Added `postinstall` script for Prisma generation
   - ✅ Added `migrate:deploy` for production migrations
   - ✅ Updated `build` script to include Prisma

7. **frontend/.env.example**
   - ✅ Created template for environment variables
   - ✅ Documents `VITE_API_URL` configuration

8. **frontend/src/services/api.ts**
   - ✅ Updated to support dynamic API URL via environment variable
   - ✅ Maintains backward compatibility with Vite proxy

---

## 🎯 Quick Start (3 Steps)

### Step 1: Choose Your Platform
Read [DEPLOYMENT_OPTIONS.md](./DEPLOYMENT_OPTIONS.md) to decide:
- **Render.com** - Easiest, good for demos (recommended to start)
- **Railway.app** - Better free tier, includes Redis
- **Fly.io** - Production-grade, no cold starts
- **AWS** - Enterprise, complex
- **Hybrid** - Mix and match

**Recommendation**: Start with **Render.com** for simplicity.

### Step 2: Follow the Guide
Open [RENDER_DEPLOYMENT_GUIDE.md](./RENDER_DEPLOYMENT_GUIDE.md) and follow step-by-step:
1. Setup external services (Upstash Redis, Gmail)
2. Deploy database
3. Deploy backend API
4. Deploy ML service
5. Deploy frontend
6. Test everything

Use [DEPLOYMENT_CHECKLIST.md](./DEPLOYMENT_CHECKLIST.md) to track progress.

### Step 3: Verify & Test
After deployment:
- ✅ All services show "Live" status
- ✅ Health checks return 200 OK
- ✅ Frontend loads without errors
- ✅ Can login with seeded user
- ✅ No CORS errors in browser console

---

## 📦 Architecture Summary

Your platform consists of **5 components**:

```
┌─────────────────────────────────────────────────────────┐
│                HOPE Platform Architecture                │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  ┌─────────────┐    ┌──────────────┐   ┌─────────────┐ │
│  │  Frontend   │───▶│  Backend API │──▶│ PostgreSQL  │ │
│  │  (React)    │    │  (Node.js)   │   │  Database   │ │
│  │             │    │              │   │             │ │
│  └─────────────┘    └──────────────┘   └─────────────┘ │
│         │                   │                │          │
│         │                   ▼                │          │
│         │            ┌─────────────┐         │          │
│         │            │   Redis     │         │          │
│         │            │  (Upstash)  │         │          │
│         │            └─────────────┘         │          │
│         │                   │                │          │
│         └───────────────────┼────────────────┘          │
│                             ▼                           │
│                      ┌─────────────┐                    │
│                      │ ML Service  │                    │
│                      │  (Python)   │                    │
│                      └─────────────┘                    │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

**Services to Deploy:**
1. **Frontend** → Static Site (React/Vite)
2. **Backend API** → Web Service (Node.js/Express + Prisma)
3. **ML Service** → Web Service (Python/FastAPI)
4. **PostgreSQL** → Database (Render or external)
5. **Redis** → Queue (Upstash - external)

---

## 💰 Cost Breakdown

### Render.com (Recommended to Start)

| Service | Free Tier | After Free |
|---------|-----------|------------|
| PostgreSQL | 90 days | $7/month |
| Backend API | 750 hrs/month | $7/month (always-on) |
| ML Service | 750 hrs/month | $7/month (always-on) |
| Frontend | Unlimited | Always free |
| Redis (Upstash) | 10k cmds/day | $0.20/100k cmds |

**Total:**
- **Days 1-90**: $0
- **Days 91+** (with auto-sleep): $7/month
- **Always-on** (no sleep): $21/month

---

## 🛠️ Pre-Deployment Requirements

Before you start deploying, make sure you have:

### Accounts Needed
- [ ] GitHub account (to connect repository)
- [ ] Render.com account ([sign up free](https://dashboard.render.com/register))
- [ ] Upstash account ([sign up free](https://console.upstash.com/))
- [ ] Gmail account with 2FA enabled (for email notifications)

### Local Setup
- [ ] Git installed and repository cloned
- [ ] Node.js 20+ installed (for generating secrets)
- [ ] Terminal access (Git Bash on Windows)

### Time Required
- [ ] ~15 minutes for account setup
- [ ] ~45 minutes for deployment
- [ ] ~10 minutes for testing
- **Total: ~1 hour**

---

## 📋 Deployment Checklist

### Phase 1: Pre-Deployment (15 min)
- [ ] Read [DEPLOYMENT_OPTIONS.md](./DEPLOYMENT_OPTIONS.md)
- [ ] Choose platform (Render recommended)
- [ ] Create Upstash Redis account
- [ ] Generate Gmail App Password
- [ ] Run `bash scripts/generate-secrets.sh`
- [ ] Save all credentials securely

### Phase 2: Deploy Services (45 min)
- [ ] Create PostgreSQL database
- [ ] Deploy Backend API
- [ ] Deploy ML Service
- [ ] Deploy Frontend
- [ ] Update cross-service URLs

### Phase 3: Testing (10 min)
- [ ] Test backend health check
- [ ] Test ML service health check
- [ ] Test frontend loads
- [ ] Test login functionality
- [ ] Check database has data
- [ ] Verify email notifications work

---

## 🆘 Troubleshooting

### Common Issues

**1. Services are slow to respond**
- **Cause**: Cold start (service was sleeping)
- **Fix**: Wait 30 seconds and retry. Consider upgrading to paid plan.

**2. CORS errors in frontend**
- **Cause**: Backend `FRONTEND_URL` doesn't match actual frontend URL
- **Fix**: Update backend environment variable and redeploy

**3. Database connection fails**
- **Cause**: Using External URL instead of Internal URL
- **Fix**: Verify you're using Internal Database URL in service configs

**4. Email notifications not working**
- **Cause**: SMTP configuration incorrect
- **Fix**: Verify Gmail App Password is correct (not regular password)

**5. Prisma migration fails**
- **Cause**: Build command doesn't run migrations
- **Fix**: Ensure build command includes `npm run migrate:deploy`

### Getting Help

1. **Check the logs**
   - Render Dashboard → Your Service → "Logs" tab
   - Look for error messages

2. **Review the guides**
   - [RENDER_DEPLOYMENT_GUIDE.md](./RENDER_DEPLOYMENT_GUIDE.md) - Full guide
   - [DEPLOYMENT_CHECKLIST.md](./DEPLOYMENT_CHECKLIST.md) - Quick reference

3. **Verify environment variables**
   - Check all required variables are set
   - No typos in variable names
   - Secrets are properly generated

4. **Test locally first**
   ```bash
   # Backend API
   cd backend-api
   npm install
   npm run build
   npm start

   # ML Service
   cd ml-service
   pip install -r requirements.txt
   uvicorn app.main:app

   # Frontend
   cd frontend
   npm install
   npm run build
   npm run preview
   ```

---

## 🎓 Learning Resources

### Platform Documentation
- **Render**: https://render.com/docs
- **Railway**: https://docs.railway.app
- **Fly.io**: https://fly.io/docs
- **Upstash**: https://docs.upstash.com
- **Vercel**: https://vercel.com/docs

### Technology Documentation
- **Node.js**: https://nodejs.org/docs
- **React**: https://react.dev
- **Prisma**: https://www.prisma.io/docs
- **FastAPI**: https://fastapi.tiangolo.com
- **PostgreSQL**: https://www.postgresql.org/docs

---

## 📊 Service URLs Template

After deployment, fill in your actual URLs:

```bash
# ===========================================
# HOPE Platform - Service URLs
# ===========================================

# Frontend
FRONTEND_URL="https://hope-platform-frontend.onrender.com"

# Backend API
BACKEND_URL="https://hope-backend-api.onrender.com"
API_DOCS="https://hope-backend-api.onrender.com/api-docs"

# ML Service
ML_SERVICE_URL="https://hope-ml-service.onrender.com"
ML_DOCS="https://hope-ml-service.onrender.com/docs"

# Database (External - for local access)
DATABASE_URL_EXTERNAL="postgresql://...@...oregon-postgres.render.com/hope_platform_db"

# Database (Internal - for services on Render)
DATABASE_URL_INTERNAL="postgresql://...@dpg-xxx-a/hope_platform_db"

# Redis (Upstash)
REDIS_URL="rediss://...@...upstash.io:6379"

# ===========================================
# Admin Credentials (from seed)
# ===========================================
ADMIN_EMAIL="admin@hope.edu"
ADMIN_PASSWORD="<check seed file>"

# ===========================================
# Deployment Date
# ===========================================
DEPLOYED_ON="<date>"
```

Save this file as `SERVICE_URLS.txt` for easy reference.

---

## ✅ Next Steps

1. **Now**: Follow [RENDER_DEPLOYMENT_GUIDE.md](./RENDER_DEPLOYMENT_GUIDE.md)
2. **After deployment**: Test all features thoroughly
3. **After 90 days**: Decide to continue with Render or migrate
4. **For production**: Consider upgrading to paid plans for reliability

---

## 📞 Support

**Questions or issues?**
- Review the troubleshooting section in [RENDER_DEPLOYMENT_GUIDE.md](./RENDER_DEPLOYMENT_GUIDE.md)
- Check [DEPLOYMENT_OPTIONS.md](./DEPLOYMENT_OPTIONS.md) for alternative platforms
- Create an issue in your GitHub repository

---

**Good luck with your deployment! 🚀**

**Last Updated**: 2026-12-08  
**Version**: 1.0  
**Author**: Claude (Sonnet 4.5)
