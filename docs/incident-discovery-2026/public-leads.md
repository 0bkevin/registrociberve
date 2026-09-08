# Public-sector and infrastructure discovery leads

Discovery-only handoff for the 2026-01-08 through 2026-09-08 window. These
items are **not audited, accepted, or ready to add**. Each viable item needs a
separate incident owner and source-level review. No database or production
writes were made.

## Baseline and duplicate check

I read `AGENTS.md`, `docs/incident-registry-inclusion.md`, the full
`docs/incident-audit-ledger.md` and `docs/incident-audit-report.md`. The
read-only clone reports all 360 records and all statuses:

```text
included              352
pending_verification    2
excluded                6
```

The dated-window query over `incident_date_summaries` returned 62 records,
all `included`, from 2026-01-11 through 2026-07-04. It returned no 2026-07-05
through 2026-09-08 row; that is an inventory observation, not evidence that no
incident occurred. Title/description matching across all statuses was also
run for VPITV, INH, ports/Bolipuertos, CPNB/PNB, INTT and related terms.

Relevant existing records checked during duplicate review:

| ID | Existing record | Relationship to discovery |
|---|---|---|
| `-bLXoTByx_gaHGBqBLvL-` | 2024 unverified claim against INH | Same institution, different dated claim and source set; not an automatic duplicate of the April 2026 server incident. |
| `navzYsYJHxV_TTY4S-w4H` | BlackHexBrotherHood claim attributed to CPNB, 2026-04-09 | Same victim family, different claimed actor/date; the September dark-web item below may still be related and requires source comparison. |
| `X6OzPo3gmSFVO9vjcVjrQ` | 207.5 GB claim attributed to PNB, 2025-12-22 | Older, different claim; not an automatic duplicate. |
| `W1NaT2JPiU9DW5LfA4FpZ` | 62 GB claim attributed to CPNB, 2025-10-18 | Older, different claim; not an automatic duplicate. |
| `eK5BJtAAjsb4kUVuZREJP` | Alleged PNB file, 2025-10-10 | Older, different claim; not an automatic duplicate. |
| `Sn0Bjgf3qBb0yHMdJUQSi` | Alleged 500 GB INTT claim, 2026-01-17 | Different alleged data-leak claim; not the August police operation below. |
| `mSbWQM0bLBm_nDhFKDGFT` | Alleged INTT records, 2026-06-07 | Different alleged data-leak claim; not the August police operation below. |

## Stronger provisional leads

### 1. VPITV live-transmission platform temporarily compromised

- **Event date:** 2026-07-23, approximately 20:00 ET. **Publication:** VPITV
  statement dated 2026-07-24; Monitoreamos also reported it on 2026-07-24.
- **Venezuelan link/victim:** VPITV, a Venezuelan independent news and live
  transmission platform (Caracas/Miami operation).
- **Supported account:** VPITV says a cyberattack temporarily took over its
  live transmission, replacing normal programming with a video attributed to
  “Hackers Turcos CRLS.GNS1963 junto a BALBAL1516,” including Maduro/Chávez
  imagery and political propaganda. The technical team says it regained
  control, activated security protocols and preserved evidence for a US
  investigation. Monitoreamos independently describes the same temporary
  signal compromise.
- **Exact sources:**
  - [VPITV victim statement](https://vpitv.com/lo-ultimo/vpitv-denuncia-ataque-en-contra-de-su-plataforma-de-transmision/)
  - [Monitoreamos corroborating report](https://monitoreamos.com/venezuela/vpitv-ataque-informatico-plataforma-transmision)
  - [VPITV’s embedded X post](https://x.com/VPITV/status/2080486946871116077) (not browser-attested; see access notes below)
- **Why new:** No VPITV 2026 incident was found in any of the 360 reviewed
  rows, including pending and excluded records. This is a distinct platform
  availability/content-integrity event, not an existing CPNB, PDVSA or media
  record.
- **Claims and limits:** The victim statement supports temporary signal
  compromise and recovery. It does not establish the intrusion vector,
  identify the real operator, or prove the named “Turkish hackers” attribution.
  The article’s “preserved evidence” statement is not a public forensic report.
- **Review priority:** High among this pass; the victim statement and a
  separate Venezuelan report provide a concrete event and consequence.

### 2. Instituto Nacional de Hipódromos (INH) server and wagering-platform attack

- **Event date:** 2026-04-19. **Publication:** El Pitazo on 2026-04-19;
  Meridiano’s follow-up on 2026-04-21.
- **Venezuelan link/victim:** Instituto Nacional de Hipódromos (INH), a
  Venezuelan public institution; its La Rinconada wagering totalizers and
  primary/contingency infrastructure were implicated.
- **Supported account:** El Pitazo reports that the INH suspended the scheduled
  race meeting after an “ataque informático masivo” against its servers. A
  Meridiano report reproduces the INH’s subsequent official communiqué/video:
  it says a volumetric DDoS began at 11:00, saturated the provider and took
  the primary server offline; a private contingency address was then shared
  with 12 technical/administrative people, followed ten minutes later by a
  second attack. The communiqué alleges database-port resource exhaustion,
  corrupted-frame scripts and a four-hour-thirty-minute disruption. The race
  meeting was cancelled and bets were later refunded.
- **Exact sources:**
  - [El Pitazo report on the suspension](https://elpitazo.net/caracas/inh-suspende-las-carreras-de-caballos-de-este-19abr-dicen-que-recibieron-un-ataque-informatico-masivo/)
  - [Meridiano report reproducing the INH communiqué](https://meridiano.net/hipismo/inh-da-a-conocer-como-fue-el-ataque-cibernetico-del-pasado-19-de-abril-en-la-rinconada-20264218550)
  - [INH official X post referenced by the report](https://x.com/OficialINH/status/2046530569220112479) (not browser-attested; see access notes)
- **Why new:** No 2026 INH incident was found. The only same-institution row,
  `-bLXoTByx_gaHGBqBLvL-`, is an unrelated 2024 attacker claim.
- **Claims and limits:** The operational details are an INH communiqué quoted
  by secondary outlets, not an independently published forensic report. The
  official X post/video and the alleged internal leak were not readable in
  the independent browser. Do not convert the communiqué’s “sabotage” or
  “internal sabotage” language into established attribution.
- **Review priority:** High enough for a dedicated owner because there is a
  named public victim, a contemporaneous service interruption and a detailed
  official account, but source retrieval should be strengthened.

### 3. PNB action after a private company’s system was allegedly hacked (adjacent public-service lead)

- **Event/publication:** 2026-08-23 (2001 Online report published the same
  day).
- **Venezuelan link/victim:** An unnamed private company in Venezuela; the
  incident intersects public services because the alleged network produced
  forged Siipol and INTT documents and offered unauthorized traffic,
  insurance and medical-document services. The PNB is the responding authority,
  not the victim.
- **Supported account:** 2001 Online reports that the PNB arrested six people
  after the company formally reported a system hack, unauthorized migration
  of its customer portfolio and financial losses. Police reportedly seized six
  laptops and eight phones, plus blank Siipol forms, INTT-branded forms and
  forged medical certificates; the case went to the Ministerio Público.
- **Exact sources:**
  - [2001 Online report](https://2001online.com/sucesos/hackearon-a-una-empresa-para-robarle-clientes-y-emitian-documentos-del-siipol-e-intt-pnb-desmantela-red-202682315120)
  - [Primera Edición report](https://primeraedicioncol.com/pnb-desmantela-red-de-ciberdelito-y-falsificacion-de-documentos-en-el-vigia/)
  - [Mundial Zulia report](https://www.mundialzulia.com/2026/08/venezuela-la-pnb-desmantela-red-de.html)
- **Why new:** No matching August 2026 PNB/INTT incident exists in the 360
  rows. Existing `Sn0Bjgf3qBb0yHMdJUQSi` and `mSbWQM0bLBm_nDhFKDGFT` are
  separate alleged INTT data claims, not this police operation.
- **Claims and limits:** The victim company is unnamed, and the police report
  as summarized does not provide technical evidence, access timeline, or a
  forensic finding. This is a lower-priority, adjacent lead rather than a
  direct government-system compromise.

## Low-confidence watchlist signals (not promoted as credible incidents)

These were retained so the next owner does not mistake them for independently
confirmed public-sector incidents.

### CPNB dark-web listing attributed to Cutzinger — 2026-09-04

[UnderCode News report](https://undercodenews.com/venezuelas-national-police-faces-a-troubling-dark-web-data-leak-report-video/)
describes a Dark Web Intelligence post by `@DailyDarkWeb` showing a forum
title attributing material to the Policía Nacional Bolivariana. The article
does not establish a dataset, size, categories, credentials, access vector or
successful breach. The [exact X post](https://x.com/DailyDarkWeb/status/2095726979781636490)
was not readable in the independent browser. This is a new disclosure date
relative to `navzYsYJHxV_TTY4S-w4H` (2026-04-09) and older PNB/CPNB claims, but
the same-victim relationship means it requires careful event-level deduplication.
Treat as a dark-web intelligence signal only.

### Venezuelan “State Ports Authority” dark-web appearance — 2026-08-11

An [UnderCode LinkedIn post](https://www.linkedin.com/posts/undercode-news_venezuelas-state-ports-authority-appears-activity-7492934350515351553-vQYb)
describes a monitoring post dated 2026-08-11. The rendered post gives no
formal authority name, technical detail, dataset, original dark-web URL or
victim confirmation. It is not safe to map “State Ports Authority” to
Bolipuertos or another Venezuelan entity without a primary source. No direct
duplicate title was found, but this should remain a watchlist item, not an
incident lead.

## Screened out during this pass

- **PDVSA late-2025 ransomware/cyberattack republications:** August reporting
  about oilfield data and an earlier PDVSA attack points back to the existing
  `BQ5j35c4hnNSKMOyYWFQU` record (2025-12-15); not a new 2026 event.
- **27 July 2026 electrical/telecom outage:** the available sector report says
  Corpoelec gave no cause and lists weather/earthquake explanations; it does
  not support cyber attribution. Do not turn an unexplained outage into a
  cyber incident.
- **June undersea-cable/telecom disruption:** available reporting attributes
  the outage to the 24 June earthquakes and physical cable damage, not a
  cyberattack.
- **CNE “new cyberattack” results:** the surfaced El Universal pages are dated
  August 2024, outside the window.
- **IVIC January 8 report:** the report describes physical destruction of
  research facilities and servers in a claimed military attack; it does not
  supply a cyber incident account and was not promoted here.

## Search and access log

### Google via independent local Playwright browser

I used the local Chromium executable specified by the task. Google returned its
`/sorry/index` “Our systems have detected unusual traffic” interstitial rather
than readable result pages; no Google result was used as evidence. The URLs
below are the actual date-bounded searches attempted (2026-09-08 UTC):

1. [site:gov.ve cyberattack July–September](https://www.google.com/search?q=site%3Agov.ve+%28ciberataque+OR+hackeo+OR+%22ataque+inform%C3%A1tico%22%29+Venezuela+after%3A2026-07-04+before%3A2026-09-09)
2. [CERT/Conatel cyberseguridad](https://www.google.com/search?q=site%3Acert.gov.ve+OR+site%3Aconatel.gob.ve+Venezuela+ciberseguridad+after%3A2026-01-07+before%3A2026-09-09)
3. [Venezuela government cyberattack August](https://www.google.com/search?q=Venezuela+ciberataque+gobierno+agosto+2026)
4. [Venezuela hackeo August](https://www.google.com/search?q=Venezuela+hackeo+%22agosto+2026%22)
5. [DDoS July/August](https://www.google.com/search?q=Venezuela+%22ataque+DDoS%22+2026+julio+OR+agosto)
6. [CANTV/Movilnet/Digitel](https://www.google.com/search?q=CANTV+OR+Movilnet+OR+Digitel+ciberataque+2026+julio+agosto)
7. [Corpoelec](https://www.google.com/search?q=CORPOELEC+ciberataque+2026+julio+agosto)
8. [Ransomware August](https://www.google.com/search?q=Venezuela+ransomware+2026+agosto)
9. [Government data leak August](https://www.google.com/search?q=Venezuela+%22filtraci%C3%B3n+de+datos%22+2026+agosto+gobierno)
10. [X Venezuela hackeo](https://www.google.com/search?q=site%3Ax.com+Venezuela+hackeo+after%3A2026-07-04+before%3A2026-09-09)
11. [X CANTV/Movilnet/Corpoelec](https://www.google.com/search?q=site%3Ax.com+%28CANTV+OR+Movilnet+OR+CORPOELEC%29+%28hackeo+OR+ciberataque+OR+ca%C3%ADda%29+after%3A2026-07-04+before%3A2026-09-09)
12. [VECERT](https://www.google.com/search?q=site%3Avecert.gob.ve+OR+site%3Avecert.org.ve+2026+Venezuela+incidente)
13. [English public-services search](https://www.google.com/search?q=Venezuela+cyber+attack+public+services+2026+July+August)
14. [Government incident September](https://www.google.com/search?q=Venezuela+government+cyber+incident+September+2026)

### Fallback web search

The available web search was then used for targeted batches including:

- `Venezuela ataque informático agosto 2026 servicio público organismo estatal`
- `Venezuela ciberataque julio 2026 organismo estatal plataforma`
- `Venezuela hackeo agosto 2026 CANTV Movilnet Corpoelec INTT PNB`
- `Venezuela ataque cibernético 2026 servidores institución`
- `INH Venezuela ataque informático masivo 19 abril 2026`
- `INH ataque informático 19 de abril 2026`, `Instituto Nacional de
  Hipódromos servidores ataque`, and `Manuel Rodríguez ataque informático INH`
- `VPITV ataque plataforma transmisión 23 julio 2026`
- `Venezuela puertos autoridad dark web agosto 2026`
- `CPNB dark web Cutzinger DailyDarkWeb Venezuela 2026`
- `Venezuela PNB red ciberdelito hackearon empresa agosto 2026`

### X/browser limitations

Live X searches for `Venezuela ciberataque`, `CORPOELEC hackeo`, `CANTV
hackeo`, `Venezuela filtración datos` and `Venezuela ciberdelito`, bounded by
`since:2026-07-04 until:2026-09-09`, rendered the X login/onboarding wall in
the independent browser. Direct attempts to inspect the exact VPITV, OficialINH
and DailyDarkWeb status URLs failed with an access/403 response before post
content rendered. No exact X post is therefore treated as browser-attested
evidence; the VPITV and INH leads rely on their accessible article reporting,
while the CPNB and ports items remain low-confidence signals.

