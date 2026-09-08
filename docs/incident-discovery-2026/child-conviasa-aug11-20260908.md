# Conviasa portal claim — 11 August 2024 child proposal

## Assignment and read boundary

This is one bounded child proposal for parent incident
`ouYF7Tgq8eNV7ELw2xNY7`, with provisional child key
`conviasa-portal-claim-2024-08-11`. It is documentation only: no child ID is
generated and no source is moved. Root makes any final child or migration
decision.

I read `AGENTS.md`, `docs/incident-discovery-2026/atomic-conviasa-20260908.md`,
the existing 2-August child packet, and the row-159 historical source-audit
sections in `docs/incident-audit-report.md` and
`docs/incident-audit-ledger.md`. This packet reuses the browser, archive and
source verification already documented in those packets; it is not a fresh
web visit or a new X verification. No DML, source transfer, new incident,
production action or review of another incident was done.

## Child verdict and atomic scope

**Propose `included / registry_criteria_met` as a qualified, reported
availability incident.** Inclusion records the official report and the
target-specific actor claim; it does not establish that a technical attack
occurred.

Proposed Spanish title:

> Conviasa denunció un nuevo presunto ataque contra su portal el 11 de agosto de 2024; alcance técnico no confirmado

Proposed description:

> El 11 de agosto de 2024, Últimas Noticias reportó que el ministro de Transporte y presidente de Conviasa, Ramón Velásquez Araguayán, denunció un nuevo presunto ataque contra el portal público de Conviasa y afirmó que había sido neutralizado. Ese mismo día, `@White_Hunters` afirmó haber derribado `www.conviasa.aero` y adjuntó una captura Check-Host con timeouts. El 21 de agosto, una nota publicada el 22 informó que Conviasa se había recuperado; es una actualización de recuperación, no un ataque adicional. La evidencia respalda un reporte oficial y un reclamo de actor sobre disponibilidad, pero no confirma DDoS, duración, causa, acceso o pérdida de datos, afectación de vuelos o reservas, sistemas internos ni atribución técnica.

This child contains only the 11-August Conviasa-portal report/claim and its
later recovery update. The recovery is not a third incident. Any statements
about another date, Metro/Metrobus fare or recharge systems, other victims,
or the broad campaign are excluded from this child's description, chronology,
impact and classification.

The scope is in the requested malicious-activity category because an official
report names an attack against an identified public portal and an exact actor
post makes a target-specific availability claim. “Nuevo ataque”,
“neutralizado”, “derribado” and the Anonymous association remain
source-qualified claims. The child is not a confirmed DDoS, compromise or
technically attributed event.

## Proposed child fields

| Field | Proposed value and boundary |
|---|---|
| Child key | `conviasa-portal-claim-2024-08-11` (documentation key only; no row generated) |
| Parent | `ouYF7Tgq8eNV7ELw2xNY7` |
| Registry status | `included`; reason code `registry_criteria_met`, subject to Root's separately authorized migration decision |
| Victim | Existing entity `FUg9wssg_sJRY05J61XmR`, Línea Aérea Conviasa; `https://www.conviasa.aero/`; domain `conviasa.aero`; direct public-portal target |
| Date summary | `publicly_reported_at = 2024-08-11`; `official_statement_date = 2024-08-11`; `attacker_claimed_at = 2024-08-11`; `primary_timeline_date = 2024-08-11`; `probable_start_date = NULL`; date confidence `medium` |
| Date interpretation | 11 August is the official-report and actor-claim anchor, not a proven attack start. Exact actor timestamp is `2024-08-11T00:42:36Z`, equal to `2024-08-10T20:42:36 VET`; retain both raw values and use 11 August as the child anchor. |
| Chronology | `2024-08-11` `update`: minister reported a new attack against the public portal and said it was neutralized. `2024-08-11` `claim`: exact `@White_Hunters` status `1822433419889938745` claimed the portal was down and attached a Check-Host timeout image. `2024-08-21` recovery report (published 2024-08-22) is a later update on this child, not a new incident. |
| Classification | `ENISA_RSIT` v1003, `availability / website_outage_or_take_down`, primary, medium confidence; source `xfrY-R-uSPe_8k_m4cpQh`. This labels a reported/claimed public-site availability condition, not DDoS. |
| Vector | Primary `unknown`; no protocol, volume, botnet, exploit, credential or log evidence. Timeouts and “attack/derribado” wording do not identify DDoS. |
| Impact | Reported/claimed point-in-time availability issue for public portal `www.conviasa.aero`; `service_disrupted = true`, `availability_impacted = true`, `service_availability_impacted = true`, `systems_impacted = true` as bounded reported impact; duration is unknown. No confirmed flight, reservation, user, internal-system, financial, confidentiality, integrity, data-loss, exfiltration or data-exposure impact. |
| Severity | `low`, affected scope `single_system`, functional impact `denial_non_critical`, information impact `unknown`, recoverability `unknown`, critical-service impact `potential`, public-confidence impact `limited`; confidence `medium`. The neutralization/recovery statements do not justify a higher level. |
| Attribution | Preserve `Anonymous` only as a `claimed_actor` label from the ministerial statement and preserve `@White_Hunters` as the exact claiming account. Attribution confidence `medium` for the public claim, not technical attribution; do not equate every alias or claim with a proven operator. |
| Verification | `has_official_statement = true`; strongest child source is the 11-August Últimas Noticias report/recovered reproductions. Missing evidence includes a recoverable first-party statement, historical independent telemetry, visible measurement time, reproducible Check-Host report, duration, mechanism, causal evidence, technical attribution and verifiable operational/data impact. |

## Source-ID allocation

The four expected rows are allocated to this child exactly once. Their
allocations are claim-scoped: repeated reporting of one ministerial statement
is not independent technical confirmation. No 2-August source is allocated to
this child, and no Metro/Metrobus proposition is carried over from a source
that also mentions it.

| Source ID and canonical URL | Historical verification reused | Claim allocated to this child | Limits and exclusions |
|---|---|---|---|
| `8ICFHCJqdlxtuzzeADeDp` — [Últimas Noticias](https://ultimasnoticias.com.ve/noticias/politica/velasquez-araguayan-denuncia-ataque-cibernetico-contra-conviasa-y-sistema-metro/) | Stored as 11-August `media_report`, corroborating, medium. The exact current page was unavailable; the earliest Wayback locator and full contemporary reproductions of the minister statement were inspected in the historical audit. Archive locator: [Wayback 20240812034145](https://web.archive.org/web/20240812034145id_/https://ultimasnoticias.com.ve/noticias/politica/velasquez-araguayan-denuncia-ataque-cibernetico-contra-conviasa-y-sistema-metro/). | Reports the minister's **new** 11-August allegation against the Conviasa portal and his statement that it was neutralized. | Single official-statement lineage; no independent telemetry, cause, mechanism or duration. The source's separate fare/recharge-system material is Metro/Metrobus context and is excluded from this child. |
| `xfrY-R-uSPe_8k_m4cpQh` — [exact `@White_Hunters` status](https://x.com/White_Hunters/status/1822433419889938745) | Stored as exact threat-actor claim, primary, medium. The historical audit visibly rendered the official card and inspected the post, quoted card/video poster and 1144×768 target image; no exact archive was found. | Status `1822433419889938745` claims the Conviasa portal was down and the actor-controlled image names `www.conviasa.aero` and shows visible Check-Host “Connection timed out” results. | Raw timestamp is `2024-08-11T00:42:36Z = 2024-08-10T20:42:36 VET`; image has blank telemetry columns, no visible capture time and no reproducible permanent report target. It establishes claim provenance, not DDoS, cause, continuity, duration or operational impact. |
| `Iia-a2v48UJICHsU3UlN_` — [Agenzia Nova](https://www.agenzianova.com/en/news/venezuela-il-governo-denuncia-nuovi-attacchi-informatici-di-anonymous/) | Stored as 12-August secondary report, corroborating, medium. The stored slug was unavailable; the corrected canonical body and earliest archive were inspected historically. Archive: [Wayback 20240813122911](https://web.archive.org/web/20240813122911id_/https://www.agenzianova.com/en/news/venezuela-il-governo-denuncia-nuovi-attacchi-informatici-di-anonymous/). | Reports the 11-August ministerial statement that the Conviasa portal was attacked again/newly and the attack was neutralized. | Secondary repetition of the same government allegation; no independent measurement. Its cross-date reference and separate Metro effects are excluded and do not alter this child anchor. |
| `Al_U2ME0KUNXLxkOFCb84` — [Orinoco Tribune](https://orinocotribune.com/renowned-hacker-claims-responsibility-for-cyber-attack-against-venezuela-and-cne/) | Stored as 22-August translated/derivative context, low. The complete article, source lineage and archive were inspected historically. Archive: [Wayback 20240823003946](https://web.archive.org/web/20240823003946id_/https://orinocotribune.com/renowned-hacker-claims-responsibility-for-cyber-attack-against-venezuela-and-cne/). | Reports the 11-August Conviasa allegation and a 21-August recovery statement; supports recovery chronology only. | Recovery is not an additional attack. Most of the article concerns a distinct ASTRA/CNE claim and is rejected for Conviasa; unrelated victim, actor and impact material must not enter this child. |

No other source ID belongs to this child. The other parent-graph rows concern a
different date or context and remain outside this source allocation.

## Uncertainty and no-write guardrails

- The official 11-August article is unavailable at its current URL, but the
  historical audit recorded its archive locator and full contemporary
  reproductions. This packet does not treat an HTTP result, snippet or failed
  retrieval as fresh verification.
- The exact actor post and image were visibly inspected in the historical
  audit. The post's UTC time is 11 August 00:42:36, while its Venezuela local
  time is 10 August 20:42:36; the discrepancy is provenance, not a second
  event or a reason to move the child anchor.
- The actor-controlled Check-Host image lacks raw telemetry, baseline,
  visible capture time and a reproducible permanent report. It cannot prove
  DDoS, causality, downtime duration, continuous unavailability or impact
  beyond the displayed claim.
- The ministerial “neutralized” statement and the later 21-August recovery
  statement are report/remediation phases of this child. Recovery is not a
  third attack. Metro/Metrobus fare or recharge effects are a separate scope
  and are not Conviasa impact.
- No source supports database access, exfiltration, data loss/exposure,
  credentials, flight or booking interruption, internal-system compromise,
  user counts, cost, technical mechanism or independent technical attribution.
  “Anonymous” and `@White_Hunters` remain source-qualified public claims.

The proposed status and fields are a guarded editorial recommendation only.
The file performs no database write, source move, merge, deletion, new-record
insertion or production change.
