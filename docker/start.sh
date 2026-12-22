#!/usr/bin/env bash
set -e

PORT="${PORT:-8080}"

php artisan storage:link || true
php artisan config:clear || true
php artisan config:cache
php artisan route:cache
php artisan view:cache

php artisan migrate --force

# Seed only when there are no users yet (demo convenience)
USER_COUNT=$(php artisan tinker --execute='echo \App\Models\User::query()->count();' 2>/dev/null | tail -n 1 | tr -dc '0-9')
USER_COUNT=${USER_COUNT:-0}
if [ "$USER_COUNT" = "0" ]; then
  php artisan db:seed --force || true
fi

exec php artisan serve --host=0.0.0.0 --port="$PORT"
