FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive

# WordPress runs on Nginx + PHP-FPM (Ubuntu packages: PHP 8.3 on 24.04)
RUN apt update \
    && apt install -y --no-install-recommends \
        ca-certificates \
        curl \
        gzip \
        tar \
        unzip \
        nginx \
        supervisor \
        php8.3-cli \
        php8.3-fpm \
        php8.3-curl \
        php8.3-gd \
        php8.3-intl \
        php8.3-mbstring \
        php8.3-mysql \
        php8.3-opcache \
        php8.3-xml \
        php8.3-zip \
        imagemagick \
        php-imagick \
    && rm -rf /var/lib/apt/lists/*

# Configure PHP-FPM to listen on localhost:9000 so Nginx can talk to it.
RUN sed -i 's|^listen = .*|listen = 127.0.0.1:9000|' /etc/php/8.3/fpm/pool.d/www.conf \
    && sed -i 's|^;clear_env = no|clear_env = no|' /etc/php/8.3/fpm/pool.d/www.conf \
    && mkdir -p /run/php

COPY images/ubuntu-frontend/nginx-default.conf /etc/nginx/sites-available/default
COPY images/ubuntu-frontend/supervisord.conf /etc/supervisor/supervisord.conf
COPY images/ubuntu-frontend/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod +x /usr/local/bin/docker-entrypoint.sh \
    && rm -f /var/www/html/index.nginx-debian.html

WORKDIR /var/www/html

ARG WORDPRESS_DOWNLOAD_URL=https://wordpress.org/latest.tar.gz
RUN curl -fsSL "$WORDPRESS_DOWNLOAD_URL" -o /tmp/wordpress.tar.gz \
    && tar -xzf /tmp/wordpress.tar.gz -C /tmp \
    && rm -rf /var/www/html/* \
    && cp -a /tmp/wordpress/. /var/www/html/ \
    && rm -rf /tmp/wordpress /tmp/wordpress.tar.gz \
    && chown -R www-data:www-data /var/www/html

# Persist only uploads/plugins/themes by default.
VOLUME ["/var/www/html/wp-content"]

EXPOSE 80

# Defaults are overwritten by compose / env_file.
ENV WORDPRESS_DB_HOST=db \
    WORDPRESS_DB_NAME=wordpress \
    WORDPRESS_DB_USER=wordpress \
    WORDPRESS_DB_PASSWORD=change-me \
    WORDPRESS_TABLE_PREFIX=wp_ \
    WORDPRESS_DEBUG=0

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD curl -fsS http://localhost/wp-login.php || exit 1

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["/usr/bin/supervisord", "-n", "-c", "/etc/supervisor/supervisord.conf"]
