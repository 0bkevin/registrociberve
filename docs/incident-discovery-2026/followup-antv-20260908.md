# ANTV / The Binary Guardians — targeted follow-up (8 September 2026)

## Decision

Candidate: `tbguardians-antv-2017-07-31` (audit row 36).

| Field | Current local value | Proposed value |
|---|---|---|
| `registry_status` | `included` | `pending_verification` |
| `registry_reason_code` | `registry_criteria_met` | `insufficient_evidence` |
| `registry_decided_at/by` | 2026-09-08 / user-approved scope decision implemented by Root | Root adjudication after this targeted follow-up, 2026-09-08 |

### Proposed decision reason — Español

> PanAm Post publicó el 31 de julio de 2017 una alegación específica que incluyó
> “ANTV” entre portales supuestamente hackeados o inaccesibles y es la única
> fuente que nombra el objetivo. Sin embargo, no identifica el dominio, aporta
> captura o artefacto, enlaza una reclamación exacta del actor, ofrece una
> medición de disponibilidad o tiene confirmación de ANTV o corroboración
> independiente. El Pitazo documentó que la página de ANTV no estaba operativa
> y mostró `antv.gob.ve` con “Sitio en mantenimiento” el 11 de diciembre de
> 2016; esto es una explicación alternativa fuerte, pero no prueba una caída
> continua ni descarta un ataque distinto el 31 de julio de 2017. Se conserva
> como alegación potencialmente comprendida en el alcance, pendiente de
> verificación; no confirma ni califica de falsa el ataque.

### English companion / translation to add if applied

> PanAm Post published a specific allegation on 31 July 2017 that included
> “ANTV” among allegedly hacked or inaccessible portals and is the only source
> naming this target. It does not identify the domain, provide a capture or
> artifact, link an exact actor claim, supply an availability measurement, or
> provide an ANTV statement or independent corroboration. El Pitazo documented
> that ANTV’s website was not operational and showed `antv.gob.ve` with “Sitio
> en mantenimiento” on 11 December 2016; this is a strong alternative
> explanation, but it does not prove continuous downtime or rule out a distinct
> attack on 31 July 2017. Retain this as a potentially in-scope allegation
> pending verification; it neither confirms nor declares the attack false.

This is not `excluded` / `outside_scope`: the contemporary PanAm Post report is
a specific allegation of potentially in-scope malicious technical activity
against a named target. It is not `included` under the clarified rule because
the evidence establishes publication of the allegation, not that ANTV was
accessed, altered, defaced, made unavailable by an attack, or otherwise
affected. `pending_verification` preserves that distinction. The 2016
maintenance report is relevant contradiction, not proof of uninterrupted
downtime and not proof that a 2017 attack could not have occurred.

No database write, source rewrite, incident import, merge, deletion,
relationship change, translation write, production action, or deployment was
performed by this packet.

## Review scope and method

This was one bounded owner-level follow-up, not a restart of the completed
360-record audit. I read `AGENTS.md`,
`docs/incident-registry-inclusion.md`, and
`docs/incident-discovery-2026/remaining-records-screen-20260908.md`. The
complete target graph, all four evidence sources, all source claim/traceability
fields, verification, date summary, chronology, classifications, vectors,
impact, severity, victim/actor relationships, and translations were read with
read-only `SELECT` queries against
`incident_registry_scope_followup_20260908_test` in the
`registrociberve-incident-audit` container.

The decisive PanAm Post page and the El Pitazo page were freshly inspected with
the web browser on 2026-09-08 UTC. The PanAm Post URL rendered an access block
and no article body was available in the fresh check; no status-only result was
treated as event evidence. The El Pitazo article body rendered and its text
states that the ANTV website was not operational. Its embedded chronology image
timed out when opened in the fresh check, so the stored prior audit’s rendered
inspection of the image showing `antv.gob.ve` and “Sitio en mantenimiento” is
explicitly carried forward as historical evidence. The previous full source
audit is likewise carried forward for Espacio Público, Freedom House, and the
recovered PanAm Post text/mirrors where stated below. No new X post/embed check
was needed for this target; the prior audit’s exact actor-state inspection is
not represented as a fresh check here.

## Complete local graph read

The target currently contains:

- one incident row, `included` / `registry_criteria_met`, with a
  claim-qualified title and description;
- one date-summary row: `publicly_reported_at` and `primary_timeline_date` are
  `2017-07-31`, `probable_start_date` is null, and date confidence is `low`;
- two chronology events on 31 July 2017: a `claim` event noting that the exact
  reviewed The Binary Guardians states did not name ANTV, and a `publication`
  event recording PanAm Post’s target-list allegation;
- four attached sources: one low-confidence primary media report, two
  high-confidence campaign-context reports, and one high-confidence
  target-specific contradiction;
- one direct-victim link to Asamblea Nacional Televisión (ANTV),
  `antv.gob.ve`, a government/legislative-media organization marked public
  service and essential criticality;
- one `The Binary Guardians` relation with role `claimed_actor`, low
  attribution confidence, `actor_claim` basis, and an explicitly indirect
  editorial attribution rather than a target-specific actor self-claim;
- one primary low-confidence classification,
  `undetermined / unconfirmed_target_list_claim`, and one primary `unknown`
  vector. The vector detail says no attack or technique was established;
- one impact row with no confirmed access, alteration, exfiltration, leak,
  credentials, operational impact, duration, financial loss, or affected
  persons. Stored `service_disrupted=false` is a required schema value and is
  not proof of normal availability; the 31 July state remains unknown;
- one severity row with all functional, information, recoverability, scope,
  critical-service, and public-confidence dimensions `unknown`, with low
  confidence; and
- one verification row with `has_official_statement=false`, strongest source
  set to the PanAm Post URL, missing evidence covering an exact actor claim,
  independent target-specific corroboration, capture/archive, ANTV
  confirmation, technical record or vector, availability/impact measurement,
  and recovery. Its historical recommendation is
  `deletion_candidate_pending_user_approval`.

There are no incident-local translations for the incident, any of its four
sources, chronology, classification, vector, impact, severity, or
verification. Five related entity translations were preserved and read: four
for The Binary Guardians (three known-vector labels and its profile summary)
and one for the victim’s industry (`medios legislativos` → `legislative
bodies`). They add no evidence and should not be regenerated or removed. If
the proposed status is later applied, add only the hash-keyed English decision
explanation above; do not create translations for unchanged fields.

## Per-source findings

### Source 1 of 4 — Espacio Público (campaign context)

URL: [https://espaciopublico.ong/vulneran-web-gobierno-tras-anuncio-eleccion-anc/](https://espaciopublico.ong/vulneran-web-gobierno-tras-anuncio-eleccion-anc/)

| Item | Finding | Fresh / historical |
|---|---|---|
| URL and local row | `tbguardians-antv-2017-07-31-source-1`; URL above. | Historical local graph read |
| Access and content | The prior complete audit inspected the page and an Arquivo.pt copy. It documents The Binary Guardians activity against CNE, MPPEUCT, VTV, Presidencia, TSJ, TVES, Comunas and PNB on 31 July, but does not mention ANTV or `antv.gob.ve`. | Historical carry-forward (2026-08-31 audit) |
| Publisher and date | Espacio Público; visible date 31 July 2017. | Historical local metadata |
| Quality | `security_research` / `context` / `high`; useful contemporary campaign context, not target-specific proof. | Historical local metadata |
| Archive | `archived_url` is null. The prior audit inspected an Arquivo.pt copy, but no archive URL is stored in this row. | Historical archive inspection |
| Corroboration | The omission does not prove ANTV was not targeted, but it provides no corroboration for PanAm Post’s specific ANTV row. | Historical finding |
| Verdict | High-quality boundary/context source. It narrows the independently documented target set and does not establish an ANTV incident. | Historical finding |

### Source 2 of 4 — PanAm Post (decisive target-list allegation)

URL: [https://panampost.com/sabrina-martin/2017/07/31/la-resistencia-online-en-venezuela/](https://panampost.com/sabrina-martin/2017/07/31/la-resistencia-online-en-venezuela/)

| Item | Finding | Fresh / historical |
|---|---|---|
| URL and local row | `tbguardians-antv-2017-07-31-source-2`; URL above. | Historical local graph read |
| Access and content | Fresh browser opening on 2026-09-08 was blocked and exposed no article body. The prior audit’s rendered/interposition check and recovered text mirrors are carried forward: the article includes the name “ANTV” in a list described as hacked and says visitors found a suspended server. It does not identify `antv.gob.ve`, provide a capture, show an artifact, link an exact actor claim, or distinguish defacement from a pre-existing unavailable page. Mirrors are copies of the same publication, not independent corroboration. | Fresh access result; historical content inspection |
| Publisher and date | PanAm Post / Sabrina Martín; 31 July 2017. Stored raw note records metadata recovered at approximately 15:51 UTC. | Historical local metadata |
| Quality | `media_report` / `primary` / `low`: high for proving the report was published and for preserving its wording; low for occurrence, target identity, technical mechanism, impact, and causal attribution. | Historical local metadata |
| Archive | `archived_url` is null. The historical text mirrors are not independent archive captures; the live page was inaccessible in the fresh browser check. | Fresh and historical access state |
| Corroboration | No target-specific second source, ANTV statement, technical record, availability measurement, actor self-claim, or contemporary capture was recovered. Espacio Público and Freedom House document other campaign targets and omit ANTV. El Pitazo supplies only the earlier maintenance explanation. | Historical full-audit finding |
| Verdict | Establishes a contemporaneous, specific reported allegation, so the lead remains potentially in scope. It does not establish that ANTV or its domain was attacked or unavailable because of the campaign. | Fresh access plus historical content finding |

### Source 3 of 4 — Freedom House (retrospective campaign context)

URL: [https://freedomhouse.org/country/venezuela/freedom-net/2018](https://freedomhouse.org/country/venezuela/freedom-net/2018)

| Item | Finding | Fresh / historical |
|---|---|---|
| URL and local row | `tbguardians-antv-2017-07-31-source-3`; URL above. | Historical local graph read |
| Access and content | The prior complete audit read the full report and searched the body for ANTV. It says The Binary Guardians affected at least 40 government sites and names CNE, TSJ, SAIME, CICPC, PNB, Ejército and Armada, but does not mention ANTV or `antv.gob.ve`. | Historical carry-forward (2026-08-31 audit) |
| Publisher and date | Freedom House; coverage period 1 June 2017–31 May 2018. The page’s current publication/modification metadata does not provide an unequivocal original publication date. | Historical local metadata |
| Quality | `security_research` / `context` / `high`; institutional retrospective campaign context, not a target-specific ANTV record. | Historical local metadata |
| Archive | `archived_url` is null; no archive capture is attached in the local row. | Historical local metadata |
| Corroboration | The campaign total and named-target list do not corroborate the PanAm Post mention. An omission does not rule out ANTV, but no ANTV-specific evidence is supplied. | Historical finding |
| Verdict | Useful high-quality negative target check and context; it cannot establish or disprove the alleged 31 July ANTV event. | Historical finding |

### Source 4 of 4 — El Pitazo (pre-existing maintenance contradiction)

URL: [https://elpitazo.net/sucesos/videos-sindicatos-desarme-liquidacion-la-cronologia-del-ocaso-antv/](https://elpitazo.net/sucesos/videos-sindicatos-desarme-liquidacion-la-cronologia-del-ocaso-antv/)

| Item | Finding | Fresh / historical |
|---|---|---|
| URL and local row | `audit-src-antv-preexisting-maintenance-2016`; URL above. | Historical local graph read |
| Access and content | The live article rendered in the fresh browser check. It is dated 11 December 2016 and states in its body that the ANTV website was not operational. The embedded chronology image timed out when opened freshly, so the prior rendered inspection is carried forward for the image detail: it identified `antv.gob.ve` and displayed “Sitio en mantenimiento.” | Fresh article body; historical image inspection |
| Publisher and date | El Pitazo / Oriana Vielma; 11 December 2016. | Fresh article metadata, consistent with local row |
| Quality | `media_report` / `contradiction` / `high`; contemporary target-specific evidence of a prior non-operational condition, not a July 2017 measurement. | Historical local metadata |
| Archive | `archived_url` is null. The live article was accessible; no archive URL is stored. | Fresh and historical access state |
| Corroboration | It supports an alternative pre-existing explanation for a later “server suspended” description. It does not measure the intervening period, prove continuous downtime, or disprove a separate attack on 31 July 2017. | Fresh body plus historical image finding |
| Verdict | Strong causal caution against treating the PanAm Post wording as proof of attack-caused outage. It changes the evidentiary confidence, not the historical possibility of a distinct attack. | Fresh and historical finding |

Together the four sources establish that PanAm Post published a specific ANTV
target-list allegation, while the other sources provide campaign boundaries or
a pre-existing availability explanation. None supplies target-specific proof of
access, alteration, defacement, DDoS, attack-caused unavailability, duration,
or recovery. Source quality here is claim-specific: PanAm Post is useful for
publication provenance but low for event occurrence; the high-quality sources
are context/contradiction evidence and do not independently name ANTV as a
2017 attack target.

## Duplicate and preservation check

The prior full-inventory comparison recorded no duplicate among the 360
incidents. Other 31 July 2017 campaign records concern distinct organizations
and target claims. Shared campaign attribution or date does not establish
identity. No duplicate without exact identity, matching target/event, and
source continuity is asserted here.

Retain the incident row, all four source rows, two chronology events,
date-summary row, victim and actor links, classification, vector, impact,
severity, verification, provenance, and the five related entity translations
even if the proposed status is later applied. No merge, source transfer, or
deletion is recommended in this packet. A pending disposition preserves the
public allegation and its limits; it is not a finding that the allegation was
false.

## Necessary corrections only (proposed, no write)

The existing title and description are already materially claim-safe: they say
PanAm Post included ANTV in a purportedly affected list, identify the missing
domain/capture and corroboration, record the broad-source omissions, and
distinguish the December 2016 maintenance report from the 2017 claim. No title,
description, source, chronology, victim, actor, vector, impact, severity, or
date rewrite is necessary for this follow-up.

If the proposed decision is authorized, change only the registry decision
fields (and ordinary `updated_at`) as follows:

```text
incidents.id = 'tbguardians-antv-2017-07-31'
registry_status = 'pending_verification'
registry_reason_code = 'insufficient_evidence'
registry_reason = [Spanish reason above]
registry_decided_at = 2026-09-08
registry_decided_by = 'Root adjudication after targeted ANTV follow-up, 2026-09-08'
```

Update the verification recommendation from the historical
`deletion_candidate_pending_user_approval` to a pending-verification wording
only if the decision is applied. Add the English companion as one
hash-keyed decision translation at that time; preserve all existing entity
translations. Do not delete or merge the record, and do not treat El Pitazo’s
2016 maintenance finding as continuous downtime or as a disproof of a
different 2017 attack.
