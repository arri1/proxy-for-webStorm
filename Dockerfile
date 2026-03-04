FROM debian:12-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends squid apache2-utils ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Папки, которые использует squid
RUN mkdir -p /var/log/squid /var/spool/squid && \
    chown -R proxy:proxy /var/log/squid /var/spool/squid

# Конфиг
COPY squid.conf /etc/squid/squid.conf

# Скрипт запуска, который создаёт пользователя из переменных окружения
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV PROXY_USER=proxyuser \
    PROXY_PASSWORD=proxypass

EXPOSE 3128

ENTRYPOINT ["/entrypoint.sh"]

