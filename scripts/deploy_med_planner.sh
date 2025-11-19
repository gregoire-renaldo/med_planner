#!/usr/bin/env bash
set -euo pipefail

# This script builds and pushes the Docker image, then triggers Kamal deploy.
# It expects a `.env` file in the repo root or med_planner folder with DOCKER_IMAGE, SSH_USER, IP_SERVER.

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

if [ -f .env ]; then
  set -o allexport; source .env; set +o allexport
fi

: "Checking variables"
test -n "${DOCKER_IMAGE-}" || { echo "DOCKER_IMAGE not set in .env"; exit 1; }
test -n "${SSH_USER-}" || { echo "SSH_USER not set in .env"; exit 1; }
test -n "${IP_SERVER-}" || { echo "IP_SERVER not set in .env"; exit 1; }

echo "Building Docker image ${DOCKER_IMAGE}:latest"
docker build -t "${DOCKER_IMAGE}:latest" .

echo "Pushing image to registry"
docker push "${DOCKER_IMAGE}:latest"

echo "Triggering Kamal push and deploy"
# Prefer bin/kamal if present, otherwise use global kamal
if [ -x bin/kamal ]; then
  bin/kamal push
  bin/kamal deploy web
else
  if command -v kamal >/dev/null 2>&1; then
    kamal push
    kamal deploy web
  else
    echo "kamal not found; please run bin/kamal push && bin/kamal deploy web manually from the repo root"
    exit 1
  fi
fi

echo "Deployment requested — confirm logs with bin/kamal logs or ssh ${SSH_USER}@${IP_SERVER}" 
