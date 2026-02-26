# Ubuntu 24.04 WordPress (Nginx + PHP-FPM)

This repo builds a **WordPress** container image based on **Ubuntu 24.04**, running **Nginx** and **PHP-FPM**.

## Quick start (local)

1. Create `.env` from the template and edit it (at least the DB passwords):

  - Copy `.env.example` to `.env`

1. Start WordPress + MariaDB:

- From the repo root:

  - `docker compose -f infra/docker-compose.yml up --build -d`

1. Open:

- WordPress: <http://localhost:8080>
- phpMyAdmin: <http://localhost:8081>

To stop:

- `docker compose -f infra/docker-compose.yml down`

WordPress will generate `wp-config.php` on first boot from the environment variables.

## Files

- `images/ubuntu-frontend/Dockerfile`: Ubuntu 24.04 WordPress image
- `images/ubuntu-frontend/nginx-default.conf`: Nginx vhost for WordPress
- `images/ubuntu-frontend/docker-entrypoint.sh`: generates `wp-config.php` if missing
- `infra/docker-compose.yml`: local stack (WordPress + MariaDB + phpMyAdmin)

## Notes

- This repo keeps a custom `wp-content/` at the repo root and **bind-mounts** it into the container at `/var/www/html/wp-content`.
  - Put custom themes in `wp-content/themes/`
  - Put custom plugins in `wp-content/plugins/`
  - `wp-content/uploads/` is intentionally ignored by git (generated content)
- For production, consider using secrets (instead of `.env`) and adding HTTPS + a reverse proxy.
