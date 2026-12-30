# Accepted adversarial precision corrections

User approved the three corrections identified by the final five-record review.
These are not new incident audits or evidence that excluded events were fabricated.

## Changes applied locally

- `3P32wC-JM5wnfqAxAuFJI`: title now distinguishes reported blocking from network
  anomalies. The reason explicitly excludes standalone ISP censorship by editorial
  scope, without claiming all deliberate availability attacks require intrusion.
  OONI leaves intentional blocking of Armando.info unresolved.
- `Dk8gkWRnjcpCqNnuRGQ7d`: description, one Cloudflare source's claims/uncertainty,
  and verification caveats distinguish article prose from Radar screenshot 462460.
  The screenshot shows eight prefixes, two origins and a latest message on January
  3 at 23:59; the prose discusses Dayco and January 2 announcements around
  15:30–17:45 UTC. Their aggregation relationship is unresolved. Neither the full
  duration nor a single origin for every screenshot prefix is inferred.
- Three new English translations (media title/reason and BGP description) match
  their current source hashes. All earlier translations are retained. Prior
  source claims and uncertainty are preserved in appended traceability.
- All statuses remain unchanged: **347 included / 3 pending / 10 excluded**.
  All 360 incidents and 1,411 sources remain; translations now total 1,207.
- Release documentation now specifies the complete baseline-plus-deltas sequence
  and the current manifest, not the pre-blackout dump alone as latest data.

Source support: [OONI](https://ooni.org/post/venezuela-internet-censorship/),
[Cloudflare](https://blog.cloudflare.com/bgp-route-leak-venezuela/).
Root independently read both texts and visually inspected the original Radar
screenshot during the preceding adversarial review. No new source research or
source identity/URL change was needed for this approved correction.

## Reproduce the current local dataset

In a clean, explicitly selected local preparation environment:

1. Obtain `prod-full-dump.scope-followup-20260908.dump` from archive checkpoint
   `73d592a8051d955a6455e18d17e2c91b731d1769`. SHA-256:
   `d61596784ab636db2b138f2f3fa6ee73c2f7c6a9b051b1db66498b7ff80458ce`.
2. Restore into an empty local database named
   `incident_registry_scope_followup_20260908_test`. Do not overwrite an existing DB.
3. Apply `blackout-exclusion-20260908.sql` from archive `4057892`, then
   `adversarial-corrections-20260908.sql`, each using `psql -v ON_ERROR_STOP=1`.
   Both are guarded local-only deltas, not production migrations.
4. Run `bun run docs/incident-discovery-2026/check-adversarial-corrections.ts`.
   Use `adversarial-counts-20260908.json` as the current count manifest.

Historical `check-scope-followup.ts` and `check-blackout-exclusion.ts` describe
their earlier checkpoints and are not postconditions for this amended DB.
The original mapping, earlier packets, dumps and manifests remain unchanged.
Their status statements are historical; this note describes the latest precision
corrections following the blackout amendment.

## Validation and release boundary

The complete SQL transaction passed a rollback rehearsal, then committed locally.
Repeat application was tested and rejected before any update.
Its before/after checks cover all 16 public tables: only two incident rows, one
source and one verification row may change in explicitly permitted fields;
all old translations must remain, with exactly three additions. The read-only
postcondition check verifies the current manifest, public counts, hashes and
zero dangling evidence or unvalidated foreign keys.

No new dump per row, deployment, production write, new incident import, deletion
or generated application snapshot replacement. SQL deltas plus the preserved dump
are the durable dataset. Before a separately authorized release, compare current
production, regenerate the embedded snapshot using this manifest, and reconcile
release fixture expectations. The earlier adversarial review could not run
`bun run check` because the installed `tinyglobby/package.json` was empty;
dependency repair and application validation remain separate release work.
