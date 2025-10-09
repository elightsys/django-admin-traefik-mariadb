#!/bin/bash
# MariaDB initialization script for Django Admin
# This script runs on first container startup

# Create Django admin user and database with proper permissions
mysql -u root -p"${MARIADB_ROOT_PASSWORD}" <<EOF
-- Ensure the django_admin user has proper privileges
GRANT ALL PRIVILEGES ON \`django_admin\`.* TO '${MARIADB_USER}'@'%';
FLUSH PRIVILEGES;

-- Verify the setup
SHOW DATABASES;
SELECT User, Host FROM mysql.user WHERE User = '${MARIADB_USER}';
EOF

echo "Django Admin MariaDB initialization completed: $(date)"