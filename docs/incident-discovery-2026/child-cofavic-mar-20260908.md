# Proposed atomic child — COFAVIC — 20 March 2017

**Child key:** `COFAVIC20March2017`
**Proposed ID:** `cofavic-web-attack-2017-03-20`
**Parent:** `Fa_h1SB76ewehMBM1payZ`
**Review date:** 2026-09-08

## Scope and disposition

This is a bounded validation of exactly the March 20, 2017 child proposed from
the dated parent aggregate. It does not audit, decide, or redistribute the
December 20, 2016 episode. The parent currently remains the only stored
COFAVIC record in the local database; this child is a proposal for Root's
adjudication, not a created row.

**Recommendation: approve with corrections as `included / registry_criteria_met`.**
The official victim statement, contemporaneous nine-NGO communication and
institutional reporting support a claim-scoped March incident involving
temporary portal unavailability. Inclusion records the supported public claim;
it does not establish a technical compromise, method, actor, four-hour public
downtime, internal-system access, or data impact.

The read-only source and relationship graph was inspected in
`registrociberve-incident-audit`, database
`incident_registry_scope_followup_20260908_test`, user `postgres`. The parent
row is currently `included / registry_criteria_met`; it has one victim edge,
one availability classification, unknown vector, one impact row, one unknown
actor edge, one verification row, four chronology rows, and seven evidence
rows. There is no dedicated parent-child relation table in the inspected
graph. No DML, source import, source deletion/merge, child creation, or
production action was performed.

## Corrected child fields

| Field | Proposed value and boundary |
|---|---|
| Title | **COFAVIC reportó un ataque contra su sitio web y una inhabilitación temporal (20 de marzo de 2017)** |
| Description | El 20 de marzo de 2017, la cuenta oficial de COFAVIC informó que su sitio web había sido atacado por segunda vez en menos de tres meses, quedó temporalmente inhabilitado y estaba en restauración. Front Line Defenders informó que el personal no podía ver ni administrar el portal y que recuperó el acceso administrativo tras aproximadamente cuatro horas con ayuda de especialistas en seguridad digital. Una comunicación contemporánea de nueve ONG dijo que el portal se suspendió varias horas y volvió en línea después de controlar el episodio y resguardar la información. No se identificaron públicamente el método, el operador, el acceso a sistemas internos, una medición independiente de la indisponibilidad pública ni un impacto sobre datos. |
| Event date | `2017-03-20`; retain the exact official timestamp `2017-03-20T19:30:22Z` (`3:30 p.m. VET`). The visible PROVEA date `2017-03-15` is a publication-metadata anomaly, not the attack date. |
| Date summary | `primary_timeline_date=2017-03-20`, `official_statement_date=2017-03-20`, `publicly_reported_at=2017-03-20`, date confidence `high`; no probable start date inferred. |
| Status | `included / registry_criteria_met`, with the title/description and source-level limits in this memo retained. |
| Victim | COFAVIC, direct victim; `cofavic.org` (`Yz4N0BjBXaELYh0K6-Xyx` in the parent graph). |
| Classification | ENISA_RSIT `1003`: `availability / website_outage_or_take_down`, high confidence, based on the official COFAVIC statement and corroborating portal suspension/return reports. |
| Vector | `unknown` / unknown confidence. Do not infer DDoS, exploitation, malware, credential theft, or any other mechanism. |
| Impact | Availability/service disruption is source-reported. Affected surfaces are the public website and administrative portal access. The approximately four hours refer to administrative-access recovery, not measured public downtime; the joint letter says several hours without an exact duration. Confidentiality, integrity, and data impact remain unknown; no exfiltration, leakage, internal access, or altered data is established. |
| Actor/attribution | Unknown. The March campaign context does not identify an operator or common cause. |
| Verification | `has_official_statement=true`; strongest URL is the exact COFAVIC X status below. Keep recommendation `retain_with_corrections` for the child’s claim-aware wording and evidence limits. |

## Exact March source allocation

These allocations are scoped to claims about the March 20 episode. The Front
Line pages cover both dated episodes, but their December statements are not
being re-audited or imported into this child. The two language rows are one
institutional source lineage, not two independent confirmations.

| Evidence ID | Allocation | Supported March claim | Limit to preserve |
|---|---|---|---|
| `audit-src-cofavic-x-843907585304616960` | Primary; official COFAVIC status; high | The victim’s official account reported a second attack in less than three months, temporary page disablement, and restoration work. Exact status date/time: March 20, 2017, 3:30 p.m. VET / 19:30:22Z. | Establishes a public victim statement, date, and reported temporary effect—not mechanism, actor, four-hour duration, internal access, motive, or data impact. |
| `HxhqfQQJHdDKuG1goV4nY` | Substantive corroboration; Front Line Defenders Spanish; high | Reports the March attack, inability to view or administer the portal, and recovery of administrative access after approximately four hours with digital-security specialists. | Institutional reporting, not telemetry or forensic proof; four hours is administrative-access recovery, not public downtime. Scope this row to March claims for this child. |
| `JOVnywyXDZhpxPwwMmPe0` | Dependent language context; Front Line Defenders English; medium | Parallel English presentation of the March attack, administrative-access loss and approximately four-hour recovery. | Translation/parallel page, not independent corroboration. Retain for linguistic traceability; do not count it as a second confirmation or let its stronger wording about December alter this child. |
| `kkGf9hX6d_TlPDrjRnzKL` | Corroboration; PROVEA; medium | Its body preserves the exact COFAVIC status reporting the March 20 attack, second-attack wording, temporary disablement and restoration. | Visible metadata says published `2017-03-15` (modified 2022-01-25), before the March 20 event. Preserve the anomaly and do not use March 15 as the incident date; it adds no proof of method, actor, four hours, or data impact. |
| `audit-src-cofavic-joint-2017-03-21` | Independent contemporaneous corroboration; nine-NGO letter; high | Letter dated March 21 (PDF created March 22) reports the portal attack on March 20, suspension for several hours, and return online after the episode was controlled and information safeguarded. | No telemetry or exact duration. “Safeguarded the information” is a reported measure/result, not forensic proof that no access or exposure occurred. |
| `TMLOAcF0GaLgg2G1q-ytL` | Campaign context only; IPYS Venezuela; low | Dated March 10, it documents the broader wave of reported attacks against Venezuelan media/NGO web platforms before the COFAVIC episode. | Predates March 20 and cannot prove this target-specific event, method, actor, duration, or impact. Its body was not accessible in the carried-forward audit. |
| `audit-src-cofavic-cidh-2017` | Institutional context only; CIDH/OEA; high | CIDH/OEA records information about the COFAVIC cyberattack in the context of the 161st session and reports of organizations attacked between March 7–17. | Derivative context for this incident (the cited passage points to Front Line Defenders); it does not independently establish the March method, four hours, actor, or data impact. |

The parent’s March remediation row is `ie5-oDioMxz57UTliy85j`; its claim row
is `oIsijjnQv3VW-fmDjQ_99`. The parent disclosure row
`wIz5Wq2gMDZkAs39uFC8x` is a March 29 publication/reporting event, not a third
attack. If chronology is copied for this child, retain the March 20 claim and
remediation rows, and label March 29 as disclosure only.

## Audit carry-forward and Root guardrails

The exact X card, both Front Line pages, PROVEA page/date anomaly, joint-NGO
PDF, CIDH/OEA passage, and IPYS interposition are carried forward from the
completed historical source audit referenced by the parent note. This packet
does not claim a fresh X fetch, current X availability, or new source content.

Keep the March child separate from the December child. Shared bilingual Front
Line URLs are source reuse with child-scoped claims, not duplicate events.
Likewise, shared PROVEA and joint-NGO URLs on other March victim records are
campaign/reporting overlap only; they do not merge COFAVIC with Acción
Solidaria, Caraota Digital, El Pitazo, PROVEA, Correo del Caroní, or the CEV.

Root should adjudicate creation and final status, and only after both atomic
children are independently validated decide whether to retire the aggregate as
preserved `excluded / duplicate_record` context. This memo recommends no
database or production change.
