# Production incident registry audit report

## Scope and immutable baseline

- Source dump: `local-dumps/prod-full-dump.dump`
- Required and observed SHA-256: `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`
- Baseline database: `incident_audit_original` (PostgreSQL-enforced read-only default)
- Reviewed working database: `incident_audit_reviewed` (created as a separate clone of the restored baseline)
- Inventory: 360 incidents, 1,069 evidence sources, 260 victim entities, and 360 verification rows
- Audit date started: 2026-08-30 UTC

The root orchestrator runs as `gpt-5.6-sol` with xhigh reasoning on the Fast service tier. Every incident is assigned to one and only one `gpt-5.6-luna` owner with xhigh reasoning on the Fast service tier. Up to 50 subagents may run concurrently subject only to the runtime's enforced hard limit, with slots continuously replenished. This runtime currently exposes four total slots and therefore enforces three concurrent delegated workers while the root remains active. Additional Luna/xhigh/Fast workers may each investigate one difficult evidence source while the unique incident owner synthesizes the incident. Every attached source receives a separate documented result covering URL, accessibility, actual claim support, publisher/account identity, date, source quality, archive/corroboration, and verdict. Reviewers perform research and return recommendations only; the root orchestrator alone reconciles source and owner proposals, applies transactional SQL to the reviewed database, validates source-reference integrity, exports and clean-restores the checkpoint dump, and commits and pushes durable artifacts.

## Currency verification against `origin/main`

Currency was re-established on 2026-08-30 UTC on `t3code-agents` before any new incident assignment:

- Both required refs were fetched. `origin/main` is `c01020ef04cbe8613926ace441cd4cd4ca78df0f`; `origin/t3code/review-incident-registries` and the checked-out checkpoint were `a3f627cadddf42f9eecebae741dd8a4c7a457a4e`.
- The merge base is exactly `c01020ef04cbe8613926ace441cd4cd4ca78df0f`, the current `origin/main` tip. Therefore main has no commits after the audit branch diverged.
- `origin/main:local-dumps/prod-full-dump.dump`, the audit branch's immutable original, and the checked-out original are byte-identical at SHA-256 `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`.
- The reviewed checkpoint matches its required SHA-256 `4064676bab251f70a60642d9e62d1151c85d8af32a53cc7a4218db544f0148a9`.
- The source archive is PostgreSQL custom format 1.16-0 with gzip compression, created 2026-08-10 19:57:21 UTC from database `registrociberve` by PostgreSQL 18.4. The reviewed archive is the same format and compression, created 2026-08-30 22:00:02 UTC from `incident_audit_reviewed` by PostgreSQL 18.6.
- Clean PostgreSQL 18.6 restores of the original and reviewed checkpoint each contain 360 incidents, 1,069 evidence sources, 260 victims, and 360 verification rows. All 16 public tables have matching row counts and canonical, order-independent row-content hashes.
- Both restores have schema fingerprint `f5601139d399296282675bd176445f51` across 587 normalized column, constraint, index, enum, and extension definitions. The `drizzle.__drizzle_migrations` table has 11 applied rows.
- Incident timestamps match in both restores: latest `created_at` 2026-07-06 20:10:10.691456 UTC and latest `updated_at` 2026-07-08 19:19:31.216318 UTC. Evidence timestamps also match: latest publication date 2026-07-04, latest access 2026-07-06 23:34:37.130619 UTC, and latest `updated_at` 2026-07-08 19:29:29.337004 UTC. The primary incident timeline spans 2011-07-29 through 2026-07-03, with two undated records.
- There are no diffs between main and the audit branch in `drizzle/`, `docker/postgres/init/`, `drizzle.config.ts`, `src/lib/server/db/`, `package.json`, or `bun.lock`; the audit branch adds only the three audit documents and reviewed checkpoint dump.
- The dangling classification/vector/attacker evidence-reference query returns zero.

Conclusion: `origin/main` has no newer authoritative production dump, migration, schema, or database-data change to incorporate. The audit resumes directly from the reviewed in-progress dump; rebuilding the 360-row ledger would discard audit-trail context without changing its inventory.

## Integrity control

After every applied transaction, the dangling-source query from `docs/incident-audit-handoff.md` must return zero. The original dump hash is checked before each checkpoint commit. Changed records and changed child rows have their cached translations invalidated.

## Checkpoint history

| Batch | Incidents | Reviewed | Corrections applied | Dangling source refs | Original SHA-256 | Reviewed dump | Commit |
|---:|---|---:|---|---:|---|---|---|
| Handoff checkpoint | `FxsgaGcmW9GkdNHNtYNLa`; `n33-berenice-gomez-twitter-2011-09`; `n33-ibeyise-pacheco-twitter-2011-09` assigned but interrupted | 0 | None | 0 | Match | `local-dumps/prod-full-dump.reviewed-in-progress.dump` (`4064676bab251f70a60642d9e62d1151c85d8af32a53cc7a4218db544f0148a9`) | This checkpoint |
| Currency verification | All 360 remain pending; no incident assigned during verification | 0 | None | 0 | Match | Existing checkpoint hash matches; clean-restored | Pre-batch currency checkpoint |

## Resumed environment state

The earlier thread was stopped on 2026-08-30 because it was running in the wrong environment (`vm-t3code-dev`). The audit is now resumed on the required `t3code-agents` machine from the durable checkpoint.

The first three historical Terra/high one-incident reviewers were interrupted before any completed report was returned. Their incident IDs remain pending in the ledger and will be reassigned to Luna/xhigh/Fast workers. Because no completed reviewer evidence was available, the prior root orchestrator applied no corrections, verification stamps, source-access timestamps, or deletion-candidate decisions. No incident was deleted.

The PostgreSQL container `registrociberve-incident-audit` on `t3code-agents` contains:

- `incident_audit_original`: restoration of the immutable production dump, with `default_transaction_read_only=on`;
- `incident_audit_reviewed`: separate clone made from that restoration; no audit DML was applied before the stop;
- PostgreSQL 18.6, which clean-restored both archives and is the current local audit runtime.

The portable authority for continuing elsewhere is the committed `local-dumps/prod-full-dump.reviewed-in-progress.dump`, together with this report and `docs/incident-audit-ledger.md`. The next environment must restore that reviewed dump, leave `local-dumps/prod-full-dump.dump` untouched, and continue from ledger row 1 because the interrupted assignments are not complete.

## Checkpoint archive and restore verification

- Reviewed archive: `local-dumps/prod-full-dump.reviewed-in-progress.dump`
- Reviewed archive SHA-256: `4064676bab251f70a60642d9e62d1151c85d8af32a53cc7a4218db544f0148a9`
- Immutable original SHA-256 rechecked: `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`
- Format: PostgreSQL custom archive, dump format 1.16-0, gzip compression
- Producer and tested server: PostgreSQL 18.6
- Clean verification database: `incident_audit_checkpoint_verify`
- Clean-restore counts: 360 incidents, 1,069 evidence sources, 260 victims, 360 verification rows
- Dangling classification/vector/attacker evidence references after clean restore: 0
- Logical comparison: canonical, order-independent row-content hashes and row counts matched across all 16 public tables for `incident_audit_original`, `incident_audit_reviewed`, and `incident_audit_checkpoint_verify`.

Restore on another machine with PostgreSQL 18:

```sh
docker run --name registrociberve-incident-audit-next \
  -e POSTGRES_PASSWORD=choose_a_local_password \
  -d postgres:18-alpine
docker cp local-dumps/prod-full-dump.reviewed-in-progress.dump \
  registrociberve-incident-audit-next:/tmp/prod-full-dump.reviewed-in-progress.dump
docker exec registrociberve-incident-audit-next \
  createdb -U postgres incident_audit_reviewed
docker exec registrociberve-incident-audit-next \
  pg_restore -U postgres -d incident_audit_reviewed \
  --no-owner --no-privileges --exit-on-error \
  /tmp/prod-full-dump.reviewed-in-progress.dump
```

After restoration, run the dangling-source SQL in `docs/incident-audit-handoff.md` and require zero before continuing.

## Deletion candidates requiring explicit user approval

No reviewed candidates have been accepted into this report yet. Entries in the handoff remain unconfirmed leads until their own individual reviews are completed.

No incident is deleted during the audit unless the user explicitly approves that exact deletion.
