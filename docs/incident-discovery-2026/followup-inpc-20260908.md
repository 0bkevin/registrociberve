# INPC/BCV / VenariX — targeted follow-up (8 September 2026)

## Decision for Root adjudication

Candidate: `auiyx7h1shYu4_2vVqrYG` (INPC/BCV claim).

| Field | Current local value | Proposed value |
|---|---|---|
| `registry_status` | `included` | `pending_verification` |
| `registry_reason_code` | `registry_criteria_met` | `insufficient_evidence` |

The exact VenariX post is a specific third-party allegation of potentially
in-scope activity against the INPC/BCV. It proves that the allegation was
published, but it does not prove that Anonymous carried out an attack or that
the INPC/BCV suffered access, alteration, data exposure, an outage, or any
other impact. The only attached image is a BCV/GlorySec card dated 21 April
2024, not an artifact from the 9-August INPC allegation. The Estímulo article
documents a broad August campaign but does not name INPC, BCV, or Banco Central.
Under the current rule this is an alleged in-scope attack with insufficient
support, so it should remain preserved as `pending_verification`, not be
called disproven or deleted.

### Proposed exact reason

**Español**

> La publicación exacta de VenariX en Español (`@_venarixES_`) del 9 de agosto
> de 2024 sólo demuestra que un tercero afirmó que Anonymous había hackeado el
> INPC, calculado por el BCV. No se recuperó una reivindicación primaria de
> Anonymous, un dominio o activo INPC afectado, una declaración del BCV,
> telemetría, medición independiente, método, duración, acceso, alteración,
> datos o impacto. La única imagen adjunta es una tarjeta de VenariX sobre un
> reclamo separado de GlorySec contra el BCV del 21 de abril de 2024; no es
> evidencia del supuesto evento de agosto. El Estímulo documentó una campaña
> general sin mencionar INPC, BCV ni Banco Central. Se conserva como alegación
> potencialmente comprendida en el alcance, pero pasa a `pending_verification`
> por evidencia insuficiente; esto no concluye que el reclamo sea falso.

**English**

> The exact 9-August 2024 VenariX en Español post (`@_venarixES_`) proves only
> that a third party alleged that Anonymous hacked the INPC, which is
> calculated by BCV. No primary Anonymous claim, affected INPC asset or
> domain, BCV statement, telemetry, independent measurement, method, duration,
> access, alteration, data, or impact was recovered. The sole attached image
> is a VenariX card about a separate GlorySec claim against BCV on 21 April
> 2024; it is not evidence of the alleged August event. El Estímulo documented
> a general campaign without naming INPC, BCV, or Banco Central. Preserve this
> as a potentially in-scope allegation, but set `pending_verification` for
> insufficient evidence; this is not a finding that the allegation was false.

The English text is supplied for the normal hash-keyed translation if Root
accepts the proposed decision. It was not inserted into the database here.

## Review boundary and method

This was one targeted INPC/BCV evidence and scope follow-up, not a repeat of
the 360-record audit or a broad discovery pass. I read `AGENTS.md`,
`docs/incident-registry-inclusion.md`, and
`docs/incident-discovery-2026/remaining-records-screen-20260908.md`. I used
only read-only `SELECT` queries through
`docker exec registrociberve-incident-audit psql -XqAt -U postgres -d
incident_registry_scope_followup_20260908_test`.

The complete target graph, verification row, all target-related translations,
and both attached source rows were read locally. No database, source,
incident, merge, deletion, translation, production, deployment, or snapshot
write was made.

The exact [X post](https://x.com/_venarixES_/status/1821886998983921678) was
freshly rendered in real Chromium on 2026-09-08 at approximately 11:32 UTC.
The visible card and its sole image were inspected. The browser rendering,
rather than an HTTP response or status code, is the basis for the current
post-content finding. The second source was not freshly re-audited in this
bounded follow-up; its complete prior inspection is carried forward with its
date and limitations below.

## Complete local graph reviewed

The local target has one incident row, one chronology event, one date summary,
two evidence sources, one victim relationship, one attacker relationship, one
classification, one vector, one impact row, one severity assessment and one
verification row. There is no incident submission row.

| Graph part | Local value and evidence limit |
|---|---|
| Incident | Title: `VenariX reportó un reclamo atribuido a Anonymous contra el INPC/BCV (9 de agosto de 2024)`. The description already records the third-party nature of the claim, the absence of technical evidence, and that the attached card concerns the separate April GlorySec/BCV claim. Its final “candidato de eliminación” wording conflicts with the proposed pending disposition and should be narrowed as described below. |
| Date summary | `publicly_reported_at` and `primary_timeline_date` are `2024-08-09`; `probable_start_date`, `attacker_claimed_at`, and `official_statement_date` are null; date confidence is `low`. |
| Chronology | `JdDjHWvNZF53LINiLCLvj`, sequence 1, event type `publication`, 2024-08-09. It records the VenariX report and states that the attachment belongs to the April case. |
| Victim | `victim-bcv-inpc-platform`: Índice Nacional de Precios al Consumidor / Banco Central de Venezuela; `bcv.org.ve`; government financial/economic-statistics service; `direct_victim`. The relationship preserves the claimed target, not a verified impact. |
| Actor | `Y6U2rKAq9xx95wyOVClM8`: Anonymous; role `suspected_actor`; attribution basis `media_report`; confidence `low`; claim source `_Fp86BTVftQbxT77faVnh`. This preserves VenariX’s attribution, not authenticated operational control. |
| Classification | `bbf657c7-ec11-4d36-bd99-e8214e3b13ad`: primary ENISA `undetermined / unverified_target_claim`, confidence `low`; rationale says only publication of the claim was verified. |
| Vector | `8bf18bc5-037d-4fe6-ba80-e8dbea089af5`: primary `unknown`, confidence `unknown`; the post supplies no DDoS, traffic, vulnerability, access, tool, log, or mitigation detail. |
| Impact | `service_disrupted=false`; no confirmed access, alteration, data exposure, credentials, duration, recovery, persons, systems, money, or operational impact. `affected_system_types` records only the claimed INPC/BCV target. |
| Severity | All stored dimensions are `unknown` with low confidence; the rationale says there is no evidence that the alleged event occurred or had a specific impact. |
| Verification | `has_official_statement=false`; strongest source is the exact X URL. Missing evidence includes a primary Anonymous claim, affected domain/asset, BCV statement, telemetry or independent measurement, method, duration, recovery, access, alteration, and data evidence. Conflicts include the 9-August claim date versus the April date shown by the attachment, and El Estímulo’s omission of INPC/BCV. The current recommendation is a deletion candidate, which should be replaced by pending verification if Root accepts this proposal. |

### Translations

The target incident, its two sources, chronology, classification, vector,
impact, severity, and verification have no attached translation rows. The
complete target-related translation query found two preserved entity
translations only:

| Entity | Field | Spanish | English |
|---|---|---|---|
| `victim-bcv-inpc-platform` | `industry` | `estadísticas económicas` | `economic statistics` |
| `Y6U2rKAq9xx95wyOVClM8` | `profile_summary` | Anonymous profile summary | English summary of Anonymous and claimed #OpVenezuela DDoS activity |

These entity translations add no evidence and must be preserved. If the
decision is later applied, add one English decision explanation through the
normal source-hash workflow; do not rewrite or remove the two existing rows.

## Attached sources

Both source rows were read from the local database. The access timestamps below
are the stored historical checks unless explicitly identified as the fresh
browser check. `archived_url` is null for both rows.

| Source | Complete URL; publisher and publication date | Access and content | Quality | Archive | Corroboration | Verdict |
|---|---|---|---|---|---|---|
| `_Fp86BTVftQbxT77faVnh` — primary X post | [https://x.com/_venarixES_/status/1821886998983921678](https://x.com/_venarixES_/status/1821886998983921678); VenariX en Español / `@_venarixES_`; 2024-08-09 | Stored access `2026-09-04T21:49:41.044219+00:00`; fresh exact-card rendering on 2026-09-08 ~11:32 UTC. The card visibly identifies the account and handle, shows `8:31 AM · Aug 9, 2024`, says `#Anonymous #hackea` the Venezuelan INPC and links it to BCV, shows the account as suspended, and has one attached image. The image rendered from [the X media URL](https://pbs.twimg.com/media/GUikA9mXoAEysOQ?format=webp&name=medium) is a BCV/GlorySec card dated April 21, 2024, labeled “unauthorized access”; it does not show INPC or an August event. The historical row preserves the 486×686 PNG artifact hash `3c40a08366280b4c1212cb1e3d3f6618c13ddda3c878e722846d669c269b3415`. | Stored `security_research` / `primary` / `low`: high for provenance of what VenariX published and low for occurrence, attribution, method, causality, or impact. | `archived_url: null`; live X card and media were accessible during the fresh browser inspection. The stored hash is a historical inspection artifact, not an archive URL. | No primary Anonymous artifact, BCV statement, technical telemetry, independent availability measurement, or other target-specific corroboration was recovered. | Confirms a dated, specific third-party INPC/BCV allegation and the separate April attachment; it does not establish a cyber incident. Preserve as primary provenance; it supports pending verification, not inclusion as a proven event. |
| `m8u2usc58Vu-vCa96x-H1` — campaign context | [https://elestimulo.com/elecciones-2024/2024-08-02/anonymous-y-cyber-hunters-hackean-al-menos-325-paginas-del-gobierno-de-maduro/](https://elestimulo.com/elecciones-2024/2024-08-02/anonymous-y-cyber-hunters-hackean-al-menos-325-paginas-del-gobierno-de-maduro/); El Estímulo; 2024-08-02 | Stored access `2026-09-04T21:49:41.044219+00:00`; the complete exact-page/authenticated extraction of 8,698 characters was inspected historically. It reports a broad Anonymous/Cyber Hunters campaign and names several sites, but the stored check found zero occurrences of `INPC`, `BCV`, or `Banco Central`. No new article re-audit was performed here. | Stored `media_report` / `context` / `low`: secondary campaign reporting, useful for context but not target-specific support. | `archived_url: null`; the historical live-page extraction is preserved in source metadata, not as an archive capture. | It provides no target-specific corroboration for INPC/BCV; its omission of those names is an explicit limitation. | Campaign context only. It cannot corroborate the 9-August INPC/BCV claim, the April attachment, Anonymous attribution, or any technical impact. |

## Duplication and related-claim boundary

The target graph and its existing verification notes distinguish this 9-August
INPC report from the separate BCV/GlorySec April card and from other BCV claims
dated 13 and 17 August. The local database also has an aggregate BCV campaign
record and other dated BCV records, but those were not re-audited in this
bounded follow-up. Different dates, claimant contexts, exact posts, and
attachments are not by themselves a canonical identity proof.

No duplicate, merge, source transfer, or deletion is recommended. A shared BCV
target, the same broad August campaign, or an image/card referring to GlorySec
does not prove that the records describe one event. Keep this row and its
sources and graph relationships physically preserved even if Root changes its
registry status. Pending verification is an evidence disposition, not a
finding that the allegation was false.

## Necessary content corrections (proposed, no write)

The current title, date, source titles, chronology date, target relationship,
unknown vector, and no-confirmed-impact fields are already suitably qualified.
Only these narrow corrections are needed if Root accepts the proposed status:

1. Change the incident decision to `pending_verification` /
   `insufficient_evidence`, with the Spanish reason above and its English
   translation through the normal workflow.
2. In the incident description, replace the final sentence
   `Se conserva como reclamo de tercero no verificado y candidato de
   eliminación, no como DDoS confirmado.` with:

   > Se conserva como alegación de tercero no verificada, pendiente de
   > verificación por evidencia insuficiente; no como DDoS confirmado ni como
   > un hecho probado.

3. Change `incident_verifications.review_recommendation` from
   `deletion_candidate_third_party_target_claim_only; retain pending explicit
   approval with no confirmed cyber incident` to a pending-verification
   recommendation, preserving the missing/conflicting evidence lists.

Do not change the source URLs, source dates, attachment relationship, April
GlorySec/BCV distinction, actor attribution to low-confidence claimed context,
victim relationship, chronology, classifications, vector, impacts, severity,
or the two existing entity translations. No database write was performed in
this packet; Root must reconcile before any separately authorized transaction.
