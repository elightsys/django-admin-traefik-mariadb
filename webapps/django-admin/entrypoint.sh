#!/usr/bin/env bash
set -e

APP_DIR="/app/app"

# .env betöltés
if [ -f "$APP_DIR/.env" ]; then
  set -a
  . "$APP_DIR/.env"
  set +a
fi

# DB várakozás
if [ -n "$MARIADB_HOST" ]; then
  echo "[wait] Waiting for MariaDB at ${MARIADB_HOST}:${MARIADB_PORT:-3306} ..."
  until nc -z "$MARIADB_HOST" "${MARIADB_PORT:-3306}"; do sleep 2; done
  echo "[ok] MariaDB is reachable."
fi
if [ -n "$POSTGRES_HOST" ]; then
  echo "[wait] Waiting for Postgres at ${POSTGRES_HOST}:${POSTGRES_PORT:-5432} ..."
  until nc -z "$POSTGRES_HOST" "${POSTGRES_PORT:-5432}"; do sleep 2; done
  echo "[ok] Postgres is reachable."
fi

# Ha nincs még Django projekt, hozzuk létre:
if [ ! -f "$APP_DIR/manage.py" ]; then
  echo "[init] Creating Django project in $APP_DIR ..."
  django-admin startproject app "$APP_DIR"
  mkdir -p "$APP_DIR/staticfiles"
fi

# Csak akkor migrálunk/statikusozunk, ha nincs tiltva
if [ "${SKIP_MIGRATE:-0}" != "1" ]; then
  python "$APP_DIR/manage.py" migrate --noinput
fi

if [ "${SKIP_COLLECTSTATIC:-0}" != "1" ]; then
  python "$APP_DIR/manage.py" collectstatic --noinput
fi

# Create default superuser if none exists
if [ "${SKIP_SUPERUSER:-0}" != "1" ]; then
  python /app/create_superuser.py
fi

exec gunicorn app.wsgi:application -c /app/gunicorn.conf.py
