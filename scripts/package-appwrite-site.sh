#!/usr/bin/env sh

set -eu

if [ ! -f src/lib/server/db/snapshot.generated.ts ]; then
	echo "Run bun run scripts/build-pglite-snapshot.ts before packaging." >&2
	exit 1
fi

mkdir -p .tmp
tar \
	--exclude='./node_modules' \
	--exclude='./.git' \
	--exclude='./.svelte-kit' \
	--exclude='./build' \
	--exclude='./.tmp' \
	--exclude='./.env' \
	--exclude='./.env.*' \
	--exclude='*.dump' \
	--exclude='registrociberve*.sql' \
	--exclude='./local-dumps' \
	-czf .tmp/appwrite-source.tar.gz .

echo "Wrote .tmp/appwrite-source.tar.gz"
