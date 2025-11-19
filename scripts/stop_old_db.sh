#!/usr/bin/env bash
set -euo pipefail

# Stop the old keep_it_simple-db to free port 5432 for med_planner-db

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

if [ -f .env ]; then
  set -o allexport
  source .env
  set +o allexport
fi

: "${IP_SERVER:?ERROR: IP_SERVER not set in .env}"
: "${SSH_USER:?ERROR: SSH_USER not set in .env}"

echo "🗄️  Stopping old keep_it_simple-db"
echo "===================================="
echo "Server: ${SSH_USER}@${IP_SERVER}"
echo ""

ssh "${SSH_USER}@${IP_SERVER}" bash <<'REMOTE_SCRIPT'
set -e

if docker ps -a --filter "name=keep_it_simple-db" --format "{{.Names}}" | grep -q keep_it_simple-db; then
  echo "Found keep_it_simple-db container"
  echo ""
  
  # Show current status
  docker ps -a --filter "name=keep_it_simple-db" --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
  echo ""
  
  echo "Stopping and removing keep_it_simple-db..."
  docker stop keep_it_simple-db 2>/dev/null || true
  docker rm keep_it_simple-db 2>/dev/null || true
  
  echo "✓ Stopped and removed keep_it_simple-db"
  echo ""
  echo "Note: Data is preserved in Docker volume"
  echo "To see volumes: docker volume ls | grep keep_it_simple"
  echo "To remove volume (DELETES DATA): docker volume rm keep_it_simple-db-data"
  
else
  echo "✓ keep_it_simple-db not found"
fi

echo ""
echo "Port 5432 is now free for med_planner-db"

REMOTE_SCRIPT

echo ""
echo "✅ Done!"
echo ""
echo "Next: Run deployment"
echo "  ./scripts/one_click_deploy.sh"
echo "  OR"
echo "  bin/kamal deploy"
echo ""
