#!/usr/bin/env bash
set -euo pipefail

# Usage: ./scripts/init_laravel.sh
# This script uses the composer container defined in docker-compose.yml to
# create a new Laravel project in ./src if it doesn't already exist.

if [ -d "src" ] && [ -f "src/artisan" ]; then
  echo "Laravel app already exists in ./src"
  exit 0
fi

echo "Creating Laravel project in ./src using composer container..."
docker compose run --rm composer create-project laravel/laravel:^10.0 /app --no-interaction

echo "Adjusting permissions..."
sudo chown -R $USER:$USER src
chmod -R 0755 src/storage src/bootstrap/cache || true

echo "Done. You can start containers with: docker compose up -d"
