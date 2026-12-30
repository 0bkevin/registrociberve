# Fifteen follow-up decisions — 8 September 2026

User authorized addressing the 15-record shortlist. Scope: individual disposition
reviews, accepted local corrections and durable checkpoints. No deployment,
production writes, physical deletion, evidence merging or new incident imports.
One Luna/xhigh incident owner each; runtime permits three workers plus root.
No service-tier selector is exposed. Root independently adjudicates proposals.

Baseline: archive `6dc5aaa`, local `incident_registry_scope_followup_20260908_test`:
360 incidents / 1,411 sources / 1,207 translations; 347 included, 3 pending, 10 excluded.
A single local baseline clone, `incident_registry_followups_baseline_20260908_test`,
is preserved for exact before/after checks; no dump per incident is required.

## Assignments and reconciliation

| Incident | Owner | State / decision |
|---|---|---|
| `ZERY3QpFnFaM1xKZ0gt0x` — Presidency | `followup_presidency` | Root accepted excluded / duplicate_record; applied |
| `IVfFcoFxxwxCkZ9zYcpSj` — PSUV | `followup_psuv` | Root accepted pending / insufficient_evidence; content/media correction; applied |
| `ItKOkD4lOVEbH6puUooMj` — CICPC | `followup_cicpc` | Root accepted excluded / duplicate_record; applied |
| `VNvbd-yqaglj6w9jKrcrN` — BANFANB | `followup_banfanb` | Root accepted excluded / no_incident_described; not proven duplicate; applied |
| `zyDNUoQJEOExpIjuG2rSY` — Palpitar / Noticia y Punto | `followup_palpitar` | Root accepted narrowed pending / insufficient_evidence; applied |
| `O740EjEPPUgOUv0LihwoI` — Farmatodo | `followup_farmatodo` | Root accepted pending / insufficient_evidence; applied |
| `6fGx1zfSylVhFQbf8ODGM` — VenApp | `followup_venapp` | Root accepted pending / insufficient_evidence; applied |
| `qkl4sB9dwLXkDRlrWlHfg` — SISGECCOM | `followup_sisgeccom` | Root accepted pending / insufficient_evidence; applied |
| `auiyx7h1shYu4_2vVqrYG` — INPC/BCV | `followup_inpc` | Root accepted pending / insufficient_evidence; applied |
| `iDKUp2AqJZ74hN_hRyyTQ` — Patria | `followup_patria` | Root accepted pending / insufficient_evidence; applied |
| `7jYdB8McRD6ph_fz_jilY` — aggregate BCV | `followup_bcv` | Root accepted pending / insufficient_evidence; applied |
| `I6-rrPUvtiMBpKpzf8IUp` — SAIME | `followup_saime` | Root accepted pending / insufficient_evidence; figure correction; applied |
| `tbguardians-antv-2017-07-31` — ANTV | `followup_antv` | Root accepted pending / insufficient_evidence; applied |
| `rmgcCKxmUpw_legsLYCb9` — Movistar | `followup_movistar` | Root accepted excluded / no_incident_described; applied |
| `h_NN8qpojaznBv2BaSF-Q` — LeakBase | `followup_leakbase` | Root accepted excluded / no_incident_described; applied |

Each owner reads its full incident graph and all source rows. Historical source
audits may be carried forward with explicit dates/limitations; decisive new
source checks are distinguished from them. X availability/content is never
inferred from HTTP status. No shortlist heuristic counts as a completed review.
Potential canonical records are consulted only to compare the owner's incident,
not assigned a second audit implicitly. Record preservation does not require
inclusion in main incident counts.

## Root reconciliation notes

- Presidency: root read both records, checked the shared exact victim/domain and
  El Estímulo URL, and freshly read CNN Chile and El Estímulo. Accept exclusion
  as duplicate; no deletion, source merge or change to the canonical record.
  The evidence supplies no separate 29-August event; absence of such evidence is
  not proof that another event could never have occurred. Historical verification
  recommendations remain preserved; the new disposition is authoritative.
- CICPC: root compared both descriptions, dates, exact public target and shared
  El Estímulo observation. The owner freshly rendered the canonical exact X post;
  root independently read El Estímulo. Accept duplicate exclusion, no source
  transfer or canonical-record change. Unknown technical cause remains unknown.
- PSUV: root independently rendered Telegram 322 and inspected both images from
  the grouped messages 322/323. Contrary to the old audit, attachments exist:
  a PSUV page with overlaid marks (SHA-256
  `e947278d0b1e0f80618a4cba7d2b7067a44b93b8fa63189a2143a4e5b32777f1`)
  and a separate 403/timeout panel
  (`048dcdef0c976659888efc63241cf3c176da809504d51c85a1d46570b0d3a824`).
  The owner described these together; root separates the two images precisely.
  Neither authenticates measurement time, intrusion, defacement or causality.
  Accept pending status and correct the stale duplicate/no-attachment statements
  in the description, source and verification, preserving their historical trail.
  The existing title is already qualified and does not need an optional rewrite.
- BANFANB: root rendered the exact official X embed and read domain-only text,
  GIF indicator and account/date. Accept no_incident_described; no proven
  duplication with the earlier claim. Correct the current merge recommendation
  and description, not the already qualified title or underlying relationships.
- Palpitar: root freshly read Espacio Público's direct director interview,
  which explicitly distinguishes Meta suspension on 10 December from reported
  hacks on 15/20/25 December. Accept pending status for the latter only, narrow
  title/description/start date and explanatory impact/severity/verification text.
  Preserve all eight source rows and chronology/relationship rows; the separate
  ISP branch is labeled out-of-scope context, not silently deleted or admitted.

- Farmatodo: root freshly read Diario 2001's explicit no-official-report and
  possible-attribution language, and rendered the exact X question in Chromium.
  Sumarium's fresh request was blocked; its older full audit is carried forward,
  not relabeled as newly available. Accept pending, no other content changes.
- VenApp: root freshly rendered Telegram 196's exact text/account/time and
  checked its single attachment link against the owner's visual/error analysis
  and prior source metadata. Accept pending, no repeated correction of already
  qualified title, dates or unknown method.
- SISGECCOM: root freshly rendered the exact X text/account/date and reconciled
  the owner's image finding with the stored source limitations. Accept pending.
  Reject optional tense/title rewrites: the existing text already attributes a
  claim, not a proven hack. Historical raw UTC time is not an error because the
  new browser displays VET; preserve it rather than manufacture a date change.

- Patria: root freshly read the full CW+ passage and its unspecified social-media
  attribution. Accept pending and retain the existing qualified content; no new
  exact-X verification is claimed for its unrelated embedded campaign posts.
- INPC/BCV: root freshly rendered the exact VenariX X text/account/date, which
  itself distinguishes the April BCV claim, and reconciled the attachment's
  historical identity. Accept pending, no inferred duplicate. Existing qualified
  title and technical fields need no rewrite; the decision supersedes older
  deletion-candidate language without erasing that historical concern.
- Aggregate BCV: root freshly read Radio Miraflores, including the ministerial
  list and the separate Banco de Venezuela payment example. Accept pending.
  Reject optional title/date rewrites: current publication-date chronology and
  qualified aggregate description already state the limits. No technique or
  national percentage is transferred to BCV; no duplicate is established.

- SAIME: root freshly read Efecto Cocuyo and individually viewed Check Point's
  Figure 2 (`ven2.png`, SHA-256
  `b312cf00fd48b839ae3aeab7ad321f04930a89c0d1fd9ceaa2a62976dc00f055`).
  It visibly names SAIME subdomains, contradicting the old no-target-artifact
  finding. Accept pending plus description/source/verification corrections.
  Preserve chronology and low-confidence actor links: the existing 7-August
  publication event should not be relabeled as the 13-August figure or attack.
- ANTV: root freshly read El Pitazo's dated non-operational-site passage;
  PanAm Post fresh retrieval was blocked, so its recovered historical content
  is explicitly carried forward. Accept pending; prior maintenance does not
  establish continuous downtime or disprove a later attack. No content rewrite.
- Movistar: root freshly rendered the official exact-X embed: Not found.
  Reconciled the empty supported-claims array, unrecovered primary content and
  prior unsuccessful archive/corroboration checks. Accept excluded provenance,
  no_incident_described, not a finding of falsity or deletion.

- LeakBase: root opened the exact URL in Chromium (seized-page title) and freshly
  read the full DOJ notice; the owner inspected the exact response body. Accept
  excluded metadata-only provenance, not a falsity finding. No data samples,
  leaked personal records or download links were accessed. Existing cautious
  description is preserved; the new reason makes the admission boundary explicit.

## Final applied outcome

All 15 dedicated owner reports were independently reconciled by Root and applied
in one guarded local transaction. **15 complete / 0 pending follow-ups.** The
JSON decisions are editorial judgments, not automatic research. Archive checkpoint
`127c489` preserves the first five proposals before any follow-up DML.

- Ten records moved from included to pending verification; five to excluded.
  Presidency and CICPC are duplicate exclusions; BANFANB, Movistar and LeakBase
  are excluded because no recoverable source content describes an incident.
- All 360 incidents, 1,411 sources, 717 chronology events and every relationship
  remain. Latest statuses: **332 included / 13 pending / 15 excluded**.
- Exactly 15 incident decisions and current verification recommendations changed.
  Earlier recommendations remain in analyst notes. Four descriptions and one
  title changed; PSUV and SAIME source metadata corrected; Palpitar's start/primary
  date, impact explanation and severity rationale narrowed. No source retirement,
  graph merging, chronology/relationship change, canonical-row change or deletion.
- Twenty hash-keyed English translations were added; all 1,207 prior translations
  remain (1,227 total). Public scope: 332 incidents, 1,307 sources, 655 chronology
  events, 247 linked victims and 80 linked attackers.
- All 46 attached source rows have separate owner dispositions. Fresh access and
  content checks are distinguished from historical audits, including historical
  X checks and unrecovered posts; this is not a claim that all 46 are newly
  accessible or every embedded X post is newly browser-verified.

Validation: first rollback rehearsal caught an ambiguous PL/pgSQL alias and
aborted without persistence; corrected rehearsal passed and ended ROLLBACK.
The same transaction then committed successfully. Repeat application was rejected
by the baseline guard. The read-only validator passed exact approved changes,
all untouched data/old translations, current translation hashes, counts/views,
validated foreign keys and zero dangling/cross-incident evidence references.

One final batch dump (not per row) was exported and clean-restored into the new
`incident_registry_followups_final_restore_20260908_test`. All 16 tables and 13
registry views match exact canonical hashes. Dump:
`local-dumps/prod-full-dump.followups-final-20260908.dump`, SHA-256
`4d7b4a275e19eece1e892276a355b753545c7bd37a1acf71a60bcdf0a3a46801`.
The immutable original and prior scoped/scope-follow-up dump hashes are unchanged.

No deployment, production write, new incident import or application snapshot
replacement occurred. Bilingual duplicate reason-label assertions pass; full
`bun run check` remains blocked by the pre-existing zero-byte
`node_modules/tinyglobby/package.json` (ERR_INVALID_PACKAGE_CONFIG). Production
currency, snapshot integration and full application validation remain separate
release gates; closing this shortlist does not certify every unflagged record anew.
