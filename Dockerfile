# chinese.lorsothy.app (HSK Lesson): Laravel on PHP-FPM + nginx (+ optional queue worker / scheduler) under supervisord.
# Deployed by Dokploy; Traefik terminates TLS. Runtime data lives on host bind mounts (see docker/README.md).
ARG PHP_VERSION=8.6

FROM php:${PHP_VERSION}-fpm-trixie AS base
RUN apt-get update \
 && apt-get install -y --no-install-recommends nginx supervisor sqlite3 unzip \
 && rm -rf /var/lib/apt/lists/* \
 && rm -f /etc/nginx/sites-enabled/default
ADD https://github.com/mlocati/docker-php-extension-installer/releases/latest/download/install-php-extensions /usr/local/bin/
RUN chmod 0755 /usr/local/bin/install-php-extensions && install-php-extensions mbstring intl bcmath gd opcache zip
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
ENV COMPOSER_ALLOW_SUPERUSER=1
WORKDIR /var/www/html

COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --prefer-dist --no-interaction --no-progress
COPY . .
RUN composer dump-autoload --optimize --classmap-authoritative --no-dev --no-interaction \
 && mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache \
 && chown -R www-data:www-data storage bootstrap/cache
COPY docker/nginx.conf /etc/nginx/conf.d/app.conf
COPY docker/php.ini /usr/local/etc/php/conf.d/zz-app.ini
COPY docker/fpm-pool.conf /usr/local/etc/php-fpm.d/zz-app.conf
COPY docker/supervisord.conf /etc/supervisor/conf.d/app.conf
COPY docker/entrypoint.sh /usr/local/bin/app-entrypoint
RUN chmod 0755 /usr/local/bin/app-entrypoint

EXPOSE 80
ENTRYPOINT ["app-entrypoint"]

# `docker build --target test .` runs the test suite on this PHP version (not used by Dokploy).
FROM base AS test
RUN composer install --no-interaction --no-progress \
 && cp -n .env.example .env && php artisan key:generate --force \
 && php artisan test

FROM base AS app
