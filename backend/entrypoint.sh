#!/bin/sh
set -e

DB_HOST=${DB_HOST:-whaticketdb}
DB_PORT=${DB_PORT:-5432}

echo "Waiting for Postgres at ${DB_HOST}:${DB_PORT}..."
# espera a porta ficar disponível
while ! nc -z "$DB_HOST" "$DB_PORT"; do
  sleep 1
done

echo "Postgres is available, running migrations..."
MIGRATIONS_PATH="./dist/database/migrations"
SEEDS_PATH="./dist/database/seeds"

if [ -d "$MIGRATIONS_PATH" ] && [ "$(ls -A $MIGRATIONS_PATH)" ]; then
  echo "Found migrations in $MIGRATIONS_PATH, running..."
  if npm run db:migrate; then
    echo "Migrations completed"
  else
    echo "Migrations failed" >&2
    exit 1
  fi
else
  echo "No migrations found at $MIGRATIONS_PATH, skipping migrations."
fi

if [ -d "$SEEDS_PATH" ] && [ "$(ls -A $SEEDS_PATH)" ]; then
  echo "Found seeds in $SEEDS_PATH, running..."
  if npm run db:seed; then
    echo "Seeds completed"
  else
    echo "Seeds finished/failed (continuing)"
  fi
else
  echo "No seeds found at $SEEDS_PATH, skipping seeds."
fi

# inicia o servidor
exec node dist/server.js
