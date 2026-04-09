#!/bin/bash
set -euo pipefail

WEB_ROOT="/var/www/html"
DB_DATA_DIR="/var/lib/mysql"
DB_READY_FILE="${DB_DATA_DIR}/.agenda_initialized"

mkdir -p "$WEB_ROOT" "$DB_DATA_DIR"
chown -R mysql:mysql "$DB_DATA_DIR"

service mysql start

for _ in $(seq 1 60); do
    if mysqladmin ping -uroot --silent >/dev/null 2>&1; then
        break
    fi
    sleep 2
done

if ! mysqladmin ping -uroot --silent >/dev/null 2>&1; then
    echo "MySQL nao iniciou corretamente." >&2
    exit 1
fi

mysql -uroot <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '';
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
SQL

if [ ! -f "$DB_READY_FILE" ]; then
    mysql -uroot < "${WEB_ROOT}/banco_contatos.sql"
    touch "$DB_READY_FILE"
fi

exec apachectl -D FOREGROUND
