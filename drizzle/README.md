# Drizzle Migrations

This repository currently uses manual SQL migrations after the generated `0000`
baseline. The `drizzle/meta` directory intentionally keeps the original baseline
snapshot plus the journal entries for each manual migration.

When adding a manual migration:

- Add the SQL file under `drizzle/`.
- Add the matching entry to `drizzle/meta/_journal.json`.
- Add schema-object checks to `scripts/repair-drizzle-history.ts` so
  `bun run db:repair-history` cannot mark the migration as applied unless the
  expected database objects already exist.

Do not rely on `drizzle-kit generate` for follow-up diffs until the migration
metadata strategy is normalized with current snapshots.
