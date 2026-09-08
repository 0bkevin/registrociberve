# Noticiero Digital DDoS report — 30 August–3 September 2019 child proposal

## Assignment and read boundary

This is exactly one bounded child proposal for parent incident
`5TNJ_DuGmxQY47w57QT0Q`, with proposed child ID
`noticiero-digital-ddos-2019-08-30`. It is documentation only: no database
row, victim, source relationship or production data was created or moved.
Root makes the final child and migration decision.

I read `AGENTS.md`,
`docs/incident-discovery-2026/atomic-freedomhouse-20260908.md`, and the
relevant Batch 84 source-audit material in
`docs/incident-audit-report.md` and `docs/incident-audit-sql/batch-084.sql`.
This packet reuses the historical 2026-08-31 browser/source verification
recorded there; it is not a new full source audit and involved no DML, paid
research, source import, source transfer, merge or deletion.

## Child verdict and atomic scope

**Propose `included / registry_criteria_met` as a qualified reported
availability incident.** The proposal records a specific director interview
about one dated portal episode. It does not turn the interview account into a
forensic DDoS finding or establish a common campaign.

Proposed Spanish title:

> Noticiero Digital reportó un DDoS y casi cinco días de inaccesibilidad (30 de agosto–3 de septiembre de 2019)

Proposed description:

> Entre el 30 de agosto y el 3 de septiembre de 2019, el director de Noticiero Digital dijo a Crónica Uno que el último ataque DDoS elevó las solicitudes a unos 50 millones en un día, saturó la base de datos y dejó la página inaccesible casi cinco días. El relato de entrevista respalda un episodio reportado de indisponibilidad contra el portal, pero no publica telemetría cruda ni confirma de manera independiente el volumen, la técnica DDoS, el actor, el acceso interno, la exposición o pérdida de datos, ni una campaña común. El 5 de octubre es la publicación de Crónica Uno, no el inicio del ataque.

This child contains only the 30-August–3-September Noticiero Digital episode.
The 5-October Crónica Uno publication is a disclosure/source phase, not a
second incident. Other Crónica Uno interviews, CNVE24, El Pitazo, the disputed
July El Pitazo date, the Freedom House coverage window, CANTV/CEOFANB claims and
any alleged common campaign are outside this child.

The scope gate is met by a named outlet’s direct report of malicious activity
against its identified public portal and concrete availability impact. “DDoS,”
the request count, saturation and outage duration remain the director’s
interview account. No actor is proposed; no CEOFANB/FANB/CANTV inference is
carried over from the parent.

## Proposed child fields

| Field | Proposed value and boundary |
|---|---|
| Child ID | `noticiero-digital-ddos-2019-08-30` (proposal key; no row generated) |
| Parent | `5TNJ_DuGmxQY47w57QT0Q` |
| Registry status | `included`; reason code `registry_criteria_met`, subject to Root’s authorized split/migration decision |
| Victim | Proposed new canonical entity `atomic-victim-noticiero-digital`, Noticiero Digital; domain `noticierodigital.com`; no existing Noticiero Digital/domain match was found in the all-360-record identity comparison |
| Date summary | `date = 2019-08-30`; preserve the reported range through `2019-09-03`; `report_date = 2019-10-05`; `official_date = null`; date confidence `medium` |
| Date interpretation | 30 August is the reported episode start/child anchor and 3 September is the reported endpoint of nearly five days of inaccessibility. 5 October is Crónica Uno’s publication date, not an attack start. |
| Chronology phases | `2019-08-30` event start (reported): the director’s account places the latest DDoS at the beginning of this range. `2019-09-03` impact/end (reported): the page was inaccessible for almost five days. `2019-10-05` publication/disclosure: Crónica Uno published the interview. These are phases of one child, not new incidents. |
| Classification | `availability / distributed_denial_of_service`, medium confidence, with `audit-row85-cronica-20191005` as the class source; retain the DDoS label as source-qualified |
| Vector | Reported resource exhaustion/attrition; no protocol, botnet, exploit, infrastructure, logs or other technical mechanism is established |
| Impact | Reported portal unavailability for almost five days after database saturation; the approximately 50 million requests in one day are an interview figure, not public telemetry. No confirmed data, confidentiality, integrity, internal-system, user, financial, access or exfiltration impact. |
| Attribution | Unknown. Do not add the parent’s low-confidence anonymous CANTV–CEOFANB/FANB allegation to this child. |
| Verification | No official first-party statement or public raw telemetry is preserved for this child. Missing evidence includes logs/traffic measurements, reproducible request count, mechanism, exact outage/recovery timestamps, causal evidence, technical attribution and any data-impact evidence. |

## Source-ID allocation

Only the event-specific Crónica Uno source and the optional dependent Freedom
House context are allocated here. Repeated aggregate reporting is not
independent telemetry or corroboration.

| Source ID and canonical URL | Historical verification reused | Claim allocated to this child | Limits and exclusions |
|---|---|---|---|
| `audit-row85-cronica-20191005` — [Crónica Uno](https://cronica.uno/fanb-activo-protocolos-ante-hackers-mientras-ataca-a-portales-de-medios-de-comunicacion/) | Stored as the 5-October-2019 `media_report` source, primary/high confidence; the full 12,306-character article, byline/date, Noticiero-specific passage and three article photographs were historically rendered and inspected on 2026-08-31. | Reports the Noticiero Digital director’s account of the latest DDoS from 30 August through 3 September 2019: about 50 million requests in one day, database saturation and nearly five days of page inaccessibility. | Direct interview account and contemporary journalism, but no raw traffic/database telemetry, reproducible measurement, protocol details, forensic artifact, exact recovery time, data impact or technical attribution. The article’s other outlet reports and anonymous CANTV–CEOFANB allegation are excluded. |
| `EJt9N3NpOnt-I2uqsjJ4M` — [Freedom House, Freedom on the Net 2020](https://freedomhouse.org/country/venezuela/freedom-net/2020) | Stored as the full live institutional report, published 2020-10-14; the C8 passage and footnote were historically inspected on 2026-08-31. | Dependent context only: Freedom House names Noticiero Digital among the outlets reported as DDoS victims during its 1 June 2019–31 May 2020 coverage period. | It does not independently date this 30-August episode, publish telemetry or verify the interview figure. Its coverage period is not an event date, and its military hypothesis is not allocated here. This source is not independent corroboration of the Crónica account. |

No SNTP, RedesAyuda or IPYS/Voces del Sur source belongs to this child: those
rows support the separate CNVE24 or El Pitazo episodes. No source is moved from
the parent by this proposal.

## Duplicate, identity and uncertainty guardrails

The atomic memo records an identity-only comparison against all 360 registry
records, including pending and excluded records. No other record contained the
Crónica Uno + Noticiero Digital + CNVE24 aggregate identity, and no existing
Noticiero Digital/domain match was found. The proposed victim ID is therefore a
new canonical-victim proposal requiring Root’s authorization; it is not an
assertion that a database entity already exists.

The parent umbrella victim edge (“Medios digitales independientes de
Venezuela (múltiples)”) must not be copied into this child. The parent may be
superseded/excluded as a duplicate aggregate only after all atomic children are
validated; this packet does not perform that action.

The source supports a reported availability episode, while the following
remain unknown or unconfirmed: raw request volume, whether all requests were
malicious, DDoS infrastructure or protocol, exact downtime/recovery, attacker,
common campaign, internal access, data exposure/loss and financial or audience
impact. “Nearly five days” and “about 50 million” must remain attributed to the
director’s account. The 2019-08-30 date is a qualified event anchor, not a
telemetry-derived timestamp.
