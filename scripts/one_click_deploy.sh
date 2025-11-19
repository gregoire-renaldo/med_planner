#!/usr/bin/env bash
# ONE-COMMAND DEPLOY: Run this to deploy med_planner
# Usage: ./scripts/one_click_deploy.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "╔════════════════════════════════════════════════════════╗"
echo "║    Med Planner - One-Click Deployment                  ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

# Step 0: Verify prerequisites
echo "📋 Checking prerequisites..."

if [ ! -f .env ]; then
  echo "❌ .env file not found!"
  echo "   Run: cp .env.example .env"
  echo "   Then fill in your credentials"
  exit 1
fi

if [ ! -x bin/kamal ]; then
  echo "❌ Kamal not installed!"
  echo "   Run: bundle install"
  exit 1
fi

source .env
: "${IP_SERVER:?❌ IP_SERVER not set in .env}"
: "${SSH_USER:?❌ SSH_USER not set in .env}"
: "${HOST:?❌ HOST not set in .env}"

echo "✓ Prerequisites OK"
echo "  Server: ${IP_SERVER}"
echo "  User: ${SSH_USER}"
echo "  Host: ${HOST}"
echo ""

# Step 1: Clean old containers
echo "🧹 Step 1/4: Cleaning old containers..."
if ssh -o ConnectTimeout=10 "${SSH_USER}@${IP_SERVER}" "docker ps -a --filter 'name=keep_it_simple' --format '{{.Names}}' | grep -v keep_it_simple-db" 2>/dev/null | grep -q .; then
  echo "  Found old containers - removing..."
  ssh "${SSH_USER}@${IP_SERVER}" "docker ps -a --filter 'name=keep_it_simple' --format '{{.Names}}' | grep -v keep_it_simple-db | xargs -r docker stop 2>/dev/null || true"
  ssh "${SSH_USER}@${IP_SERVER}" "docker ps -a --filter 'name=keep_it_simple' --format '{{.Names}}' | grep -v keep_it_simple-db | xargs -r docker rm 2>/dev/null || true"
  echo "  ✓ Old containers removed"
else
  echo "  ✓ No old containers to remove"
fi
echo ""

# Step 2: Verify secrets file
echo "🔐 Step 2/4: Verifying secrets configuration..."
if [ ! -f .kamal/secrets ]; then
  echo "❌ .kamal/secrets file not found!"
  exit 1
fi
echo "✓ Secrets configuration OK"
echo ""

# Step 3: Setup infrastructure if needed
echo "🏗️  Step 3/4: Setting up infrastructure..."
if ssh "${SSH_USER}@${IP_SERVER}" "docker ps --filter 'name=kamal-proxy' --format '{{.Names}}'" 2>/dev/null | grep -q kamal-proxy; then
  echo "  ✓ Infrastructure already exists"
  
  # Check if database exists
  if ssh "${SSH_USER}@${IP_SERVER}" "docker ps --filter 'name=med_planner-db' --format '{{.Names}}'" 2>/dev/null | grep -q med_planner-db; then
    echo "  ✓ Database already running"
  else
    echo "  Setting up database..."
    bin/kamal accessory boot db || {
      echo "  ⚠️  Database setup had warnings - will try during deploy"
    }
  fi
else
  echo "  Running first-time setup (this sets up proxy and database)..."
  bin/kamal setup || {
    echo "  ⚠️  Setup had warnings - continuing with deploy"
  }
fi
echo ""

# Step 4: Deploy!
echo "🚀 Step 4/4: Deploying med_planner..."
echo "  This may take 5-10 minutes on first deploy..."
echo ""

bin/kamal deploy || {
  echo ""
  echo "❌ Deploy failed!"
  echo ""
  echo "Troubleshooting:"
  echo "  1. Check logs: bin/kamal app logs"
  echo "  2. Verify config: bin/kamal config"
  echo "  3. Check server: ssh ${SSH_USER}@${IP_SERVER} 'docker ps -a'"
  echo ""
  exit 1
}

echo ""
echo "╔════════════════════════════════════════════════════════╗"
echo "║           ✅  DEPLOYMENT SUCCESSFUL!                   ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""
echo "🎉 Med Planner is now running!"
echo ""
echo "Next steps:"
echo "  • Visit: https://${HOST}"
echo "  • View logs: bin/kamal app logs -f"
echo "  • Run console: bin/kamal console"
echo "  • Check status: bin/kamal app details"
echo ""
echo "Database migration from keep_it_simple:"
echo "  ./scripts/migrate_keep_it_simple_db.sh"
echo ""
