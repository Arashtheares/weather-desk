#!/usr/bin/env bash
set -euo pipefail
docker compose up -d --wait db
docker compose build app
docker compose run --rm --no-deps app bin/rails db:prepare
docker compose up -d --no-build
app_host=$(sed -n 's/^APP_HOST=//p' .env)
curl --fail --silent --show-error --retry 10 --retry-all-errors --max-time 5 "https://${app_host}/up"
