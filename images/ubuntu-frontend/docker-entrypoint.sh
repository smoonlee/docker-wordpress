#!/usr/bin/env bash
set -euo pipefail

cd /var/www/html

wp_bool() {
    case "${1:-}" in
        1|true|TRUE|yes|YES|on|ON) echo "true" ;;
        *) echo "false" ;;
    esac
}

gen_secret() {
    # 64 chars, URL-safe-ish (works fine inside PHP single-quoted strings)
    tr -dc 'A-Za-z0-9!@#$%^&*()-_=+[]{}:,.?/' < /dev/urandom | head -c 64
}

write_wp_config() {
    : "${WORDPRESS_DB_HOST:=db}"
    : "${WORDPRESS_DB_NAME:=wordpress}"
    : "${WORDPRESS_DB_USER:=wordpress}"
    : "${WORDPRESS_DB_PASSWORD:=change-me}"
    : "${WORDPRESS_TABLE_PREFIX:=wp_}"
    : "${WORDPRESS_DEBUG:=0}"

    local wp_debug
    wp_debug="$(wp_bool "$WORDPRESS_DEBUG")"

    local AUTH_KEY="${WORDPRESS_AUTH_KEY:-$(gen_secret)}"
    local SECURE_AUTH_KEY="${WORDPRESS_SECURE_AUTH_KEY:-$(gen_secret)}"
    local LOGGED_IN_KEY="${WORDPRESS_LOGGED_IN_KEY:-$(gen_secret)}"
    local NONCE_KEY="${WORDPRESS_NONCE_KEY:-$(gen_secret)}"
    local AUTH_SALT="${WORDPRESS_AUTH_SALT:-$(gen_secret)}"
    local SECURE_AUTH_SALT="${WORDPRESS_SECURE_AUTH_SALT:-$(gen_secret)}"
    local LOGGED_IN_SALT="${WORDPRESS_LOGGED_IN_SALT:-$(gen_secret)}"
    local NONCE_SALT="${WORDPRESS_NONCE_SALT:-$(gen_secret)}"

    cat > wp-config.php <<PHP
<?php

define( 'DB_NAME', '${WORDPRESS_DB_NAME}' );
define( 'DB_USER', '${WORDPRESS_DB_USER}' );
define( 'DB_PASSWORD', '${WORDPRESS_DB_PASSWORD}' );
define( 'DB_HOST', '${WORDPRESS_DB_HOST}' );
define( 'DB_CHARSET', 'utf8mb4' );
define( 'DB_COLLATE', '' );

// Unique keys and salts.
define( 'AUTH_KEY',         '${AUTH_KEY}' );
define( 'SECURE_AUTH_KEY',  '${SECURE_AUTH_KEY}' );
define( 'LOGGED_IN_KEY',    '${LOGGED_IN_KEY}' );
define( 'NONCE_KEY',        '${NONCE_KEY}' );
define( 'AUTH_SALT',        '${AUTH_SALT}' );
define( 'SECURE_AUTH_SALT', '${SECURE_AUTH_SALT}' );
define( 'LOGGED_IN_SALT',   '${LOGGED_IN_SALT}' );
define( 'NONCE_SALT',       '${NONCE_SALT}' );

\$table_prefix = '${WORDPRESS_TABLE_PREFIX}';

define( 'WP_DEBUG', ${wp_debug} );

if ( ! defined( 'ABSPATH' ) ) {
    define( 'ABSPATH', __DIR__ . '/' );
}

require_once ABSPATH . 'wp-settings.php';
PHP

    chown www-data:www-data wp-config.php
    chmod 0640 wp-config.php
}

# Create wp-config.php on first run
if [[ ! -f wp-config.php ]]; then
    echo "[entrypoint] wp-config.php not found; generating from environment variables."
    write_wp_config
fi

# Ensure runtime dirs exist
mkdir -p /run/php /run/nginx
chown -R www-data:www-data /run/php || true

exec "$@"
