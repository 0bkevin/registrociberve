#!/usr/bin/env sh

set -eu

if [ ! -f src/lib/server/db/snapshot.generated.ts ]; then
	echo "Run bun run scripts/build-pglite-snapshot.ts before packaging." >&2
	exit 1
fi

mkdir -p .tmp
# Retained local audit artifacts (or a merged archive PR) are not build inputs.
# Keep docs/incident-registry-counts.json for snapshot validation.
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
	--exclude='./docs/incident-audit-*' \
	--exclude='./docs/incident-discovery-*' \
	--exclude='./docs/incident-classification-*' \
	--exclude='./scripts/data-audits' \
	--exclude='./.antigravitycli' \
	--exclude='./.firecrawl' \
	--exclude='./.agents' \
	--exclude='./.impeccable' \
	-czf .tmp/appwrite-source.tar.gz .

echo "Wrote .tmp/appwrite-source.tar.gz"
