# Presidency duplicate follow-up — 8 September 2026

## Assignment and disposition

- Candidate: `ZERY3QpFnFaM1xKZ0gt0x`
- Canonical comparison only: `IbISe63LmwqifGSslOdws`
- Local read-only database: `incident_registry_scope_followup_20260908_test` in `registrociberve-incident-audit`
- Review boundary: one targeted duplicate adjudication. This is not a second owner assignment or a new broad research pass.
- Current stored status: both records are `included` / `registry_criteria_met`.
- Proposed status: `excluded`
- Proposed reason code: `duplicate_record`
- Proposed decision date/by: `2026-09-08`, Root adjudication after this targeted follow-up
- Database action in this packet: none. No deletion, merge, production write, or new incident is authorized.

### Proposed decision reason

**Español:** `Registro duplicado de IbISe63LmwqifGSslOdws. Las cuatro fuentes adjuntas describen únicamente el mismo episodio de indisponibilidad de presidencia.gob.ve observado el 1 y 2 de agosto de 2024; no hay evidencia de un evento separado el 29 de agosto. Esta fila, sus cuatro fuentes y sus relaciones se conservan para la procedencia. La exclusión solo evita el doble conteo en el registro principal y no significa que las observaciones sean falsas ni que la fila haya sido eliminada.`

**English:** `Duplicate record of IbISe63LmwqifGSslOdws. The four attached sources describe only the same presidencia.gob.ve unavailability episode observed on 1 and 2 August 2024; no evidence supports a separate 29 August event. This row, its four sources, and its relationships are preserved for provenance. Exclusion only prevents double-counting in the main registry and does not mean that the observations are false or that the row was deleted.`

`duplicate_record` is the proposed reason because the underlying July 31–August 2 claim is the same specific alleged cyber event represented by the canonical row. `outside_scope` would be inaccurate, and `insufficient_evidence` would describe the limits of the DDoS/cause claim rather than the decisive duplicate disposition.

## Record and graph comparison

| Field | Candidate `ZERY3QpFnFaM1xKZ0gt0x` | Canonical `IbISe63LmwqifGSslOdws` |
|---|---|---|
| Title | `Registro duplicado: indisponibilidad de presidencia.gob.ve observada entre el 1 y 2 de agosto de 2024` | `Cyber Hunters afirmó haber derribado presidencia.gob.ve; fuentes observaron indisponibilidad, sin DDoS confirmado` |
| Victim relationship | `bEQ_REWa0dSv__iwyjamI`, Presidencia de la República Bolivariana de Venezuela; `presidencia.gob.ve`; `direct_victim` | Exact same victim ID, name, domain, website and role |
| Date summary | `primary_timeline_date` 2024-08-01; `publicly_reported_at` 2024-08-01; `official_statement_date` 2024-08-12; no `probable_start_date` or `attacker_claimed_at` | `primary_timeline_date` and `probable_start_date` 2024-07-31; `publicly_reported_at` and `attacker_claimed_at` 2024-07-31; official statement 2024-08-12 |
| Chronology | One event: CNN Chile's 1 August observation of the same outage | Four events: July 31 Cyber Hunters claim, August 1 ENTER.CO observation, August 2 El Estímulo observation, August 12 VTV statement |
| Sources | 4 | 7 |
| Classification | ENISA_RSIT 1003, `availability / website_outage_or_take_down`, primary, high confidence | Exact same classification and confidence; rationale uses the target outage observations |
| Vector and impact | `unknown`; public portal service disrupted and availability impacted; no data impact | Exact same bounded vector/impact: public portal availability only, no demonstrated data impact |
| Actor relationship | Anonymous, `attributed_actor`, low confidence, media-report basis | Cyber Hunters, `claimed_actor`, medium confidence, direct actor-claim basis |
| Translations | 0 attached rows | 0 attached rows |

The actor difference is an attribution-quality difference inside two records for the same event, not evidence of a second event. The target's description already states that it is not a separate August 29 incident and that its sources do not establish DDoS, technical cause, duration, internal access, or data impact.

## Candidate's four attached source rows

The database's stored source checks below are historical checks recorded on **2026-09-03**. Fresh page checks were performed for this packet on **2026-09-08**. A fresh page being readable does not turn its historical 2024 report into fresh event evidence.

### 1. CNN Chile — `oQGHunudJ8g9BJWidP6FN`

URL: [CNN Chile, “El masivo ataque anunciado por Anonymous contra Nicolás Maduro: sitios oficiales del Gobierno de Venezuela están caídos”](https://www.cnnchile.com/mundo/el-masivo-ataque-anunciado-por-anonymous-contra-nicolas-maduro-sitios-oficiales-del-gobierno-de-venezuela-estan-caidos_20240801/)

- Stored metadata: published 2024-08-01; `media_report`, `primary`, high confidence; strongest source for the candidate. The stored report says CNN observed `presidencia.gob.ve` down at the close of its August 1 edition, attributes that condition to Anonymous, and includes a Presidency Check-Host/developer-tools image. Its two embedded posts are a broad 45-site campaign statement and a solidarity message; neither names Presidency.
- **Historical availability/check (2026-09-03):** complete live article, metadata, embedded X cards, hero and target screenshot were inspected through the recorded authenticated Firecrawl HTTP 200 (10,156 Markdown characters, cache hit). The stored target image was inspected and hash-recorded. The two embedded X statuses (`1818452818748989608`, `1818978794264576064`) were not independently browser-verified because the then-current T3 host was unavailable.
- **Fresh availability/check (2026-09-08):** the browser opened the live page successfully. The current text still says the Presidency site was down at publication time on August 1 and preserves the July 31/August 1 embedded campaign context. Direct fresh attempts to open its X links returned 403/no readable post, so no fresh X content is claimed.
- Quality and limits: contemporaneous, target-specific media observation, but no raw probe history, restoration time, mechanism, DDoS telemetry, or technical attribution. The page supports point-in-time unavailability on August 1, not an August 29 event.
- **Verdict:** supports the same August 1 observation already represented by the canonical row; partial support for an alleged campaign outage; duplicate evidence, not a separate incident.

### 2. Check Point Research — `OQiUG-7Qmotfqi4d34vKx`

URL: [Check Point Research, “Hacktivism’s Role in Political Conflict: The Renewed Campaign of #OpVenezuela”](https://blog.checkpoint.com/research/hacktivisms-role-in-political-conflict-the-renewed-campaign-of-opvenezuela/)

- Stored metadata: published 2024-08-13; `security_research`, `corroborating`, high confidence. The article documents the broad July 31 #OpVenezuela campaign, reproduces actor DDoS claims, and its Figure 1 shows a Presidency Check-Host timeout screenshot. It says collaborating groups targeted Venezuelan government sites including the Presidency, but does not publish independent target telemetry, duration, raw probe data, mitigation, or a separate August 29 event.
- **Historical availability/check (2026-09-03):** complete report and all six substantive figures were inspected. The recorded authenticated Firecrawl extraction returned HTTP 200 (8,507 Markdown characters, cache miss), with the report's archive URL and image hashes preserved.
- **Fresh availability/check (2026-09-08):** the browser opened the live Check Point article successfully. It still dates the campaign to July 31, describes actor claims against more than 45 government websites, and identifies the Presidency among targeted sites. The current text supplies no new target-specific proof or August 29 event.
- Quality and limits: high-quality security-research/campaign analysis, but the Presidency evidence remains an actor-originated screenshot and campaign narrative rather than independent service telemetry.
- **Verdict:** corroborates the canonical July 31–August 2 campaign context only; does not establish a distinct candidate incident.

### 3. El Estímulo — `FR5F9mUenREem0puKctC4`

URL: [El Estímulo, “Anonymous y Cyber Hunters hackean al menos 325 páginas del Gobierno de Maduro”](https://elestimulo.com/elecciones-2024/2024-08-02/anonymous-y-cyber-hunters-hackean-al-menos-325-paginas-del-gobierno-de-maduro/)

- Stored metadata: published 2024-08-02; `media_report`, `corroborating`, high confidence. It names the Presidency among the listed sites, reports that El Estímulo checked the listed pages from inside and outside Venezuela and could not view them at publication, and embeds campaign X posts. It also contains the impossible “31 de agosto” wording on a page published August 2; that is a chronology typo, not evidence of an August 29 event.
- **Historical availability/check (2026-09-03):** complete live page, metadata, four exact X cards and media were inspected through the recorded authenticated Firecrawl HTTP 200 (8,514 Markdown characters, cache miss); the earliest successful Wayback copy from 2024-08-02 was also inspected. The four exact X statuses were visibly rendered in Batch 122, but the stored note records the current T3 host as unavailable at that time.
- **Fresh availability/check (2026-09-08):** the browser opened the live page successfully. It still shows the August 2, 2024 publication time, says the Presidency and other listed portals could not be viewed, and preserves the same “31 de agosto” chronology error. Fresh direct attempts for the embedded X links returned 403/no readable post; no fresh X rendering is claimed.
- Quality and limits: strong contemporaneous independent reachability observation, but no raw probes, exact test time, history, restoration time, or technical cause. Crucially, this exact URL is attached to the canonical row as source `4SqyZRMxzKAruzbKyzLxL`, with the same August 2 publication date and the same substantive observation.
- **Verdict:** decisive exact-source overlap and same-event evidence; it supports the canonical episode and proves no separate August 29 event.

### 4. Resolver / reproduced Publimetro — `T_LpAEHVv9b4I078e7NIh`

URL: [Resolver, “Ciberguerra contra Maduro: 30 millones de ataques por minuto y Cyber Hunters no baja la guardia”](https://www.resolver.se/2024/08/ciberguerra-contra-maduro-30-millones-de-ataques-por-minuto-y-cyber-hunters-no-baja-la-guardia/)

- Stored metadata: Resolver wrapper published 2024-08-13; body credits Ignacio Gómez Villaseñor / Publimetro and retains August 12, 2024 at 15:39; `media_report`, `context`, low confidence. It names the Presidency among many sites allegedly taken down and repeats campaign-wide official figures. It provides no target-specific telemetry and no distinct August 29 event.
- **Historical availability/check (2026-09-03):** complete live article, WordPress REST metadata, copied byline/date, hero and substantive government slide were inspected through the recorded authenticated Firecrawl HTTP 200 (5,627 Markdown characters, cache miss), with media hashes preserved.
- **Fresh availability/check (2026-09-08):** the browser opened the live page successfully. The page still identifies the August 13 wrapper date, credits the August 12 Publimetro article, names the Presidency in the campaign list, and describes the July 31 offensive and aggregate figures. The page's X mentions are not a target-specific fresh post inspection.
- Quality and limits: derivative republication with conflicting wrapper/body dates and broad aggregate claims; it cannot establish the target's mechanism, duration, or a separate event.
- **Verdict:** low-quality context for the same campaign; no independent candidate incident.

## X/browser accounting

The attached candidate rows contain embedded X references but no direct X source row. In line with the source-review rule, direct X content is not treated as freshly verified when the browser cannot load it.

- The CNN article's two embedded X statuses were explicitly recorded as not independently browser-verified in the historical 2026-09-03 audit. Fresh direct access on 2026-09-08 returned 403/no readable post.
- The El Estímulo article's four exact X statuses were historically visibly rendered in Batch 122 on 2026-09-03, and the page itself was historically inspected. Fresh direct access on 2026-09-08 returned 403/no readable post.
- The canonical direct actor row, [White_Hunters status 1818816971137593434](https://x.com/White_Hunters/status/1818816971137593434), was historically visibly rendered on 2026-09-03 with its account, timestamp and two Check-Host/developer-tools attachments inspected. A fresh direct browser request on 2026-09-08 returned 403/no readable post. The historical inspection remains historical evidence and is not represented as a fresh check.

The X limitations do not change the duplicate finding: the decisive identity proof is the exact reused El Estímulo URL, the exact victim/domain, and the matching August 1–2 observations; the X posts add campaign/claim context but do not supply an independent date or target-specific DDoS telemetry.

## Duplicate proof and boundary decision

1. The candidate and canonical row point to the exact same victim primary key `bEQ_REWa0dSv__iwyjamI`, the same organization, the same `presidencia.gob.ve` domain, and the same direct-victim role.
2. The candidate's CNN source reports the portal down on August 1. Its El Estímulo source reports the same portal unavailable on August 2. The canonical chronology already contains those same August 1 and August 2 observations, alongside the July 31 actor claim.
3. The candidate's El Estímulo URL is byte-for-byte the same URL as canonical source `4SqyZRMxzKAruzbKyzLxL`. The current page's publication date and substantive content match the canonical stored source.
4. Check Point and Resolver are later campaign reports that describe the same July 31–August 2 campaign and list the Presidency among many targets. Neither supplies evidence of an August 29 event or target-specific technical data.
5. Both records have the same high-confidence ENISA availability classification, unknown attack vector, public-portal availability impact, and no demonstrated data impact. The candidate's additional Anonymous relationship is a low-confidence media attribution; the canonical's direct Cyber Hunters claim is the stronger source relationship for the same episode.
6. No candidate source, chronology row, date summary, verification field, or fresh page supports a separate 29 August 2024 event. The “31 de agosto” phrase in El Estímulo is an impossible article chronology error and is rejected as an event date.

This is an exact duplicate, not merely a similar title or an unresolved possible overlap. Exclude the candidate from the main registry counts while preserving the candidate record and its evidence graph.

## Proposed exact corrections (for Root adjudication; not applied here)

1. Update only the candidate's registry decision fields to:

   - `registry_status = 'excluded'`
   - `registry_reason_code = 'duplicate_record'`
   - `registry_reason` = the bilingual decision reason above (store Spanish in the decision field; retain the English translation separately if the release workflow requires it)
   - `registry_decided_at = 2026-09-08` (exact adjudication timestamp to be chosen by Root)
   - `registry_decided_by = 'Root adjudication after targeted Presidency duplicate follow-up, 2026-09-08'`

2. Update the candidate verification recommendation by appending, without erasing its prior audit trail: `confirmed_duplicate_of IbISe63LmwqifGSslOdws after individual source review; same 31 July–2 August 2024 episode; no separate 29 August event; preserve all child rows; no deletion or merge.`
3. Append the same confirmed-duplicate result to the canonical verification notes where the current text calls the relationship “probable,” so the earlier decision trail remains visible while the follow-up disposition is unambiguous. Keep the canonical record `included`; do not assign the candidate's low-confidence Anonymous relationship to the canonical row.
4. Preserve all four candidate source rows, including the exact reused El Estímulo URL, all archived URLs and historical access metadata; preserve the victim, actor, classification, vector, chronology and impact rows. Do not add an August 29 chronology event, a new source, or a new incident. No child-row deletion or merge is needed for the exclusion.
5. If the application exposes reason labels, add the bilingual label for this text reason code: `duplicate_record` → `Registro duplicado` / `Duplicate record`. This packet makes no code change.

The proposed correction reduces the public included count by one while retaining a navigable excluded/provenance record. It is not a finding that the underlying outage observation or actor claim was false, and it is not permission to delete either database row.
