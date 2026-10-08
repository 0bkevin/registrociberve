# Appwrite registry release — 2026-10-08

Authorized by the user on 2026-10-08: inspect current Appwrite, back it up, and
publish the previously reviewed registry. Appwrite Cloud project
`6a9a7e24002d7090b4bd` remains production. No PostgreSQL production instance is
introduced; the existing local audit container prepares and validates artifacts.

## Production currency and backup

All **17,557** rows of Appwrite `registrociberve/postgres_rows` were exported
with cursor pagination (the API total is capped at 5,000). Every source key,
deterministic ID and parsed payload exactly matches `incident_audit_original`:
zero additions, missing rows or content changes. Latest archive row update:
`2026-09-04T08:28:06.395+00:00`. Both live user-input tables have zero rows.
No newer production incident data needs reconciliation.

Private backup: `database-backups/backup-pre-20261008`, 16,495,492 bytes,
SHA-256 `3a09d3661ecb001ab6defe3122e5c32b75b557e31fe20c8ce42b441a470fd713`.
It contains every row of all three original tables, their columns/indexes and
permissions, both original Storage files, Site/deployment metadata and variable
metadata. Appwrite does not return existing secret variable values; those remain
configured on the Site. No credential or backup payload is committed to Git.
A restricted local copy is at `local-dumps/appwrite-backup-20261008/`.

The uploaded backup was downloaded and checked against its SHA-256; every
contained file matches the backup manifest. Manifest SHA-256:
`04a47cd3b5bcad18969911d482f55b03294f72301021a3733fa3bd8ccfb421c5`.
Original Storage files and table remain intact:

| Resource | SHA-256 |
|---|---|
| `prod-20260829` | `2af13ec1790cc8eb64b98e2a5d0f64271001b172660fc9c9a1e06d12cd9677f5` |
| `runtime-20260829` | `9f05cd745bcb2254fe4ce5b0c59e89055ceb9bf41beed3a42e45c19b00b97bba` |

The Appwrite original source dump differs in archive bytes from the retained
local original, but all imported production row payloads match the local
original restore. Neither original is overwritten.

Previous live deployment: `6a9bf054c33514d4b44d`, built from
`fe8e2618160c20029824c5504cdb26189b06f07e` on branch `prod`.
Its source download endpoint returned HTTP 404, so rollback source was
reconstructed with `git archive` from that exact recorded commit and uploaded as
private `site-source-pre-20261008`. The old runtime file is preserved separately.

## Reviewed release artifacts

New private canonical table: `registrociberve/registry_rows_20261008`, **7,272**
rows. All IDs, source tables/keys and parsed payloads were read back and compared
with the final reviewed source. Canonical payload export hash:
`16754b5c7f52496383216d1d4efd272595fa350e9023592c65a919e899804d78`.
The old table is preserved, including invalidated translations and obsolete
relationships. The new table contains only the final reviewed export. All
original 360 incident IDs remain, plus 16 individually reviewed child records.
Live submissions/corrections use their existing separate tables.

| Private Storage file | Bytes | SHA-256 |
|---|---:|---|
| `reviewed-20261008` | 1,559,535 | `826c359d6debb59e85dbe156cb572ddb37ffd0168f6974a3746e9df8c8609f7c` |
| `runtime-reviewed-20261008` | 7,474,226 | `295184ce3fceab52fb6c141c4aecb06d03e3dd24893379f29316505df828e973` |

Both files were downloaded after upload and checked byte-for-byte by SHA-256.
The reviewed source dump remains unchanged. The rebuilt runtime matches all
**29 published canonical hashes**: 16 base tables and 13 scoped views.
Final-only and clean-restore validation passes, including source integrity.

Totals: **376 records, 1,470 sources, 1,311 translations; 314 included,
32 pending, 30 excluded/context**. Public counts: **314 incidents, 1,199 sources,
596 chronology events, 231 victims, 76 actors**. No incident was deleted.

## Application validation and activation

The invalid local dependency was repaired by `bun install --frozen-lockfile`
without changing the lockfile. `bun run check` reports zero errors/warnings;
`bun run build` passes. Full local HTTP checks pass against the built embedded
runtime: all 314 paginated incidents, all 62 retained non-included detail pages,
claims pagination/status filters, search, bilingual labels/empty states,
statistics, sitemap and entity directories.

The default manifest now describes this final dataset. Remote snapshot builds
validate every base-table count, disposition totals and the inclusion view;
the historical 352/2/6 runtime can no longer pass this build's manifest.

Release variables select `runtime-reviewed-20261008` and
`registry_rows_20261008`. The new manual deployment is built with activation
disabled; it is activated only after a successful build and release checks.
Activation ID, public verification and temporary-key cleanup are appended below
when finished. The GitHub `prod` branch remains a separate deployment trigger;
merging the application PR into `main` alone does not update that branch.

## Rollback

For immediate rollback, select the prior deployment
`6a9bf054c33514d4b44d` in Appwrite while it remains available. Restore
`APPWRITE_SNAPSHOT_FILE_ID=runtime-20260829` and
`APPWRITE_ARCHIVE_TABLE_ID=postgres_rows` before rebuilding older code.
If deployment retention has removed that artifact, deploy the exact prior
commit from `site-source-pre-20261008` with its original runtime snapshot and
existing Site secret variables. Do not build the current reviewed application
against the old runtime: it deliberately rejects that dataset. This restores the
old public scope; it does not erase the reviewed table or new backups.

Keep the backup and prior resources until a reviewed successor is confirmed.
