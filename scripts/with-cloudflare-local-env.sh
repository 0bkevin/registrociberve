#!/usr/bin/env sh

set -a
if [ -f .env ]; then
	. ./.env
fi
set +a

if [ -n "${DATABASE_URL:-}" ] && [ -z "${CLOUDFLARE_HYPERDRIVE_LOCAL_CONNECTION_STRING_HYPERDRIVE:-}" ]; then
	export CLOUDFLARE_HYPERDRIVE_LOCAL_CONNECTION_STRING_HYPERDRIVE="$DATABASE_URL"
fi

exec "$@"
