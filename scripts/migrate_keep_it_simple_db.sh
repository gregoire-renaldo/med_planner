#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

if [ -f .env ]; then
  set -o allexport; source .env; set +o allexport
fi

echo "This will attempt to dump the keep_it_simple DB from the server and restore to med_planner DB."
echo "Make sure you have SSH access to ${SSH_USER}@${IP_SERVER} and that containers are named keep_it_simple-db and med_planner-db."

read -p "Proceed? [y/N] " PR
if [ "${PR,,}" != "y" ]; then
  echo "Abort."; exit 1
fi

TMP=/tmp/keep_it_simple_backup_$(date +%s).sql

echo "Dumping keep_it_simple production DB to ${TMP} on remote host"
ssh "${SSH_USER}@${IP_SERVER}" "docker exec keep_it_simple-db pg_dump -U ${POSTGRES_USER:-keep_it_simple} ${POSTGRES_DB:-keep_it_simple_production} -Fc" > "${TMP}"

echo "Transferring dump to remote host and restoring into med_planner DB (create DB if needed)"
scp "${TMP}" "${SSH_USER}@${IP_SERVER}:/tmp/"
ssh "${SSH_USER}@${IP_SERVER}" <<'EOF'
set -e
docker exec -i med_planner-db bash -lc "psql -U ${POSTGRES_USER:-med_planner} -c 'CREATE DATABASE med_planner_production;' || true"
docker exec -i med_planner-db pg_restore -U ${POSTGRES_USER:-med_planner} -d med_planner_production /tmp/$(basename ${TMP})
EOF

echo "DB migration complete. Remember to run rails db:migrate on med_planner if needed."
