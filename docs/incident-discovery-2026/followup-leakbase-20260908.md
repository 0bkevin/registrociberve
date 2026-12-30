# LeakBase URL slug — targeted follow-up (8 September 2026)

## Decision

Candidate: `h_NN8qpojaznBv2BaSF-Q` — `URL incautada de LeakBase conserva un
reclamo no verificable sobre “14 M Venezuela Citizen Full Data”`.

| Field | Current local value | Proposed value |
|---|---|---|
| `registry_status` | `included` | `excluded` |
| `registry_reason_code` | `registry_criteria_met` | `no_incident_described` |
| Physical record | retained | retained as excluded provenance |

### Razón propuesta en español

> La URL exacta de LeakBase sólo conserva un slug descriptivo,
> `14-m-venezuela-citizen-full-data`; después de la incautación, la página
> muestra únicamente el banner oficial de incautación y no el hilo, autor,
> publicación, muestra, descarga, campos, procedencia, acceso, exfiltración,
> publicación o impacto. En la inspección no se obtuvo ninguna descarga,
> muestra de datos ni dato personal. La fecha local del 12 de diciembre de
> 2025 es una fecha heredada del registro, no una fecha de publicación
> recuperada. El comunicado del DOJ confirma el cierre e incautación general
> de LeakBase y la preservación de contenido para evidencia, pero no confirma
> la existencia, autenticidad, origen ni impacto del supuesto conjunto
> venezolano. El slug es metadata/procedencia, no una alegación de incidente
> descrita por una fuente recuperable; por ello corresponde `excluded` /
> `no_incident_described`, no `pending_verification`. Se conserva el registro
> y su evidencia histórica sin concluir que el reclamo desaparecido fuera
> falso.

### Proposed English reason

> The exact LeakBase URL preserves only a descriptive slug,
> `14-m-venezuela-citizen-full-data`; after the seizure, the page shows only
> the official seizure banner and not the thread, author, publication, sample,
> download, fields, provenance, access, exfiltration, publication, or impact.
> No download, data sample, or personal data was obtained during the
> inspection. The local 12 December 2025 date is inherited record metadata,
> not a recovered publication date. The DOJ release confirms the general
> shutdown and seizure of LeakBase and preservation of forum content as
> evidence, but does not confirm the existence, authenticity, origin, or impact
> of the alleged Venezuelan dataset. The slug is metadata/provenance, not an
> incident allegation described by a recoverable source; therefore use
> `excluded` / `no_incident_described`, not `pending_verification`. Preserve the
> record and historical evidence without concluding that the vanished claim
> was false.

The distinction is deliberate. A recovered, specific allegation of an
in-scope data theft with weak corroboration could remain
`pending_verification` / `insufficient_evidence`. Here, the alleged dataset
claim is not recoverable as source content; only a descriptive URL slug and a
separate platform-seizure notice remain. Exclusion is an evidence-boundary
decision, not a falsity finding.

No database write, source rewrite, translation write, incident import, merge,
deletion, production action, or deployment was performed by this packet.

## Review scope and method

This was one bounded owner-level follow-up, not a restart of the completed
inventory. I read `AGENTS.md`, `docs/incident-registry-inclusion.md`, and
`docs/incident-discovery-2026/remaining-records-screen-20260908.md`. The
complete incident graph, both attached evidence sources, all source claim and
traceability fields, verification, date summary, chronology, classification,
vector, impact, severity, victim/actor relationships, and related translations
were read with read-only `SELECT` queries against
`incident_registry_scope_followup_20260908_test` in the
`registrociberve-incident-audit` container.

On 2026-09-08 UTC, the exact stored LeakBase URL was fetched directly. It
returned HTTP 200 with the page title `This Website Has Been Seized` and the
seizure-banner HTML/inline image only. No thread body, leak download, sample,
or personal data was accessed. The fresh response body hash was
`7a9e0674e1e03a8ce1e511121aba7a8bc6ef2ccda9e614867e9239e5fa02ba48`. The
source row preserves a 2026-09-04 direct/authenticated-Firecrawl inspection
with hash
`dcaa9185bf587120acf88cb2dc8270d945f68d1ee62e3d0a3b7bcaf2e881a3cc`; both
inspections found the seizure banner, not the historical thread. The hash
difference is preserved as retrieval provenance and is not treated as a
recovered change to the thread.

The prior no-archive/recovered-text audit is carried forward explicitly: no
pre-seizure capture of the exact thread or verified recovered post text was
found. No archive URL is invented from the current seizure page. The DOJ page
was freshly read on 2026-09-08 and the source row's earlier 2026-09-04 full
inspection is preserved; it is context for the seizure, not evidence of the
Venezuelan claim.

## Complete local graph

The target currently contains:

- one incident row, currently `included` / `registry_criteria_met`, whose
  description already says that the original thread cannot be examined and
  that the slug cannot establish author, date, fields, count, origin, access,
  exfiltration, or impact;
- one chronology event, sequence 1, dated `2025-12-12`, `claim` type. Its raw
  description records an inherited local URL/slug and unavailable original
  content; this is provenance and must not be recast as a verified event date;
- two attached sources, detailed below;
- one dataset victim relation, `Conjunto de datos de ciudadanos venezolanos
  (origen no identificado)`, with no website/domain and `data_subject_group`
  role;
- one `Actor desconocido` relation with unknown attribution. It records that
  the author cannot be identified from the surviving slug and seized page;
- one primary low-confidence `undetermined /
  unconfirmed_forum_listing` classification. Its rationale says that only a
  descriptive URL survives;
- one primary `unknown` vector. Its detail says there is no recoverable content
  describing initial access or a technique;
- one impact row with no confirmed exfiltration, data leak, personal data,
  credentials, service disruption, availability, systems, people, or money
  impact. The stored `service_disrupted=false` value is a schema value and is
  not proof of service continuity;
- one severity row with `unknown` severity, all impact dimensions unknown, and
  low confidence; and
- one verification row with `has_official_statement=false`, strongest source
  set to the LeakBase URL, and missing evidence for the original thread,
  author/timestamp, pre-seizure capture, sample/schema/hash/origin,
  independent corroboration, and access/exfiltration/publication/impact.
  Its historical recommendation is a conditional deletion candidate pending
  user approval; that historical wording should not be mistaken for an
  applied deletion.

There are no incident-local translations for the incident, either source,
chronology, classification, vector, impact, severity, or verification. The
related entity translations are preserved and add no incident evidence:

- victim industry: `conjunto de datos ciudadano no identificado` →
  `unidentified citizen dataset`;
- actor profile summary: the Spanish note that no trusted actor was identified
  and the prior captured value was an interface/extraction artifact → its
  English equivalent.

No translation was created in this read-only follow-up. If Root applies the
proposed disposition, add only the hash-keyed English decision explanation
through the normal workflow and preserve both existing entity translations.

## Per-source findings

### Source 1 of 2 — exact LeakBase thread URL

Source row: `2UQdygrRVkCUZj4LGbF3W`
URL: [https://leakbase.la/threads/14-m-venezuela-citizen-full-data.47050](https://leakbase.la/threads/14-m-venezuela-citizen-full-data.47050)

| Field | Finding |
|---|---|
| Access and content | **Fresh, 2026-09-08:** direct retrieval returned HTTP 200, page title `This Website Has Been Seized`, and only the law-enforcement seizure banner/inline image. No original thread, post text, leak download, sample, or personal data was present or accessed. **Historical, 2026-09-04:** the local row records direct and authenticated Firecrawl inspections with the same seizure-banner result; no pre-seizure snapshot was recovered. |
| Publisher and date | Stored publisher: `LeakBase / seizure banner`; `published_at` is null. The raw local note says `2025-12-12 survives only as inherited local record date`; the original publication date is unavailable. The slug itself is URL metadata, not a publication record. |
| Quality | Stored `archive` / `primary` / `low`. The exact URL is useful provenance for what was retained locally and for the current seizure state, but it cannot establish that the thread existed as described or any dataset fact. |
| Archive | `archived_url` is null. Historical no-archive and no-recovered-text findings are carried forward; no archive capture is substituted. |
| Corroboration | None for the alleged Venezuelan dataset. The DOJ notice corroborates only the later LeakBase platform seizure and evidence preservation. No source identifies this thread, its author, its alleged count, its fields, its origin, or any access/exfiltration/impact. |
| Verdict | **Fresh + historical:** the surviving URL proves only that the requested location now exposes a seizure banner and that the registry retained a descriptive slug. It does not describe a recoverable incident or support inclusion/pending as a sourced allegation. |

The fresh and historical response hashes differ, but both retrieved states are
the same evidentiary category: seizure-banner content only. Neither hash is a
hash of the alleged dataset or a thread capture.

### Source 2 of 2 — U.S. Department of Justice seizure notice

Source row: `audit-row284-doj-seizure`
URL: [https://www.justice.gov/opa/pr/united-states-leads-dismantlement-one-worlds-largest-hacker-forums](https://www.justice.gov/opa/pr/united-states-leads-dismantlement-one-worlds-largest-hacker-forums)

| Field | Finding |
|---|---|
| Access and content | **Fresh, 2026-09-08:** the official DOJ press release was opened/read in full. It announces the March 3–4, 2026 international shutdown and seizure of LeakBase and says forum posts and related records were secured for evidence. It does not identify the Venezuelan thread or dataset, and it supplies no sample or target-specific incident evidence. **Historical, 2026-09-04:** the local source row records a full inspection. |
| Publisher and date | U.S. Department of Justice, Office of Public Affairs; press release 26-205; `published_at=2026-03-04`, updated 4 March 2026. |
| Quality | Stored `official_statement` / `context` / `high`. It is authoritative for the platform seizure and its general evidentiary context, not for the existence, authenticity, origin, or impact of this Venezuelan dataset. |
| Archive | `archived_url` is null. The live official page was accessible in the fresh check; no separate archive URL is needed or added to the local row by this packet. |
| Corroboration | Corroborates Source 1's current seizure-banner state and explains why forum content is unavailable. It does not corroborate the URL slug, a 14-million count, Venezuelan provenance, a data leak, or any victim impact. |
| Verdict | **Fresh + historical:** authoritative platform-seizure context only; it cannot convert metadata-only provenance into a described cyber incident. |

## Duplicate and preservation check

The exact LeakBase thread URL appears in only this incident's source rows, and
the target victim ID is not shared by another incident. Other Venezuelan data
claims in the local graph have materially different datasets, actors, source
chains, dates, or scales (for example, a separate approximately 270,000-card
claim and distinct payroll/mining-sector claims). Shared country, data-leak
theme, or the general DOJ seizure notice does not prove event identity. No
duplicate disposition is asserted.

Retain the incident row, both source rows, the chronology/date summary,
victim/actor relations, classification, vector, impact, severity, verification,
provenance fields, and related entity translations even if the status is later
changed. Do not merge it into another Venezuelan dataset claim, move the DOJ
source, or physically delete the historical record without a separate explicit
approval.

## Necessary corrections for Root adjudication (not applied)

Apply only the decision fields in a separately authorized transaction:

```text
incidents.id = 'h_NN8qpojaznBv2BaSF-Q'
registry_status = 'excluded'
registry_reason_code = 'no_incident_described'
registry_reason = [Spanish reason above]
registry_decided_at = 2026-09-08
registry_decided_by = 'Root adjudication after targeted LeakBase follow-up, 2026-09-08'
```

The existing title and description are cautious but still call the slug an
unverifiable “claim.” For provenance precision, revise them only if the
decision is applied:

- Suggested title: `URL incautada de LeakBase conserva un slug descriptivo, sin contenido de incidente verificable`.
- Suggested description: `El registro local conserva la URL https://leakbase.la/threads/14-m-venezuela-citizen-full-data.47050, cuyo slug descriptivo alude a “14 M Venezuela Citizen Full Data” y cuya fecha del 12 de diciembre de 2025 es heredada. El hilo original no fue recuperado; la página exacta sólo muestra el banner de incautación de LeakBase. No se obtuvo descarga, muestra ni dato personal, y no pueden verificarse autor, publicación, campos, conteo, origen, acceso, exfiltración, publicación o impacto. El comunicado del DOJ del 4 de marzo de 2026 confirma la incautación general del foro y la preservación de su contenido, pero no este supuesto conjunto venezolano. Se conserva como procedencia histórica excluida por no describir un incidente recuperable.`

Keep the chronology event as a dated provenance entry, but describe it as an
inherited URL/slug record rather than a verified claim or publication. Keep the
unknown vector, unknown severity, no-confirmed-impact fields, victim/actor
relationships, both sources, historical no-archive/recovered-text notes, and
entity translations. Update the verification recommendation to match the
applied `excluded` / `no_incident_described` decision while preserving the old
conditional-deletion recommendation in the audit trail. Add one hash-keyed
English decision translation only if Root applies the decision. No new source,
download, sample, PII, chronology event, merge, deletion, or production change
is warranted by this follow-up.
