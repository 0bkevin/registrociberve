# Private-sector discovery leads (2026-09-08)

Discovery only; no incident is marked audited or completed here. Dates are
event/publication dates in the requested inclusive window (2026-01-08 through
2026-09-08). Ransomware/leak-site entries are claims, not proof of encryption,
exfiltration, file counts, or successful compromise.

## DB comparison

Read-only query against `registrociberve-incident-audit` /
`incident_audit_reviewed`:

```sql
SELECT i.id, d.primary_timeline_date, i.registry_status, i.title
FROM incidents i
JOIN incident_date_summaries d ON d.incident_id = i.id
WHERE d.primary_timeline_date BETWEEN DATE '2026-01-08' AND DATE '2026-09-08'
ORDER BY d.primary_timeline_date, i.id;
```

The query returned 62 dated rows, all with `registry_status = included`; no
`pending_verification` or `excluded` row was skipped. The latest primary date
in the clone is 2026-07-04. Candidate-name/domain matching across all
incident titles, descriptions, and evidence URLs found no Pirámide Seguros or
Venelectronics record. La Occidental has one older, included record:

| Existing ID | Existing date | Existing record | Duplicate interpretation |
|---|---:|---|---|
| `GJsVEnOBA9CbIpL6nTfIK` | 2023-04-21 | ALPHV/BlackCat claim against C.A. de Seguros La Occidental | Same entity, but the 2026 Gunra listing has a different disclosure date and actor; treat as a possible related event, not an automatic duplicate. |

The existing 2025 record `xOkfzaH2hlJhkrEkMEFh0` covers C.A. Venezolana de
Pinturas (2025-05-09) and is discussed below as a screened-out tracker
duplicate, not as a new lead.

## Plausible new leads

### 1. C.A. de Seguros La Occidental / “Occidental” — Gunra claim

- **Event/publication date:** 2026-09-04 (Ransomware.live discovery
  2026-09-04 06:58 UTC; SOCRadar/other trackers report the same date).
- **Entity/geographic tie:** The official company site identifies Seguros La
  Occidental as a Venezuelan insurer founded in 1956, with Caracas and
  Maracaibo/Zulia locations and RIF J-070011300: [official company site](https://laoccidental.grupodgfarm.com/).
- **Claim:** Gunra listed `laoccidental.com`; tracker metadata describes an
  insurance business, approximately US$157m revenue and an alleged 300 GB,
  but those quantities are unverified telemetry/claim metadata. The public
  listing also warns it is a duplicate entry, which likely refers to the
  older same-company record, but a second 2026 listing can still be a distinct
  event.
- **Sources:** [Ransomware.live victim page](https://www.ransomware.live/id/T2NjaWRlbnRhbEBndW5yYQ),
  [SOCRadar victim page](https://socradar.io/free-tools/ransomware-intelligence/victims/occidental-gunra-d03968b4),
  [GalaxyWarden claim analysis](https://www.galaxywarden.com/blog/breach/occidental-gunra-2026-09),
  [Recent Breaches claim analysis](https://recentbreaches.com/breach/occidental-gunra-2026-09).
- **Why new:** No 2026 La Occidental row exists in the reviewed DB. The
  2023 ALPHV record is a different actor/date and should be a relation check,
  not a reason to drop this lead without owner adjudication.
- **Evidence limits:** No company confirmation, regulator filing, sample, or
  forensic report was located in this discovery pass. GalaxyWarden and Recent
  Breaches explicitly call it an unverified leak-site claim; SOCRadar and
  Ransomware.live are tracker derivatives. Do not assert encryption, data
  theft, 300 GB, or exposed credentials as fact.

### 2. Pirámide Seguros — Gunra claim with customer-portal telemetry

- **Event/publication date:** 2026-06-30 (Ransomware.live discovery 12:25
  UTC; SOCRadar publishes the same date; telemetry described as active
  2026-06-22–30).
- **Entity/geographic tie:** SOCRadar identifies Pirámide Seguros as a
  Venezuelan financial-services/insurance company and uses the domain
  `segurospiramide.com`; the Venezuelan insurance-market bulletin lists
  Pirámide C.A. among Venezuelan insurers: [SOCRadar report](https://socradar.io/blog/data-breach/piramide-seguros-gunra-ransomware-2026/),
  [2026 insurance bulletin PDF](https://notiseguros.net/wp-content/uploads/2026/03/Boletin-Cifras-Nro-52-Febrero-2026-bS.pdf).
- **Claim:** Gunra publicly listed Pirámide Seguros. SOCRadar says its
  stealer-log telemetry found about 25 recent credential records on
  customer-facing portals, not corporate workstation credentials; this is
  exposure telemetry and not proof of a ransomware intrusion or of the listed
  count. Ransomware.live shows 708 “compromised users” in its own telemetry,
  which should likewise remain unverified.
- **Sources:** [Ransomware.live victim page](https://www.ransomware.live/id/UGlyw6FtaWRlIFNlZ3Vyb3NAZ3VucmE),
  [SOCRadar report](https://socradar.io/blog/data-breach/piramide-seguros-gunra-ransomware-2026/),
  [Jordi Serrano/KAIROS tracker summary](https://jordiserrano.me/blog/piramide-seguros),
  [HookPhish tracker summary](https://www.hookphish.com/blog/ransomware-group-gunra-hits-piramide-seguros/).
- **Why new:** No Pirámide Seguros row or matching source URL exists in the
  reviewed DB. This is a private Venezuelan insurer/financial-sector lead and
  is not one of the already inventoried 2026 public-sector claims.
- **Evidence limits:** No public statement by Pirámide, regulator notice,
  forensic report, or released sample was located. SOCRadar labels the event
  “Alleged”; all tracker summaries ultimately depend on the Gunra listing and
  telemetry. Do not treat the credential counts as confirmed affected users.

### 3. Venelectronics — LockBit 5 claim against Venezuelan electronics retailer

- **Event/publication date:** 2026-06-18 public report; Ransomware.live
  discovery 2026-06-20 09:19 UTC (its estimated attack date is 2026-05-20).
- **Entity/geographic tie:** Venelectronics’ own site says it is a Venezuelan
  retail/e-commerce business with stores in Caracas and Valencia and national
  shipping: [official company “about” page](https://ns1.venelectronics.com/nosotros.php),
  [official store page](https://venelectronics.com/nuestras-tiendas/).
- **Claim:** LockBit 5 publicly claimed a cyberattack against
  `venelectronics.com`. Ransomware.live shows the listing and describes the
  business as electronics retail; DeXpose reports a June 18 public claim and
  threat to release data. Ransomware.live’s “61 compromised users” and
  “five third-party credentials” are tracker telemetry, not confirmed impact.
- **Sources:** [Ransomware.live victim page](https://www.ransomware.live/id/dmVuZWxlY3Ryb25pY3MuY29tQGxvY2tiaXQ1),
  [DeXpose report](https://www.dexpose.io/lockbit-5-strikes-venezuelan-electronics-retailer-venelectronics/),
  [official site](https://venelectronics.com/).
- **Why new:** No Venelectronics row, title, or evidence URL was found in the
  reviewed DB. It fills the private retail gap and is not the existing IVOO
  Electronics 2025 record.
- **Evidence limits:** DeXpose and Ransomware.live are secondary/tracker
  sources; no official Venelectronics confirmation, forensic report, sample,
  or proof of encryption/exfiltration was located. Use “LockBit 5 claim” as
  the event framing until an owner finds independent corroboration.

## Screened-out or duplicate tracker hits

- **C.A. Venezolana de Pinturas / `venezolanadepinturas.com`:**
  Ransomware.live shows an L Group publication on 2026-08-07 but gives an
  estimated attack date of 2025-05-09 and marks the entry as a duplicate. The
  reviewed DB already has `xOkfzaH2hlJhkrEkMEFh0` for the 2025-05-09 J Group
  claim. This is not a new 2026 event without evidence that the August post is
  a separate attack. [Tracker page](https://www.ransomware.live/id/dmVuZXpvbGFuYWRlcGludHVyYXMuY29tQEwgR3JvdXA).
- **Corporación Prokompra, CHX/C.H. Express, Meditron, FONDONORMA, BNC and
  Cisneros Group:** Ransomware.live’s country query returned these within the
  date window, but each already maps to an included 2026 DB row (or, for the
  two CHX spellings, a same-entity/related listing already represented by the
  C.H. Express record). No new lead was created.
- **Cashea and Credix:** Broad web searches surfaced the February Cashea
  breach and April Credix reporting, both already represented in the reviewed
  DB (`nx4NOkggZBo1YjurOQKWj` and `W-il9FSVwlPWd8kJoAUUm` respectively).
  Root corrected the Credix mapping against the actual database on 2026-09-08;
  `L5V1o_pVhQ9HJAgiZQbJp` is SmartBuy, not Credix.
- **BeyGoo’s unnamed “financial platform in Venezuela”:** The 2026-06-26
  article says only that an unnamed platform appeared in an analyst report; no
  victim name or incident-specific URL was public, so it cannot safely become
  an incident owner lead. [Article](https://es.linkedin.com/pulse/el-sector-financiero-se-mantiene-como-uno-de-los-objetivos-prioritarios-hz7pf).

## Search log and access limitations

### Google (independent Playwright browser)

On 2026-09-08 I ran these 15 safe, date-bounded Google searches in an
independent local Chromium instance. Google returned a `/sorry/index` bot
challenge after the first request, so no Google result was used as evidence;
the attempted query and blocked search URL are retained here for auditability.
The browser was not a shared preview tab. The first attempted URL was
[`google.com/search?q=Venezuela+ransomware+empresa+after:2026-07-04+before:2026-09-09`](https://www.google.com/search?q=Venezuela+ransomware+empresa+after%3A2026-07-04+before%3A2026-09-09&hl=es); subsequent URLs use the same path/query encoding.

1. `Venezuela ransomware empresa after:2026-07-04 before:2026-09-09`
2. `Venezuela "ransomware" "agosto" 2026 empresa`
3. `Venezuela "filtración de datos" empresa after:2026-07-04 before:2026-09-09`
4. `Venezuela "brecha de seguridad" banco after:2026-01-07 before:2026-09-09`
5. `Venezuela ciberataque banco fintech after:2026-07-04 before:2026-09-09`
6. `site:ve "ciberataque" empresa after:2026-07-04 before:2026-09-09`
7. `site:ve "ransomware" after:2026-01-07 before:2026-09-09`
8. `intitle:ransomware Venezuela after:2026-01-07 before:2026-09-09`
9. `"Venezuela" "Qilin" after:2026-01-07 before:2026-09-09`
10. `"Venezuela" "LockBit" after:2026-01-07 before:2026-09-09`
11. `"Venezuela" "The Gentlemen" ransomware 2026`
12. `"Venezuela" "data breach" company after:2026-01-07 before:2026-09-09`
13. `"Caracas" extortion ransomware company 2026`
14. `"Venezuela" "datos expuestos" empresa 2026`
15. `"Venezuela" "acceso no autorizado" empresa after:2026-01-07 before:2026-09-09`

### Fallback web search

Because Google was blocked, I used the available web search for the following
focused query batches (returned URLs were opened/read where relevant):

- `Venezuela ransomware empresa after:2026-07-04 before:2026-09-09`; `Venezuela filtración de datos empresa after:2026-07-04 before:2026-09-09`; `Venezuela ciberataque banco fintech 2026`; `Venezuela ransomware Qilin LockBit 2026`.
- `"Pirámide Seguros" ransomware 2026 Venezuela`; `"Piramide Seguros" ataque ransomware junio 2026`; `"PIRAMIDE SEGUROS" ciberataque Venezuela 2026`; `"plataforma financiera" Venezuela exposición registros 2026`; `Venezuela empresa ransomware julio 2026`; `Venezuela empresa ransomware agosto 2026`.
- `site:socradar.io/blog/data-breach Venezuela 2026 ransomware`; `site:socradar.io/free-tools/ransomware-intelligence/victims Venezuela 2026`; `site:dexpose.io Venezuela ransomware 2026 company`; `site:hookphish.com/blog Venezuela ransomware 2026`; `site:recentbreaches.com/breach Venezuela 2026 ransomware`.
- `Venezuela empresa "ataque informático" 2026 datos clientes`; `Venezuela "datos de clientes" "ciberataque" 2026 empresa`; `Venezuela "exposición de credenciales" empresa 2026`; `Venezuela "filtración de clientes" 2026 empresa`.
- `"Lab Pharma" Venezuela hackeo 2026`; `"Euromercado" Venezuela hackeo 2026`; `"San Diego" Venezuela hackeo datos 2026 empresa`; `"clínica" Caracas hackeo datos 2026`; `"Bimbo" Venezuela proveedor ataque informático 2026`.

The fallback search independently surfaced the Pirámide, Occidental and
Venelectronics reports above, plus duplicate Cashea/Credix results and generic
campaign material. Search results for “Clínica Vida” were Brazil, “Verona 83”
was Italy, and similarly named foreign entities were excluded after checking
official geography.

### Ransomware.live public search (browser, no API/download)

The public search page was directly read at these URLs:

- [`+country:ve after:2026-01-07 before:2026-09-09`](https://www.ransomware.live/search?q=%2Bcountry%3Ave%20after%3A2026-01-07%20before%3A2026-09-09) — 11 matches; three plausible new event leads after DB comparison (Occidental, Pirámide, Venelectronics), one old-event duplicate (Venezolana de Pinturas), and seven already represented.
- [`+country:ve after:2026-07-04`](https://www.ransomware.live/search?q=%2Bcountry%3Ave%20after%3A2026-07-04) — only Occidental and Venezolana de Pinturas; no additional July/August Venezuelan private-sector victim.
- [`+sector:financial +country:ve after:2026-01-07 before:2026-09-09`](https://www.ransomware.live/search?q=%2Bsector%3Afinancial%20%2Bcountry%3Ave%20after%3A2026-01-07%20before%3A2026-09-09) — Pirámide, FONDONORMA, BNC; latter two already in DB.
- [`+website:.ve after:2026-01-07 before:2026-09-09`](https://www.ransomware.live/search?q=%2Bwebsite%3A.ve%20after%3A2026-01-07%20before%3A2026-09-09) — included foreign false positives (Italy, U.S., etc.) and known Venezuelan rows; no additional verified Venezuelan entity after identity checks.

The site was accessible. It states it indexes publicly visible leak-site/open
web information and does not host or inspect stolen content. Its “duplicate
entry,” “compromised users,” and “data exfiltrated” fields are tracker claims
or telemetry; they were not used as independent proof. No active scanning,
file download, secret-dork search, PII copying, or criminal-forum access was
performed. No X post was used as evidence.
