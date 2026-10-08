# Registry inclusion

Implemented 2026-09-07–08 on `t3code/review-incident-registries`. The authorized
Appwrite release is recorded in [the 2026-10-08 release log](deployment/appwrite-release-20261008.md).
Historical statements below describe their original local-only checkpoints. This is an editorial disposition of existing audited records,
not another incident/source research pass. All 360 individual audits remain complete.

## Current prepared checkpoint — atomicity findings addressed

The 30 originally flagged records now have explicit non-counting dispositions.
A final comparison also moved an unrecoverable AMB web claim to pending.
Six preserved aggregate parents produced 16 individually reviewed children
(11 included, 5 pending). No original record or evidence was deleted.

**Latest local data: 376 records, 1,470 sources, 1,311 translations;
314 included, 32 pending, 30 excluded/context.** Public scope: 314 incidents,
1,199 sources, 596 chronology events, 231 victims and 76 actors.

See the separate audit PR's [resolution and ownership ledger](https://github.com/0bkevin/registrociberve/blob/c9277395969d99513d828c1a250d369b0728020b/docs/incident-discovery-2026/atomicity-resolution-20260908.md)
and [Root-approved child/source allocations](https://github.com/0bkevin/registrociberve/blob/c9277395969d99513d828c1a250d369b0728020b/docs/incident-discovery-2026/atomicity-approved-children-20260908.json).
The historical 30-ID hold remains preserved there; the new dispositions supersede
its not-applied state. Pending claims are not declared false or merged without
evidence. Known campaign/child overlaps no longer add to the incident count.

Count one underlying event per included record. Disclosure, recovery and later
publication are phases when continuity is supported, not automatic new attacks.
Do not split by article, date, platform or victim alone, manufacture member
incidents from campaign totals, or infer a new breach from a later leak post.

Each child had its own Luna/xhigh owner and Root reconciliation. Source claims
are child-specific; historical browser/access metadata remains unchanged.
No blanket fresh-X verification or new forensic certification of unflagged
records is claimed. Dates, context-only follow-ups, actor attribution and
reported versus established effects remain explicitly qualified.

The local transaction passed rollback rehearsal, repeat-application rejection,
all-row preservation checks, source/foreign-key checks and a clean restore
matching all 16 tables and 13 registry views. The original and previous reviewed
dumps remain unchanged. Reason labels pass in both languages; full
`bun run check` remains blocked by the existing invalid tinyglobby package.

**No production write, deployment or snapshot replacement.** Production
currency, snapshot integration, full app validation and explicit release
authorization remain separate gates. Historical counts and checkpoint
instructions below do not override this latest dataset.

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

Standalone ISP censorship/access filtering is also outside the editorial scope.
This does not mean censorship is harmless or necessarily unintentional, and
absence of intrusion alone does not disqualify a deliberate availability attack.
Keep separately supported DDoS and other attacks distinct from access filtering.

Use the existing decision fields; no new enum or schema migration is needed:

| Scope and evidence | `registry_status` | `registry_reason_code` |
|---|---|---|
| In-scope third-party attack/activity with sufficient reviewed support | `included` | Specific documented admission reason |
| Specific alleged in-scope attack, but insufficient supporting evidence | `pending_verification` | `insufficient_evidence` |
| Policy/copyright/moderation-only event, with no separately supported attack | `excluded` | `outside_scope` |
| Standalone ISP censorship/access filtering | `excluded` | `outside_scope` |
| Explicit editorial non-admission of an unsupported claim (2019 blackout) | `excluded` | `insufficient_evidence` |
| Same underlying event already represented by another retained record | `excluded` | `duplicate_record` |
| Multi-event campaign/series retained only as context | `excluded` | `aggregate_record` |
| Possible repeat publication or duplicate relationship unresolved | `pending_verification` | `possible_duplicate` |
| Evidence does not delimit a single event | `pending_verification` | `event_identity_unresolved` |

Record the actual boundary and evidence limitations in `registry_reason`, with
the decision maker/date. Scope exclusion is not a finding that the event was
false, and pending verification is not a holding category for known out-of-scope
events. Preserve sources and the earlier decision trail; do not delete records.
For new research leads, keep the excluded review packet without inserting an
otherwise unrelated incident merely to assign it a status.

This rule supersedes the earlier complaint-process-abuse admission rationale.
The [recent discovery decisions](https://github.com/0bkevin/registrociberve/blob/bcf963508fc75f3ee84e616ee39649686f6981ae/docs/incident-discovery-2026/README.md) now exclude
the three 2026 media suspension proposals. Existing audit row 109,
`qpev-false-copyright-restriction-2023-03-04`, was flagged because its accepted
audit documents editorial restrictions but no technical compromise or
credential theft. That flag and four related scope-boundary cases have now
been individually reconciled in the local-only follow-up below. The initial
SQL mapping and initial scoped dump remain historical artifacts, not the final
follow-up dataset. No bulk title/organization-based exclusion was performed.

## Completed local scope follow-up, 2026-09-08

At the user's request, five existing borderline records received one individual
Luna/xhigh scope review each, with Root adjudication. The
[follow-up ledger, source findings and validation](https://github.com/0bkevin/registrociberve/blob/73d592a8051d955a6455e18d17e2c91b731d1769/docs/incident-discovery-2026/scope-followup-20260908.md)
are preserved in archive PR #4.

| Record | New local disposition |
|---|---|
| QPEV / El Nacional false-copyright restriction, 2023 | Excluded: copyright-process abuse, no separately supported attack |
| El Pitazo / Armando.info reported blocking and access anomalies, 2018 | Excluded by editorial scope: standalone ISP filtering; intentional blocking of Armando.info remains unresolved |
| CANTV BGP route leak, 2026 | Excluded: measured anomaly, probable accidental routing cause |
| Movilnet GSM interruption / fiber cuts, 2017 | Pending verification: specific official cyberattack allegation without sufficient technical evidence |
| National blackout, 2019 | Excluded by subsequent explicit user decision: insufficient evidence of a third-party cyberattack |

The follow-up also repairs one Movilnet source's incorrect Oneindia URL while
preserving the previous URL in provenance, and adds five English decision
explanations. Exactly five incident decisions and one source changed; all
other incident content, evidence relationships and previous translations were
preserved. Pre-amendment checkpoint totals are **360 incidents, 1,411 sources, 347 included, 4 pending,
9 excluded, and 1,204 translations**. A new dump clean-restores with matching
canonical hashes for all 16 tables and 13 registry views and no dangling evidence.

The subsequent user-directed blackout exclusion changes the latest local totals
to **347 included, 3 pending, 10 excluded**. All records and sources remain.
The archive's `blackout-exclusion-20260908.sql` and accompanying review note
preserve this one-record amendment on top of the unchanged follow-up dump.
Its English decision explanation was updated too. This is an editorial exclusion,
not a finding that deliberate fabrication or a definitive outage cause is proven.
The historical dump/manifest retain their pre-amendment counts.

The accepted adversarial precision correction further narrows the media title
and reason and records the Cloudflare BGP chart/prose discrepancy in the incident,
source and verification metadata. It adds three English translations while
preserving all old translations: that checkpoint has **1,207 translations**.
At that checkpoint statuses remained **347/3/10**. Its historical manifest is
`docs/incident-discovery-2026/adversarial-counts-20260908.json` in archive PR #4.

**No production write, deployment, new incident import, or application snapshot
replacement was performed.** The five-record review is complete, but production
currency and new discovery admissions are separate release tasks. The default
`docs/incident-registry-counts.json`, existing generated snapshot and original
fixture checks still describe the initial 352/2/6 dataset. For a future
authorized release, restore the latest atomicity-corrected dump below,
then use/review the latest `atomicity-counts-20260908.json` through
`PGLITE_EXPECTED_COUNTS` and reconcile release fixture expectations with the new
snapshot. The initial, scope-follow-up and adversarial manifests are historical;
none matches the latest dataset. Do not replay local-only SQL on production.

## Completed fifteen-record shortlist follow-up, 2026-09-08

All fifteen flagged records received one dedicated Luna/xhigh follow-up owner,
with independent Root adjudication and one local correction transaction. The
[final ledger and individual source findings](https://github.com/0bkevin/registrociberve/blob/f6d6f7b56af326a60564f8fe4f9f8a0567790ab0/docs/incident-discovery-2026/followups-ledger-20260908.md)
close this queue: ten moved to pending verification, five to excluded.

The excluded records are the duplicate Presidency and CICPC entries, the
BANFANB domain-only post, the unrecoverable Movistar X lead and the LeakBase
metadata-only URL. Exclusion is not deletion or a finding of falsity. The
PSUV site claim remains separate from its database-extraction report; its
previously missed images are now documented. SAIME's target-list image was
also restored to the evidence assessment. Palpitar is narrowed to reported
account hacks, with Meta suspension and ISP filtering labeled outside scope.

Earlier shortlist checkpoint: **360 incidents, 1,411 sources, 1,227 translations;
332 included, 13 pending and 15 excluded**. Public scope: 332 incidents,
1,307 sources, 655 chronology events, 247 linked victims and 80 linked actors.
All prior source rows, relationships and translations are preserved. All 46
attached sources have separate follow-up dispositions, distinguishing fresh
checks from historical audits and unavailable evidence; no blanket fresh-X
verification is claimed.

The guarded rollback rehearsal, application, repeat-application rejection,
read-only preservation/integrity checks and one final clean restore passed.
All 16 tables and 13 registry views match canonical hashes. This closes the
shortlist, not a new certification of every unflagged record. No deployment,
production write, new incident import or snapshot replacement occurred.
Bilingual reason-label assertions pass; full `bun run check` is blocked by
the pre-existing zero-byte `node_modules/tinyglobby/package.json`.
Production currency, snapshot integration and full application validation
remain release gates.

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

The latest local dataset is the **complete atomicity-corrected dump**, with
its ledger, manifests and checks at
[archive commit `c927739`](https://github.com/0bkevin/registrociberve/commit/c9277395969d99513d828c1a250d369b0728020b).

1. Obtain `local-dumps/prod-full-dump.atomicity-final-20260908.dump` and
   verify SHA-256 `826c359d6debb59e85dbe156cb572ddb37ffd0168f6974a3746e9df8c8609f7c`.
2. Restore into a **new/empty local preparation database** named
   `incident_registry_atomicity_20260908_test`. Never overwrite an existing
   database. The full dump includes all accepted corrections and migration 0010;
   do not replay historical deltas or the initial decision mapping.
3. Obtain `atomicity-db.ts`, `check-atomicity.ts`,
   `atomicity-operations-20260908.json`, `atomicity-counts-20260908.json`,
   `atomicity-canonical-hashes-20260908.json` and the historical
   `atomicity-holds-20260908.json` from the archive's
   `docs/incident-discovery-2026/`. Run
   `ATOMICITY_FINAL_ONLY=1 bun run docs/incident-discovery-2026/check-atomicity.ts`.
   This read-only mode needs no baseline clone and checks all 29 final hashes.
4. Expect 376 records, 1,470 sources, 1,311 translations and statuses
   **314/32/30**. Use `atomicity-counts-20260908.json`, not earlier fixtures.
5. Rebuild/validate the application snapshot only in a separately authorized
   release. No production write is implied.

The archive also preserves the earlier scope-follow-up dump and the three
ordered blackout, adversarial and fifteen-record SQL deltas as an audit trail.
The latest delta is local-name/content guarded and rejects repeat application.
Do not apply any delta to the final dump or directly to production.

For the initial PostgreSQL dataset, restore the initial scoped checkpoint into an empty database. It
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
   `bun run scripts/build-pglite-snapshot.ts`. For the latest prepared dataset,
   explicitly set `PGLITE_EXPECTED_COUNTS` to the obtained archive file
   `docs/incident-discovery-2026/atomicity-counts-20260908.json`.
   The default `docs/incident-registry-counts.json` is only the initial fixture.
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
may remain ignored for release preparation. That original archive commit is
historical, not the latest preparation input. In a fresh application checkout,
obtain the latest atomicity-corrected dump and validation manifests using the preparation
steps above, verify its SHA-256, and restore only into the named local DB.
Do not overwrite the immutable original or replay historical audit SQL on the
scoped dump. Merging either PR does not import data or deploy a new snapshot.

The application PR retains migration 0010, the initial decision mapping, the
current reviewed count manifest, validation scripts, and these release instructions.
The five-record reconciliation is preserved separately at
[archive commit `73d592a`](https://github.com/0bkevin/registrociberve/commit/73d592a8051d955a6455e18d17e2c91b731d1769),
including its new dump, manifest and read-only validation script. The three
earlier dump artifacts and the initial decision mapping remain unchanged.

| Artifact | SHA-256 |
|---|---|
| Immutable `local-dumps/prod-full-dump.dump` | `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd` |
| Previous `local-dumps/prod-full-dump.reviewed-in-progress.dump` | `625a5bb885c75d9d07ae4f78197608a06b8fbe1efd2d8b5800c47e9db02961f6` |
| Historical initial scoped `local-dumps/prod-full-dump.registry-scoped.dump` | `24b028c57ef85693d71a7a53bf4bcdbbd6433e0597440a8dd1fe7896bb562323` |
| Historical pre-amendment `local-dumps/prod-full-dump.scope-followup-20260908.dump` | `d61596784ab636db2b138f2f3fa6ee73c2f7c6a9b051b1db66498b7ff80458ce` |
| Historical complete `local-dumps/prod-full-dump.followups-final-20260908.dump` | `4d7b4a275e19eece1e892276a355b753545c7bd37a1acf71a60bcdf0a3a46801` |
| Latest complete `local-dumps/prod-full-dump.atomicity-final-20260908.dump` | `826c359d6debb59e85dbe156cb572ddb37ffd0168f6974a3746e9df8c8609f7c` |
| Historical initial PGlite archive (rebuild required, not committed) | `96ab082c2d4604f28a9d367f8f2448f1d98f9aebcd49d6a54fcfcaaa91408246` |

Initial scoped totals (before the follow-up above): 360 incidents, 1,411 sources, 717 chronology events, 261 victims,
87 actors, 1,199 translations. Public included scope: 352 incidents, 1,389 sources,
701 chronology events, 255 linked victims, 81 linked actors. Separate section:
six excluded and two pending records, with their 22 evidence rows preserved.

Historical application/initial-fixture validation commands (not a sign-off for
the current final follow-up dataset):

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
