# Registry inclusion

Implemented 2026-09-07–08 on `t3code/review-incident-registries`. Production has
not been changed. This is an editorial disposition of existing audited records,
not another incident/source research pass. All 360 individual audits remain complete.

## Current admission rule — user clarification, 2026-09-08

The registry covers malicious third-party activity against systems, services,
accounts or data: unauthorized access or attempts, account/credential theft,
malware/ransomware, data theft and deliberate technical disruption such as DDoS.
A specific, sourced allegation may be recorded with explicit uncertainty; the
attacker need not be identified, and an attempted attack need not succeed.
Neither a generic outage nor the word “attack” alone establishes this scope.

Platform-policy enforcement, copyright complaints, moderation, account
suspensions and content takedowns are **outside scope on their own**, even when
someone alleges malicious reporting or censorship. They do not become cyber
incidents merely because a third party submitted the complaints. A separately
documented unauthorized access/attack must be reviewed on its own merits.

Use the existing decision fields; no new enum or schema migration is needed:

| Scope and evidence | `registry_status` | `registry_reason_code` |
|---|---|---|
| In-scope third-party attack/activity with sufficient reviewed support | `included` | Specific documented admission reason |
| Specific alleged in-scope attack, but insufficient supporting evidence | `pending_verification` | `insufficient_evidence` |
| Policy/copyright/moderation-only event, with no separately supported attack | `excluded` | `outside_scope` |

Record the actual boundary and evidence limitations in `registry_reason`, with
the decision maker/date. Scope exclusion is not a finding that the event was
false, and pending verification is not a holding category for known out-of-scope
events. Preserve sources and the earlier decision trail; do not delete records.
For new research leads, keep the excluded review packet without inserting an
otherwise unrelated incident merely to assign it a status.

This rule supersedes the earlier complaint-process-abuse admission rationale.
The [recent discovery decisions](https://github.com/0bkevin/registrociberve/blob/bcf963508fc75f3ee84e616ee39649686f6981ae/docs/incident-discovery-2026/README.md) now exclude
the three 2026 media suspension proposals. Existing audit row 109,
`qpev-false-copyright-restriction-2023-03-04`, is flagged for a follow-up
`excluded` / `outside_scope` disposition: its accepted audit documents editorial
restrictions but no technical compromise or credential theft. The initial SQL
mapping below and its dump are historical artifacts, not proof that every
included record meets this clarified rule. **No database reclassification or
production write was made with this documentation update.** Reconcile existing
borderline records individually before a future data-changing release; do not
bulk-exclude by title or by affected organization.

## Data model and initial decisions

Migration `0010_registry_inclusion` adds `registry_status`, `registry_reason_code`,
`registry_reason`, `registry_decided_at`, and `registry_decided_by` to `incidents`.
The enum is `included`, `pending_verification`, `excluded`. New and imported rows
default to pending, with reason `awaiting_review`. Included/excluded decisions
require a nonempty reason/code, a decision timestamp, and decision maker.
This replaces neither evidence confidence nor actor attribution. An included
claim can still have qualified, disputed, or unknown details.

`docs/incident-registry-decisions.sql` explicitly identifies the 360 reviewed
IDs. It preserves prior inclusion for 352 records and applies these eight
user-approved dispositions:

| Audit row | Incident ID | Record | Status | Reason code |
|---|---|---|---|---|
| 127 | ZOwEqnbK63nHE7LiUxpR8 | CNE/Smartmatic claim | excluded | debunked_claim |
| 163 | TOOkbj2cZAwK894SMniaH | Televen TDA fault | excluded | technical_failure |
| 182 | S0g7rEt8ONiUsG1p7zbUn | TVES digital-concession statement | excluded | no_incident_described |
| 222 | IUeoBfj5zimDjHx88totF | NIC.ve maintenance notice | excluded | maintenance_notice |
| 227 | GnyVTR6fkOJCKE2zgnFtE | SAREN domain reference | excluded | no_incident_described |
| 234 | KMOTtP5b7zIPSWQwOa2uP | Globovisión HTTP 500 | pending_verification | insufficient_evidence |
| 264 | 8pTQQTWU42StNDDDoTFqd | IPASME forum title | pending_verification | insufficient_evidence |
| 293 | esZJ-HeGTrF-4CoKzRqjS | CORPOELEC physical damage | excluded | outside_scope |

The manifest is a migration mapping, not an automated research heuristic. It
requires all reviewed IDs and their 1,411 evidence rows, and aborts rather than
overwriting prior editorial decisions. Additional IDs remain pending. All titles,
descriptions, sources, victim/actor relationships and prior translations are
preserved. Eight English translations of the new decision explanations are added
locally, with source hashes; no paid translation/research service is called.

The decision SQL and this document preserve the initial decision trail. Future
changes should be reviewed and recorded in a new transactional SQL file, updating
all five decision fields and `updated_at`, without rewriting this manifest or
deleting the old evidence. Translation lookups are keyed by the reason's source
hash, so a changed reason does not reuse a stale English explanation.

## Public query scope

`main_registry_incidents` selects only included records. Twelve
`registry_incident_*` views apply that same scope to child tables and primary
classification/vector views. Public queries must use these scopes, including:

- Home, directory, pagination API, search and filter options.
- All statistics, date/facet filters and statistics JSON exports.
- Victim/actor lists, associations, counts, ranks and record-share statistics.
- Sitemaps. Entities with no included relationships are omitted from directories.

`/reclamos` queries the original tables for pending/excluded records. It supports
status/search filters and pagination, with Spanish/English labels and reasons.
Original `/incidentes/[id]` URLs keep their full evidence graphs, with a prominent
disposition explanation, a link back to claims, and `noindex, follow` metadata.
Share images identify non-included records as pending/excluded, not as a member
of the incident totals. Raw database backups intentionally contain all records.

## Deployment integration

`origin/main` was fetched during implementation. Its two newer commits are
`e0739d1` (Appwrite/PGlite deployment) and `fe8e261` (Bun-only tooling). These
changes are incorporated into this branch. Main removed the tracked original
dump, rather than adding a newer dump; the separate audit archive now retains
the immutable original as explicitly required by the user. No Appwrite account,
archive table, Storage file, Site deployment or production DNS was modified.

For local PostgreSQL, restore the scoped checkpoint into an empty database. It
already contains migration 0010 and the decisions: do not replay them. To upgrade
the previous completed reviewed checkpoint instead, run `bun run db:migrate`
with `DATABASE_URL` explicitly pointing to the reviewed clone, then apply
`docs/incident-registry-decisions.sql` with `psql -v ON_ERROR_STOP=1`. Do not use
the original, unreviewed production dump as the decision script's input.

For Appwrite's embedded runtime, follow `docs/deployment/appwrite.md`, with this
additional requirement: rebuild the snapshot from the scoped reviewed database
and deploy that snapshot with this application release. Updating Appwrite's
`postgres_rows` archive alone does not refresh the running site's embedded data.

1. Export the scoped database as plain SQL using `pg_dump --inserts --no-owner
   --no-acl` (include schema and data, not only data).
2. Set `PGLITE_SOURCE_SQL` to that export and run
   `bun run scripts/build-pglite-snapshot.ts`. Its default reviewed count manifest
   is `docs/incident-registry-counts.json`; a future reviewed dataset can specify
   a replacement through `PGLITE_EXPECTED_COUNTS`.
3. Validate the resulting snapshot and application locally. The generated
   `snapshot.generated.ts` remains ignored; it is included in deployment packaging.
4. In a separately authorized production release, upload the new source dump and
   runtime archive to new private Storage file IDs, refresh the canonical row
   export, and set `APPWRITE_SNAPSHOT_FILE_ID` to the new runtime ID before building
   or deploying. Do not fetch the old default `runtime-20260829` for this release.
5. Keep the previous app/snapshot pair recoverable. Roll back them as a pair if
   necessary; reverting only the application would restore the old unfiltered
   behavior. Runtime initialization and remote snapshot fetches reject archives
   lacking the inclusion view.

## Durable artifacts and verification

The audit ledger, report, handoff, historical correction SQL, research packets,
and three dumps are preserved in the separate
[`t3code/incident-audit-archive` PR #4](https://github.com/0bkevin/registrociberve/pull/4),
at [archive commit `bcf9635`](https://github.com/0bkevin/registrociberve/commit/bcf963508fc75f3ee84e616ee39649686f6981ae).
They are not part of the application PR or its deployment upload. Local copies
may remain ignored for release preparation. In a fresh application checkout,
obtain the required dump from that pinned archive commit, verify its SHA-256
below, and restore only into an explicitly selected local preparation database.
Do not overwrite the immutable original or replay historical audit SQL on the
scoped dump. Merging either PR does not import data or deploy a new snapshot.

The application PR retains migration 0010, the initial decision mapping, the
count manifest, validation scripts, and these release instructions. The initial
mapping and scoped dump still require the admission-rule reconciliation noted
above before a data-changing release; splitting the PRs does not resolve it.

| Artifact | SHA-256 |
|---|---|
| Immutable `local-dumps/prod-full-dump.dump` | `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd` |
| Previous `local-dumps/prod-full-dump.reviewed-in-progress.dump` | `625a5bb885c75d9d07ae4f78197608a06b8fbe1efd2d8b5800c47e9db02961f6` |
| New `local-dumps/prod-full-dump.registry-scoped.dump` | `24b028c57ef85693d71a7a53bf4bcdbbd6433e0597440a8dd1fe7896bb562323` |
| Generated local PGlite archive (rebuildable, not committed) | `96ab082c2d4604f28a9d367f8f2448f1d98f9aebcd49d6a54fcfcaaa91408246` |

Stored totals: 360 incidents, 1,411 sources, 717 chronology events, 261 victims,
87 actors, 1,199 translations. Public included scope: 352 incidents, 1,389 sources,
701 chronology events, 255 linked victims, 81 linked actors. Separate section:
six excluded and two pending records, with their 22 evidence rows preserved.

Validation commands:

- `bun run check` and `bun run build`.
- `REGISTRY_TEST_DATABASE_URL=... bun run scripts/check-registry.ts` against both
  a fresh disposable database and a fresh restore/clone of the previous reviewed
  checkpoint. Test names must end in `_test`; use newly prepared databases.
- `REGISTRY_TEST_DATABASE_URL=... bun run scripts/check-registry-snapshot.ts`
  against the clean restore of the scoped checkpoint, after generating the snapshot.
- `bun run scripts/check-registry-http.ts http://127.0.0.1:4175` against the
  reviewed test dataset, in PostgreSQL mode and the built embedded-runtime mode.

The database checks cover defaults, decision constraints, exact eight dispositions,
repeat-application rejection, reversible transitions, preservation of pre-existing
child data, all 12 child scopes, canonical equality of 16 tables and 13 scoped views
between PostgreSQL and PGlite, and zero dangling/cross-incident evidence references.
The HTTP checks cover all 352 paginated records, main/global searches, every
non-included detail page, claims filters/empty states, statistics with/without a
date range, sitemap, home and entity directories. Browser checks exercised the
status filter, navigation to the labeled detail page, English/Spanish, desktop,
375px mobile and dark mode, with no horizontal overflow or page errors.
