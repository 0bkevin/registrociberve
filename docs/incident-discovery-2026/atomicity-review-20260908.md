# Duplicate-event and single-incident review — 2026-09-08

## Result: not cleared for release

The previous source audit did not enforce the newly explicit **one underlying
incident per counted record** rule. It deliberately retained campaign summaries
and some multi-episode records. Those historical `no duplicate` conclusions do
not certify atomic incident counting. This review found remaining bundles,
parent/child counting overlap and unresolved event identities.

The [hold manifest](atomicity-holds-20260908.json) records **30 existing IDs**
requiring resolution: 28 currently included and two already pending. This is
**not 30 confirmed duplicates**, not 30 exclusions, and not a decision that their
claims are false. Their database statuses have not changed. A release must not
claim a deduplicated, single-event inventory while these issues remain open.

No DML, split, merge, source reassignment, new incident import, deletion,
deployment or production write occurred. The final follow-up dump remains an
unchanged preparation checkpoint, not an atomicity-cleared release candidate.
Its 360 incidents / 1,411 sources / 717 chronology events / 1,227 translations
and 332 included / 13 pending / 15 excluded remain unchanged.

## Coverage and limits

Root screened the entire 360-record title/date/victim inventory, all multiple
victim links, normalized-title equality and source-URL overlap within shared
victim identities. The [identity inventory](atomicity-inventory-20260908.json)
preserves all 360 unique IDs. Root inspected the descriptions, chronologies and
verification limitations of the focused candidates, plus duplicate comparators.
These SQL checks generated candidates only; they did not adjudicate incidents.

Six dedicated Luna/xhigh owners were assigned one existing incident each. Root
reconciled their proposals against local records and carried-forward source
audits. Exact `gpt-5.6-luna` and `xhigh` were accepted; the tool exposes no Fast
tier selector. At most three workers ran alongside Root, the runtime hard limit.
No worker was given a second incident audit; comparison rows were identity-only.

This is **not a fresh 360-incident or 1,411-source re-audit**, and unflagged rows
are not newly certified. Existing individual source findings remain historical,
including their exact-X browser dates and limitations. Root freshly read the
decisive Front Line Defenders COFAVIC report, the Espacio Público Palpitar
interview, CPJ's N33 report, Crónica Uno's October 2019 article and El Pitazo's
1 July 2018 first-party report. Attempts to retrieve the Conviasa August-11
article and its Agenzia Nova republication, and the combined WhatsApp report,
failed; their historical source findings are not relabeled as fresh checks.
No HTTP status or search snippet was accepted as X verification.

## Counting rule for corrections

- One record represents one evidenced event, including its disclosure,
  remediation and later publication phases. Multiple sources are not multiple
  incidents. A later post or changed dataset size does not establish a new breach.
- A new victim, date or hostname is a lead, not by itself proof of a separate
  event. A common actor, campaign hashtag or reporter is not proof of continuity.
- Distinct source-reported recurrences and successor-account incidents can be
  separated. Each resulting record needs its own scoped sources, dates, victims,
  attribution, impact and uncertainty; do not clone the strongest parent finding
  into every child.
- Campaign summaries and undelimited incident series must not add one to the
  same totals as their member incidents. Preserve them as non-counting context.
  Do not invent 50, 100 or 200 incidents from campaign statistics.
- A multi-origin advertised dataset proves, at most, one grouped publication
  claim. It does not prove either one common intrusion or one intrusion per
  institution. Keep such unresolved claims outside a purported atomic count.
- Preserve all old provenance. Never physically delete a duplicate. A confirmed
  duplicate can be excluded with its surviving ID recorded. A campaign parent
  is not necessarily an exact duplicate of one child: its reason must say
  `aggregate`, rather than imply full equivalence or complete child coverage.

These are editorial requirements for the next correction, not an implemented
schema migration, UI feature or automatic deployment gate.

## Evidence-backed split findings

| Existing record | Root adjudication of proposal | Implementation state |
|---|---|---|
| COFAVIC `Fa_h1SB76ewehMBM1payZ` | Two reported episodes, **20 Dec 2016** and **20 Mar 2017**. The [Front Line Defenders report](https://www.frontlinedefenders.org/es/case/cyber-attack-comite-de-familiares-de-victimas-de-los-sucesos-de-febrero-marzo-de-1989-cofavic) expressly distinguishes them. March recovery is not a third incident. December support is retrospective and must not inherit March's first-party evidence. | Split supported; no children inserted. [Owner/source allocation](atomic-cofavic-20260908.md). |
| Conviasa `ouYF7Tgq8eNV7ELw2xNY7` | Separate **2 Aug** and explicitly new **11 Aug 2024** reports. Preserve the exact claim timestamp's UTC/Venezuela distinction. Recovery on 21 Aug, reported 22 Aug, is not another attack. Do not import Metro impact. | Split supported from the historical source graph, not fresh availability. [Owner/source allocation](atomic-conviasa-20260908.md). |
| Palpitar `zyDNUoQJEOExpIjuG2rSY` | The [direct interview](https://espaciopublico.ong/hackean-cuenta-en-instagram-del-medio-palpitar-trujillano/) describes successor accounts lost on **15, 20 and 25 Dec 2022**. Three separate alleged episodes; all retain pending evidence status. Exact handle spellings need preservation; account identity rests on the interview's succession, not case-sensitive spelling. Meta suspension and Noticia y Punto ISP filtering are not children. | Split supported, not three proven intrusions. [Owner/source allocation](atomic-palpitar-20260908.md). |
| Four-media WhatsApp `rdn-whatsapp-phishing-2023-07-21` | The stored source graph identifies RDN (21 July), Correo del Caroní and Radio Fe y Alegría (14 August), and QPEV (16 August 2023). Different reported impersonation targets; a common code-request technique does not establish one intrusion. None establishes successful account takeover. | Four target-specific claim slices proposed, not yet individually admitted or inserted. Existing IPYS/medium reports must be allocated without treating shared reporting as independent corroboration. |
| Freedom House `5TNJ_DuGmxQY47w57QT0Q` | Annual-period summary combines several media and episodes. Do not turn the report year into an attack date, or fabricate a Crónica Uno incident from its presence in the aggregate. The El Pitazo July calendar conflict needs reconciliation before a child is created. | Aggregate not cleared; see [dedicated owner](atomic-freedomhouse-20260908.md) and final reconciliation below. |

Root does not accept the COFAVIC proposal's need to create two new IDs as a
requirement: a guarded correction can retain the existing ID for one narrowed
event and create only the other record, while preserving the original graph in
the immutable checkpoint and explicit lineage. Nor does this review approve an
automatic `duplicate_record` label for every retired aggregate. Both decisions
must be specified in the actual migration; no sources have been moved here.

## Campaign overlap and unresolved boundaries

The [CPJ report](https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/)
describes the N33 campaign and several named victims, not one account event.
The parent `tCJ7XuydwX_ysN_I_Eg8c` overlaps six `n33-*` rows. Root accepts the
[owner's non-counting-parent finding](atomic-n33-20260908.md), but **does not
accept describing all six children as newly verified atomic records**: the
Luis Carlos Díaz row explicitly describes repeated intrusions without individual
dates/counts. Bocaranda's unknown date alone is not duplicate proof. Preserve
campaign context and any unrepresented victims rather than calling the parent
fully superseded by six events.

Other definite aggregate forms include #OpVenezuela 2014, Packrat,
Bandidos/Bandook, GlorySec's 50-site and 100-company claims, and Los Ciberandinos.
The GlorySec summaries overlap the separately stored Tu Ticket and King Bike
claims. The 2014 campaign has a separately stored PSUV takeover. These are
counting relationships, not authority to invent remaining member incidents.

The manifest separately flags CONATEL, VTV, CFG, MINHVI, CANTV and the El Pitazo
WhatsApp sequence for boundary resolution. MPPRIJP's alleged ministry-domain
attack must not absorb an unlinked criminal-records-service outage. Porlamar
and Maiquetía need separate target assessments because their operators and
contradictory evidence differ; neither one airport's denial nor another's
alleged incident transfers to the other.

Hecatombe, the 31-institution payroll post and the three-ministry payroll post
remain grouped release claims with unresolved extraction origins. FANB's
400/420-GB and Milicia publications may overlap, but different publication
dates/URLs do not establish independent intrusions. Likewise BNC's 2025 outage
allegation and 2026 Qilin listing are different reports, not proven independent
breaches. These are holds for uncertainty, not forced merges.

## Duplicate comparison outcomes

Normalized title equality returned **zero groups**. This is not semantic
deduplication proof. The shared-victim/shared-normalized-URL screen returned
12 pairs; Root compared their descriptions and recorded evidence limitations:

| Pair | Result / boundary |
|---|---|
| Presidency `ZERY3QpFnFaM1xKZ0gt0x` / `IbISe63LmwqifGSslOdws` | Previously adjudicated duplicate. First remains excluded; no new action. |
| CICPC `ItKOkD4lOVEbH6puUooMj` / `v42LSGfpbVEBlqV9138Mb` | Previously adjudicated duplicate. First remains excluded; no new action. |
| PSUV `IVfFcoFxxwxCkZ9zYcpSj` / `hAsK2KN8_jZWSVyXbT7bv` | 10-Aug site claim versus 4-Aug database report. Shared articles do not prove event identity; no merge. |
| BANFANB `VNvbd-yqaglj6w9jKrcrN` / `a-jJuKjCJaR8D8DXeV6ON` | Domain-only post already excluded; not a proven duplicate of earlier availability claim. |
| MUD `mud-unidadvenezuela-defacement-2017-07-29` / `mud-unidadvenezuela-defacement-2017-08-06` | First event corrected to28July;6August explicitly described as a recurrence. Retain separate. |
| AMB `38mBgBtIPdLiMlBsVbFBR` / `Fa9VLCaHV-Kxy55gRytle` | Reported data publication versus unrecoverable web claim. Later shared web reporting cannot validate either identity. No merge or clearance of the unrecoverable claim. |
| DGCIM `HnIzthKUDRFGqHVgqWILO` / `IV20FXUkmhOG8ktTpCCmv` | 5-Aug web availability claim versus1–2Aug data publication. Shared article explicitly context; no proven duplicate. |
| Movilnet `OsFmNS2GkwW0_LCeDJBr9` / `tbguardians-movilnet-web-2017-08-07` | GSM/fiber interruption versus website claim; shared reporting is not common-event proof. |
| Aporrea `aporrea-ddos-2023-05-07` / `e4a8rYfSAQj2sNLYt3qey` | 2023 versus2017; old row explicitly labels shared2023article as unrelated context. |
| El Pitazo `el-pitazo-ddos-2017-03-09` / `pIBNukPRjrEvDna3HhDuH` | March2017 versusJune2018; shared retrospective journalism is not a duplicate. |
| Barráez `h1xlgiXHX-rD_tmmynI_j` / `iVr_e58s5j5R5efJNGj9N` | April2019website report versusSeptember2018Twitter loss. Different surface and event. |
| BNC `AdGPxFaW1lzp3ODk2XZFQ` / `ZIJpwH6ybmc9xcCj7aE3s` | July2025outage versusApril2026listing; no proven duplicate, but a later listing alone cannot establish a new underlying breach. Both recorded in hold manifest. |

URL normalization was only a candidate search (scheme, X/Twitter host aliases,
case, query/fragment handling), not permission to rewrite URLs or treat
case-sensitive paths and removed queries as the same evidence. Grouped victim
profiles can also hide parent/child overlaps, so they were inspected separately.

## Avoid false splits

Kontigo's 5/8 January 2026 sequence describes reuse of tokens captured during the
same compromise: two phases are not automatically two incidents. El Cambur's
bounded January–February2017 response and Aporrea's brief interruption/restart
in May2023 can remain one continuous incident unless new evidence establishes
separate boundaries. El Pitazo's overnight June2018 waves require the same
care. A later data publication, disclosure, arrest or restoration is not a new
incident on its own. Several institutional accounts, portals or domains can
belong to one event; the AN/CapitolioTV2018 and embassy2019 examples must not be
split solely by platform/country. The SNV/SUNAVAL identity is not two victims.

## Durable state and validation

### Root reconciliation of the Freedom House owner

Root accepts the [owner's](atomic-freedomhouse-20260908.md) three proposed
event slices: Noticiero Digital (30 August–3 September 2019), CNVE24 (reported
14 September, start unknown) and El Pitazo (30 September–2 October 2019).
These are proposals, not newly admitted child records. Crónica Uno's recurring
attacks lack individual boundaries and must not become one artificial child.

The purported July 2019 El Pitazo episode repeats the 20:50–06:40 and 1,800-IP
details of the existing 29–30 June 2018 record `pIBNukPRjrEvDna3HhDuH`, in
addition to its impossible weekday/date combination. This strengthens a
possible misdated/reused-report relationship; it still does not justify
inventing a 2019 child or forcibly merging sources. The aggregate remains held,
and the established 2018 record is not newly excluded. Freedom House's report
window is not independent resolution of the incident year.

### Dedicated owner ledger

| Assignment | Only incident owned | Root outcome |
|---|---|---|
| `/root/atomic_cofavic` | `Fa_h1SB76ewehMBM1payZ` | Split finding accepted; migration/child admission not applied. |
| `/root/atomic_conviasa` | `ouYF7Tgq8eNV7ELw2xNY7` | Split finding accepted; historical source limits preserved. |
| `/root/atomic_palpitar` | `zyDNUoQJEOExpIjuG2rSY` | Three pending allegations accepted as split proposal; no technical upgrade. |
| `/root/atomic_n33` | `tCJ7XuydwX_ysN_I_Eg8c` | Non-counting aggregate accepted; blanket atomic-child/fully-superseded wording rejected. |
| `/root/atomic_fanb` | `XkeMKxe-WacUJAUTbJGry` | Possible lineage accepted; atomic release clearance rejected. |
| `/root/atomic_freedomhouse` | `5TNJ_DuGmxQY47w57QT0Q` | Three child slices proposed; July/Crónica boundaries remain unresolved. |

All six packets are reviewed proposals. This ledger does not create six new
source audits or completed child records. The other manifest entries are
Root's focused triage findings, not fictitious worker assignments.

### Root reconciliation of the FANB owner

Root accepts the [FANB owner's](atomic-fanb-20260908.md) unresolved
update/repackaging finding and rejection of forced merging. Root **rejects its
recommendation to release both records as included atomic incidents**: cautious
wording about confirmation does not resolve the user's separate counting rule.
Both publication objects can remain traceable without asserting two underlying
incidents. A different victim-profile ID for Milicia likewise does not prove a
disjoint dataset; the pre-existing Milicia audit explicitly flags overlap with
both FANB rows. No source or record is removed, and these three IDs remain on
the release hold. No download of a leaked corpus or personal-record comparison
is required or authorized by this review.

The baseline is `local-dumps/prod-full-dump.followups-final-20260908.dump`,
SHA-256 `4d7b4a275e19eece1e892276a355b753545c7bd37a1acf71a60bcdf0a3a46801`.
`FOLLOWUPS_FINAL_ONLY=1 bun run docs/incident-discovery-2026/check-followups.ts`
passed after this review: all 29 published canonical hashes, source coverage,
translations, counts/views and evidence integrity match. No new dump/restore
was necessary because no database row changed. The original dump is untouched.

Before release, reconcile the held IDs, independently admit each proposed child,
record retained/superseded IDs and source allocations, apply one guarded local
transaction, and validate the new full graph/counts with one checkpoint dump.
Do not publish the present 332 count as certified unique atomic incidents.
The earlier source-audit completion and data-integrity passes remain valid for
their stated scope; they do not close this new editorial requirement.
