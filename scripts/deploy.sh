#!/usr/bin/env bash
set -euo pipefail

# Quick deployment script for med_planner
# This replaces the old keep_it_simple deployment

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "🚀 Med Planner Deployment"
echo "=========================="
echo ""

# Check .env exists
if [ ! -f .env ]; then
  echo "❌ ERROR: .env file not found"
  echo "   Copy .env.example to .env and fill in your values:"
  echo "   cp .env.example .env"
  exit 1
fi

# Load environment
set -o allexport
source .env
set +o allexport

echo "✓ Loaded environment"
echo ""

# Verify Kamal is available
if [ ! -x bin/kamal ]; then
  echo "❌ ERROR: bin/kamal not found"
  echo "   Run: bundle install"
  exit 1
fi

echo "✓ Kamal available (version $(bin/kamal version))"
echo ""

# Step 1: Verify configuration
echo "🔧 Step 1: Verifying configuration..."
bin/kamal config > /dev/null || {
  echo "❌ Configuration error. Check config/deploy.yml and .env"
  exit 1
}
echo "✓ Configuration OK"
echo ""

# Step 2: Setup (bootstrap server if needed - only first time)
echo "🔧 Step 2: Setting up server infrastructure (if needed)..."
if ssh ${SSH_USER}@${IP_SERVER} "docker ps --filter 'name=kamal-proxy' --format '{{.Names}}'" 2>/dev/null | grep -q kamal-proxy; then
  echo "✓ Infrastructure already exists"
else
  echo "Running setup (first time only)..."
  bin/kamal setup || {
    echo "⚠️  Setup had issues - continuing with deploy"
  }
fi
echo ""

# Step 3: Deploy
echo "🚢 Step 3: Deploying med_planner..."
bin/kamal deploy || {
  echo "❌ Deploy failed!"
  echo ""
  echo "Troubleshooting steps:"
  echo "  1. Check logs: bin/kamal app logs"
  echo "  2. Check containers on server: ssh ${SSH_USER}@${IP_SERVER} 'docker ps -a'"
  echo "  3. Verify secrets: bin/kamal env push"
  echo "  4. Check config: cat config/deploy.yml"
  exit 1
}

echo ""
echo "✅ Deployment complete!"
echo ""
echo "Next steps:"
echo "  • Check logs: bin/kamal app logs -f"
echo "  • Check status: bin/kamal app details"
echo "  • Visit: https://${HOST}"
echo ""
