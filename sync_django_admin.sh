#!/usr/bin/env bash
set -Eeuo pipefail

# --- BEÁLLÍTÁSOK ---
SRC="/mnt/raid/docker/webapps/django-admin"   # forrás a működő stackből
DEST="webapps/django-admin"                   # cél a jelenlegi mappán belül

# --- VÉDŐKORLÁTOK ---
[[ -d "$SRC" ]] || { echo "HIBA: Forrás mappa nem létezik: $SRC"; exit 1; }

mkdir -p "$DEST/app/app"

# --- KÖTELEZŐ FÁJLOK ---
cp -av "$SRC/Dockerfile" "$SRC/entrypoint.sh" "$SRC/gunicorn.conf.py" "$SRC/requirements.txt" "$DEST/"

# --- DJANGO PROJEKT (manage.py + belső app/) ---
cp -av "$SRC/app/manage.py" "$DEST/app/"
cp -av "$SRC/app/app/" "$DEST/app/app/"

# --- .env sablon (NEM a valódi!) ---
# -n: ne írja felül, ha már létezik .env.example
cp -avn "$SRC/app/.env" "$DEST/app/.env.example" || true

echo
echo "Kész. Cél mappa: $DEST"
