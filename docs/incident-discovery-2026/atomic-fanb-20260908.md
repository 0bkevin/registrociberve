# FANB 420 GB claim — atomic relationship and release review (8 September 2026)

**Target:** `XkeMKxe-WacUJAUTbJGry`

**Target claim date:** 23 January 2026

**Public claimant:** `malconguerra2`

**Scope:** one bounded relationship/release review of the target; comparator identity checks only

## Decision in brief

Keep `XkeMKxe-WacUJAUTbJGry` as an **included, claim-scoped provenance record**. Its
recovered DarkForums post and visible sample-like material are enough to document
that a public claim was made, but they do not confirm a FANB compromise, a 420 GB
dataset, unauthorized access, exfiltration, affected people, or operational impact.
The current `included / registry_criteria_met` disposition is therefore compatible
with the evidence only when those limits remain visible; `included` must not be
read as confirmation of the allegation.

The relationship to `rPyrjUP4sQsDUrxICc576` (29 September 2025, same claimant,
FANB, approximately 400 GB claim) is best recorded as:

> **Possible update, continuation, or repackaging of the same alleged corpus;
> underlying corpus and intrusion identity unresolved.**

The two publication dates and exact DarkForums URLs establish distinct public
posts, not distinct underlying intrusions. Conversely, the absence of dataset
hashes, downloadable content, or matched records prevents proving that the
posts refer to one corpus. Do not force either a merge or a distinct-intrusion
finding. Keep both public claims separately traceable and expose the provisional
relationship as uncertainty-aware context.

The additional comparator `bGTC2o7fJirGLxWk_LbO4` (3 October 2025, same claimant,
Milicia Bolivariana, 15.2 GB claim) is only a same-actor/military-theme identity
comparator. Its different victim entity does not support merging it with either
FANB record.

## Read boundary and provenance limits

This is a targeted atomicity follow-up, not a new source audit. The local database
was queried read-only:

```text
container: registrociberve-incident-audit
database: incident_registry_scope_followup_20260908_test
user: postgres
```

The complete target graph was read: incident, evidence, chronology, date summary,
victim and attacker edges/entities, verification, impact, severity,
classification, vector, and target-local translations. The comparator reads were
restricted to identity fields (incident identity/title, date summary, victim and
actor identity, and source URL/title/date metadata). The comparator source bodies,
media, download areas, and technical claims were **not** re-audited here.

This execution used the accepted exact Luna/xhigh configuration; the interface did
not expose a Fast service-tier selector, so no Fast-tier claim is made for this
packet. No production database, local database, source row, relationship,
translation, or registry status was changed. No new record was created and no
source was downloaded or transferred.

The target's source inspection, media inspection, and traceability hashes below
are carried forward from the completed historical audit in
[`docs/incident-audit-report.md`](../incident-audit-report.md), principally the
row-300 section. They are **historical source-audit findings** from 4 September
2026, not fresh browser verification on 8 September. The fresh work in this
packet is the final-graph read and bounded relationship analysis. A current URL
fetch, HTTP response, search snippet, or unavailable page is not treated as
evidence.

## Current target graph

The target currently has the following complete graph. A count of zero for
incident-local translations does not mean the global entity translations should
be removed: the shared actor profile has one English translation and the shared
FANB victim profile has one English industry translation; neither adds incident
evidence.

| Graph component | Current value |
|---|---|
| Incident | `included`; reason `registry_criteria_met`; title qualifies the 420 GB statement as a claim and says authenticity is unconfirmed |
| Description | 23-Jan-2026 DarkForums publication attributed to six FANB components; alleged 140 GB compressed / approximately 420 GB uncompressed / 351,309 main folders; apparent personal/military sample material; no confirmed provenance, access, exfiltration, or impact |
| Date summary | `publicly_reported_at=2026-01-23`; `attacker_claimed_at=2026-01-23`; `primary_timeline_date=2026-01-23`; `probable_start_date=NULL`; date confidence `low` |
| Chronology | One `claim` event on 2026-01-23; raw post display `23-01-26 08:16 PM`, modified `10:27 PM` |
| Evidence | One primary `threat_actor_claim` source; `medium` for publication/claim provenance, not for the alleged breach |
| Victim | One direct-victim edge to `Fuerza Armada Nacional Bolivariana (FANB)`; government/defense, critical, public service |
| Actor | One `claimed_actor` edge to `malconguerra2`; attribution basis `actor_claim`, confidence `medium`; this establishes authorship of the forum claim, not technical participation |
| Verification | No official statement; missing chain of custody, dataset hashes, independent FANB provenance, access/exfiltration evidence, inspectable video, affected people/systems, and FANB notification |
| Impact | `exfiltration_claimed=true`; all confirmation/impact fields unknown or null; no confirmed data leak, people, systems, service, financial, confidentiality, integrity, or availability impact; `service_disrupted=false` is schema-required and not proof of continuity |
| Classification/vector | Low-confidence `information_content_security / leak_of_confidential_information`; vector `unknown` because no access method, vulnerability, credential, malware, or acquisition method is identified |
| Severity | `unknown`, confidence `low`; information impact `suspected`, all other dimensions unknown |
| Target-local translations | 0; preserve the shared actor/victim profile translations |

### Target source and historical traceability

The stored canonical URL is [DarkForums — DOCUMENTS VENEZUELA ARMED FORCES
MASSIVE 420GB - 23/01/2026](https://darkforums.as/Thread-Document-VENEZUELA-ARMED-FORCES-MASSIVE-420GB-23-01-2026).
The stored `.ru` address redirected to the `.as` address. The historical audit
recovered the complete thread directly and through authenticated Firecrawl. It
recorded that the visible author was `malconguerra2`, the post displayed
23 January 2026 at 20:16 (modified 22:27), and the post named six FANB
components. The quantities and categories below remain **claims made by the
post**, not normalized facts:

- 140 GB compressed, approximately 420 GB uncompressed, and 351,309 main
  folders;
- photos/portraits, signatures, fingerprints, family relationships, and other
  apparent structured personal/military material; and
- two apparent image montages plus a Files.fm sample-video landing page.

The historical traceability fields are:

| Artifact | Historical traceability |
|---|---|
| Direct thread response | SHA-256 `5075f81fc86a0a3e60d1d0c9ce839dbd962aba629546fa6618cd0667fa655a41` |
| Authenticated Firecrawl response | SHA-256 `7f8c10939a63a79a1d831f25a4023491955c1a0b3ce6802bfbc5b06663b0ac90` |
| `SAMPLE-ARMY-VE.png` | 1023×706 PNG; SHA-256 `f7f6b79ff1c49435d039c2f0d3b5b2aff8dd4467fab3c191383183608b842e75` |
| `ARMY-SOL.png` | 1541×1247 PNG; SHA-256 `a0d547149aece5e28457d2838df5c0984dc47fc632f8e1428f8a60516db2aeed` |
| Files.fm landing response | SHA-256 `43c785b431da22260199a68d57defa599c0f2366f528aa6a5993548d1cb80ef8`; identifies an MP4 but the video was not renderable |

The two images were historically inspected separately and showed apparent
portraits, signatures, and fingerprints. The audit deliberately did not repeat
or publish visible personal data. The Files.fm URL returned 403 directly; the
authenticated landing response exposed metadata only, not an inspectable video.
No raw dataset, authenticated download, dataset hash, stable row identifier, or
FANB confirmation was obtained. The apparent images prove public presentation of
sample-like material, not the material's identity, origin, completeness, or
representativeness.

## Comparator identity checks (not source re-audits)

The following fields are sufficient for identity comparison, but not for
reconstructing either comparator's technical evidence.

| Record | Identity fields read | Relationship relevance |
|---|---|---|
| `rPyrjUP4sQsDUrxICc576` | `malconguerra2`; FANB direct-victim edge; primary claim date and public date 2025-09-29; source URL [DarkForums — National Armed Forces of Venezuela and main entities corrupt, UPDATE DATA 27-09-2025](https://darkforums.as/Thread-National-Armed-Forces-of-Venezuela-and-main-entities-corrupt-UPDATE-DATA-27-09-2025); source displays 29-09-25 and says `UPDATE DATA 27/09/2025` | Strong identity overlap: same public pseudonym, same broad FANB target, same forum lineage, and the historical row-265 record is the approximately 400 GB claim. The source body/media were not re-opened in this packet. |
| `bGTC2o7fJirGLxWk_LbO4` | `malconguerra2`; Milicia Bolivariana direct-victim edge; primary claim/public date 2025-10-03; source URL [DarkForums — VENEZUELA Bolivarian Militia UPDATED 163.5k, 15.2GB](https://darkforums.as/Thread-VENEZUELA-Bolivarian-Militia-UPDATED-163-5k-15-2GB); source displays 03-10-25 | Same actor and military-data theme only. Milicia is a different victim entity from the FANB edge used by the target; this comparator is context, not a demonstrated duplicate or same-corpus match. The source body/media were not re-opened in this packet. |

The historical row-265 audit described its source as a 29 September 2025
`UPDATE DATA 27/09/2025` FANB claim with approximately 400 GB uncompressed and
apparent photos/signatures/fingerprints. That description is used here only as
carry-forward context for the requested comparator. It is not a fresh source
finding, and no row-265 sample was downloaded or compared against the row-300
files in this review.

## Relationship assessment

### What is established

1. The same public pseudonym, `malconguerra2`, is stored as the claimed author
   of both FANB posts. This is strong evidence of a shared publication identity,
   not proof of the operator's real identity or technical access.
2. Both posts use DarkForums and concern alleged Venezuelan military/FANB data.
   The January target explicitly names six FANB components; the September
   comparator is the earlier FANB claim. This supports a common claim lineage.
3. The claim phenotype overlaps: both posts are described as presenting
   military/personal data with apparent photos or portraits, signatures,
   fingerprints, and family relationships, while asserting large volumes.
   The January post changes the claimed quantities and folder count.

### What is not established

1. No exact same record, person, identifier, filename, dataset hash, image hash
   across the two posts, or authenticated downloadable corpus has been matched.
   The target's per-response and per-image hashes document its own historical
   retrieval; they do not establish equality with the comparator's underlying
   files. Distinct source URLs and distinct media files are publication-level
   differences, not proof that the underlying alleged data are different.
2. No source establishes that either apparent sample originated at the FANB,
   was acquired through unauthorized access, was exfiltrated, or represented
   the claimed scale. No raw leak was downloaded, and no personal data were
   reproduced in this memo.
3. Different post dates (29 September 2025 versus 23 January 2026) establish
   two publication events. They do **not** establish two distinct intrusions:
   one intrusion can be advertised later, updated, split, repackaged, or
   re-sold. The January post's distinct URL similarly establishes a distinct
   publication object, not a distinct technical event.
4. Missing hashes and missing raw files prevent proving a merge or same-corpus
   relationship. That evidentiary gap is not positive evidence of distinctness.

### Are the apparent artifacts the same?

Only at the category level is there a documented resemblance. The historical
descriptions of both FANB claims mention apparent military portraits/photos,
signatures, fingerprints and family relationships. That resemblance is
consistent with an update, continuation, or repackaging, but it is not an
artifact match. There is no recorded cross-row image hash, pixel match, stable
record value, filename continuity, dataset hash, or accessible underlying file
on which to base a stronger conclusion. The correct answer is therefore:

> **Similar apparent artifact categories; same artifacts not demonstrated.**

The Milicia comparator adds a related military-data pattern but no FANB-specific
artifact identity. Its common claimant is useful actor context only.

## Release recommendation and future guardrails

Release `XkeMKxe-WacUJAUTbJGry` as an included, claim-provenance record with its
current cautious graph. Keep the date explicitly as the DarkForums publication/
claim date, not a verified compromise date. Keep `leak_of_confidential_information`
low-confidence, vector unknown, exfiltration claimed but unconfirmed, and all
actual impact fields unknown. Do not expose 420 GB, 351,309 folders, FANB
provenance, or affected-person counts as established facts.

Add or display a non-destructive relationship note equivalent to:

> The 23-Jan-2026 `malconguerra2` FANB post may update, continue, or repackage
> the 29-Sep-2025 FANB claim (`rPyrjUP4sQsDUrxICc576`). The same public claimant,
> forum, target family, and apparent artifact categories support a possible
> lineage, but different publication objects do not prove distinct intrusions,
> and missing dataset hashes/raw files do not prove a merge. Treat both as
> separately traceable public claims; do not count them as two confirmed breaches
> or collapse them into one record without new corpus-level evidence.

Keep `rPyrjUP4sQsDUrxICc576` as its own traceable claim and keep
`bGTC2o7fJirGLxWk_LbO4` as separate Milicia context. Do not merge, delete, move
sources, create a new incident, or downgrade the target solely because the
claims may overlap. A future merge or consolidation decision would require at
least one of the following: authenticated raw files from both claims, a
reproducible cross-dataset hash/record match, an explicit author statement that
the January post updates the September corpus, or independent FANB evidence
linking both publications to one event. Until then, the release-safe position is
**separate provenance records with a provisional possible-update relationship,
not forced merge and not forced distinct-intrusion classification**.

This document is a recommendation for Root's adjudication. It contains no DML,
no new record, no deletion, no production action, and no fresh source audit of
either comparator.
