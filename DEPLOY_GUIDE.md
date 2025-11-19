# Med Planner - Quick Deploy Guide

## ✅ Prerequisites Checklist

Before deploying, make sure you have:

- [x] `.env` file with all required variables (see `.env.example`)
- [x] SSH access to your OVH server
- [x] Docker installed on your OVH server
- [x] Docker Hub credentials (or your registry credentials)
- [x] Rails master key set in `.env`

## 🚀 Deploy in 3 Simple Steps

### 1. Clean up old containers (one-time)

```bash
./scripts/cleanup_old_containers.sh
```

This removes the old `keep_it_simple` web containers to free up ports.

### 2. Setup infrastructure (first time only)

```bash
bin/kamal setup
```

This sets up kamal-proxy, database, and required infrastructure.

### 3. Deploy the application

```bash
./scripts/deploy.sh
```

Or manually:

```bash
# Setup infrastructure (first time only)
bin/kamal setup

# Deploy application
bin/kamal deploy
```

### 3. Verify deployment

```bash
# Check logs
bin/kamal app logs -f

# Check running containers
bin/kamal app details

# Or SSH to server
ssh ${SSH_USER}@${IP_SERVER}
docker ps
```

## 🔧 Troubleshooting

### Deploy stuck or slow?

The build/push phase can be slow. Check:

```bash
# Monitor build progress
bin/kamal deploy --verbose

# Check build locally
docker build -t ${DOCKER_IMAGE}:latest .
```

### Old containers conflicting?

```bash
# List all containers on server
ssh ${SSH_USER}@${IP_SERVER} 'docker ps -a'

# Stop specific container
ssh ${SSH_USER}@${IP_SERVER} 'docker stop container_name && docker rm container_name'
```

### Can't connect to server?

```bash
# Test SSH
ssh ${SSH_USER}@${IP_SERVER}

# Verify .env variables
grep -E "^(IP_SERVER|SSH_USER|HOST)=" .env
```

### Registry authentication fails?

```bash
# Test Docker Hub login
docker login -u "$KAMAL_REGISTRY_USERNAME" -p "$KAMAL_REGISTRY_PASSWORD"

# Verify credentials in .env
grep -E "^KAMAL_REGISTRY" .env
```

## 📋 Common Commands

```bash
# View logs
bin/kamal app logs -f

# Run Rails console
bin/kamal console

# Run migrations
bin/kamal app exec 'bin/rails db:migrate'

# Restart app
bin/kamal app restart

# Full redeploy
bin/kamal deploy

# Rollback (if something breaks)
bin/kamal rollback

# SSH to server
bin/kamal app exec --interactive --reuse bash
```

## 🗄️ Database Migration (from keep_it_simple)

If you need to migrate data from `keep_it_simple-db`:

```bash
./scripts/migrate_keep_it_simple_db.sh
```

## 📝 Notes

- **Service name**: `med_planner` (not `keep_it_simple`)
- **Database**: New PostgreSQL 15 container `med_planner-db`
- **Proxy**: Uses existing `kamal-proxy` (shared with old app)
- **SSL**: Auto-managed by Kamal via Let's Encrypt
- **Image**: `gregrnldo/med_planner` on Docker Hub

## ⚠️ Known Issues

### "doctor" command not found

The `doctor` command doesn't exist in Kamal 2.8.2. Use `bin/kamal version` instead.

### Build is very slow

First build can take 5-10 minutes. Subsequent builds are faster with caching.
To speed up: enable BuildKit cache (see advanced config).

### Port conflicts

If deploy fails with port conflicts, ensure old `keep_it_simple` web container is stopped.

## 🔗 Useful Links

- [Kamal Documentation](https://kamal-deploy.org/)
- [Rails on Docker](https://guides.rubyonrails.org/docker.html)
