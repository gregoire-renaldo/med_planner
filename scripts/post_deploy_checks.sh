#!/usr/bin/env bash
set -euo pipefail

# Query logs and run migrations remotely or locally after Kamal deploy.
if [ -f .env ]; then
  set -o allexport; source .env; set +o allexport
fi

echo "Tailmed logs:"
if [ -x bin/kamal ]; then
  echo "Tailing Kamal logs: bin/kamal logs -f"
  bin/kamal logs -f
else
  echo "Use docker logs on the server to tail med_planner logs, or run bin/kamal logs if available"
fi

echo "If you want to update the DB after restore/run migrations:"
echo "bin/kamal exec --run 'bundle exec rails db:migrate' web" || true
