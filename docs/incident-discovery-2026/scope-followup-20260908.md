# Scope follow-up, 8 September 2026

User request: review only the existing records that need scope reconciliation.
No production writes, deployment, incident deletion, or new incident imports.
This is a targeted editorial follow-up to completed audits, not a restart of the
360-incident audit and not a claim that every previous source was checked again.

## Boundaries and assignments

The root selected five records from the completed ledger whose prior findings
raise a concrete boundary issue under the user's third-party-attack-only rule.
Text searches selected candidates only; they do not determine any disposition.
Already excluded/pending records and unrelated attack records are unchanged.

| Row | Incident ID | Issue | Individual Luna/xhigh owner | State |
|---|---|---|---|---|
| 69 | `OsFmNS2GkwW0_LCeDJBr9` | Movilnet GSM interruption and physical fiber cuts | `scope_movilnet069` | Root accepted and applied locally: pending verification |
| 77 | `3P32wC-JM5wnfqAxAuFJI` | ISP access filtering versus an attack | `scope_blocks077` | Root accepted and applied locally: excluded |
| 83 | `VJP6uzzISiTQmDVWfIijq` | Blackout impact versus unsupported cyber causation | `scope_blackout083` | Root accepted and applied locally: pending verification |
| 109 | `qpev-false-copyright-restriction-2023-03-04` | Copyright-complaint enforcement, not account compromise | `scope_qpev109` | Root accepted and applied locally: excluded |
| 292 | `Dk8gkWRnjcpCqNnuRGQ7d` | Verified route anomaly, probably accidental | `scope_bgp292` | Root accepted and applied locally: excluded |

One incident per owner, no source helpers or repeated challenge reviews. The
runtime enforces four total active-agent slots including root, so at most three
owners run concurrently. All owners use the exposed `gpt-5.6-luna` override and
`xhigh`; this API has no service-tier selector. Root independently reconciles
the findings before accepting any correction. The five records have 36 attached
evidence rows in total; per-source review details belong in each owner's packet.

## Local baseline

A fresh local-only database, `incident_registry_scope_followup_20260908_test`,
was restored in container `registrociberve-incident-audit` from the immutable
scoped checkpoint `local-dumps/prod-full-dump.registry-scoped.dump`, SHA-256
`24b028c57ef85693d71a7a53bf4bcdbbd6433e0597440a8dd1fe7896bb562323`.
It contains 360 incidents, 1,411 sources, and statuses 352 included / 2 pending /
6 excluded. The existing reviewed clone, original dump, scoped checkpoint,
application snapshot, and production remain untouched.

## Root reconciliation

All five dispositions were applied only to the isolated local follow-up
database after reconciliation and a successful rollback trial. Root read the current
incident descriptions, prior audit records, and relevant evidence, then
reconciled the complete individual proposals rather than accepting labels
automatically.

- [Row 109](scope-qpev109.md): accept `excluded` / `outside_scope`. Root
  freshly read IPYS/Voces del Sur; the owner freshly browser-verified the exact
  Deniz post. Both support a copyright-process restriction, not unauthorized
  access. Sources and factual descriptors remain unchanged.
- [Row 77](scope-blocks077.md): accept `excluded` / `outside_scope`. Root
  freshly read OONI and browser-rendered all five attached exact X posts; the
  packet distinguishes the other eight historical web-source checks. Corrected
  the owner's translated reason-code spelling and clarified that measured ISP
  surfaces are not the same as the administrative decision-maker. This
  preserves documented censorship without presenting it as site compromise.
- [Row 292](scope-bgp292.md): accept `excluded` / `outside_scope`. Root
  independently checked Cloudflare's route-leak explanation. The APNIC reader
  timed out for Root; prior detailed inspection and the owner's separately
  documented HTML access remain explicit, not recast as current Root browser
  inspection. The real anomaly is preserved; probable accidental cause is not
  represented as certainty.
- [Row 69](scope-movilnet069.md): accept `pending_verification` /
  `insufficient_evidence`. Root freshly read the complete AFP/Phys.org report.
  It documents an official GSM cyberattack allegation, but the physical cuts
  and separate website campaign do not prove its cause. Root additionally
  verified and repaired the incorrect Oneindia numeric URL while preserving
  the old URL and prior inspection in source traceability.
- [Row 83](scope-blackout083.md): accept `pending_verification` /
  `insufficient_evidence`. Root independently read AP/KSL's account and the
  existing incident description. The official allegation is specific, but
  neither the blackout's magnitude nor competing physical explanations prove
  cyber causation. Do not claim a definitive physical cause, universal air-gap
  immunity, or a disproven allegation.

Root's primary-source checks:
[IPYS/Voces del Sur](https://vocesdelsurunidas.org/incidentes/portales-de-el-nacional-y-que-pasa-en-venezuela-fueron-limitados-tras-falsa-denuncia-por-plagio%EF%BF%BC/),
[OONI](https://ooni.org/post/venezuela-internet-censorship/),
[Cloudflare](https://blog.cloudflare.com/bgp-route-leak-venezuela/).
For the pending decisions and URL repair:
[AFP/Phys.org](https://phys.org/news/2017-08-cyberattack-millions-mobile-venezuela.html),
[AP/KSL](https://www.ksl.com/article/46509634/ap-explains-whats-behind-venezuelas-historic-blackout),
[correct PTI/Oneindia article](https://www.oneindia.com/international/cyber-attack-affects-7-million-mobile-phones-in-venezuela-2519572.html).

An attempted follow-up turn to the completed row-77 owner while all four active
slots were occupied was rejected with `collab tool failed: agent thread limit
reached`. No additional reviewer was spawned; Root performed the bounded fresh
source checks in that packet. The accepted one-owner-per-incident assignments
remain unchanged.

## Local corrections and verification

The [explicit transaction](scope-decisions-20260908.sql) updates only the five
reviewed incidents' decision fields and timestamps, repairs one source URL and
its access/provenance metadata, and adds five hash-keyed English decision
translations. It refuses any database other than the named follow-up test
database and checks the expected initial decisions, counts and source graph.
It is deliberately not a production migration.

The Oneindia repair retains source ID `G-0kxWVw8o6vHUFN7ASKT` and its incident
relationship. Numeric ID `2525632` currently opens a railway article;
`2519572` is the correct PTI report. The previous URL is appended to
`traceability`, not mislabeled as an archive. No unrelated source was changed.

- Five incident owners completed; all five proposals reconciled by Root.
- The packets individually document all 36 attached evidence rows. Fresh
  checks versus carried-forward historical checks are explicitly identified;
  this is not a claim of 36 new browser verifications. All six directly
  attached X posts in this five-record set were freshly browser-rendered
  (five by Root for row 77, one by the owner for row 109).
- Full transaction executed successfully with `ROLLBACK`, returning to the
  initial 352/2/6 and 1,199 translations, then executed once with `COMMIT` in
  the isolated local follow-up database.
- The first rollback trial caught a PL/pgSQL record-variable/alias collision;
  the failed transaction was rolled back, the alias was corrected, and the
  complete rollback trial then passed before any committed correction.
- Repeat application and execution against a different local database both
  failed their guards before changing data.
- Exactly five incident rows and one evidence row changed, only in the
  permitted fields. All 355 other incidents, 1,410 other evidence records,
  titles/descriptions, relationships, dates, classifications, impacts and
  prior translations are preserved. Five new English explanations match the
  current Spanish reason hashes.
- One post-review dump was exported and clean-restored into
  `incident_registry_scope_followup_restore_20260908_test`. All 16 public
  tables and 13 registry views match canonically. No dangling/cross-incident
  evidence references or unvalidated foreign keys remain.
- Reproducible read-only check:
  `bun run docs/incident-discovery-2026/check-scope-followup.ts` — PASS.

Baseline nuance: `incident_registry_scope_test`, used for owner read-only
inspection, contains the same data but earlier initial-decision timestamps
than the durable scoped dump. The first strict comparison detected only those
360 decision/update timestamps and eight decision-translation timestamps.
The new restore instead matched **all 16 tables exactly** against the existing
clean checkpoint restore `incident_registry_restore_test`, which is the
baseline used for final preservation checks. No substantive difference was
ignored or normalized away in those final checks.

| Item | Final local value |
|---|---|
| Stored incidents / evidence | 360 / 1,411 |
| Included / pending / excluded | 347 / 4 / 9 |
| Stored translations | 1,204 (1,199 preserved + 5 explanations) |
| Public sources / chronology events | 1,353 / 679 |
| Public linked victims / actors | 254 / 80 |
| New dump | `local-dumps/prod-full-dump.scope-followup-20260908.dump` |
| New dump SHA-256 | `d61596784ab636db2b138f2f3fa6ee73c2f7c6a9b051b1db66498b7ff80458ce` |

The [new count manifest](scope-counts-20260908.json) accompanies this checkpoint.
All previous dumps remain byte-for-byte unchanged:

- Original: `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`.
- Completed reviewed: `625a5bb885c75d9d07ae4f78197608a06b8fbe1efd2d8b5800c47e9db02961f6`.
- Initial scoped: `24b028c57ef85693d71a7a53bf4bcdbbd6433e0597440a8dd1fe7896bb562323`.

## Release boundary

This work does not certify production currency or authorize a release. New
discovery proposals remain separate. Any eventual release must compare current
production, preserve newer records/submissions, and validate a matching app and
snapshot. Historical SQL and old checkpoints must not be replayed blindly.

This closes the five-record scope follow-up only. No new incident proposals
were imported. The app's default initial-scope manifest and generated runtime
snapshot were deliberately not replaced, and no deployment build was run.
An eventual separately authorized release must use/review the new manifest
(the snapshot builder accepts `PGLITE_EXPECTED_COUNTS`) and update the relevant
release-fixture expectations alongside its new snapshot. This checkpoint is
not a certification that production has no newer data.
