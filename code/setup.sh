#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/api-src"
TARGET_DIR="$SCRIPT_DIR/laravel"

cd "$SCRIPT_DIR"

if ! command -v docker >/dev/null 2>&1; then
    echo "Docker is not installed" >&2
    exit 1
fi

if [[ ! -f .env ]]; then
    cp env.example .env
fi

if ! docker compose version >/dev/null 2>&1; then
    echo "Docker Compose is not available" >&2
    exit 1
fi

set -a
source .env
set +a

php_run() { docker compose run --rm --no-deps -T -e COMPOSER_ALLOW_SUPERUSER=1 php "$@"; }

#Step 1: Build images
echo "Building Docker images"
docker compose build

#Step 2: Create Laravel project
if [[ ! -f "$TARGET_DIR/artisan" ]]; then
    echo "Creating Laravel project"
    docker compose run --rm --no-deps -T -e COMPOSER_ALLOW_SUPERUSER=1 \
        -v "$SCRIPT_DIR:/work" -w /work php \
        composer create-project laravel/laravel laravel "^13.0" --no-scripts
fi

#Step 3: Configure Laravel environment
echo "Configuring Laravel environment"
if [[ ! -f "$TARGET_DIR/.env" ]]; then
    php_run cp .env.example .env
fi

php_run sed -i \
    -e 's/^APP_URL=.*/APP_URL=http:\/\/localhost:8000/' \
    -e 's/^DB_CONNECTION=.*/DB_CONNECTION=mysql/' \
    -e 's/^[# ]*DB_HOST=.*/DB_HOST=mysql/' \
    -e 's/^[# ]*DB_PORT=.*/DB_PORT=3306/' \
    -e "s/^[# ]*DB_DATABASE=.*/DB_DATABASE=$MYSQL_DATABASE/" \
    -e "s/^[# ]*DB_USERNAME=.*/DB_USERNAME=$MYSQL_USER/" \
    -e "s/^[# ]*DB_PASSWORD=.*/DB_PASSWORD=$MYSQL_PASSWORD/" \
    -e 's/^SESSION_DRIVER=.*/SESSION_DRIVER=file/' \
    -e 's/^CACHE_STORE=.*/CACHE_STORE=file/' \
    -e 's/^QUEUE_CONNECTION=.*/QUEUE_CONNECTION=sync/' \
    .env

#Step 4: Install dependencies and generate app key
echo "Installing dependencies"
php_run composer install --no-interaction --no-scripts
php_run php artisan package:discover

if ! grep -q '^APP_KEY=base64:' "$TARGET_DIR/.env"; then
    php_run php artisan key:generate --force
fi

#Step 5: Install Sanctum
if [[ ! -f "$TARGET_DIR/routes/api.php" ]]; then
    echo "Installing Sanctum"
    php_run php artisan install:api --no-interaction --without-migration-prompt
fi

#Step 6: Copy application files
echo "Copying API files"
docker compose run --rm --no-deps -T -v "$SOURCE_DIR:/source:ro" php sh -c '
    mkdir -p app/Http/Controllers/Api
    for f in \
        app/Http/Controllers/Api/AuthController.php \
        app/Http/Controllers/Api/VenueController.php \
        app/Http/Controllers/Api/EventController.php \
        app/Models/Venue.php \
        app/Models/Event.php \
        app/Models/User.php \
        database/migrations/2026_12_06_224724_create_venues_table.php \
        database/migrations/2026_12_06_225411_create_events_table.php \
        database/seeders/VenueSeeder.php \
        database/seeders/EventSeeder.php \
        database/seeders/UserSeeder.php \
        routes/api.php \
        public/test_client.html
    do
        cp "/source/$f" "$f"
    done'

php_run chown -R www-data:www-data storage bootstrap/cache

#Step 7: Start containers
echo "Starting Docker containers"
docker compose up -d --wait
docker compose exec -T php php artisan config:clear

#Step 8: Run migrations
echo "Running migrations"
docker compose exec -T php php artisan migrate --force

#Step 9: Seed and verify
echo "Seeding database"
docker compose exec -T php php artisan db:seed --class=VenueSeeder --force
docker compose exec -T php php artisan db:seed --class=EventSeeder --force
docker compose exec -T php php artisan db:seed --class=UserSeeder --force
docker compose exec -T php php artisan route:list --path=api

#Step 10: Print instructions
echo "Setup complete"
echo "API: http://localhost:8000/api"
echo "Test venues: http://localhost:8000/api/venues"
echo "Test events: http://localhost:8000/api/events"
echo "cURL tests: bash test_curl.sh"
echo "HTML test client: http://localhost:8000/test_client.html"
echo "Stop containers: docker compose down"
