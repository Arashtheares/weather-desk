# Deployment and recovery

Use a Linux DigitalOcean Droplet or Linode with Docker Compose v2, rsync and a domain pointed at the instance. Allow HTTPS and HTTP for Caddy and restrict SSH to deployment access. Use a separate instance per app with this configuration because each Caddy binds host ports 80 and 443. PostgreSQL has no exposed host port. Run one Puma process per app to keep in-memory per-client rate limits consistent.

1. On the instance, copy `deploy/env.example` to `deploy/.env`, set file permissions to 600, and fill in the hostname. Generate separate hexadecimal values for `SECRET_KEY_BASE` and `POSTGRES_PASSWORD` with `openssl rand -hex 48`. Database credentials are established when the volume is first initialised.
2. From `deploy/`, run `bash release.sh` to provision the database, migrate, start the services and check HTTPS health.
3. For Weather Desk, provision accounts with `docker compose exec app bin/rails db:seed` after setting the demo email/password variables. Keep admin credentials private. Use fictional member data for a portfolio demo.
4. Set GitHub Actions production environment variables `DEPLOY_ENABLED=true`, `DEPLOY_HOST` (user@hostname) and `DEPLOY_PATH` (absolute app directory). Add `DEPLOY_SSH_KEY` and `DEPLOY_KNOWN_HOSTS` as secrets. Verify the server fingerprint independently before trusting it. The deployment account needs access to run Docker commands. Protect `main` and the production environment. The workflow uploads the source and runs the release only on a passing push to main.
5. Check `/up` externally and set an alert if it fails repeatedly. Run `docker compose logs app` to see request tags and JSON event messages. Track provider errors and latency by provider name. Use host/container CPU, memory and disk monitoring for capacity.

## Backup and restore

From the deploy directory run `bash backup.sh /absolute/path/backup.dump`. Copy the restricted dump to encrypted off-server storage. Schedule daily backups and verify backup age. For a restore drill on the deployment host, use a fresh, disposable database name:

```sh
docker compose exec -T db createdb -U portfolio portfolio_restore_check
docker compose exec -T db pg_restore -U portfolio --exit-on-error -d portfolio_restore_check < /absolute/path/backup.dump
docker compose exec -T db psql -U portfolio -d portfolio_restore_check -c 'SELECT * FROM schema_migrations;'
```

Check key table counts and run an application smoke test against the restored copy before recording recovery time. Remove the disposable database when the drill is complete. These are deployment procedures. The local test suite exercises SQLite and controlled provider responses.

For rollback, redeploy the last known-good Git commit through the same release process. Prefer additive migrations compatible with both releases. For destructive schema changes, preserve a backup and plan recovery explicitly before deploying.
