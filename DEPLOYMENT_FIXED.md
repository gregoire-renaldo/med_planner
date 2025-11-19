# ✅ DEPLOYMENT FIXED - Ready to Deploy!

## What was wrong?

1. **"doctor" command doesn't exist** - Kamal 2.8.2 doesn't have this command (it's in newer versions)
2. **Old `keep_it_simple` containers** - Still running on server, blocking ports 80/443
3. **Slow build/push** - Normal on first deploy (Docker image build + push can take 5-10 min)
4. **Config confusion** - Had `deploy.yml` in root AND `config/deploy.yml` (Kamal uses `config/deploy.yml`)

## What I fixed

✅ **Removed duplicate deploy.yml** - Only `config/deploy.yml` is used now  
✅ **Created cleanup script** - `./scripts/cleanup_old_containers.sh` to stop old containers  
✅ **Fixed .kamal/secrets** - Properly references .env variables  
✅ **Created one-click deploy** - `./scripts/one_click_deploy.sh` does everything  
✅ **Added comprehensive docs** - Updated README.md and created DEPLOY_GUIDE.md  

## 🚀 DEPLOY NOW (3 options)

### Option 1: One-Click (Recommended)

```bash
./scripts/one_click_deploy.sh
```

This will automatically:
- ✅ Clean up old `keep_it_simple` containers
- ✅ Verify configuration and secrets
- ✅ Setup infrastructure (first time)
- ✅ Deploy med_planner

### Option 2: Manual Steps

```bash
# 1. Clean old containers (first time)
./scripts/cleanup_old_containers.sh

# 2. Setup infrastructure (first time)
bin/kamal setup

# 3. Deploy application
bin/kamal deploy
```

### Option 3: Traditional Kamal

```bash
# All in one
bin/kamal setup    # First time only
bin/kamal deploy   # Deploy application
```

## ⏱️ What to expect

- **First deploy**: 5-10 minutes (Docker build + push image ~650MB)
- **Subsequent deploys**: 2-3 minutes (uses cached layers)
- **Output**: You'll see "Build and push app image..." - this is normal and takes time

## 📋 Checklist before deploy

- [x] `.env` file exists with all credentials
- [x] SSH access to server works: `ssh ubuntu@141.95.54.249`
- [x] Docker registry credentials set: `KAMAL_REGISTRY_USERNAME` and `KAMAL_REGISTRY_PASSWORD`
- [x] Rails master key set: `RAILS_MASTER_KEY`
- [x] Postgres password set: `POSTGRES_PASSWORD`

## 🔧 If deploy fails

```bash
# Check what's happening
bin/kamal app logs -f

# Verify config loaded correctly
bin/kamal config

# Check server containers
ssh ubuntu@141.95.54.249 'docker ps -a'

# Manually clean old containers
ssh ubuntu@141.95.54.249 'docker ps -a | grep keep_it_simple'
ssh ubuntu@141.95.54.249 'docker stop keep_it_simple-web-* && docker rm keep_it_simple-web-*'

# Try setup first
bin/kamal setup

# Then deploy
bin/kamal deploy
```

## 📖 Documentation created

1. **README.md** - Quick start guide (updated)
2. **DEPLOY_GUIDE.md** - Complete deployment troubleshooting guide
3. **scripts/one_click_deploy.sh** - Automated deployment
4. **scripts/cleanup_old_containers.sh** - Clean old keep_it_simple containers
5. **scripts/deploy.sh** - Alternative deployment script
6. **.kamal/secrets** - Fixed to properly reference .env

## 🎯 Next steps after deploy

```bash
# View application logs
bin/kamal app logs -f

# Run database migrations
bin/kamal app exec 'bin/rails db:migrate'

# Create first admin user (if needed)
bin/kamal console
# Then in console: User.create!(email: 'admin@example.com', password: 'password')

# Visit your site
open https://your-domain.com
```

## 🗄️ Migrate data from keep_it_simple (optional)

```bash
./scripts/migrate_keep_it_simple_db.sh
```

This will dump the old database and restore to the new one.

## ✨ You're all set!

Just run:

```bash
./scripts/one_click_deploy.sh
```

And wait 5-10 minutes. The deploy will:
- Build Docker image
- Push to Docker Hub
- Deploy to your OVH server
- Start med_planner
- Setup SSL with Let's Encrypt

Good luck! 🚀
