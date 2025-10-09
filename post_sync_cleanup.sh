#!/usr/bin/env bash
set -Eeuo pipefail

# --- BEÁLLÍTÁSOK ---
# A repó gyökere — ezt állítsd arra a könyvtárra, ahová szinkronizálsz:
REPO_ROOT="/mnt/raid/docker/repos/django-admin-traefik-mariadb"

# A szinkronizált cél (ahová az előző script másolt)
DEST="${REPO_ROOT}/webapps/django-admin"

ENV_EXAMPLE="${DEST}/app/.env.example"

# --- ELLENŐRZÉSEK ---
[[ -d "$DEST" ]] || { echo "HIBA: Nem találom a célt: $DEST"; exit 1; }
[[ -f "$ENV_EXAMPLE" ]] || { echo "FIGYELEM: Nincs .env.example: $ENV_EXAMPLE (kihagyom a sed cseréket)"; }

# --- TITKOK HELYETTESÍTÉSE .env.example-BEN ---
if [[ -f "$ENV_EXAMPLE" ]]; then
  # Debianon GNU sed van, az -i jó így
  sed -i 's/^DJANGO_SECRET_KEY=.*/DJANGO_SECRET_KEY=CHANGE_ME/' "$ENV_EXAMPLE" || true
  sed -i 's/^MARIADB_PASSWORD=.*/MARIADB_PASSWORD=CHANGE_ME/' "$ENV_EXAMPLE" || true
fi

# --- FÖLÖS ARTEFAKTOK TÖRLÉSE ---
rm -rf "${DEST}/app/staticfiles" || true
rm -f  "${DEST}/app/db.sqlite3"  || true

echo "Kész: titkok helyettesítve és fölös fájlok törölve a(z) ${DEST}-ban."
