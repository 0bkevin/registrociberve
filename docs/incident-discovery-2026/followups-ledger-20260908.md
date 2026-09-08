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
| `ZERY3QpFnFaM1xKZ0gt0x` — Presidency | `followup_presidency` | Root accepted excluded / duplicate_record; awaiting transaction |
| `IVfFcoFxxwxCkZ9zYcpSj` — PSUV | `followup_psuv` | Root accepted pending / insufficient_evidence; content/media correction; awaiting transaction |
| `ItKOkD4lOVEbH6puUooMj` — CICPC | `followup_cicpc` | Root accepted excluded / duplicate_record; awaiting transaction |
| `VNvbd-yqaglj6w9jKrcrN` — BANFANB | `followup_banfanb` | Root accepted excluded / no_incident_described; not proven duplicate; awaiting transaction |
| `zyDNUoQJEOExpIjuG2rSY` — Palpitar / Noticia y Punto | `followup_palpitar` | Root accepted narrowed pending / insufficient_evidence; awaiting transaction |
| `O740EjEPPUgOUv0LihwoI` — Farmatodo | `followup_farmatodo` | Assigned |
| `6fGx1zfSylVhFQbf8ODGM` — VenApp | `followup_venapp` | Assigned |
| `qkl4sB9dwLXkDRlrWlHfg` — SISGECCOM | `followup_sisgeccom` | Assigned |
| `auiyx7h1shYu4_2vVqrYG` — INPC/BCV | Not assigned | Queued |
| `iDKUp2AqJZ74hN_hRyyTQ` — Patria | Not assigned | Queued |
| `7jYdB8McRD6ph_fz_jilY` — aggregate BCV | Not assigned | Queued |
| `I6-rrPUvtiMBpKpzf8IUp` — SAIME | Not assigned | Queued |
| `tbguardians-antv-2017-07-31` — ANTV | Not assigned | Queued |
| `rmgcCKxmUpw_legsLYCb9` — Movistar | Not assigned | Queued |
| `h_NN8qpojaznBv2BaSF-Q` — LeakBase | Not assigned | Queued |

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

The JSON decisions and content-change manifest are explicit root adjudications,
not automatic research or applied database state. At this checkpoint five owner
reports are reconciled; zero of these 15 database changes have been applied.
