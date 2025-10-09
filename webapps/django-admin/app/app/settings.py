"""
Django settings for app project (Traefik + Docker + MariaDB).
Hardening: WhiteNoise, HSTS, secure cookies, Axes brute-force védelem,
rejtett admin URL .env-ből.
"""

from pathlib import Path
import os

BASE_DIR = Path(__file__).resolve().parent.parent

# --- Core flags from env ---
SECRET_KEY = os.getenv("DJANGO_SECRET_KEY", "CHANGE_THIS_IN_PROD")
DEBUG = os.getenv("DJANGO_DEBUG", "false").lower() == "true"

# A Traefik mögötti hostnév(ek). Adj hozzá másik domaint, ha kell.
ALLOWED_HOSTS = ["django.vlasits.dev", "localhost", "127.0.0.1"]

# CSRF a HTTPS originre – ha több domain lesz, bővítsd a listát.
CSRF_TRUSTED_ORIGINS = ["https://django.vlasits.dev"]

# --- Apps ---
INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",

    # Security / auth extras
    "axes",       # brute-force védelem /admin loginon
    "django_otp", # 2FA alap (később bővíthető)
]

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "whitenoise.middleware.WhiteNoiseMiddleware",  # statikus fájlok Nginx nélkül
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "axes.middleware.AxesMiddleware",              # Axes middleware
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "app.urls"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.debug",
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

WSGI_APPLICATION = "app.wsgi.application"

# --- Database (MariaDB) ---
DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.mysql",
        "NAME": os.getenv("MARIADB_DATABASE", "django_admin"),
        "USER": os.getenv("MARIADB_USER", "django_admin"),
        "PASSWORD": os.getenv("MARIADB_PASSWORD", ""),
        "HOST": os.getenv("MARIADB_HOST", "mariadb"),
        "PORT": os.getenv("MARIADB_PORT", "3306"),
        "OPTIONS": {
            "charset": "utf8mb4",
        },
    }
}

# --- Password validation ---
AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator"},
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
]

# --- I18N / TZ ---
LANGUAGE_CODE = "en-us"
TIME_ZONE = "UTC"
USE_I18N = True
USE_TZ = True

# --- Static files via WhiteNoise ---
STATIC_URL = "/static/"
STATIC_ROOT = BASE_DIR / "staticfiles"
STATICFILES_STORAGE = "whitenoise.storage.CompressedManifestStaticFilesStorage"

# --- Default PK type ---
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

# --- Security behind reverse proxy (Traefik) ---
# A kérések HTTPS-nek látszódjanak a Django felé az X-Forwarded-Proto alapján:
SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")

# Prod-ban legyen kényszerített HTTPS, secure sütik, HSTS (DEBUG-ben ne).
SECURE_SSL_REDIRECT = not DEBUG
SESSION_COOKIE_SECURE = not DEBUG
CSRF_COOKIE_SECURE = not DEBUG
SECURE_HSTS_SECONDS = 31536000 if not DEBUG else 0
SECURE_HSTS_INCLUDE_SUBDOMAINS = not DEBUG
SECURE_HSTS_PRELOAD = not DEBUG
X_FRAME_OPTIONS = "DENY"
SECURE_REFERRER_POLICY = "strict-origin-when-cross-origin"

# --- Admin URL rejtése .env-ből (trailing slash KELL) ---
ADMIN_URL = os.getenv("DJANGO_ADMIN_URL", "site-admin/")

# --- Axes (brute-force védelem) ---
AUTHENTICATION_BACKENDS = [
    "axes.backends.AxesBackend",                  # Axes előre
    "django.contrib.auth.backends.ModelBackend",
]
AXES_FAILURE_LIMIT = int(os.getenv("AXES_FAILURE_LIMIT", "5"))
AXES_COOLOFF_TIME = int(os.getenv("AXES_COOLOFF_TIME_HOURS", "1"))  # órákban
AXES_ONLY_ADMIN_SITE = True  # csak az admin loginra fókuszáljon

# --- Logging (egyszerű konzol kimenet Dockerhez) ---
LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "handlers": {
        "console": {"class": "logging.StreamHandler"},
    },
    "root": {"handlers": ["console"], "level": "INFO"},
}
