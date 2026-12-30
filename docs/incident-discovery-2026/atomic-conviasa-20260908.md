# Atomicity review: Conviasa August 2024

**Incident under review:** `ouYF7Tgq8eNV7ELw2xNY7`
**Review date:** 2026-09-08 UTC
**Owner:** one bounded owner for this incident only; historical audit owner CLI `01a06808-21fe-78b1-a392-6b97bf49f5f8`
**Read boundary:** the complete graph for this record; identity-only matching against all 360 incident rows

## Disposition in brief

The current row is a **two-episode pack**. The 2 August report and the 11
August report should become two incident records if the requested invariant is
one incident per record. The evidence for that split is stronger than the
evidence for a continuous event: the minister's 11 August account calls it a
“new” attack, reports neutralization, and separates Metro/Metrobus systems;
the same date has a target-specific `@White_Hunters` claim and timeout image.
The 2 August chain has its own official report and a separate aviation report
of users seeing the portal down.

This is a **granularity recommendation, not a finding that either attack was
technically confirmed**. Keep the two records claim-aware, retain the current
`included` disposition unless a separately authorized scope review changes it,
and keep DDoS, access, data loss, flight impact and attribution unconfirmed.
Do not create a third incident for the 21 August recovery statement, the
Metro/Metrobus effects, or the broad 325-site campaign.

Suggested stable allocation:

| Potential record | Date anchor | Proposed identity | Source allocation |
|---|---|---|---|
| Existing ID `ouYF7Tgq8eNV7ELw2xNY7` retained as the first child | 2024-08-02 report/observation; attack start unknown | Conviasa public portal, alleged attack attributed by the minister to Anonymous | `rsq5Nm8u7bbeRPqrRFs56`, `Kevz2WRQsDmriO2kEi-5L`, `audit-row159-aviacionline-20240803`, plus the 2-August context pointers `TSnBPNrUGkQvFxZ_QwZfk`, `OL-nNpBhi29JThpcb16U9`, and `bc1ca1333cc5f638cbd1a` |
| New child ID to be assigned only by an authorized data migration | 2024-08-11 report/claim; attack start unknown | Conviasa public portal, new alleged attack reported by the minister and claimed by `@White_Hunters` | `xfrY-R-uSPe_8k_m4cpQh`, `8ICFHCJqdlxtuzzeADeDp`, `Iia-a2v48UJICHsU3UlN_`, and `Al_U2ME0KUNXLxkOFCb84` as later context/recovery reporting |

No child ID was generated and no source was moved. The table is a proposal for
a guarded migration, not executable DML.

## Read-only basis and current graph

The local final audit database was read with `docker exec
registrociberve-incident-audit psql -XqAt -U postgres -d
incident_registry_scope_followup_20260908_test`. No transaction, write,
source transfer, merge, delete, production action or new incident was run.

The current incident row is `included` with reason code
`registry_criteria_met`. Its title is “Conviasa reportó ciberataques atribuidos
a Anonymous el 2 y 11 de agosto; alcance técnico no confirmado”. The graph
contains the following rows:

| Graph component | Count | Relevant current value |
|---|---:|---|
| `incidents` | 1 | Public portal claim; status `included` |
| `incident_date_summaries` | 1 | `publicly_reported_at=2024-08-02`, `official_statement_date=2024-08-02`, `attacker_claimed_at=2024-08-11`, `primary_timeline_date=2024-08-02`, `probable_start_date=NULL` |
| `incident_chronology_events` | 3 | 2-Aug disclosure; 11-Aug minister update; 11-Aug actor claim |
| `incident_evidence_sources` | 10 | Nine historical audit rows plus the Aviacionline row added by that audit |
| `incident_verifications` | 1 | Official statement present; retain with corrections and separate 2/11-Aug episodes |
| `incident_impacts` | 1 | Reported public-portal availability only; no confirmed data impact |
| `incident_severity_assessments` | 1 | Low; single system; medium confidence |
| `incident_victims` / `victims` | 1 / 1 | Línea Aérea Conviasa; `conviasa.aero`; public portal |
| `incident_attackers` / `attackers` | 1 / 1 | `Anonymous`; public aliases include Cyber Hunters, CyberHuntersOp and White_Hunters; attribution is claimed, not technical |
| `incident_classifications` / primary | 1 / 1 | Availability / `website_outage_or_take_down`, medium confidence |
| `incident_vectors` / primary | 1 / 1 | `unknown`; no protocol, volume, botnet, exploit, credential or log evidence |
| `incident_submissions` | 0 | No submission row tied to this record |
| `record_correction_reports` | 0 | No correction-report row tied to this record |
| incident-local translations | 0 | Shared victim and attacker translations remain entity-level and unchanged |

The impact graph says that the portal was reportedly unavailable on 2 August
and that the 11-August actor image shows timeouts. It explicitly excludes any
confirmed outage duration, flights, reservations, users, internal systems,
database access, loss or exposure of data. The 11-August recharge collapse and
restoration belong to Metro/Metrobus, not to Conviasa operations.

The earlier row-159 review in `docs/incident-audit-report.md` and
`docs/incident-audit-ledger.md` is treated here as **historical source-audit
evidence**, not as a new research pass. That audit individually inspected the
nine then-stored sources, the exact actor post and target image, and added the
Aviacionline row. Its dedicated owner was CLI
`01a06808-21fe-78b1-a392-6b97bf49f5f8` (`gpt-5.6-luna`/xhigh/Fast) and it
reviewed this one incident only. The fresh work for this packet is the direct
read of the final local graph and its identity matches. No new X result is inferred from
HTTP, a snippet or an unavailable page; a future migration that needs current
X verification must browser-check the exact post and substantive media.

## Attack, report and recovery dates

The schema's date summary correctly leaves `probable_start_date` empty. The
dates below must not be collapsed into one undifferentiated “incident date”.

| Date (UTC/Venezuela where relevant) | Date kind | Evidence and interpretation |
|---|---|---|
| 2024-08-02 | First reported episode / disclosure | `Últimas Noticias` reports the minister and Conviasa president's statement that an attack attributed to Anonymous occurred and information was safeguarded. `Aviacionline`, published 3 August, reports that users saw `conviasa.aero` down during the afternoon of 2 August. These establish a reported allegation and a point-in-time observation, not a proven start time or cause. |
| 2024-08-03 UTC | Embedded-post timestamp / later publication metadata | The first minister post embedded by `Últimas Noticias` is represented by snowflake `1819525164448514103` and currently renders “Not found”; the article and derivatives preserve its text. `Kevz...` and `TSn...` have 2-August visible labels but 3-August JSON-LD/metadata. These are publication/provenance details, not a third event. |
| 2024-08-11 | Second reported episode / official update | `Últimas Noticias` reports a **new** attack against the Conviasa portal and says it was neutralized. The wording distinguishes it from the 2-August report and separately discusses Metro/Metrobus payment systems. No neutralization time or continuous outage is published. |
| 2024-08-11 00:42:36Z / 2024-08-10 20:42:36 VET | Target-specific actor claim | The exact `@White_Hunters` status `1822433419889938745` claims the portal was down and attaches a Check-Host image showing timeouts. The post's UTC date is 11 August while the Venezuela local time is the prior evening; retain the source's exact raw time and use 11 August as the child date anchor because the official report and source publication are dated 11 August. |
| 2024-08-21 (reported 2024-08-22) | Recovery statement | Orinoco Tribune reports a 21-August statement that Conviasa had recovered from attacks against several institutions. This is a later recovery/update claim attached to the 11-August child if a split is applied. It is not evidence of a new attack and must not become a third child. |

### Why the 2 and 11 August episodes are separate

The separation is based on event-specific evidence, not merely on two dates:

1. The 11-August source expressly says “new” attack, while referring back to
   the earlier report.
2. The 2-August evidence chain is a ministerial report plus an independent
   aviation outlet's user observation. It contains no 11-August claim.
3. The 11-August chain is a second ministerial report plus a target-specific
   actor status and image. It contains no evidence of continuous downtime from
   2 August.
4. The official statement separates Conviasa from the Metro/Metrobus payment
   systems, so those effects cannot be used to make one larger incident pack.

The underlying technical events remain uncertain. It is possible that both
reports describe activity in one coordinated campaign, but a campaign-level
relationship is not the same as one incident. Conversely, the record should
not claim two technically proven attacks: each child should state “reported”
or “claimed”, preserve the unknown vector and retain the evidence limits.

## Complete source preservation and proposed child allocation

All ten current source rows must survive a split exactly once. “Primary” and
“corroborating” below describe the proposition supported by the source, not
independent proof that the attack occurred.

| Evidence row and URL | Stored date / source role | Supported proposition and proposed child |
|---|---|---|
| [`rsq5Nm8u7bbeRPqrRFs56`](https://ultimasnoticias.com.ve/politica/colectivo-anonymous-hackeo-pagina-web-de-conviasa/) | 2024-08-02; `media_report`, primary, high | Complete page preserves the minister's initial allegation and safeguarding statement. Its database-attempt wording is an outlet paraphrase without forensics. **Allocate to the 2-August child.** |
| [`Kevz2WRQsDmriO2kEi-5L`](https://www.diarioultimahoradigital.com.ve/2024/08/02/gobierno-denuncia-un-ciberataque-contra-aerolinea-conviasa-y-acusa-al-grupo-anonymous/) | 2024-08-02 visible label / 2024-08-03 JSON-LD; derivative EFE copy, corroborating, medium | Reproduces the same initial official allegation and safeguarding wording; no independent measurement. **Allocate to the 2-August child.** |
| [`audit-row159-aviacionline-20240803`](https://www.aviacionline.com/venezuela-conviasa-sufre-presunto-ciberataque-de-anonymous) | Published 2024-08-03; reports afternoon 2024-08-02 observations; `media_report`, corroborating, medium | Best non-government source for a point-in-time observation that users saw the website down; unnamed users, no raw probe, duration or cause. **Allocate to the 2-August child.** |
| [`TSnBPNrUGkQvFxZ_QwZfk`](https://primeraedicioncol.com/caida-la-pagina-del-ministerio-publico-tras-ataque-de-anonymous/) | 2024-08-02 label / 2024-08-03 metadata; derivative, context, medium | One sentence repeats the first Conviasa report; the article's actual target-specific outage is Ministerio Público. **Keep as context on the 2-August child; do not count it as independent Conviasa evidence.** |
| [`OL-nNpBhi29JThpcb16U9`](https://telecom.gob.ve/denuncian-ataque-cibernetico-contra-aerolinea-conviasa/) | Stored 2024-08-05; official-domain pointer, context, low | Exact page and archive unavailable; `supported_claims=[]`. The URL is provenance only. **Keep with the 2-August child because its title/lineage point to the initial report; do not treat it as verified official evidence.** |
| [`bc1ca1333cc5f638cbd1a`](https://playmultimedios.com.ve/2024/08/03/anonymous-se-acredita-la-caida-de-325-paginas-web-de-la-administracion-de-maduro/) | 2024-08-03; derivative campaign report, corroborating, low | Repeats the broad 325-site claim, names Conviasa and repeats the initial minister statement, with no target measurement. **Allocate to the 2-August child as campaign/initial-report context.** |
| [`8ICFHCJqdlxtuzzeADeDp`](https://ultimasnoticias.com.ve/noticias/politica/velasquez-araguayan-denuncia-ataque-cibernetico-contra-conviasa-y-sistema-metro/) | 2024-08-11; `media_report`, corroborating, medium | Reports a new Conviasa portal attack and neutralization, while separating Metro/Metrobus. Current page is unavailable; the earliest archive and reproductions preserve the statement. **Allocate to the 11-August child.** |
| [`xfrY-R-uSPe_8k_m4cpQh`](https://x.com/White_Hunters/status/1822433419889938745) | 2024-08-11 00:42:36Z; exact actor claim, primary, medium | Exact post and 1144×768 actor-controlled Check-Host image name `www.conviasa.aero` and show timeouts. Blank telemetry fields, no visible capture time and no reproducible report prevent a DDoS/causality finding. **Allocate to the 11-August child.** |
| [`Iia-a2v48UJICHsU3UlN_`](https://www.agenzianova.com/en/news/venezuela-il-governo-denuncia-nuovi-attacchi-informatici-di-anonymous/) | 2024-08-12; secondary report, corroborating, medium | Reports the 11-August statement, recalls 2 August and keeps Metro effects separate. It is one secondary lineage, not independent telemetry. **Allocate to the 11-August child; retain its 2-August reference only as cross-date context.** |
| [`Al_U2ME0KUNXLxkOFCb84`](https://orinocotribune.com/renowned-hacker-claims-responsibility-for-cyber-attack-against-venezuela-and-cne/) | 2024-08-22; translated/derivative report, context, low | Reports the 11-August allegation and a 21-August recovery statement; most of its article is an unrelated ASTRA/CNE claim. **Allocate to the 11-August child as recovery/context only; reject its CNE material for Conviasa.** |

No source should be copied into both children merely because it mentions the
other date. The cross-date references can be preserved in the child
description/chronology as source-qualified context. The broad 325-site
campaign is context, not an aggregate “pack” record.

## Proposed child graph and field narrowing

### Child A — 2 August

Retain `ouYF7Tgq8eNV7ELw2xNY7` as the stable ID for the first child to avoid
unnecessary remapping of existing links. A claim-aware title could be:

> Conviasa denunció un presunto ciberataque atribuido a Anonymous el 2 de agosto de 2024; alcance técnico no confirmado

Use 2024-08-02 as the primary timeline/report/official-statement date, leave
`probable_start_date` empty, and do not set an attacker-claim date unless a
target-specific 2-August actor claim is recovered. Keep one chronology event
for the 2-August minister disclosure and the same-day-afternoon observation
reported later by Aviacionline. The classification remains medium-confidence
availability / website outage or take-down; vector unknown; impact limited to
reported public-portal availability; severity low.

The actor edge should identify the minister's public attribution to Anonymous
with `rsq5...` as its claim source. The edge must not turn the historical
campaign list or aliases into technical attribution.

### Child B — 11 August

Create a new ID only in a separately authorized migration. A claim-aware title
could be:

> Conviasa denunció un nuevo presunto ataque contra su portal el 11 de agosto de 2024; alcance técnico no confirmado

Use 2024-08-11 as the primary timeline/report/official-statement date and the
exact X claim date, retaining the raw UTC/local discrepancy. Leave
`probable_start_date` empty. Preserve separate chronology entries for the
minister's 11-August report and the exact `@White_Hunters` claim. If the
recovery statement is retained in chronology, record it as a **21-August
recovery report published on 22 August**, not as a new incident.

The classification remains medium-confidence availability / website outage or
take-down; vector unknown; impact limited to the reported portal timeout and
ministerial neutralization claim; severity low. The Metro/Metrobus recharge
collapse belongs in source limitations/context and must not be copied into
Conviasa impact fields. Preserve the public Anonymous attribution and the
`@White_Hunters` claim as source-qualified labels; do not assert that all
aliases are technically the same actor.

## Identity-only comparison across all 360 records

The identity query matched Conviasa in the incident title/description or the
linked victim name/domain for exactly three records, including the target.
Other graphs were not opened for this comparison, as requested.

| Record | Identity/date summary | Deduplication result |
|---|---|---|
| `1trkXlpreSA-tiAAfFA5u` | Línea Aérea Conviasa / `conviasa.aero`; May 2023 apparent TeamHDP public-page defacement | Distinct earlier target event; do not merge with August 2024. |
| `ouYF7Tgq8eNV7ELw2xNY7` | Línea Aérea Conviasa / `conviasa.aero`; 2 and 11 August 2024 reports currently packed in one row | Target of this atomicity review. |
| `U6WPMk6VEh1tRm8iDLgiE` | Línea Aérea Conviasa / `conviasa.aero`; April 2026 GordonFreeman/Shukaku_Daemon alleged 165-GB data claim | Distinct later alleged data event; do not merge with August 2024. |

Shared victim identity and domain are not duplicate proof. The 2023 row is a
public-page alteration, the target is two August 2024 availability claims, and
the 2026 row is a later alleged data sale. No source or chronology from those
other rows was transferred.

## Uncertainty, no-write boundary and final recommendation

The evidence supports a **moderate-to-high confidence in editorial
separation** of two reported episodes, but only low-to-medium confidence in
the underlying technical events. In particular:

- The minister's statements are primary evidence that the claims were made;
  they are not public forensics.
- Aviacionline supplies the best independent 2-August point-in-time outage
  observation, but its users and measurements are unnamed.
- The 11-August Check-Host image is actor-controlled and lacks a visible time,
  raw telemetry and reproducible permanent report; it does not prove DDoS,
  causality or duration.
- The first minister post is currently unavailable as an exact X object, and
  the historical audit's exact-post/media inspection is explicitly retained as
  historical provenance. No new X claim is inferred here.
- Nothing supports database access, exfiltration, data loss, flight or booking
  disruption, internal-system compromise, continuous downtime or technical
  attribution.

Therefore, for the user's “no duplicate events / one incident per record / no
packs” rule:

1. Split the current aggregate into exactly two potential incident records,
   retaining the current ID for the 2-August child and assigning a new ID to
   the 11-August child only through an authorized, guarded migration.
2. Preserve all ten source rows exactly once using the allocation above, and
   preserve the source-level dates, archive/access limitations and claim
   uncertainty.
3. Keep recovery as an update on the 11-August child; do not create a recovery
   incident. Keep Metro/Metrobus and broad 325-site references out of the
   Conviasa incident scope.
4. Keep the two children included under the existing admission policy only as
   bounded reported allegations/availability claims. Narrow descriptions,
   chronology, actor edges, impact and dates as above; do not upgrade either
   to a confirmed DDoS or data incident.
5. Do not merge either child with the May 2023 or April 2026 Conviasa rows.

This document is an evidence and granularity proposal only. It performs no
database write, production change, deletion, merge, new-incident insertion or
source transfer.
