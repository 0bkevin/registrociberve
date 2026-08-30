# Production incident registry audit report

## Scope and immutable baseline

- Source dump: `local-dumps/prod-full-dump.dump`
- Required and observed SHA-256: `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`
- Baseline database: `incident_audit_original` (PostgreSQL-enforced read-only default)
- Reviewed working database: `incident_audit_reviewed` (created as a separate clone of the restored baseline)
- Inventory: 360 incidents, 1,069 evidence sources, 260 victim entities, and 360 verification rows
- Audit date started: 2026-08-30 UTC

Every incident is assigned to one and only one `gpt-5.6-terra` reviewer at high reasoning. Review batches contain at most three concurrent reviewers. Reviewers perform research and return recommendations only; the root orchestrator alone applies transactional SQL to the reviewed database, validates source-reference integrity, exports the checkpoint dump, and commits and pushes durable artifacts.

## Integrity control

After every applied transaction, the dangling-source query from `docs/incident-audit-handoff.md` must return zero. The original dump hash is checked before each checkpoint commit. Changed records and changed child rows have their cached translations invalidated.

## Checkpoint history

| Batch | Incidents | Reviewed | Corrections applied | Dangling source refs | Original SHA-256 | Reviewed dump | Commit |
|---:|---|---:|---|---:|---|---|---|
| Handoff checkpoint | `FxsgaGcmW9GkdNHNtYNLa`; `n33-berenice-gomez-twitter-2011-09`; `n33-ibeyise-pacheco-twitter-2011-09` assigned but interrupted | 0 | None | 0 | Match | `local-dumps/prod-full-dump.reviewed-in-progress.dump` (`4064676bab251f70a60642d9e62d1151c85d8af32a53cc7a4218db544f0148a9`) | This checkpoint |

## Environment-stop handoff

The user stopped the audit on 2026-08-30 because this thread was running in the wrong environment (`vm-t3code-dev`). No new review batches may be launched from this checkpoint.

The first three Terra/high one-incident reviewers were assigned, but the thread interruption stopped all three before any completed report was returned. Their incident IDs remain pending in the ledger. Because no completed reviewer evidence was available, the root orchestrator applied no corrections, verification stamps, source-access timestamps, or deletion-candidate decisions. No incident was deleted.

The PostgreSQL container `registrociberve-incident-audit` contains:

- `incident_audit_original`: restoration of the immutable production dump, with `default_transaction_read_only=on`;
- `incident_audit_reviewed`: separate clone made from that restoration; no audit DML was applied before the stop;
- a clean verification database may be created during checkpoint verification and is not authoritative.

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
