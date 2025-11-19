# med_planner — Basic deployment instructions

This document explains how to deploy `med_planner` to a server and replace the previous `keep_it_simple` instance. It provides both a simple Docker Compose setup (local or server) and a Kamal-based config if you're using the same deployment tooling as `keep_it_simple`.

## 1. Environment variables

Copy `keep_it_simple/.env` into `planning/med_planner/.env`, then edit to match your app:

  - `KAMAL_REGISTRY_USERNAME` and `KAMAL_REGISTRY_PASSWORD` — credentials for the Docker image registry
  - `RAILS_MASTER_KEY` — your Rails encrypted credentials key
  - `POSTGRES_USER`, `POSTGRES_PASSWORD` — database credentials
  - `DB_HOST` — for the Kamal deployment set to `med_planner-db`
  - `HOST`, `IP_SERVER` — DNS and server IP for Kamal
  - `SENTRY_DSN`, `PAPERTRAIL_HOST`, `PAPERTRAIL_PORT`, `DEVISE_SECRET_KEY` — optional service keys

Keep secrets out of git. Add them in `.kamal/secrets` for Kamal, or use a secret manager on your server.

This repository includes a local `.gitignore` that ignores `.env` and `postgres_password.secret` — do *not* commit these files.

## 2. Docker Compose deployment (quick test & local run)

Create a password secret file locally (recommended) before `docker compose up -d`:

```bash
# in planning/med_planner
cp .env.example .env
echo -n "$(cat .env | grep POSTGRES_PASSWORD | cut -d '=' -f2)" > postgres_password.secret || true
docker compose up -d --build
```

To run database migrations:

```bash
docker compose run --rm med_planner bin/rails db:create db:migrate
docker compose run --rm med_planner bin/rails db:seed
```

To stop and remove existing `keep_it_simple` containers (on the server):

```bash
# Check containers
docker ps -a | grep keep_it_simple
# Stop & remove
docker stop keep_it_simple && docker rm keep_it_simple
```

## 3. Kamal deployment (recommended production flow)

If you used Kamal for `keep_it_simple`, update `config/deploy.yml` in `planning/med_planner` with the values from `keep_it_simple/config/deploy.yml` (we provide a starting template at the project root). Ensure:

- `service: med_planner`
- `image: gregrnldo/med_planner` (or your image)
- `env.secret` includes `RAILS_MASTER_KEY` and `POSTGRES_PASSWORD`
- an accessory `db` is specified with `POSTGRES_PASSWORD` secret

To build and deploy with Kamal:

```bash
# Build the image and push to your registry
docker build -t gregrnldo/med_planner .
docker push gregrnldo/med_planner

# On your host, adapt this to your settings. Prefer `bin/kamal` that ships with the repository:

# Build/push the image (requires Docker remote login):
bin/kamal push

# Deploy to the `web` target (calls ssh on `IP_SERVER` in `config/deploy.yml`):
bin/kamal deploy web

# If you have a global installed Kamal, you can also run `kamal push` and `kamal deploy web`.

# Troubleshooting:
- If `kamal` returns an exit code 1, run `bin/kamal doctor` to check the toolchain.
- Ensure `.env` contains the `KAMAL_REGISTRY_USERNAME` and `KAMAL_REGISTRY_PASSWORD` variables and that you are able to `docker login` to the registry.
- Make sure `config/deploy.yml` uses `Dotenv` by confirming the first line reads `<% require "dotenv"; Dotenv.load(".env") %>` and `IP_SERVER` is the correct server IP.
- If deploy fails due to missing `RAILS_MASTER_KEY`, ensure the `RAILS_MASTER_KEY` is present in `.kamal/secrets` or set in the server environment.

Also ensure your SSH access is working for `IP_SERVER` and the `SSH_USER` in `.env` is correct. You can test the connection like this:

```bash
# from your local machine
ssh ${SSH_USER}@${IP_SERVER}
```

If you see `Permission denied`, add your public key to `~/.ssh/authorized_keys` for the `SSH_USER` account on the server. For Kamal automation, the same SSH key is used for pushing Docker images and remote build helpers.
```

If you don't want to run the accessory DB from Kamal (for an existing DB server), update `accessories` or set `DB_HOST` to the external host in `.env` before deploy.

## 4. Replace `keep_it_simple` with `med_planner`

1. Stop `keep_it_simple` containers/services; optionally save backups of volumes and DBs.
2. Update DNS and reverse-proxy settings, or update `config/deploy.yml` to use the same `host` and `IP_SERVER`.
3. Deploy `med_planner` and verify logs: `bin/kamal logs` or `docker compose logs -f`.

## 5. Helpful extras

- #1 — Use `kamal` secrets and `Dotenv` for secret management
- #2 — To keep asset continuity, set `asset_path` in `deploy.yml` to `/rails/public/assets`
- #3 — When migrating, list and move over `ActiveStorage` files if you're reusing same storage volume
