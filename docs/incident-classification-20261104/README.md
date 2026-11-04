# Incident classification model — 2026-11-04

This change separates three questions that the registry used to mix together.

**What happened** is a public `incident_type` with 8 values, backed by an official ENISA RSIT pair.

**How strong the evidence is** is a new `evidence_level`:

| Level | Meaning |
|---|---|
| A · Confirmado | The victim or an authority acknowledged it |
| B · Corroborado | A source independent of the actor verified it |
| C · No verificado | Only the actor's claim, or relays of it |
| D · Disputado | The victim, an authority or an independent analysis contradicted it |

**Who did it** is a simplified attribution.

The rules are in [GUIDE.md](GUIDE.md).

## Why

The 2026-10-27 runtime had 88 distinct free-text subcategories across the 390 published incidents. 52 of them were used only once, and many encoded verification status, for example `unverified_data_sale_claim`. 109 incidents (28%) sat in "undetermined" although their claimed type was known. The vector was `unknown` for 85% of incidents and severity for 63%. The placeholder actor "Actor desconocido" ranked as the most active actor.

Every government and tracker framework we reviewed keeps type, impact and certainty in separate fields: ENISA RSIT, CISA, Spain's national guide, VERIS, EuRepoC and the CyberPeace Institute.

## Review

Every one of the 464 records in the 2026-10-27 runtime was reviewed against its stored research: 390 included, 18 pending and 56 excluded. The review covered all 1,951 sources, 443 actor links, 299 victims and 114 actors, following GUIDE.md. Decisions rest on the stored audit metadata (titles, publishers, supported claims, relevance and uncertainty notes); pages were refetched only where that was insufficient. A consistency pass then applied one rule across the review batches: a statement by a named victim or authority that is quoted, embedded or preserved by a third party counts as acknowledgement. Those overrides are recorded in `incident-decisions.json`.

The files in this directory:

| File | Contents |
|---|---|
| `incident-decisions.json` | Per incident: type, RSIT pair, evidence level, a Spanish and English reason, the origin of every source, every actor-link decision, and the consistency overrides |
| `entity-decisions.json` | Victim sectors and actor form, motivation, type and removals |
| `editorial-flags.md` | 157 incidents and 39 entity notes for follow-up editing: possible duplicates, actor links to check, titles that overstate evidence. None blocks this release. |
| `build-apply-sql.ts` → `apply-classification.sql` | Deterministic SQL generated from the JSON. Do not edit it by hand. |
| `prepare-snapshot.ts` | Applies migration 0014 and the SQL to the production runtime and verifies the result |

## Production base (verified 2026-11-04)

The snapshot that production actually serves was downloaded read-only from Appwrite storage:

- Site variable `APPWRITE_SNAPSHOT_FILE_ID` = `runtime-followup-20261102`.
- Active deployment `6ae91734a128280cc4fa`, deployed 2026-11-02.
- File SHA-256 `18a93484b5fcba5c844c186dd3238f4ed58fa7c90b57e59ae5e560a7f9f01c76`.

Its 396 published IDs are identical to the live `/api/incidents`.

A row-by-row diff against the 2026-10-27 runtime shows that the two 2026-11-02 releases (thundernet and followup) only **added** rows:

- 6 incidents with 12 sources and 5 actor links;
- 3 actors and 4 victims.

No existing row changed. The 464 decisions above therefore apply unchanged. The 6 new incidents and 7 entities were classified from fetched sources with machine-verified quotes (`adversarial/reviews/new-incidents-20261102.json`) and adjudicated. `prepare-snapshot.ts` now requires this production file as its input.

## Result (public scope)

| | Before | After |
|---|---|---|
| Distinct primary subcategories | 88 | 15 (official RSIT only, enforced by a CHECK) |
| "Undetermined" incidents | 109 | 9 |
| Evidence level | — | 71 confirmed · 48 corroborated · 274 unverified · 3 disputed |
| Source origin | — | 840 relay · 292 context · 226 victim/authority · 164 actor · 152 independent |
| Unattributed incidents (no placeholder actor) | shown as "Actor desconocido" | 88, shown as "No atribuido" with the moved note |

Public types: data leak or sale 139, service disruption 106, ransomware or extortion 49, defacement 40, intrusion 23, account takeover 19, fraud 11, undetermined 9.

These figures are after two [adversarial review](adversarial/README.md) rounds. In each, independent Codex reviewers (`gpt-6.1-sol`, high effort) re-checked every record against fetched sources with machine-verified quotes, and the orchestrator adjudicated every proposal:

- **First round:** 163 accepted, 4 rejected, 79 actor roles made consistent.
- **Final round** (all 470 records, 303 victims and 114 actors): 127 accepted, 10 rejected.

Public scope is otherwise unchanged from production: 396 incidents, 1,674 sources and 692 events. Counts are in `docs/incident-registry-counts.json`. `incident_classifications` keeps 472 rows:

- one secondary RSIT row is inserted, for the CNE account takeover;
- one is deleted: Palpitar Trujillano's DNS-blocking row, which described Noticia y Punto. The SQL asserts that exact ID.

### Other changes in the data

- **Attribution.**
  - `incident_role` is now `perpetrator | facilitator`.
  - `attribution_basis` gains `authority_statement` and `contested`.
  - A claim-only or contested basis is always `low` confidence; a CHECK enforces this.
  - 65 placeholder links and 3 placeholder actors were removed. Their notes moved to `incidents.attribution_note`, with English translations where they existed.
  - 21 actor links were added where a source names the actor, for example Anonymous on Conviasa (the minister's own words) and Cyber Hunters on CICPC. Each has a claim source and a Spanish and English summary.
- **Actors.** `actor_form` is now `group | individual | brand | unknown`. `motivation` drops `disruption` and gains `notoriety`.
- **Victims.** `victim_sector` is replaced by 15 registry-specific sectors (government, defense and security, finance, …) instead of the GICS market sectors.
- **Translations.** 470 editorial English translations were added for the evidence reasons, plus the moved attribution notes and the summaries of the added links.

## Verification

`prepare-snapshot.ts` checks the following.

**Input**
- The input is the current production runtime `runtime-followup-20261102` (SHA-256 `18a93484…1c76`).
- Migrations 0011–0013 are present.

**Data rules**
- Every incident, source, link, victim and actor has exactly one reviewed decision.
- RSIT pairs, attribution rules and evidence reasons pass validation, using constraints added `NOT VALID` and then validated.
- Every evidence level is supported by its source origins:
  - A needs a victim or authority source.
  - B and D need an independent source or a victim or authority source.

**Only intended changes**
- A row-by-row diff before and after allows changes only in the listed columns.
- The only deletions allowed are the 65 placeholder links, the 3 placeholder actors and their 13 translations, and the one misplaced secondary classification.
- The only insertions allowed are translations, the added actor links, the CNE secondary classification and the migration record.

**Reload and counts**
- Reloading the dump reproduces every table exactly.
- The count manifest matches.

**App checks**
- `bun run check`, `bun test` and `bun run build` pass.
- `scripts/check-registry.ts` passes on a fresh PostgreSQL 17 database. It now also covers the three new guards.
- Every page and API route was exercised locally against the prepared runtime in Spanish and English.

Reproduce the runtime with:

```sh
bun run docs/incident-classification-20261104/build-apply-sql.ts   # regenerate SQL (optional)
bun run docs/incident-classification-20261104/prepare-snapshot.ts /path/to/runtime-followup-20261102.tar.gz .tmp/runtime-classification-20261104.tar.gz
```

The archive bytes differ between runs because the dump embeds timestamps. The content, counts and diff are identical. Record the SHA-256 of the archive that is actually published.

## Release (not yet performed)

The app and the data must ship together. The new app refuses a runtime without migration 0014 (`embedded.ts`), and the old app cannot read the new enum values.

Releasing needs explicit authorization and a scoped Appwrite key. Follow the 2026-10-27 runbook:

1. Upload the prepared runtime to `database-backups` as `runtime-classification-20261104`, download it again and verify the SHA-256.
2. Import the canonical rows into a new private archive table, `registry_classification_20261104`, and verify them payload by payload.
3. Set `APPWRITE_SNAPSHOT_FILE_ID` and `APPWRITE_ARCHIVE_TABLE_ID`, then build and activate.
4. Check the live `/api/incidents` totals: 396 incidents and 1,674 sources.

**Rollback:** reactivate deployment `6ae91734a128280cc4fa`, which embeds `runtime-followup-20261102`. Then restore the Site variables `APPWRITE_SNAPSHOT_FILE_ID=runtime-followup-20261102` and `APPWRITE_ARCHIVE_TABLE_ID=registry_followup_20261102`.
