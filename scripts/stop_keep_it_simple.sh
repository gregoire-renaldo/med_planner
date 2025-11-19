#!/usr/bin/env bash
set -euo pipefail

# Stop and remove keep_it_simple containers on the remote server.
if [ -f .env ]; then
  set -o allexport; source .env; set +o allexport
fi

read -p "This will stop and remove containers named keep_it_simple and keep_it_simple-db on ${IP_SERVER}. Proceed? [y/N] " PR
if [ "${PR,,}" != "y" ]; then
  echo "Abort."; exit 1
fi

ssh "${SSH_USER}@${IP_SERVER}" <<'EOF'
set -e
docker ps -a | grep keep_it_simple && docker stop keep_it_simple && docker rm keep_it_simple || true
docker ps -a | grep keep_it_simple-db && docker stop keep_it_simple-db && docker rm keep_it_simple-db || true
EOF

echo "Old services stopped/removed."
