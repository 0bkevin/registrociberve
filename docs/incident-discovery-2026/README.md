# Recent-incident discovery and admission review

Started 2026-09-08. Search window: **2026-01-08 through 2026-09-08** (approximately
the last eight months). Event dates and publication/discovery dates are recorded
separately. Searches cannot establish exhaustive coverage or that unreported
incidents did not occur.

Baseline: commit `ff9b480`, 360 audited records across all registry statuses,
1,411 sources, and scoped dump SHA-256
`24b028c57ef85693d71a7a53bf4bcdbbd6433e0597440a8dd1fe7896bb562323`.
Duplicates must be checked against all 360 records, including pending/excluded
ones, not just the 352-item public list.

## Workflow and assignments

The user requested Luna agents for discovery and source investigation, with the
root limited to orchestration, independent review and reconciliation. Three
concurrent Luna/xhigh discovery workers use the runtime's three available worker
slots. The collaboration interface exposes no Fast service-tier selector; no
Fast attestation is asserted. No other worker model is substituted.

| Worker | Bounded task | Output | Status |
|---|---|---|---|
| discover_public | Government, public services, telecom and infrastructure discovery | public-leads.md | Discovery complete; three leads and two watchlist signals |
| discover_private | Private companies, banking, retail, ransomware/exposure discovery | private-leads.md | Discovery complete; three leads |
| discover_civil | Media, civil society, education, health and account-compromise discovery | civil-leads.md | Discovery complete; five leads |
| review_piramide | One incident: Pirámide Seguros / Gunra claim | review-piramide.md | Root reviewed; propose pending verification |
| review_patria | One incident: Sistema Patria profile misuse / May 2026 | review-patria.md | Root reviewed; propose inclusion with explicit police attribution |
| review_vpitv | One incident: VPITV broadcast takeover / July 2026 | review-vpitv.md | Root reviewed; propose inclusion as victim-reported event |
| review_inh | One incident: INH server outage / April 2026 | review-inh.md | Root reviewed; propose inclusion; technical cause remains attributed |
| review_venelectronics | One incident: Venelectronics / LockBit 5 claim | review-venelectronics.md | Root reviewed; propose pending verification |
| review_occidental | One candidate: La Occidental / Gunra September listing | review-occidental.md | Individual review running |
| review_armando | One incident: Armando.info suspension reported May 6 | review-armando.md | Individual review running |
| review_pitazo | One incident: El Pitazo Instagram suspension May 25 | review-pitazo.md | Individual review running |

Remaining individual-review queue (not assigned concurrently to multiple
owners): El Nacional July 26; unnamed El Vigía company/August police
report. In-scope named-victim leads are prioritized. Watchlist-only signals and
scope rejections do not count as completed incident reviews or accepted additions.

These are discovery assignments, not multi-incident audit assignments. A viable
new lead must subsequently receive one dedicated Luna incident owner and a
separate source-level assessment for each proposed source before root acceptance.
Sources must record exact URL, accessibility, content/claim support, identity,
publication date, primary/secondary quality, corroboration and limitations.
X requires browser inspection of the specific post and its substantive media;
HTTP success and search snippets do not establish post visibility or claim truth.

Search logs distinguish actual Google results/dorks from other search services
and document access limitations. Dorks target public incident reporting, not
exposed secrets or breach corpora. No active probing, credential collection,
malware/breach-data downloads or criminal-forum logins are permitted.

No production writes, Appwrite uploads or deployments are authorized by this
discovery task. Accepted additions will first be documented as reviewed admission
proposals; discovery alone does not publish a record or change statistics.

## Root reconciliation

Individual admission review is in progress. No new incident has been inserted.

Root checked the reviewed database directly: no Pirámide or Venelectronics
title/description match; La Occidental has the older 2023 record
`GJsVEnOBA9CbIpL6nTfIK`. Its 2026 listing requires a separate-event versus
republication decision. Root corrected the discovery packet's Credix ID against
the database; the mistaken ID belonged to SmartBuy. The August Venezolana de
Pinturas tracker listing is already discussed in the 2025 incident description
(`xOkfzaH2hlJhkrEkMEFh0`) and is not a new incident on available evidence.

Root opened the original SOCRadar Pirámide report and DeXpose Venelectronics
report: they support publication of allegations, not independently confirmed
company compromise. SOCRadar's customer-credential telemetry is not proof of
internal intrusion or a confirmed victim count. Neither the tracker date nor
publication date automatically establishes the attack date.

Civil/media scope triage: the site's current methodology includes documented
loss of service and process abuse, and existing record
`qpev-false-copyright-restriction-2023-03-04` covers false copyright complaints.
The three new account-suspension leads therefore merit individual review, with
no assumption of credential compromise or a shared campaign/operator.

The influence-only lead is **screened out of admission**, not labeled a completed
incident audit. Root read the [original Cazadores investigation](https://www.cazadoresdefakenews.info/operacion-digital-inautentica-defiende-alejandro-betancourt-y-ataca-a-medios/)
on 2026-09-08: it describes coordinated propaganda and inauthentic accounts, but
does not establish account takeover, malware, stolen data or service disruption.
Buying/reusing accounts is not evidence that those accounts were hacked. This
is relevant digital-rights context, but insufficient to create a cybersecurity
incident under the present scope; no new row or actor attribution is proposed.
