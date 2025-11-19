# Med Planner

Medical appointment planning and management system.

## 🚀 Quick Deploy to OVH Server

**TL;DR - Deploy in one command:**

```bash
./scripts/one_click_deploy.sh
```

This will:

1. ✅ Clean up old `keep_it_simple` containers
2. ✅ Push secrets to server
3. ✅ Setup infrastructure (kamal-proxy, database)
4. ✅ Deploy med_planner application

### First-time setup

1. **Copy environment file:**

   ```bash
   cp .env.example .env
   ```

2. **Fill in your credentials in `.env`:**
   - `IP_SERVER` - Your OVH server IP
   - `HOST` - Your domain name
   - `KAMAL_REGISTRY_USERNAME` - Docker Hub username
   - `KAMAL_REGISTRY_PASSWORD` - Docker Hub password/token
   - `RAILS_MASTER_KEY` - Rails master key
   - `POSTGRES_PASSWORD` - Database password
   - `SSH_USER` - SSH user (default: ubuntu)

3. **Deploy:**

   ```bash
   ./scripts/one_click_deploy.sh
   ```

### Manual deployment (if you prefer step-by-step)

```bash
# 1. Clean old containers (first time only)
./scripts/cleanup_old_containers.sh

# 2. Setup infrastructure (first time only)
bin/kamal setup

# 3. Deploy application
bin/kamal deploy
```

### Common commands

```bash
# View logs
bin/kamal app logs -f

# Run Rails console
bin/kamal console

# Run database migrations
bin/kamal app exec 'bin/rails db:migrate'

# Restart application
bin/kamal app restart

# SSH into container
bin/kamal app exec --interactive --reuse bash
```

### Troubleshooting

See [DEPLOY_GUIDE.md](DEPLOY_GUIDE.md) for detailed troubleshooting and configuration.

**Common issues:**

- **Deploy stuck?** First deploy takes 5-10 minutes for Docker build/push
- **Port conflicts?** Run `./scripts/cleanup_old_containers.sh`
- **"doctor" not found?** Use `bin/kamal version` instead (Kamal 2.8.2 doesn't have doctor command)
- **SSH issues?** Verify `IP_SERVER` and `SSH_USER` in `.env`, test with `ssh ${SSH_USER}@${IP_SERVER}`

## 📚 Documentation

- [DEPLOY_GUIDE.md](DEPLOY_GUIDE.md) - Complete deployment guide
- [README-deploy.md](README-deploy.md) - Original deployment notes

## Development
