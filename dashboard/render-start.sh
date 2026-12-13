#!/bin/sh
# Server-side dashboard code calls the API directly over the private network.
set -eu
export API_INTERNAL_URL="${API_INTERNAL_URL:-http://$API_HOSTPORT}"
export DASHBOARD_URL="${DASHBOARD_URL:-${RENDER_EXTERNAL_URL:-}}"
exec node server.js
