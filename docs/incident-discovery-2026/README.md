# Recent-incident discovery and admission review

Six supplemental user-provided Venezuelan CTI leads are reviewed separately in
[the VECERT follow-up](vecert-followup.md): two pending-verification admission
proposals and four research holds, with no database changes. These do not change
the original ten-candidate discovery totals below.

Started 2026-09-08. Search window: **2026-01-08 through 2026-09-08** (approximately
the last eight months). Event dates and publication/discovery dates are recorded
separately. Searches cannot establish exhaustive coverage or that unreported
incidents did not occur.

Baseline: commit `ff9b480`, 360 audited records across all registry statuses,
1,411 sources, and scoped dump SHA-256
`24b028c57ef85693d71a7a53bf4bcdbbd6433e0597440a8dd1fe7896bb562323`.
Duplicates must be checked against all 360 records, including pending/excluded
ones, not just the 352-item public list.

## Current scope — user clarification, 2026-09-08

Only malicious third-party activity or attempts against systems, services,
accounts or data qualify. Copyright complaints, platform-policy enforcement,
moderation, suspensions and takedowns alone do not qualify, even when abusive
reporting is alleged. A separate unauthorized access/attack needs its own
support; loss of account availability is not evidence of credential compromise.
The attacker may remain unknown and attack claims must retain their uncertainty.

This supersedes the earlier process-abuse admission rationale. Armando.info,
El Pitazo and El Nacional suspension proposals are now **excluded / outside_scope**,
not pending verification. Their individual source reviews remain preserved;
no new incident rows are proposed for them. The same rule applies regardless of
the affected outlet or organization. See
[the registry admission policy](../incident-registry-inclusion.md).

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
| review_occidental | One candidate: La Occidental / Gunra September listing | review-occidental.md | Root reviewed; hold, unresolved possible duplicate |
| review_armando | One incident: Armando.info suspension reported May 6 | review-armando.md | Root reviewed; excluded / outside_scope after user clarification |
| review_pitazo | One incident: El Pitazo Instagram suspension May 25 | review-pitazo.md | Root reviewed; excluded / outside_scope after user clarification |
| review_nacional | One incident: El Nacional Instagram suspension July 26 | review-nacional.md | Root reviewed; excluded / outside_scope after user clarification |
| review_elvigia | One candidate: unnamed company / El Vigía police report | review-elvigia.md | Root reviewed; propose pending verification, no invented victim |

All ten reviewed candidates have exactly one dedicated incident owner assigned;
no additional discovery pass is queued. In-scope named-victim leads were
prioritized. Watchlist-only signals and
discovery-only scope rejections do not count as completed incident reviews or
accepted additions. The three suspension cases already individually reviewed
retain their completed review history but are not admission recommendations.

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

All ten individual admission reviews and root reconciliations are complete.
**Three inclusion proposals, three pending-verification proposals, one held
possible duplicate and three excluded/out-of-scope cases. No new incident has
been inserted.** These are bounded research results, not a claim of exhaustive
coverage of the period.

The latest root scope disposition at the end of a packet governs over its
earlier reconciliation and worker proposal. The proposals are not executable
migrations; some worker field suggestions required schema/date corrections,
documented explicitly.
No counts manifest, snapshot or original audit decision was changed.

## Final admission recommendations

| Candidate | Date basis | Root recommendation | Individual review |
|---|---|---|---|
| INH / La Rinconada wagering outage | Event and first report: 19 April | Include; operational interruption and institutional cyberattack account; DDoS/insider claims remain attributed | [INH](review-inh.md) |
| Armando.info Instagram/Facebook restrictions | Report: 6 May; onset several days earlier, unknown | Excluded / outside_scope; copyright restrictions, no separately supported attack | [Armando.info](review-armando.md) |
| Sistema Patria profile misuse | First report: 12 May; access/arrest dates unknown | Include as specific police allegation; no platform-wide breach or guilt finding | [Patria](review-patria.md) |
| El Pitazo Instagram suspension | Event: 25–26 May | Excluded / outside_scope; suspension/restoration is not account compromise | [El Pitazo](review-pitazo.md) |
| Venelectronics / LockBit 5 claim | Report: 18 June; tracker discovery: 20 June | Pending; no independently confirmed compromise | [Venelectronics](review-venelectronics.md) |
| Pirámide Seguros / Gunra claim | Report/tracker discovery: 30 June | Pending; tracker/telemetry do not confirm corporate compromise | [Pirámide](review-piramide.md) |
| VPITV broadcast takeover | Event: 23 July; publication: 24 July | Include as victim-reported content substitution; operator/vector unknown | [VPITV](review-vpitv.md) |
| El Nacional Instagram suspension | Reported event: 26 July; disclosure: 13 August | Excluded / outside_scope; copyright complaints, no separately supported attack | [El Nacional](review-nacional.md) |
| Unnamed company / El Vigía police report | Report: 23 August; incident date unknown | Pending; unnamed victim limits verification and deduplication | [El Vigía](review-elvigia.md) |
| La Occidental / Gunra listing | Listing: 4 September; attack date unknown | Hold; possible relationship to 2023 case unresolved; neither insert nor merge | [La Occidental](review-occidental.md) |

The former use of availability/process abuse and the 2023 El Nacional/QPEV
precedent is superseded by the user's narrower scope. That existing row
(`qpev-false-copyright-restriction-2023-03-04`) is flagged for a separate
`excluded` / `outside_scope` database decision, not silently changed or deleted.
The three remaining inclusion proposals concern reported server attacks,
unauthorized profile use and broadcast takeover respectively; their existing
source limitations and attribution qualifications remain in force.
All dates above are in 2026; disclosure-only dates do not establish when access
actually happened.

### Not promoted for admission

- CPNB/Cutzinger September signal: unavailable exact X post and unresolved
  relationship to existing police-data claims. Watchlist only, not a completed
  individual incident review **in this original pass**. The subsequent
  [individual follow-up](review-cpnb-cutzinger.md) recovered both exact X posts
  and now recommends pending verification; no underlying breach is confirmed.
- “State Ports Authority” August signal: formal victim identity and original
  evidence missing. Do not guess Bolipuertos. Watchlist only.
- Influence-only August campaign: scope-screened out below; no proven system,
  data or service compromise in the inspected investigation.
- Venezolana de Pinturas / L Group and late-2025 PDVSA republications:
  represented in existing records; not counted as new 2026 incidents.
- Physical/earthquake/electrical outages and maintenance: no cyber attribution
  inferred. The El Pitazo YouTube removal was kept separate, not independently
  reviewed and is outside scope without a separately supported attack.

### Search and social-source limitations

Actual Google/Google-dork requests in independent Chromium encountered the
unusual-traffic challenge; none produced evidence used here. Workers recorded
the attempted queries and continued with other web searches and public pages.
No challenge bypass or repeated paid-service setup was attempted. No research
API credential was found in the process environment; no secret is stored here.

Three exact X posts were visibly inspected by individual owners: VPITV's
`2080486946871116077`, Armando.info's `2052052261308715382`, and Ewald
Scharfenberg's `2052026585671172443`. The INH and SNTP/El Nacional exact-post
attempts were unavailable and are not verified sources. Some profiles/searches
also showed login/errors; absence of visible results does not prove absence of
a post or incident. El Pitazo's director's exact Instagram reel was readable.
Root's own VPITV X attempt was blocked; Root instead inspected the four
owner-preserved images and independently read the victim's website statement.

### Reconciliation notes

Editorial rule used in reconciliation: inclusion does not require a public
forensic report or a proven attacker identity. An identified victim's concrete
report, or a specific attributed police report, can support an incident with
explicitly limited confidence. Tracker-only listings without primary support
remain pending. Under the subsequent user clarification, reported abuse of
platform complaint processes alone is excluded as outside scope, never silently
relabeled as credential compromise or retained as an unconfirmed cyberattack.
Unresolved repeat listings are held, not automatically inserted or merged.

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

Historical civil/media triage relied on the earlier scope and existing record
`qpev-false-copyright-restriction-2023-03-04` to review three suspension leads.
The later user clarification supersedes that admission rationale, not the
source inspection history. All three are now outside scope; no credential
compromise or shared campaign/operator is inferred.

The influence-only lead is **screened out of admission**, not labeled a completed
incident audit. Root read the [original Cazadores investigation](https://www.cazadoresdefakenews.info/operacion-digital-inautentica-defiende-alejandro-betancourt-y-ataca-a-medios/)
on 2026-09-08: it describes coordinated propaganda and inauthentic accounts, but
does not establish account takeover, malware, stolen data or service disruption.
Buying/reusing accounts is not evidence that those accounts were hacked. This
is relevant digital-rights context, but insufficient to create a cybersecurity
incident under the present scope; no new row or actor attribution is proposed.

## Final checkpoint validation

On 2026-09-08, checked ten distinct review packets, their index links and root
reconciliation sections. `git diff --check` passed; the research directory
contains no supplied Firecrawl/You credential patterns. All individual workers
finished; no research assignment remains running.

Read-only database verification still returns **360 incidents, 1,411 sources,
352 included, two pending and six excluded**. Immutable original dump SHA-256
remains `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`;
the scoped dump remains
`24b028c57ef85693d71a7a53bf4bcdbbd6433e0597440a8dd1fe7896bb562323`.
No new dump/restore was needed because this pass made no audit DML. No
application build, deployment, paid API setup or Appwrite upload was performed.

The subsequent user scope clarification changes documentation and proposed
admission dispositions only. The initial stored status counts above remain
unchanged; they are not evidence that existing records meet the narrowed rule.
No repeat source research or new worker assignment was needed for this scope
decision, and original source-level review results are preserved.

For a subsequent authorized import, use only the **current root-reconciled,
in-scope** proposals; do not insert the three excluded suspension leads.
Preserve source limitations and reuse existing entities. Recheck current-state
claims and unresolved identities before promotion. Any dataset-changing import
must update the reviewed counts manifest and rebuild/validate the embedded
snapshot as described in `../incident-registry-inclusion.md`; these research
documents alone do not change the production site's data.
