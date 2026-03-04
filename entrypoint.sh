#!/bin/sh
set -e

PROXY_USER="${PROXY_USER:-proxyuser}"
PROXY_PASSWORD="${PROXY_PASSWORD:-proxypass}"

PASSWORD_FILE="/etc/squid/passwords"

if [ ! -f "$PASSWORD_FILE" ]; then
  touch "$PASSWORD_FILE"
  chmod 640 "$PASSWORD_FILE"
fi

# Пересоздаём пользователя при каждом старте контейнера
htpasswd -b -c "$PASSWORD_FILE" "$PROXY_USER" "$PROXY_PASSWORD"
chown proxy:proxy "$PASSWORD_FILE"

# Инициализация директорий кэша, если нужно
if [ ! -d "/var/spool/squid/00" ]; then
  echo "Initializing squid cache directories..."
  chown -R proxy:proxy /var/spool/squid
  su -s /bin/sh proxy -c "squid -z"
fi

echo "Starting squid..."
exec su -s /bin/sh proxy -c "squid -N -d 1"

