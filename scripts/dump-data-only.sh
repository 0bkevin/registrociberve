#!/usr/bin/env sh

set -eu

if [ -z "${SOURCE_DATABASE_URL:-}" ]; then
	echo "SOURCE_DATABASE_URL is required." >&2
	echo "Example: SOURCE_DATABASE_URL='postgres://user:password@host.docker.internal:5432/db' bun run db:dump:data" >&2
	exit 1
fi

DUMP_FILE="${DUMP_FILE:-registrociberve-data.sql}"
POSTGRES_IMAGE="${POSTGRES_IMAGE:-postgres:18-alpine}"

docker run --rm -i "$POSTGRES_IMAGE" \
	pg_dump --data-only --no-owner --no-privileges --exclude-schema=drizzle \
	"$SOURCE_DATABASE_URL" > "$DUMP_FILE"

echo "Wrote $DUMP_FILE"
