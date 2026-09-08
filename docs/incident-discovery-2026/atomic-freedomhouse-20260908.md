# Atomic granularity review — Freedom House media aggregate — 2026-09-08

## Scope and read-only boundary

This is a bounded identity/granularity review of exactly
`5TNJ_DuGmxQY47w57QT0Q`, currently titled **“Freedom House reportó ataques DDoS
contra Crónica Uno, Noticiero Digital, CNVE24 y El Pitazo (junio de 2019–mayo
de 2020)”**. It is not a second full source audit. The historical source-level
work in [`incident-audit-report.md`](../incident-audit-report.md), especially
its Batch 84 section, is explicitly carried forward. Its browser, PDF, X-card,
media, accessibility and claim-limit findings were completed on 2026-08-31 and
remain historical evidence, not fresh 2026-09-08 verification.

The local PostgreSQL database
`incident_registry_scope_followup_20260908_test` was queried read-only through
`registrociberve-incident-audit`. No DML, source deletion, incident deletion,
merge, production change, new incident, or source import was performed.

## Current graph checkpoint

The row is `included / registry_criteria_met`, with five evidence rows, six
chronology rows, one generic victim link, one date summary, one classification,
one vector, one impact, one severity assessment, one suspected-attacker edge
and one verification row. Its current date summary is
`probable_start_date = 2019-07-01`, `publicly_reported_at = 2019-09-14`, and
`primary_timeline_date = NULL`. Neither date is a safe aggregate event date:
the former comes from the disputed El Pitazo July claim and the latter is the
SNTP publication/observation date.

The victim edge is the umbrella entity `d8O5_wR1nFUDa3-TDpe4G`, “Medios
digitales independientes de Venezuela (múltiples),” marked direct victim. The
graph does not yet contain named canonical victim entities for Crónica Uno,
Noticiero Digital or CNVE24. The existing canonical El Pitazo entity is
`BAGCEL0H0arT6PwC69k3q`, `elpitazo.net`. A future authorized split must resolve
the named entities; it must not invent IDs or carry the umbrella edge into each
child.

The classification is medium-confidence `availability /
distributed_denial_of_service`; the vector is medium-confidence `attrition`.
The impact records reported unavailability ranging from hours to nearly five
days, with no public evidence of internal access, data exposure or alteration.
The suspected military/state-linked attacker edge is low-confidence and based
on an anonymous-source allegation in Crónica Uno; it is not individualized
technical attribution and must not be copied into children. See the current
[Crónica Uno article](https://cronica.uno/fanb-activo-protocolos-ante-hackers-mientras-ataca-a-portales-de-medios-de-comunicacion/)
and [Freedom House C8 passage](https://freedomhouse.org/country/venezuela/freedom-net/2020).

## Granularity decision

The current row is a multi-outlet, multi-date pack and does not satisfy the
one-incident-per-row rule. Three episodes have individually usable event
identity and date/range support:

1. **Noticiero Digital — 30 August–3 September 2019.** Its director told
   Crónica Uno that the latest DDoS raised requests to about 50 million in one
   day, saturated the database and left the page inaccessible for almost five
   days. The source is a direct interview but publishes no raw telemetry.
   ([Crónica Uno](https://cronica.uno/fanb-activo-protocolos-ante-hackers-mientras-ataca-a-portales-de-medios-de-comunicacion/))
2. **CNVE24 — reported 14 September 2019; attack start unresolved.** The exact
   SNTP card says CNVE24 had been under cyberattacks for more than twelve hours
   and reported over one thousand attacks. The post date is an exact
   institutional publication/observation date, not proof that the attack began
   that day. RedesAyuda preserves the same report and describes temporary loss
   of access. ([SNTP exact card](https://x.com/sntpvenezuela/status/1172962559542124546),
   [RedesAyuda 2019 report](https://redesayuda.org/wp-content/uploads/2020/09/RedesAyuda-Informe-Publico-Anual-2019-ESPANOL-FINAL-Agosto.pdf))
3. **El Pitazo — 30 September–2 October 2019.** IPYS/Voces del Sur reports a
   DDoS against `elpitazo.net`, resource consumption and two days of page
   unavailability, with director César Batiz saying the origin and reason were
   unknown. RedesAyuda independently preserves the same citation chain. ([IPYS /
   Voces del Sur](https://vocesdelsurunidas.org/incidentes/nuevo-ataque-contra-pagina-web-de-el-pitazo/),
   [RedesAyuda 2019 report](https://redesayuda.org/wp-content/uploads/2020/09/RedesAyuda-Informe-Publico-Anual-2019-ESPANOL-FINAL-Agosto.pdf))

These are proposal-level child events only; no child IDs are invented. Each
could retain `included / registry_criteria_met` as a claim-aware reported
availability incident, with medium mechanism confidence, unknown actor and
unknown data impact. Inclusion would not establish a common campaign or a
forensic DDoS finding.

## Proposed atomic child fields

| Proposed child (new ID only if separately authorized) | Date handling | Supported scope and limits | Proposed graph treatment |
|---|---|---|---|
| **Noticiero Digital reportó un DDoS y casi cinco días de inaccesibilidad (30 agosto–3 septiembre de 2019)** | `probable_start_date` / primary event date `2019-08-30`; preserve the range through `2019-09-03`; publication is Crónica Uno `2019-10-05` | About 50 million requests in one day, database saturation and near-five-day inaccessibility are an interview account, not measured public telemetry. ([Crónica Uno](https://cronica.uno/fanb-activo-protocolos-ante-hackers-mientras-ataca-a-portales-de-medios-de-comunicacion/)) | Named Noticiero Digital victim requires entity resolution. Availability/DDoS and attrition may remain qualified; no actor, mechanism detail, data or common-campaign claim. |
| **CNVE24 reportó más de 12 horas de ataques contra su plataforma (14 septiembre de 2019; inicio no resuelto)** | Use `2019-09-14` as the exact report/observation date; do not infer an attack start from “more than twelve hours” | Exact SNTP card reports over 1,000 attacks and more than 12 hours; RedesAyuda describes more than 1,000 simultaneous requests and temporary access loss. Neither publishes logs. ([SNTP](https://x.com/sntpvenezuela/status/1172962559542124546), [RedesAyuda](https://redesayuda.org/wp-content/uploads/2020/09/RedesAyuda-Informe-Publico-Anual-2019-ESPANOL-FINAL-Agosto.pdf)) | Named CNVE24 victim requires entity resolution. Keep date/start distinction, medium DDoS claim confidence, unknown actor and unknown data impact. Do not count SNTP and RedesAyuda as independent telemetry. |
| **El Pitazo reportó un DDoS y dos días de indisponibilidad (30 septiembre–2 octubre de 2019)** | `probable_start_date` / primary event date `2019-09-30`; preserve the stated end date `2019-10-02`; publication/report date `2019-10-02` | IPYS reports a target-specific DDoS, server-resource consumption and two-day outage; the director did not know origin/reason. ([IPYS / Voces del Sur](https://vocesdelsurunidas.org/incidentes/nuevo-ataque-contra-pagina-web-de-el-pitazo/)) | Reuse canonical El Pitazo entity `BAGCEL0H0arT6PwC69k3q`. Keep outage and DDoS language source-qualified; no actor, telemetry, data effect or relation to the July claim. |

If the parent is split, the current aggregate should be excluded from the main
scope as a preserved `duplicate_record`/superseded pack only after the atomic
children are independently validated. Exclusion means no public double count,
not deletion. Do not leave the current row included as a four-outlet aggregate.

## Unresolved events and dates — no child proposed yet

### El Pitazo “July 2019” claim

The current chronology uses `2019-07-01` because the Crónica Uno article says
“1° de julio de 2019,” 20:50 through the following morning 06:40, and 1,800 IP
addresses. The same article also says the overnight endpoint was “sábado 2,”
which is incompatible with the 2019 calendar: 1 July 2019 was Monday and 2
July was Tuesday. ([Crónica Uno](https://cronica.uno/fanb-activo-protocolos-ante-hackers-mientras-ataca-a-portales-de-medios-de-comunicacion/))

This is more than a weekday typo. The exact times, overnight Friday/Saturday
pattern and 1,800-IP figure closely match the first-party El Pitazo report
published 1 July **2018**, which dates the underlying event to Friday 29–
Saturday 30 June 2018. Espacio Público reproduces that 2018 event and its
footnote separately labels the same dates. ([El Pitazo primary, 1 July 2018](https://elpitazo.net/regiones/gran-caracas/el-pitazo-sufrio-dos-nuevos-ataques-masivos-a-sus-servidores/),
 [Espacio Público, 2 July 2018](https://espaciopublico.ong/portal-web-el-pitazo-sufrio-nuevos-ataques-a-sus-servidores/))

The existing 2018 record `pIBNukPRjrEvDna3HhDuH` is a separately audited,
source-supported 29–30 June 2018 event. The historical audit records that its
first-party El Pitazo report, Espacio Público and RedesAyuda agree on that
event; it also explicitly excludes March 2017 and November 2018 material. The
2019 Crónica wording may be a misdated/reused account, but this packet does not
resolve whether it represents a second July event, a wrong-year citation, or a
republication. Do **not** create a 2019-07-01 child, move the Crónica/Freedom
House rows into the 2018 record, or use the report window to manufacture a date.
Leave the date and event identity unresolved for Root.

Freedom House says only that El Pitazo was offline for several hours after a
July DDoS and cites the October Crónica article; it does not independently
solve the year or provide a day-level event date. ([Freedom House C8](https://freedomhouse.org/country/venezuela/freedom-net/2020))

### Crónica Uno recurring attacks

Crónica Uno's director reported recurring DDoS activity and at least two large
attacks that affected the portal, but the current graph has no event date,
duration or separate target-specific source for either attack. The 5 October
2019 article date is a publication date, not an attack date. ([Crónica Uno](https://cronica.uno/fanb-activo-protocolos-ante-hackers-mientras-ataca-a-portales-de-medios-de-comunicacion/))

Do not turn “at least two” into one child, because that would still pack
multiple underlying events. Do not create two undated children, assign October
5, or infer dates from the 1 June 2019–31 May 2020 Freedom House coverage
window. Hold the Crónica Uno event identity unresolved pending date-specific
support. The Crónica source may remain preserved as parent provenance and
campaign context, but it is not a dated child record.

## Source allocation proposal

Allocation is claim-scoped. Reusing an aggregate report on a child is not
independent corroboration; a source must not be copied with broader claims than
it actually supports.

| Current source | Historical/fresh access status and actual support | Proposed allocation |
|---|---|---|
| `EJt9N3NpOnt-I2uqsjJ4M` — [Freedom House](https://freedomhouse.org/country/venezuela/freedom-net/2020), published 2020-10-14 | Historical full live report, C8 passage and footnote inspected 2026-08-31. It names the four outlets, gives CNVE24’s September “over 1,000 / over 12 hours” and El Pitazo’s July claim, and characterizes military involvement as likely based on Crónica—not forensic attribution. The 21 linked X statuses were unrelated to C8. A bounded fresh page spot-check on 2026-09-08 confirmed the same C8 wording. | Allocate as dependent context to Noticiero Digital and CNVE24; allocate its July statement only to the unresolved El Pitazo date lead. Do not use it as support for the 30 Sep–2 Oct El Pitazo child, for a Crónica date, or for a common actor. |
| `audit-row85-cronica-20191005` — [Crónica Uno](https://cronica.uno/fanb-activo-protocolos-ante-hackers-mientras-ataca-a-portales-de-medios-de-comunicacion/), published 2019-10-05 | Historical full 12,306-character article, byline/date and images inspected 2026-08-31. Fresh 2026-09-08 spot-check confirms the Noticiero date range, CNVE passage and the internally conflicting El Pitazo July wording. It is the strongest contemporary synthesis, but its CANTV–CEOFANB allegation relies on unnamed FANB sources. | Primary event source for Noticiero Digital; partial corroboration for CNVE24; source for the unresolved El Pitazo July lead and undated Crónica recurrence. Do not allocate it as proof of El Pitazo 30 Sep–2 Oct. |
| `audit-row85-sntp-x-20190914` — [SNTP exact X card](https://x.com/sntpvenezuela/status/1172962559542124546), published/observed 2019-09-14 | Historical exact official card, account, timestamp and pixels visibly inspected 2026-08-31; no attachment or telemetry. | Allocate only to the CNVE24 child, with 14 September as report/observation date and attack onset unresolved. |
| `audit-row85-redesayuda-20200821` — [RedesAyuda Annual 2019 PDF](https://redesayuda.org/wp-content/uploads/2020/09/RedesAyuda-Informe-Publico-Anual-2019-ESPANOL-FINAL-Agosto.pdf), PDF metadata 2020-08-21 | Historical complete PDF and printed pages 39–40 inspected 2026-08-31. It preserves the CNVE24 report and the 30 Sep–2 Oct El Pitazo report; its figures depend on SNTP/IPYS and are not independent telemetry. | Allocate to CNVE24 and El Pitazo 30 Sep–2 Oct as corroborating source-family evidence. Do not use for the disputed July claim or an undated Crónica child. |
| `audit-row85-voces-20191002` — [IPYS / Voces del Sur](https://vocesdelsurunidas.org/incidentes/nuevo-ataque-contra-pagina-web-de-el-pitazo/), published 2019-10-02 | Historical full live 2,056-character report and generic El Pitazo artwork inspected 2026-08-31. It gives a target-specific 30 Sep–2 Oct DDoS/outage and unknown origin/reason, without logs. | Primary target-specific corroboration for the El Pitazo 30 Sep–2 Oct child only. |

The historical audit also documented and detached two out-of-period sources
(El Diario’s 26 July 2020 event and Cinco8’s January 2021 TalCual report) and
checked all 27 exact X links exposed by the original pages; those findings are
carried forward. They are not child evidence here. See the Batch 84 source
table and X inventory in [`incident-audit-report.md`](../incident-audit-report.md).

## Identity-only duplicate comparison across all 360 records

The database was searched across all 360 incidents, including pending and
excluded statuses, using title/description outlet names, linked victim names or
domains, exact source URLs, and event/date identity. No other record contains
the Crónica Uno + Noticiero Digital + CNVE24 aggregate identity. The exact
Freedom House URL is reused on the distinct Héroes de la Salud record
`u7ljGln6-R5Ofk7VVcVJG`; the RedesAyuda 2019 PDF is reused on the distinct
Sebastiana Barráez record `h1xlgiXHX-rD_tmmynI_j`. Shared reporting URLs are
not duplicate event identity.

Nearest El Pitazo identity matches are:

| Record | Identity/date found in inventory | Result |
|---|---|---|
| `el-pitazo-ddos-2017-03-09` | March 2017 DDoS/desindexation and approximately 17 hours’ inaccessibility | Distinct event; not a duplicate. |
| `pIBNukPRjrEvDna3HhDuH` | First-party 29–30 June 2018 two-phase DDoS; same 20:50–06:40 / 1,800-IP pattern now repeated by the disputed 2019 Crónica wording | Nearest possible duplicate/misdated-source candidate. Preserve as separate audited 2018 event; leave the 2019 date unresolved and do not merge or transfer sources in this packet. |
| `3P32wC-JM5wnfqAxAuFJI` | August 2018 El Pitazo/Armando.info ISP-blocking and access-anomaly record, excluded | Distinct access-interference thread, not DDoS identity. |
| `el-pitazo-whatsapp-phishing-2023-05-26` | May–June 2023 reader-facing WhatsApp impersonation/phishing | Distinct victim/service and date. |
| `I-KVwzXK4SmYdBqfSYMhj` | November 2025 El Pitazo portal/acervo access-loss report | Distinct later event. |

The many 7 August 2017 records that mention El Pitazo in descriptions are
campaign-source/list references for other victims, not evidence that El Pitazo
was the target of this 2019–20 aggregate. No comparator graph was opened; this
was an identity-only comparison as requested. No duplicate, deletion or source
retirement is proposed from the inventory check alone.

## Evidence boundaries and root handoff

- Do not treat the Freedom House coverage period as an incident date.
- Do not treat report/publication dates as attack starts: this is especially
  important for SNTP’s 14 September CNVE24 card and Freedom House’s 14 October
  2020 report.
- Do not assert a single coordinated campaign, CANTV/CEOFANB responsibility,
  malware, internal access, data exposure, or a common operator. The military
  hypothesis is low-confidence anonymous-source reporting only. ([Crónica Uno](https://cronica.uno/fanb-activo-protocolos-ante-hackers-mientras-ataca-a-portales-de-medios-de-comunicacion/),
  [Freedom House](https://freedomhouse.org/country/venezuela/freedom-net/2020))
- Keep Crónica Uno’s event count/date unresolved and keep the El Pitazo July
  year unresolved. Do not manufacture children for either boundary.
- The three proposed children are source-bounded reported availability/DDoS
  episodes, not forensic findings. Preserve unknown vector detail beyond
  reported DDoS, unknown actor and unknown data impact.
- If Root authorizes implementation, create only the three dated child records
  above, resolve named victims, preserve each source row once with the scoped
  allocation, and exclude the current aggregate only after validation. Until
  then, the database remains unchanged and the current parent graph remains
  preserved for adjudication.

This packet is a granularity and evidence-allocation proposal only. Root makes
the final split, status, date and duplicate adjudication.
