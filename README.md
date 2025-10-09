# Django Admin on Docker with Traefik & MariaDBcat > README.md <<'MD'

# Django Admin on Docker (Traefik + MariaDB)

A production-ready Django admin interface containerized with Docker, featuring Traefik reverse proxy and MariaDB database.

Production-ready Django Admin stack:

## Features- Django 4.2 LTS + Gunicorn

- MariaDB (mysqlclient)

- **Django 4.2 LTS** - Long-term support version- WhiteNoise for static files

- **MariaDB 10.11** - Reliable database backend- django-axes for brute-force protection

- **Traefik-ready** - Production reverse proxy configuration- Traefik-ready labels sample (see compose example below)

- **Security hardened** - django-axes for brute-force protection

- **WhiteNoise** - Static file serving without nginx## Quick start

- **Health checks** - Container health monitoring```bash

- **Auto superuser** - Automatic admin user creationcp webapps/django-admin/app/.env.example webapps/django-admin/app/.env

- **Development friendly** - Easy local setup# set secrets in .env

docker compose up --build -d

## Quick Startdocker compose exec django-admin bash -lc "python /app/app/manage.py createsuperuser"

open http://localhost:8000/site-admin/

1. **Clone the repository**
   ```bash
   git clone https://github.com/elightsys/django-admin-traefik-mariadb.git
   cd django-admin-traefik-mariadb
   ```

2. **Start the stack**
   ```bash
   docker compose up -d
   ```

3. **Access the admin interface**
   - URL: http://localhost:8000/site-admin/
   - Username: `admin`
   - Password: `demo123`

## Configuration

### Environment Variables

The Django app uses these environment variables (configured via `.env` file):

```bash
# Django settings
DJANGO_SECRET_KEY=CHANGE_THIS_TO_A_LONG_RANDOM_VALUE
DJANGO_DEBUG=false
DJANGO_ADMIN_URL=site-admin/

# Database connection
MARIADB_DATABASE=django_admin
MARIADB_USER=django_admin
MARIADB_PASSWORD=StrongPassChangeMe!
MARIADB_HOST=mariadb
MARIADB_PORT=3306
```

### Docker Compose Services

- **mariadb**: MariaDB 10.11 database with persistent storage
- **django-admin**: Django 4.2 LTS admin interface

### Default Superuser

The system automatically creates a default superuser on first startup:
- **Username**: admin (configurable via `DJANGO_SUPERUSER_USERNAME`)
- **Email**: admin@example.com (configurable via `DJANGO_SUPERUSER_EMAIL`)  
- **Password**: demo123 (configurable via `DJANGO_SUPERUSER_PASSWORD`)

## Production Deployment

### With Traefik

This stack is designed to work with Traefik reverse proxy. Example labels for production:

```yaml
labels:
  - "traefik.enable=true"
  - "traefik.http.routers.django-admin.rule=Host(`admin.yourdomain.com`)"
  - "traefik.http.routers.django-admin.entrypoints=websecure"
  - "traefik.http.routers.django-admin.tls.certresolver=myresolver"
  - "traefik.http.services.django-admin.loadbalancer.server.port=8000"
```

### Security Considerations

**⚠️ IMPORTANT: Change these before production deployment:**

1. **Change the superuser password** in `docker-compose.yml`
2. **Set a strong SECRET_KEY** in the `.env` file
3. **Update ALLOWED_HOSTS** in `settings.py` for your domain
4. **Change database passwords** in both `.env` and `docker-compose.yml`
5. **Enable HTTPS** with proper SSL certificates
6. **Review security settings** in `settings.py`

### Recommended Security Updates

```bash
# 1. Update superuser credentials
DJANGO_SUPERUSER_USERNAME=your-admin-user
DJANGO_SUPERUSER_PASSWORD=your-strong-password

# 2. Generate a new SECRET_KEY
python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"

# 3. Update database password
MARIADB_PASSWORD=your-secure-database-password
```

## Development

### Project Structure

```
django-admin-traefik-mariadb/
├── docker-compose.yml          # Main orchestration file
├── mariadb/                    # MariaDB configuration
│   ├── conf.d/custom.cnf      # Database config
│   └── init/01-init.sh        # Database initialization
└── webapps/django-admin/       # Django application
    ├── Dockerfile             # Django container
    ├── app/                   # Django project files
    ├── entrypoint.sh          # Container startup script
    └── requirements.txt       # Python dependencies
```

### Customization

1. **Add Django apps** - Place your apps in `webapps/django-admin/app/`
2. **Modify settings** - Edit `webapps/django-admin/app/app/settings.py`
3. **Add dependencies** - Update `webapps/django-admin/requirements.txt`
4. **Database init** - Modify `mariadb/init/01-init.sh` for custom setup

### Building

```bash
# Rebuild containers
docker compose build --no-cache

# Reset everything (⚠️ destroys data)
docker compose down -v && docker compose up -d
```

## Included Packages

- **Django 4.2** - Web framework
- **django-axes** - Brute-force protection
- **WhiteNoise** - Static file serving
- **PyMySQL** - MariaDB/MySQL connector
- **Gunicorn** - WSGI HTTP server

## Health Checks

Both services include health checks:
- **MariaDB**: Database connection verification
- **Django**: HTTP endpoint availability

## Volume Management

- **mariadb_data**: Persistent database storage
- **django app**: Bind-mounted for development

## License

This project is open source. Feel free to use and modify for your needs.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## Support

For issues or questions, please open a GitHub issue.

---

**Created by**: elightsys  
**Repository**: https://github.com/elightsys/django-admin-traefik-mariadb