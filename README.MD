# Django Admin on Docker (Traefik + MariaDB)

Production‑ready Django 4.2 LTS stack running behind Traefik with MariaDB.

**Includes**

* Django + Gunicorn + WhiteNoise
* MariaDB (mysqlclient)
* Optional: `django-axes` (brute‑force protection)
* Traefik‑ready labels

---

## Prerequisites

* Docker Engine + Docker Compose v2
* (Prod) An existing Traefik Docker network (e.g. `web`)
* (Prod) DNS host pointed to Traefik (e.g. `admin.example.com`)

---

## Project layout

```
webapps/django-admin/
  app/
    app/              # Django project (settings.py, urls.py, ...)
    manage.py
    .env.example
  Dockerfile
  entrypoint.sh
  gunicorn.conf.py
  requirements.txt

# helper scripts in repo root
sync_django_admin.sh
post_sync_cleanup.sh
```

> Your repo path: `/mnt/raid/docker/repos/django-admin-traefik-mariadb`

---

## Environment variables (`webapps/django-admin/app/.env`)

Copy the example and set secrets:

```bash
cp webapps/django-admin/app/.env.example webapps/django-admin/app/.env
```

**Minimal keys**

```
# Django
DJANGO_SECRET_KEY=CHANGE_ME
DJANGO_DEBUG=0
DJANGO_ALLOWED_HOSTS=admin.example.com,localhost

# MariaDB
MARIADB_HOST=db
MARIADB_PORT=3306
MARIADB_NAME=django
MARIADB_USER=django
MARIADB_PASSWORD=CHANGE_ME

# Other
TIME_ZONE=UTC
```

---

## One‑time sync & cleanup (optional, already prepared)

From repo root:

```bash
# copy files from your working stack into repo structure
./sync_django_admin.sh

# sanitize env example & remove build artefacts
./post_sync_cleanup.sh
```

---

## Docker Compose (production with Traefik)

Save as `compose.yml` in **repo root**, then adjust host/email/network as needed.

```yaml
services:
  django-admin:
    build: ./webapps/django-admin
    image: django-admin:latest
    env_file:
      - ./webapps/django-admin/app/.env
    depends_on:
      - db
    volumes:
      - static:/app/staticfiles
    labels:
      - traefik.enable=true
      - traefik.http.routers.django-admin.rule=Host(`admin.example.com`)
      - traefik.http.routers.django-admin.entrypoints=websecure
      - traefik.http.routers.django-admin.tls=true
      - traefik.http.routers.django-admin.tls.certresolver=letsencrypt
      - traefik.http.services.django-admin.loadbalancer.server.port=8000
    networks: [web]

  db:
    image: mariadb:11
    environment:
      - MARIADB_DATABASE=django
      - MARIADB_USER=django
      - MARIADB_PASSWORD=${MARIADB_PASSWORD}
      - MARIADB_ROOT_PASSWORD=CHANGE_ME_ROOT
    volumes:
      - dbdata:/var/lib/mysql

volumes:
  dbdata:
  static:

networks:
  web:
    external: true
```

### Local development (without Traefik)

Expose a port instead:

```yaml
services:
  django-admin:
    ports:
      - "8000:8000"
```

Then open [http://localhost:8000/](http://localhost:8000/)

---

## First run

```bash
docker compose up --build -d
docker compose exec django-admin bash -lc "python /app/app/manage.py migrate"
docker compose exec django-admin bash -lc "python /app/app/manage.py collectstatic --noinput"
docker compose exec django-admin bash -lc "python /app/app/manage.py createsuperuser"
```

Visit:

* **Prod**: `https://admin.example.com/site-admin/`
* **Local**: `http://localhost:8000/site-admin/`

---

## Useful commands

```bash
# Logs
docker compose logs -f django-admin

# Django shell
docker compose exec django-admin bash -lc "python /app/app/manage.py shell"

# DB dump (inside container)
docker compose exec db bash -lc "mysqldump -udjango -p\$MARIADB_PASSWORD django > /tmp/backup.sql"
```

---

## .gitignore (recommended)

Add to repo root `.gitignore`:

```
# Secrets & env
.env
*.env
**/.env
*.env.*
webapps/django-admin/app/.env

# Django artefacts
**/staticfiles/
**/db.sqlite3
__pycache__/
*.pyc

# Build/logs
*.log
build/
dist/
```

---

## Security notes

* **Never** commit real `.env`. Use `.env.example` with placeholders only.
* Ensure `DJANGO_DEBUG=0` in production.
* Keep `ALLOWED_HOSTS` accurate.
* Consider enabling `django-axes` and Traefik rate‑limits.

---

## Troubleshooting

* **Module import error**: project module is `app`, so set `DJANGO_SETTINGS_MODULE=app.settings`.
* **Static files not served**: run `collectstatic` and ensure volume `static` is mounted.
* **Database connection refused**: confirm `MARIADB_HOST=db` and the service name matches in compose.

---

## License

MIT (or your choice)
