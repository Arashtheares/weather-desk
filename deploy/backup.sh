#!/usr/bin/env bash
set -euo pipefail
umask 077
target=${1:?usage: bash backup.sh /absolute/path/backup.dump}
temporary=$(mktemp "${target}.XXXXXX")
trap 'rm -f "$temporary"' EXIT
docker compose exec -T db sh -ec 'pg_dump --format=custom --username="$POSTGRES_USER" "$POSTGRES_DB"' > "$temporary"
test -s "$temporary"
mv "$temporary" "$target"
