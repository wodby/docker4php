#!/usr/bin/env bash

set -e

if [[ -n "${DEBUG}" ]]; then
    set -x
fi

# Pint is a dev-only formatter the test never runs. Its releases without a known
# security advisory require PHP 8.3+, so it would block installs on PHP 8.2.
# Scripts are skipped until vendor/ exists, then run in their usual order.
composer create-project --no-install --no-scripts laravel/laravel laravel
cd laravel
composer remove --dev --no-update laravel/pint
composer install
composer run-script post-root-package-install
composer run-script post-create-project-cmd
php artisan key:generate
sed -i "s/^DB_HOST=.*/DB_HOST=${DB_HOST}/" .env
sed -i "s/^DB_DATABASE=.*/DB_DATABASE=${DB_NAME}/" .env
sed -i "s/^DB_USERNAME=.*/DB_USERNAME=${DB_USER}/" .env
sed -i "s/^DB_PASSWORD=.*/DB_PASSWORD=${DB_PASSWORD}/" .env
php artisan migrate --seed

sudo chgrp -R www-data storage bootstrap/cache
sudo chmod -R ug+rwx storage bootstrap/cache

curl -s nginx | grep -q "Laravel"