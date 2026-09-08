# COFAVIC — atomic December child review (8 September 2026)

## Decision for Root adjudication

**Accepted as one atomic child proposal, with corrections.** This is a proposal
for exactly one child; it is not a database insertion or a decision on the
March episode. The proposed stable key is
`cofavic-web-attack-2016-12-20`, with aggregate parent
`Fa_h1SB76ewehMBM1payZ`.

| Field | Proposed child value |
|---|---|
| `registry_status` | `pending_verification` |
| `registry_reason_code` | `insufficient_evidence` |
| Event/primary date | `2016-12-20`; retrospective claim, low date confidence |
| Report/publication date | `2017-03-29`; Front Line Defenders publication, not the event date |
| Vector | `unknown` |
| Impact | Unknown; no December availability, duration, access, data or recovery effect established |
| Actor | Unknown; the reported retaliation is a qualified motive, not attribution |

The evidence supports preserving a specific, dated in-scope cyberattack
allegation, but it is not sufficient for `included`. Front Line Defenders (FLD)
is the only stored source that specifically dates the alleged episode to 20
December 2016, and it reports the event retrospectively on 29 March 2017. No
contemporary primary COFAVIC statement, technical artifact, independent
corroboration, method, actor, duration, public-availability measurement,
internal-access evidence or data-impact evidence was found. `pending_verification`
preserves the allegation without inheriting the March episode's support.

The Spanish FLD wording says the December episode was **believed** to be
retaliation for COFAVIC's 9 December report. The parallel English page uses a
stronger formulation, but it is a translation of the same institutional case,
not an independent confirmation; the Spanish qualification controls.

## Scope and method

This was one bounded December-child review of parent
`Fa_h1SB76ewehMBM1payZ`, not a March audit or a new discovery pass. The complete
parent incident, date summary, four chronology rows, seven source rows, victim
and actor links/entities, classification, vector, impact, severity,
verification, translations and side-table metadata were read with read-only
`SELECT` queries against database
`incident_registry_scope_followup_20260908_test` in the
`registrociberve-incident-audit` Docker container. The exact assigned owner
context is Luna/xhigh; a Fast service-tier selector was not exposed, so no Fast
selection is claimed.

The all-360 identity/URL scan was limited to COFAVIC identity, date and exact
source overlap. It did not reopen comparator records or audit March sources.
No database write, source transfer, source rewrite, child insertion, deletion,
merge, production action or deployment was performed. The prior source audit is
carried forward where explicitly labeled below; no mandatory new research was
needed to preserve this evidence-bounded pending proposal.

## Proposed child identity and safe content

Proposed Spanish title:

> Front Line Defenders registró un ataque similar contra el sitio web de COFAVIC (20 de diciembre de 2016)

Proposed Spanish description:

> Front Line Defenders informó retrospectivamente que el sitio web de COFAVIC sufrió un ataque similar el 20 de diciembre de 2016. La página institucional, publicada el 29 de marzo de 2017, señaló que se creía que el episodio había sido una represalia por un informe de COFAVIC del 9 de diciembre. No se encontró una fuente primaria contemporánea independiente ni evidencia pública del método, actor, duración, disponibilidad pública, acceso interno o impacto sobre datos. La pérdida de acceso administrativo y la recuperación tras aproximadamente cuatro horas corresponden al episodio separado de marzo de 2017 y no se trasladan a este registro.

This wording attributes the event to FLD, keeps the motive explicitly
qualified, and prevents the aggregate's March evidence or four-hour figure from
being presented as December evidence. It does not claim that a method, actor,
compromise, public outage or data effect was established.

## Date and chronology correction

The dates must remain separate:

| Date field/event | Child treatment | Reason |
|---|---|---|
| `2016-12-20` | `primary_timeline_date`; one `claim` chronology event | This is the date FLD retrospectively assigns to the alleged December attack. It is not independently confirmed. |
| `2017-03-29` | `publicly_reported_at` and source `published_at`; report/disclosure date only | This is when FLD published the case. It must not become the attack date. |
| `probable_start_date` | null | No start time or interval is reported. |
| `official_statement_date` | null | No December COFAVIC statement is stored. |
| `attacker_claimed_at` | null | No actor claim is stored for December. |

The existing parent claim chronology row
`bhW5ra8IVjQc3znG6MnzQ` is the correct provenance for the child proposal. Its
raw date text should continue to say that FLD published on 29 March and
reported the 20 December event retrospectively. If a future migration copies
the parent's 29 March disclosure row for lineage, it must be a publication
event only, never a second attack or a second child. The 20 March date, the
official COFAVIC X status, the remediation wording and the approximately
four-hour administrative recovery are March-only material and were not audited
again here.

The separate March record is supported as a distinct occurrence only for this
identity/granularity check: the official March wording calls it the second
attack in less than three months. The 90-day separation and that source-reported
ordinal establish why the December claim is not silently folded into March;
they do not establish continuity, common operation, common method or common
attribution.

## Proposed child graph fields

### Victim and actor

Reuse the existing direct-victim entity and identity without creating a new
entity:

- victim ID `Yz4N0BjBXaELYh0K6-Xyx`;
- COFAVIC (Comité de Familiares de Víctimas de los Sucesos de Febrero-Marzo de
  1989), `https://cofavic.org`, domain `cofavic.org`;
- `victim_kind=organization`, `organization_type=non_profit`,
  `incident_victim_role=direct_victim`, `criticality=important`,
  `public_service=false`.

Do not assign an actor based on the qualified retaliation wording or March
campaign context. If the child schema requires an actor edge, reuse the
unknown-actor entity `UFclUDqtixWulbmulGaQ-` with unknown attribution and no
claim source; do not turn the motive into attribution.

### Classification, vector, impact and severity

Do not copy the parent's primary `availability /
website_outage_or_take_down` classification, because its source is the March
COFAVIC status and its impact details are not December evidence. If a child
classification is required, use a low-confidence
`ENISA_RSIT 1003 / undetermined / unconfirmed_retrospective_attack_claim`
classification whose rationale says that FLD preserves a dated attack claim
but does not establish a technical effect. A classification should not be
read as a technical finding.

Use primary vector `unknown`, with detail that no protocol, traffic pattern,
exploit, credential, malware, access method or other mechanism is reported.

The impact graph must be child-local and unknown:

- no confirmed availability, confidentiality, integrity, data, people,
  systems or financial impact;
- no `estimated_downtime_hours` and no December recovery duration;
- no exfiltration, leak, credential, record-count or affected-person claim;
- no March administrative-access recovery or public-outage figure copied into
  this child.

If the schema requires `service_disrupted=false`, retain that required boolean
only as “not established,” not as proof that the site was available. All
substantive impact dimensions remain null/unknown, and affected-system arrays
should not add unsupported December effects. Severity should be recomputed for
the child as `unknown` with low confidence; the parent's low/minimal March
assessment must not be inherited.

Verification should be child-local: `has_official_statement=false`, strongest
source URL the Spanish FLD page, `review_recommendation=retain_with_corrections`,
and missing evidence covering a contemporaneous primary statement, independent
corroboration, technical artifact/log, method/vector, actor/attribution,
duration or availability measurement, recovery, internal access and data
impact.

## Exact source allocation and complete source metadata

Only these two existing source rows are allocated to the December child. The
allocation is claim-scoped: it does not transfer or delete the parent rows, and
the March-only sources are not copied here.

### 1. Spanish FLD — decisive dated retrospective source

| Metadata | Stored value |
|---|---|
| Source ID | `HxhqfQQJHdDKuG1goV4nY` |
| Parent/display order | `Fa_h1SB76ewehMBM1payZ` / `1` |
| Canonical URL | `https://www.frontlinedefenders.org/es/case/cyber-attack-comite-de-familiares-de-las-victimas` |
| Title / publisher | `Cyber-ataque contra COFAVIC` / Front Line Defenders |
| Publication | `2017-03-29`; raw: `Fecha visible: 29 de marzo de 2017` |
| Access | `2026-08-31T02:10:00.659338+00:00`; raw: `2026-08-31 UTC: propietario Luna y raíz renderizaron la página completa y los pasajes de ambos eventos`; historical audit, not fresh X verification |
| Stored source metadata | `source_category=public_record`; `evidence_purpose=corroborating`; `confidence_level=high`; `language=es`; `news_scope=null`; `archived_url=null` |
| Stored supported claims | FLD reports the March attack and approximately four-hour administrative recovery; records a similar attack on 20 December 2016 and qualifies the retaliation motive as a belief; places March in the CIDH 161st-session context. |
| Stored traceability | Spanish institutional FLD page; English version is a parallel translation, not independent corroboration; no telemetry, logs or forensic report; Spanish uses `se cree` for the December motive. |
| Stored uncertainty | Strong institutional account, but no forensic proof of method, operator, exact public unavailability or data impact; December motivation is a qualified belief. |
| Stored relevance | Most detailed institutional source for both episodes and March recovery; for this child, allocate only the dated December report and its qualified motive. |
| Stored timestamps | `created_at=2026-06-20T14:56:47.14827+00:00`; `updated_at=2026-08-31T02:10:00.659338+00:00`. |

For the child copy/relation, narrow `supported_claims` to: “FLD informó
retrospectivamente que el sitio de COFAVIC sufrió un ataque similar el 20 de
diciembre de 2016; señaló como creencia que pudo ser una represalia por el
informe del 9 de diciembre.” Do not carry the March attack, four-hour recovery,
or 161st-session details as December support.

**Source verdict:** supports publication of a specific, dated December
allegation; partial support for occurrence; does not establish mechanism,
attribution, public outage or data impact.

### 2. English FLD — parallel translation, not independent corroboration

| Metadata | Stored value |
|---|---|
| Source ID | `JOVnywyXDZhpxPwwMmPe0` |
| Parent/display order | `Fa_h1SB76ewehMBM1payZ` / `2` |
| Canonical URL | `https://www.frontlinedefenders.org/en/case/cyber-attack-comite-de-familiares-de-las-victimas` |
| Title / publisher | `Cyber-attack on Comité de Familiares de Víctimas de los Sucesos de Febrero-Marzo de 1989 - COFAVIC` / Front Line Defenders |
| Publication | `2017-03-29`; raw: `Visible date: 29 March 2017` |
| Access | `2026-08-31T02:10:00.659338+00:00`; raw: `2026-08-31 UTC: propietario Luna y raíz renderizaron la versión inglesa completa`; historical audit, not fresh X verification |
| Stored source metadata | `source_category=public_record`; `evidence_purpose=context`; `confidence_level=medium`; `language=en`; `news_scope=null`; `archived_url=null` |
| Stored supported claims | Parallel English FLD case for the 20 December 2016 and 20 March 2017 episodes; repeats administrative-access loss/recovery after approximately four hours and March CIDH context. |
| Stored traceability | Institutional FLD parallel translation; not independent corroboration; English uses stronger retaliation wording than Spanish, while the canonical record preserves the Spanish caution. |
| Stored uncertainty | Adds no independence or technical evidence; the stronger English motive wording does not override Spanish `se cree`. |
| Stored relevance | Linguistic traceability and wording comparison only; not a second confirmation. |
| Stored timestamps | `created_at=2026-06-20T14:56:47.14827+00:00`; `updated_at=2026-08-31T02:10:00.659338+00:00`. |

For the child, narrow `supported_claims` to the same December claim as the
Spanish row and label the row dependent/parallel. Do not count these two
language rows as two independent confirmations and do not use the stronger
English motive wording.

**Source verdict:** supports parallel publication of the FLD December claim;
not independent corroboration and not technical proof.

No exact December X source is needed or allocated. The existing exact COFAVIC X
row (`audit-src-cofavic-x-843907585304616960`) is March-only. No new X browser
inspection is claimed or required for this December decision.

## Sources deliberately excluded from this child

The following parent sources concern the March episode or broader context and
must not be allocated as December proof:

- `kkGf9hX6d_TlPDrjRnzKL` (PROVEA): body/date anomaly and exact COFAVIC status
  concern 20 March 2017.
- `audit-src-cofavic-joint-2017-03-21`: contemporaneous March NGO letter about
  suspension and return online.
- `TMLOAcF0GaLgg2G1q-ytL` (IPYS): 10 March context, before the March event;
  unavailable target-specific body and not evidence of December.
- `audit-src-cofavic-x-843907585304616960`: exact official March X status.
- `audit-src-cofavic-cidh-2017`: derivative CIDH/OEA March-session context.

This allocation avoids turning campaign context, a later report, a source-date
anomaly or March recovery into December evidence. The parent rows remain
preserved as audit provenance until any authorized split is independently
validated.

## Historical audit status

The FLD page inspections above are explicitly **historical audit carry-forward,
not fresh X verification**. They were recorded on 31 August 2026 in the parent
source metadata. No HTTP status, search snippet or X availability is used as
evidence here. There is no mandatory new research: the preserved institutional
claim is sufficient to define one atomic pending child, while its missing
evidence is recorded rather than filled by inference.

No March source was re-audited. March facts were read only as necessary to
prevent date/source contamination in the December child.

## Duplicate and preservation check

A read-only scan across all 360 incidents found only the aggregate parent in
incident title/description searches for COFAVIC. The only COFAVIC victim/domain
link is the parent link to `Yz4N0BjBXaELYh0K6-Xyx`, and both exact FLD URLs occur
only on the parent. No second COFAVIC identity or exact source owner was found.
This is an identity/overlap check, not a re-audit of comparators.

The child is distinct from the March episode because it has a separate event
date and is the earlier episode that the victim later described as a second
attack in less than three months. It is not a source-language duplicate, a
campaign peer or a new record per article.

The parent currently remains `included / registry_criteria_met` with all seven
sources, four chronology rows, victim/unknown-actor links, classification,
vector, impact, severity, verification and two unrelated entity translations
preserved. No `incident_submissions` or `record_correction_reports` row is
attached to the parent. Any later split must preserve those rows and exclude
the aggregate from public counting only after both children are present and
validated; no deletion or source merge is proposed here.

## Implementation guardrails (not executed)

If Root later authorizes a guarded migration:

1. Create exactly `cofavic-web-attack-2016-12-20` as the December child; do not
   create a child for the March event in this packet.
2. Set it to `pending_verification / insufficient_evidence`, use the safe
   claim-aware title/description above, and keep event date 20 December
   separate from FLD's 29 March publication date.
3. Reuse the COFAVIC victim entity and unknown actor treatment; do not infer an
   operator or retaliation as fact.
4. Allocate only `HxhqfQQJHdDKuG1goV4nY` and `JOVnywyXDZhpxPwwMmPe0`, with
   child-scoped supported-claims text. Do not allocate the March X or March
   context rows, and do not count Spanish/English as independent corroborators.
5. Keep vector and impact unknown, preserve all parent evidence and historical
   audit labels, and retire the aggregate only in a later authorized action
   after both atomic children are independently validated.

No DML, source rewrite, child insertion, production action, deployment or
additional research was performed by this review.
