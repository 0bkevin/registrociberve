# User-directed blackout exclusion

This amendment supersedes only row 83's pending disposition in checkpoint
`73d592a8051d955a6455e18d17e2c91b731d1769`. The user explicitly requested exclusion
of the 2019 national blackout from the cyber-incident registry.

- Incident: `VJP6uzzISiTQmDVWfIijq`.
- New status: `excluded`; reason code: `insufficient_evidence`.
- Rationale: the reviewed sources do not establish a third-party cyberattack.
  The decision does not assert that deliberate governmental fabrication has
  been independently established, nor settle the blackout's definitive cause.
- Original individual research: [blackout review](scope-blackout083.md).
- All eight attached sources and historical allegation content remain unchanged.
- Updated only this incident's editorial disposition metadata and its matching
  English decision translation, transactionally in the named local review DB.
- Totals: 360 incidents, 1,411 sources, 1,204 translations;
  **347 included / 3 pending / 10 excluded**. Public included counts are unchanged.

## Reproduction and validation

The prior dump and count manifest are immutable historical checkpoint artifacts;
they still describe 347/4/9. Apply `blackout-exclusion-20260908.sql` after restoring
that checkpoint into the explicitly named local review database. The SQL refuses
other database names and an already-amended baseline. It is not a production migration.

Run `bun run docs/incident-discovery-2026/check-blackout-exclusion.ts` to compare
against the preserved pre-amendment clean restore: exactly one incident and its
English explanation may change; all other rows across all 16 tables must match.
The earlier `check-scope-followup.ts` remains a historical pre-amendment check;
it must not be run against the amended database expecting the old counts.

No new dump was generated for this one-record amendment. The committed SQL delta
and prior dump together preserve the reproducible result. No deployment,
production write, application snapshot update, new incident import or deletion.
