#!/bin/sh
# Start script for the Mem0 API on Render.
set -eu

# Upstream builds its OpenAI client at import time and crashes without a key.
if [ -z "${OPENAI_API_KEY:-}" ]; then
  echo "OPENAI_API_KEY is required: the default LLM and embedder are OpenAI models." >&2
  echo "Set it in this service's Environment tab and redeploy." >&2
  exit 1
fi

# Users, API keys, and request logs share the memories database.
export APP_DB_NAME="${APP_DB_NAME:-$POSTGRES_DB}"

# Memory change history is SQLite on the service's disk.
mkdir -p "$(dirname "${HISTORY_DB_PATH:-/app/history/history.db}")"

alembic upgrade head
exec uvicorn main:app --host 0.0.0.0 --port "${PORT:-10000}" \
  --proxy-headers --forwarded-allow-ips '*'
