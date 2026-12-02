#!/bin/sh
# Container start: prepare writable dirs, back up SQLite before pending migrations, migrate, cache, then supervisord.
set -e
cd /var/www/html
as_app() { runuser -u www-data -- "$@"; }

# Bind-mounted storage may start empty.
mkdir -p storage/app/public storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache
chown -R www-data:www-data storage bootstrap/cache

# SQLite needs a writable directory for its journal file.
if [ "${DB_CONNECTION:-sqlite}" = "sqlite" ] && [ -n "$DB_DATABASE" ]; then
  dbdir=$(dirname "$DB_DATABASE")
  mkdir -p "$dbdir" && chown www-data:www-data "$dbdir"
  [ -f "$DB_DATABASE" ] && chown www-data:www-data "$DB_DATABASE"
fi

if [ "${RUN_MIGRATIONS:-true}" = "true" ]; then
  if as_app php artisan migrate --pretend --force 2>/dev/null | grep -qv "Nothing to migrate"; then
    if [ -n "$DB_DATABASE" ] && [ -f "$DB_DATABASE" ]; then
      mkdir -p "$dbdir/backups"
      sqlite3 "$DB_DATABASE" ".backup '$dbdir/backups/pre-migrate-$(date +%Y%m%d-%H%M%S).sqlite'"
      ls -1t "$dbdir"/backups/pre-migrate-*.sqlite 2>/dev/null | tail -n +6 | xargs -r rm -f
      chown -R www-data:www-data "$dbdir/backups"
    fi
    as_app php artisan migrate --force
  fi
fi

[ -e public/storage ] || as_app php artisan storage:link >/dev/null 2>&1 || true
as_app php artisan optimize

# One switch per extra process; never enable SCHEDULER in more than one place.
export QUEUE_WORKER="${QUEUE_WORKER:-false}" SCHEDULER="${SCHEDULER:-false}"
exec /usr/bin/supervisord -n -c /etc/supervisor/supervisord.conf
