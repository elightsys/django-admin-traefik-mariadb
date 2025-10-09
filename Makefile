# Makefile for Django Admin on Docker (Traefik + MariaDB)
# Repo root: /mnt/raid/docker/repos/django-admin-traefik-mariadb

# --- Config ---
COMPOSE ?= docker compose
SERVICE ?= django-admin
DB_SERVICE ?= db
DB_USER ?= django
DB_NAME ?= django
BACKUP_DIR ?= backups
TIMESTAMP := $(shell date +%Y%m%d-%H%M%S)
ENV_FILE := ./webapps/django-admin/app/.env

# Helper to run manage.py inside the app container
MANAGE = $(COMPOSE) exec $(SERVICE) bash -lc 'python /app/app/manage.py $(1)'

# Default target
.DEFAULT_GOAL := help

.PHONY: help up build start stop restart down ps logs sh shell exec \
	env migrate makemigrations collectstatic createsuperuser showmigrations check \

db-backup db-restore db-sh db-wait

## help: Show this help (default)
help:
	@echo "Available targets:" && \
	egrep -h '^[a-zA-Z_-]+:.*?##' $(MAKEFILE_LIST) | \
	awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

## up: Build and start in detached mode
up: build
	$(COMPOSE) up -d

## build: Build images
build:
	$(COMPOSE) build

## start: Start existing containers
start:
	$(COMPOSE) start

## stop: Stop containers (keep data)
stop:
	$(COMPOSE) stop

## restart: Restart app container
restart:
	$(COMPOSE) restart $(SERVICE)

## down: Stop and remove containers (keep volumes)
down:
	$(COMPOSE) down

## ps: Show container status
ps:
	$(COMPOSE) ps

## logs: Tail app logs
logs:
	$(COMPOSE) logs -f $(SERVICE)

## sh: Interactive shell in app container
sh:
	$(COMPOSE) exec $(SERVICE) bash -l

## shell: Django shell
shell:
	@$(call MANAGE,shell)

## env: Create .env from example if missing
env:
	@if [ ! -f "$(ENV_FILE)" ]; then \
	  cp ./webapps/django-admin/app/.env.example $(ENV_FILE); \
	  echo "Created $(ENV_FILE) from .env.example"; \
	else \
	  echo "$(ENV_FILE) already exists"; \
	fi

## migrate: Apply database migrations
migrate:
	@$(call MANAGE,migrate)

## makemigrations: Create new migrations from changes
makemigrations:
	@$(call MANAGE,makemigrations)

## collectstatic: Collect static files (uses WhiteNoise)
collectstatic:
	@$(call MANAGE,collectstatic --noinput)

## createsuperuser: Create a Django superuser (interactive)
createsuperuser:
	@$(call MANAGE,createsuperuser)

## showmigrations: List migrations
showmigrations:
	@$(call MANAGE,showmigrations)

## check: Django system checks
check:
	@$(call MANAGE,check --deploy)

## exec CMD='python -V': Run an arbitrary command in app container (bash -lc)
exec:
	@if [ -z "$(CMD)" ]; then \
	  echo "Usage: make exec CMD='your command'"; exit 2; \
	fi
	$(COMPOSE) exec $(SERVICE) bash -lc "$(CMD)"

## db-backup: Dump MariaDB to ./backups/<db>-<timestamp>.sql
##            Requires MARIADB_PASSWORD present inside the db container.
db-backup:
	@mkdir -p $(BACKUP_DIR)
	$(COMPOSE) exec $(DB_SERVICE) bash -lc "mysqldump -u$(DB_USER) -p\$$MARIADB_PASSWORD $(DB_NAME) > /tmp/$(DB_NAME)-$(TIMESTAMP).sql"
	$(COMPOSE) cp $(DB_SERVICE):/tmp/$(DB_NAME)-$(TIMESTAMP).sql $(BACKUP_DIR)/
	$(COMPOSE) exec $(DB_SERVICE) bash -lc "rm -f /tmp/$(DB_NAME)-$(TIMESTAMP).sql"
	@echo "Backup saved to $(BACKUP_DIR)/$(DB_NAME)-$(TIMESTAMP).sql"

## db-restore FILE=backups/xxx.sql: Restore a SQL dump into $(DB_NAME)
db-restore:
	@if [ -z "$(FILE)" ]; then \
	  echo "Usage: make db-restore FILE=backups/<dump>.sql"; exit 2; \
	fi
	@test -f "$(FILE)" || (echo "File not found: $(FILE)" && exit 2)
	@echo "Restoring $(FILE) into $(DB_NAME)..."
	@cat "$(FILE)" | $(COMPOSE) exec -T $(DB_SERVICE) bash -lc "mysql -u$(DB_USER) -p\$$MARIADB_PASSWORD $(DB_NAME)"
	@echo "Restore completed."

## db-sh: Shell into the DB container
db-sh:
	$(COMPOSE) exec $(DB_SERVICE) bash -l

## db-wait: Wait for DB TCP port before migrations (useful in CI)
db-wait:
	@echo "Waiting for MariaDB at $(DB_SERVICE):3306 ..."; \
	until $(COMPOSE) exec -T $(DB_SERVICE) bash -lc 'bash -c ">/dev/tcp/127.0.0.1/3306"' 2>/dev/null; do \
	  sleep 1; printf "."; \
	done; echo " OK";
