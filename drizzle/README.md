# Drizzle Migrations

This repository currently uses manual SQL migrations after the generated `0000`
baseline. The `drizzle/meta` directory intentionally keeps the original baseline
snapshot plus the journal entries for each manual migration.

When adding a manual migration:

- Add the SQL file under `drizzle/`.
- Add the matching entry to `drizzle/meta/_journal.json`.
- Validate it against both a fresh database and the current migrated database.
- Treat committed migration files and journal timestamps as append-only; fix
  already-published schema changes with a new forward migration.

Do not rely on `drizzle-kit generate` for follow-up diffs until the migration
metadata strategy is normalized with current snapshots.
