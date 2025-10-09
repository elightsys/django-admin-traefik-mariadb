FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=on

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential curl pkg-config \
    libpq-dev default-libmysqlclient-dev libmariadb-dev libmariadb-dev-compat \
    default-mysql-client netcat-openbsd \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
RUN python -m pip install --upgrade pip setuptools wheel

COPY requirements.txt /app/
RUN pip install --no-cache-dir -r requirements.txt

COPY gunicorn.conf.py entrypoint.sh create_superuser.py /app/
RUN chmod +x /app/entrypoint.sh

VOLUME ["/app/app"]
EXPOSE 8000
ENTRYPOINT ["/app/entrypoint.sh"]
