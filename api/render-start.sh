#!/bin/sh
# Start script for the Mem0 API on Render.
set -eu

# Users, API keys, and request logs share the memories database.
export APP_DB_NAME="${APP_DB_NAME:-$POSTGRES_DB}"

# Memory change history is SQLite on the service's disk.
mkdir -p "$(dirname "${HISTORY_DB_PATH:-/app/history/history.db}")"

alembic upgrade head
exec uvicorn main:app --host 0.0.0.0 --port "${PORT:-10000}" \
  --proxy-headers --forwarded-allow-ips '*'
