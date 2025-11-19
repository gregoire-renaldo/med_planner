#!/usr/bin/env bash
set -euo pipefail

# Stop old keep_it_simple containers to free up ports for med_planner

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

if [ -f .env ]; then
  set -o allexport
  source .env
  set +o allexport
fi

: "${IP_SERVER:?ERROR: IP_SERVER not set in .env}"
: "${SSH_USER:?ERROR: SSH_USER not set in .env}"

echo "🧹 Cleaning up old keep_it_simple containers"
echo "=============================================="
echo "Server: ${SSH_USER}@${IP_SERVER}"
echo ""

# Connect and stop old containers
ssh "${SSH_USER}@${IP_SERVER}" bash <<'REMOTE_SCRIPT'
set -e

echo "Current containers:"
docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"
echo ""

# Check if med_planner containers exist
MED_PLANNER_EXISTS=$(docker ps -a --filter "name=med_planner" --format "{{.Names}}" | grep -v "keep_it_simple" || true)

# Stop keep_it_simple web containers
KEEP_IT_SIMPLE_WEB=$(docker ps -a --filter "name=keep_it_simple" --format "{{.Names}}" | grep -v "keep_it_simple-db" || true)

if [ -n "$KEEP_IT_SIMPLE_WEB" ]; then
  echo "Found keep_it_simple web containers to remove:"
  echo "$KEEP_IT_SIMPLE_WEB"
  echo ""
  
  for container in $KEEP_IT_SIMPLE_WEB; do
    echo "Stopping and removing: $container"
    docker stop "$container" 2>/dev/null || true
    docker rm "$container" 2>/dev/null || true
  done
  
  echo "✓ Cleaned up old web containers"
else
  echo "✓ No keep_it_simple web containers found"
fi

# Handle old database
echo ""
if docker ps -a --filter "name=keep_it_simple-db" --format "{{.Names}}" | grep -q keep_it_simple-db; then
  if [ -n "$MED_PLANNER_EXISTS" ]; then
    echo "⚠️  keep_it_simple-db is still running but med_planner exists"
    echo "   The old DB is using port 5432 which conflicts with new DB"
    echo ""
    read -p "Stop keep_it_simple-db? (Data will be preserved in volume) [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
      echo "Stopping keep_it_simple-db..."
      docker stop keep_it_simple-db 2>/dev/null || true
      docker rm keep_it_simple-db 2>/dev/null || true
      echo "✓ Stopped old database"
      echo "  Data is preserved in Docker volume 'keep_it_simple-db_data'"
    else
      echo "⚠️  WARNING: Port 5432 conflict will prevent new database from starting"
      echo "   Either:"
      echo "   1. Stop old DB: docker stop keep_it_simple-db && docker rm keep_it_simple-db"
      echo "   2. Change new DB port in config/deploy.yml"
    fi
  else
    echo "ℹ️  keep_it_simple-db found (running on port 5432)"
    echo "   Will stop it if it conflicts with new deployment"
  fi
fi

echo ""
echo "Remaining containers:"
docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"

REMOTE_SCRIPT

echo ""
echo "✅ Cleanup complete!"
echo ""
echo "Note: keep_it_simple-db was preserved for data migration"
echo "To remove it later: ssh ${SSH_USER}@${IP_SERVER} 'docker stop keep_it_simple-db && docker rm keep_it_simple-db'"
echo ""
