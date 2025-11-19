# Kamal 2.8.2 Quick Reference

## ✅ Commands that work in Kamal 2.8.2

```bash
# Deploy
bin/kamal deploy              # Full deploy
bin/kamal setup               # First-time setup (proxy + accessories)
bin/kamal redeploy            # Redeploy current version

# Application management
bin/kamal app logs            # View logs
bin/kamal app logs -f         # Tail logs
bin/kamal app exec 'command'  # Run command in container
bin/kamal app restart         # Restart app
bin/kamal app stop            # Stop app
bin/kamal app start           # Start app
bin/kamal app details         # Show app details
bin/kamal app remove          # Remove app containers

# Accessories (database, etc)
bin/kamal accessory boot db   # Start database
bin/kamal accessory restart db
bin/kamal accessory logs db
bin/kamal accessory remove db

# Proxy
bin/kamal proxy boot          # Start kamal-proxy
bin/kamal proxy logs
bin/kamal proxy restart
bin/kamal proxy remove

# Configuration
bin/kamal config              # Show parsed configuration
bin/kamal version             # Show Kamal version

# Server management
bin/kamal server exec 'cmd'   # Run command on server
```

## ❌ Commands that DON'T exist in 2.8.2

```bash
bin/kamal doctor              # ❌ Not available (added in later versions)
bin/kamal env push            # ❌ Not available (secrets pushed during setup/deploy)
bin/kamal env                 # ❌ Not available
```

## 🔑 Secrets Management in 2.8.2

Kamal 2.8.2 reads secrets from `.kamal/secrets` file automatically during:
- `bin/kamal setup` - Pushes secrets during initial setup
- `bin/kamal deploy` - Uses secrets when deploying
- `bin/kamal accessory boot db` - Uses secrets for accessories

**No separate `env push` command needed!**

Just ensure your `.kamal/secrets` file correctly references environment variables:

```bash
# .kamal/secrets
RAILS_MASTER_KEY=$RAILS_MASTER_KEY
POSTGRES_PASSWORD=$POSTGRES_PASSWORD
KAMAL_REGISTRY_USERNAME=$KAMAL_REGISTRY_USERNAME
KAMAL_REGISTRY_PASSWORD=$KAMAL_REGISTRY_PASSWORD
```

## 🚀 Typical Workflow

### First deployment
```bash
# 1. Ensure .env is configured
cat .env

# 2. Clean old containers
./scripts/cleanup_old_containers.sh

# 3. Setup infrastructure
bin/kamal setup

# 4. Deploy
bin/kamal deploy
```

### Updates/Redeploys
```bash
# Just deploy
bin/kamal deploy
```

### Troubleshooting
```bash
# Check configuration
bin/kamal config

# Check what's running
ssh ubuntu@your-server 'docker ps -a'

# View app logs
bin/kamal app logs -f

# View proxy logs
bin/kamal proxy logs

# View database logs
bin/kamal accessory logs db
```

## 📝 Notes

- **Kamal 2.8.2** is the version in your Gemfile.lock
- Secrets are **auto-loaded** from `.kamal/secrets` during setup/deploy
- `.env` file is loaded by `config/deploy.yml` using Dotenv
- Use `bin/kamal` (project-local) not global `kamal` to ensure version consistency
