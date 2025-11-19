#!/usr/bin/env bash
set -euo pipefail

# Prepare server for med_planner deployment by stopping old keep_it_simple containers
# and verifying SSH connectivity

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "=== Med Planner Deployment Preparation ==="
echo ""

# Load environment
if [ -f .env ]; then
  set -o allexport
  source .env
  set +o allexport
  echo "✓ Loaded .env file"
else
  echo "ERROR: .env file not found. Copy .env.example to .env and fill in your values."
  exit 1
fi

# Verify required variables
: "${IP_SERVER:?ERROR: IP_SERVER not set in .env}"
: "${SSH_USER:?ERROR: SSH_USER not set in .env}"
: "${DOCKER_IMAGE:?ERROR: DOCKER_IMAGE not set in .env}"
: "${HOST:?ERROR: HOST not set in .env}"

echo "✓ Environment variables loaded"
echo "  IP_SERVER: ${IP_SERVER}"
echo "  SSH_USER: ${SSH_USER}"
echo "  DOCKER_IMAGE: ${DOCKER_IMAGE}"
echo "  HOST: ${HOST}"
echo ""

# Test SSH connectivity
echo "Testing SSH connection to ${SSH_USER}@${IP_SERVER}..."
if ssh -o ConnectTimeout=10 -o BatchMode=yes "${SSH_USER}@${IP_SERVER}" "echo 'SSH connection successful'" 2>/dev/null; then
  echo "✓ SSH connection successful"
else
  echo "ERROR: Cannot connect to ${SSH_USER}@${IP_SERVER}"
  echo "  Please verify:"
  echo "  1. IP_SERVER is correct in .env"
  echo "  2. SSH_USER is correct in .env"
  echo "  3. Your SSH key is added to the server's ~/.ssh/authorized_keys"
  echo "  4. Server firewall allows SSH (port 22)"
  exit 1
fi
echo ""

# Check for old keep_it_simple containers
echo "Checking for old keep_it_simple containers on server..."
OLD_CONTAINERS=$(ssh "${SSH_USER}@${IP_SERVER}" "docker ps -a --filter 'name=keep_it_simple' --format '{{.Names}}' 2>/dev/null" || echo "")

if [ -n "$OLD_CONTAINERS" ]; then
  echo "Found old containers:"
  echo "$OLD_CONTAINERS"
  echo ""
  
  read -p "Stop and remove these containers? [y/N] " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Stopping and removing old keep_it_simple containers..."
    ssh "${SSH_USER}@${IP_SERVER}" <<'EOF'
set -e
# Stop and remove keep_it_simple web container
if docker ps -a | grep -q keep_it_simple-web; then
  echo "  Stopping keep_it_simple-web..."
  docker stop keep_it_simple-web 2>/dev/null || true
  docker rm keep_it_simple-web 2>/dev/null || true
fi

# Stop and remove any keep_it_simple container
if docker ps -a | grep -q "keep_it_simple" | grep -v "keep_it_simple-db"; then
  echo "  Stopping keep_it_simple..."
  docker stop $(docker ps -a | grep "keep_it_simple" | grep -v "keep_it_simple-db" | awk '{print $1}') 2>/dev/null || true
  docker rm $(docker ps -a | grep "keep_it_simple" | grep -v "keep_it_simple-db" | awk '{print $1}') 2>/dev/null || true
fi

echo "✓ Old keep_it_simple web containers stopped"
EOF
    echo "✓ Old containers cleaned up"
  else
    echo "Skipping container cleanup. WARNING: This may cause port conflicts!"
  fi
else
  echo "✓ No old keep_it_simple web containers found"
fi
echo ""

# Check Docker is available on server
echo "Verifying Docker on server..."
ssh "${SSH_USER}@${IP_SERVER}" "docker --version" || {
  echo "ERROR: Docker not available on server"
  exit 1
}
echo "✓ Docker is available on server"
echo ""

# Check if kamal-proxy is running (needed for Kamal deployments)
echo "Checking kamal-proxy status..."
PROXY_STATUS=$(ssh "${SSH_USER}@${IP_SERVER}" "docker ps --filter 'name=kamal-proxy' --format '{{.Status}}' 2>/dev/null" || echo "")
if [ -n "$PROXY_STATUS" ]; then
  echo "✓ kamal-proxy is running: $PROXY_STATUS"
else
  echo "⚠ kamal-proxy not running - Kamal will start it on first deploy"
fi
echo ""

# Verify registry credentials
echo "Verifying Docker registry credentials..."
if [ -z "${KAMAL_REGISTRY_USERNAME:-}" ] || [ -z "${KAMAL_REGISTRY_PASSWORD:-}" ]; then
  echo "WARNING: KAMAL_REGISTRY_USERNAME or KAMAL_REGISTRY_PASSWORD not set in .env"
  echo "  These are required for pushing images to Docker Hub"
else
  echo "✓ Registry credentials found in .env"
fi
echo ""

echo "=== Preparation Complete ==="
echo ""
echo "Next steps:"
echo "  1. Review config/deploy.yml to ensure it matches your setup"
echo "  2. Run: bin/kamal env push    # Push secrets to server"
echo "  3. Run: bin/kamal deploy      # Deploy the application"
echo ""
echo "For detailed logs during deployment, use:"
echo "  bin/kamal deploy --verbose"
echo ""
