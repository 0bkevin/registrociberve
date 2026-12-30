# Conviasa portal claim — 2 August 2024 child proposal

## Assignment and read boundary

This is one bounded child proposal for parent incident
`ouYF7Tgq8eNV7ELw2xNY7`, with the provisional child key/proposed stable ID
`conviasa-portal-claim-2024-08-02`. It is not a new source audit and does not
create an incident ID in the database. Root makes the final child and migration
decision.

I read `AGENTS.md`, the complete parent graph in the read-only database
`incident_registry_scope_followup_20260908_test` through
`registrociberve-incident-audit`, and the historical metadata and supported
claims for the six rows allocated below. The earlier source audit's exact-X
inspection is carried forward: the embedded minister status
`1819525164448514103` currently renders `Not found`; no fresh X claim is made
from HTTP, snippets or an unavailable post. No database write, source move,
new source, new incident, production action or other incident review was done.

## Child verdict and atomic scope

**Propose `included / registry_criteria_met` as a reported, claim-aware
availability incident.** Inclusion records the concrete public allegation and
the reported portal observation; it does not confirm that the attack occurred
technically.

Proposed Spanish title:

> Conviasa reportó un presunto ataque contra su portal atribuido a Anonymous el 2 de agosto de 2024; alcance técnico no confirmado

Proposed description:

> El 2 de agosto de 2024, una fuente periodística reportó que el ministro de Transporte y presidente de Conviasa, Ramón Velásquez Araguayán, atribuyó públicamente a Anonymous un presunto ataque contra el portal de Conviasa y dijo que la información fue resguardada. Aviacionline informó que múltiples usuarios observaron el portal caído durante la tarde del 2 de agosto. Estas fuentes establecen un reporte oficial reproducido por prensa y una observación puntual de disponibilidad, pero no confirman DDoS, causa, duración, acceso a base de datos, pérdida o exposición de datos, interrupción de vuelos o reservas, afectación de sistemas internos ni atribución técnica.

This child contains only the 2-August report/observation. A later episode,
recovery account and unrelated transport-service effects are outside this
child and must not be copied into its description, chronology, impact or
severity. The broad campaign list is context only, not an aggregate incident.

The scope is in the requested malicious-activity category because the minister
reported an attack against an identified public portal. “Attack” and
“attributed to Anonymous” remain source-qualified allegations. The child is
not a confirmed DDoS or confirmed compromise.

## Proposed child fields

| Field | Proposed value and boundary |
|---|---|
| Child key | `conviasa-portal-claim-2024-08-02` (documentation key only; no row generated) |
| Parent | `ouYF7Tgq8eNV7ELw2xNY7` |
| Registry status | `included`; reason code `registry_criteria_met`, subject to Root's authorized migration decision |
| Victim | Existing entity `FUg9wssg_sJRY05J61XmR`, Línea Aérea Conviasa; `https://www.conviasa.aero/`; domain `conviasa.aero`; direct victim; state-owned airline; public service |
| Date summary | `publicly_reported_at = 2024-08-02`; `official_statement_date = 2024-08-02`; `primary_timeline_date = 2024-08-02`; `probable_start_date = NULL`; `attacker_claimed_at = NULL`; date confidence `medium` |
| Date interpretation | 2 August is the report/observation anchor, not a proven attack start. The Aviacionline article was published 3 August and reports the afternoon 2-August observation. The minister post's UTC snowflake metadata is retained as provenance, not as a third event. |
| Chronology | One proposed `disclosure` event on `2024-08-02`: ministerial allegation and safeguarding statement, with the same-day-afternoon user observation reported by Aviacionline. `event_date_raw`: “Minister statement Friday 2 August; embedded X snowflake is 2024-08-03 UTC.” No onset or duration is inferred. |
| Classification | `ENISA_RSIT` v1003, `availability / website_outage_or_take_down`, primary, medium confidence; source `audit-row159-aviacionline-20240803`. This labels reported public-site availability, not DDoS. |
| Vector | Primary `unknown`; no protocol, volume, botnet, exploit, credential or log evidence. Timeouts/“derribado” language do not identify DDoS. |
| Impact | Reported point-in-time availability issue for `portal web público www.conviasa.aero`; `service_disrupted = true`, `availability_impacted = true`, `service_availability_impacted = true`, `systems_impacted = true`; no duration. Exfiltration/data loss/exposure, confidentiality, integrity, people, money, flights, bookings and internal-system impact remain unknown or unconfirmed. |
| Severity | `low`, affected scope `single_system`, functional impact `denial_non_critical`, information impact `unknown`, recoverability `unknown`, critical-service impact `potential`, public-confidence impact `limited`; confidence `medium`. Do not raise severity from the allegation or campaign context. |
| Attribution | `Anonymous` may be retained only as a `claimed_actor` edge, attribution basis `victim_statement`, claim source `rsq5Nm8u7bbeRPqrRFs56`, confidence `medium`. This is public official attribution reported by a media source, not technical attribution. Do not carry campaign aliases or assign an operator. |
| Verification | `has_official_statement = true`; strongest source is the Últimas Noticias report below. Missing evidence includes recoverable first-party publication, historical telemetry/probes, duration, mechanism, causal evidence, technical attribution and any verifiable data/operational impact. The database-attempt wording in the article is not evidence of database access. |

## Source allocation and historical review

All six rows below are allocated to this child exactly once in the proposed
split. Allocation is claim-scoped: repeated reporting of one statement is not
independent technical corroboration. Stored access dates and inspection notes
are historical audit metadata carried forward; they are not fresh claims.

| Source key and canonical URL | Historical metadata and inspection | Exact support for this child | Limits / child disposition |
|---|---|---|---|
| `rsq5Nm8u7bbeRPqrRFs56` — [Últimas Noticias](https://ultimasnoticias.com.ve/politica/colectivo-anonymous-hackeo-pagina-web-de-conviasa/) | Publisher/byline: Randolph Borges / Últimas Noticias; published `2024-08-02`; Spanish; `media_report`, `primary`, high confidence. Complete live page and quoted statement inspected in the prior audit (`accessed_at` 2026-09-03). | Reports the minister and Conviasa president's public statement that Conviasa was targeted by a cyberattack attributed to Anonymous and that authorities safeguarded company information. | Strongest source for the initial public report, not technical confirmation. Its additional database-attempt wording is an outlet paraphrase; do not map it to access, exfiltration or data impact. The embedded minister status `1819525164448514103` is currently `Not found`; preserve the article's historical text without a fresh X claim. **Allocate as primary official-report provenance.** |
| `Kevz2WRQsDmriO2kEi-5L` — [Diario Última Hora Digital](https://www.diarioultimahoradigital.com.ve/2024/08/02/gobierno-denuncia-un-ciberataque-contra-aerolinea-conviasa-y-acusa-al-grupo-anonymous/) | Editor / Diario Última Hora Digital (EFE copy); visible article date `2024-08-02`; JSON-LD `2024-08-03T02:56:03Z`; Spanish; `media_report`, `corroborating`, medium confidence. Live page unavailable; complete archived page, metadata and body inspected 2026-09-03. Historical archive: [Wayback](https://web.archive.org/web/20251012010730id_/https://www.diarioultimahoradigital.com.ve/2024/08/02/gobierno-denuncia-un-ciberataque-contra-aerolinea-conviasa-y-acusa-al-grupo-anonymous/). | Reproduces the initial government allegation and wording that information was safeguarded. | Same EFE/public-statement lineage; no independent observation, telemetry, operational effect, mechanism or attribution. Keep the visible 2-August report date and later metadata separate. **Allocate as corroborating circulation evidence.** |
| `audit-row159-aviacionline-20240803` — [Aviacionline](https://www.aviacionline.com/venezuela-conviasa-sufre-presunto-ciberataque-de-anonymous) | Gastón Sena / aviation-specialist outlet; published `2024-08-03 09:21`; reports observations from the afternoon of `2024-08-02`; Spanish; `media_report`, `corroborating`, medium confidence. Complete canonical article inspected 2026-09-03; no Wayback capture. | Reports that multiple users observed the Conviasa website down during the 2-August afternoon and carefully calls the cyberattack alleged/possible. | Users are unnamed; no raw probes, duration, cause or independent attribution. **Allocate as the best non-government point-in-time availability observation and classification source.** |
| `TSnBPNrUGkQvFxZ_QwZfk` — [Primera Edición COL](https://primeraedicioncol.com/caida-la-pagina-del-ministerio-publico-tras-ataque-de-anonymous/) | Primera Edición COL; article label `2024-08-02`, metadata `2024-08-03T03:08:51Z`; Spanish; `media_report`, `context`, medium confidence. Complete article/date and Conviasa sentence inspected 2026-09-03. Historical archive: [Wayback](https://web.archive.org/web/20240813201943id_/https://primeraedicioncol.com/caida-la-pagina-del-ministerio-publico-tras-ataque-de-anonymous/). | One sentence says Ramón Velásquez reported a Conviasa cyberattack earlier that Friday. | The article's target-specific outage concerns Ministerio Público, not Conviasa; it supplies no independent Conviasa observation, mechanism, duration or impact. **Allocate as initial-report context only; do not count as independent corroboration.** |
| `OL-nNpBhi29JThpcb16U9` — [Telecom Venezuela](https://telecom.gob.ve/denuncian-ataque-cibernetico-contra-aerolinea-conviasa/) | Telecom Venezuela official-domain pointer; stored date `2024-08-05`; Spanish; `official_statement`, `context`, low confidence. Exact URL was individually attempted on 2026-09-03; no body or archive was recoverable; `supported_claims = []`. | None verified from the inaccessible page; title/lineage preserve a pointer to the initial report. | Do not substitute other outlets for the unavailable page or treat it as verified official evidence. **Allocate as provenance pointer only.** |
| `bc1ca1333cc5f638cbd1a` — [Play Multimedios](https://playmultimedios.com.ve/2024/08/03/anonymous-se-acredita-la-caida-de-325-paginas-web-de-la-administracion-de-maduro/) | Administrador / Play Multimedios 95.7 FM; visible date `2024-08-03`, JSON-LD `2024-08-03T23:59:44Z`; Spanish; `media_report`, `corroborating`, low confidence. Complete archived article, metadata and hero inspected 2026-09-03. Historical archive: [Wayback](https://web.archive.org/web/20250206152550id_/https://playmultimedios.com.ve/2024/08/03/anonymous-se-acredita-la-caida-de-325-paginas-web-de-la-administracion-de-maduro/). | Repeats the initial minister allegation/safeguarding statement and names Conviasa in a broad alleged target list. | No target measurement or technical evidence; broad 325-site campaign context is not proof of this portal's cause or a campaign incident. **Allocate as low-confidence initial-report/campaign context only.** |

The source allocation intentionally excludes each row's unsupported material:
the database-access paraphrase, the separate Ministerio Público observation, the
unavailable Telecom page's unverified content, and the broad campaign list do
not become child facts. The six rows must retain their original URLs, stored
publication metadata, archive/access limitations and confidence/purpose labels
if a future authorized migration materializes the child.

## Identity and duplicate check

The all-360 identity-only comparison in the atomic brief found exactly three
Conviasa identity matches. The earlier record
`1trkXlpreSA-tiAAfFA5u` concerns an apparent May 2023 public-page defacement,
and `U6WPMk6VEh1tRm8iDLgiE` concerns a later April 2026 alleged data claim;
both are distinct events and neither is a duplicate of this 2-August portal
claim. The parent `ouYF7Tgq8eNV7ELw2xNY7` is the aggregate graph being narrowed,
not a second child to merge. Shared victim identity/domain does not establish
duplicate event identity.

## Root handoff and no-write guardrails

1. Retain the current parent ID as the 2-August child only through an
   separately authorized, guarded migration; the provisional key above does
   not authorize an insert or ID generation.
2. Keep the child `included / registry_criteria_met` only as a bounded,
   explicitly reported allegation/availability claim. Do not promote it to a
   confirmed DDoS, database incident, data incident or technically attributed
   event.
3. Use only the six source rows in this file for this child. Preserve the
   source-level dates and historical access notes, and do not duplicate a
   source merely because it repeats another report.
4. Keep onset, downtime, cause, data, flight/booking, internal-system and
   technical attribution fields unknown or unconfirmed. No later episode,
   recovery statement or unrelated service effect is a child chronology or
   impact.
5. This packet changes no database state and is not an executable migration.
