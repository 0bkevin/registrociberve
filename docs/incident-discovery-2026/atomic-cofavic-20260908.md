# Atomic granularity review — COFAVIC — 2026-09-08

## Scope and method

This was a dedicated identity/granularity review of only
`Fa_h1SB76ewehMBM1payZ`, the `inc_032_cofavic` owner assignment. It was not a
new audit of the other March 2017 records. Comparators were queried only for
identity, victim, date and exact-source overlap.

The review used the read-only database
`incident_registry_scope_followup_20260908_test` through the audit container,
with 360 incidents, 1,411 evidence rows, 717 chronology rows and current
statuses 332 included / 13 pending / 15 excluded. No database write, new
record, source deletion, source merge, production action or subagent was used.

The prior Batch 26 source audit is carried forward explicitly. It already
rendered the exact COFAVIC X card in a browser, inspected both Front Line
Defenders pages, rendered the PROVEA page and its date anomaly, documented the
IPYS Cloudflare interposition, inspected the complete eight-page joint-NGO PDF,
and inspected the relevant CIDH/OEA PDF passage. No X availability or content
is inferred from HTTP status here, and no fresh decisive source was needed for
the identity/granularity decision.

## Disposition

The evidence supports two distinct reported episodes, not one continuing
intrusion:

* Front Line Defenders retrospectively records a similar attack on **20
  December 2016**.
* COFAVIC's exact official status on **20 March 2017** says the site was
  attacked for the second time in less than three months, was temporarily
  disabled and was being restored.

The 90-day separation and the victim's “second attack” wording establish
separate reported occurrences. Nothing reviewed establishes persistence,
unbroken compromise, a common operator, a common method or a common cause.
The March campaign context does not turn the December and March episodes into
one intrusion.

Accordingly, the current title and record are an incident bundle and do not
meet the requested one-incident-per-record granularity. Narrowing the current
record to March would silently discard a separately dated, specifically sourced
December claim. The supported correction is to split it into two atomic child
records, then retire the aggregate from the main scope as preserved provenance
(recommended status `excluded`, reason `duplicate_record`) after the children
exist. Retirement means exclusion from public incident counts, not deletion.

## Current local record

| Field | Read-only value / implication |
|---|---|
| ID and title | `Fa_h1SB76ewehMBM1payZ` — `Ciberataques contra el sitio web de COFAVIC (20 de diciembre de 2016 y 20 de marzo de 2017)` |
| Current disposition | `included` / `registry_criteria_met`; decided 2026-09-08; `User-approved registry scope decision, 2026-09-07; implemented by root` |
| Victim | COFAVIC, `cofavic.org`, direct victim; the only COFAVIC identity match in all 360 incidents |
| Current date summary | Primary/public/official date `2017-03-20`, high confidence |
| Chronology | `2016-12-20` claim; `2017-03-20` claim; `2017-03-20` remediation; `2017-03-29` disclosure |
| Classification/vector | Availability / `website_outage_or_take_down`; vector unknown |
| Impact | Temporary portal disablement and loss of administrative access; approximately four hours refers to administrative-access recovery, not independently measured public downtime; data impact unknown |
| Attribution | Actor unknown; no public operator, method, internal access, data access or data impact established |
| Verification | Official statement present; recommendation `retain_with_corrections`; missing independent primary December source remains recorded |

## Atomic children and exact source mapping

These are proposal-level children only; no IDs are invented because no new
records were authorized.

### Child A — 20 December 2016

Provisional claim-aware title: **Front Line Defenders registró un ataque similar
contra el sitio web de COFAVIC (20 de diciembre de 2016)**.

* Event date: `2016-12-20`, one `claim` chronology event (`bhW5ra8IVjQc3znG6MnzQ`).
* `HxhqfQQJHdDKuG1goV4nY` — Front Line Defenders Spanish, published
  `2017-03-29`, high-confidence institutional report. It is the only stored
  source that specifically dates this episode. It says the attack was similar
  and that retaliation for COFAVIC's 9 December report was **believed**, not
  established.
* `JOVnywyXDZhpxPwwMmPe0` — Front Line Defenders English, published
  `2017-03-29`, a parallel translation of the same case, not an independent
  corroborator. Its stronger English retaliation wording must not override the
  cautious Spanish formulation.
* No exact December victim post, contemporaneous independent primary source,
  method, actor, duration, public-availability measurement or data effect was
  found in the carried-forward audit.

The conservative status proposal is `pending_verification` /
`insufficient_evidence`: the specific allegation remains preserved, but the
current aggregate's March evidence must not be inherited as confirmation of the
December episode. If the editorial threshold treats one high-quality
retrospective institutional report as sufficient for an explicitly qualified
admission, this child could instead be `included`; either choice must retain
the same uncertainty and claim-aware wording.

### Child B — 20 March 2017

Provisional claim-aware title: **COFAVIC reportó un ataque contra su sitio web y
una inhabilitación temporal (20 de marzo de 2017)**.

* Event date: `2017-03-20`; retain the official/public date and the exact
  primary timestamp `2017-03-20T19:30:22Z` (`3:30 p.m. VET`).
  The existing claim and remediation chronology rows are
  `oIsijjnQv3VW-fmDjQ_99` and `ie5-oDioMxz57UTliy85j`, respectively.
* `audit-src-cofavic-x-843907585304616960` — exact official COFAVIC status,
  primary source. It says this was the second attack in less than three months,
  temporarily disabled the page and was under restoration. It does not prove
  mechanism, actor, four-hour duration, internal access or data effects.
* `kkGf9hX6d_TlPDrjRnzKL` — PROVEA. The body preserves the exact COFAVIC
  status, but its visible publication metadata says `2017-03-15` while the
  body contains the 20 March event; retain that anomaly and do not use 15 March
  as the attack date.
* `audit-src-cofavic-joint-2017-03-21` — contemporaneous letter of nine NGOs,
  dated `2017-03-21` (PDF created 22 March). It independently reports several
  hours of portal suspension and return online after the episode was controlled
  and information was safeguarded; it supplies no telemetry or exact duration.
* `HxhqfQQJHdDKuG1goV4nY` and `JOVnywyXDZhpxPwwMmPe0` — the Front Line pages
  describe both episodes. If source rows are reused for both children, their
  supported-claims text must be child-scoped; the English page remains a
  dependent parallel translation.
* `TMLOAcF0GaLgg2G1q-ytL` — IPYS, dated `2017-03-10`, context only. It predates
  the COFAVIC event and its body was not accessible in the prior audit; it must
  not be mapped as target-specific proof.
* `audit-src-cofavic-cidh-2017` — CIDH/OEA report, context for COFAVIC's
  participation in the 161st session and reports of attacks between 7–17 March;
  it is derivative for this incident and does not strengthen method or
  attribution.
* March chronology may retain the `2017-03-20` remediation event and the
  `2017-03-29` disclosure row (`wIz5Wq2gMDZkAs39uFC8x`). The latter is a
  publication date, not a third attack. If the disclosure row is copied to both
  children because the report covers both episodes, it remains a reporting
  event only. The child should be `included` / `registry_criteria_met` with the
  existing claim, vector, impact and attribution limits.

The bilingual Front Line rows are the only cross-episode evidence. Reusing
them for both children is source reuse, not creation of a duplicate event; the
Spanish and English rows must not be counted as two independent confirmations.
The aggregate's original rows and graph should remain preserved while any
authorized split is validated.

## All-360 identity and overlap check

The read-only identity queries found no other incident with COFAVIC in its
title/description, no other `COFAVIC` victim link, and no other `cofavic.org`
victim/domain link. The exact COFAVIC X, Front Line URLs, IPYS URL and CIDH URL
are unique to this record. Two context URLs are intentionally shared:

* The PROVEA article is also attached to the distinct Acción Solidaria, Caraota
  Digital and PROVEA March 2017 records.
* The joint-NGO PDF is also attached to the distinct Acción Solidaria record.

The nearby March records concern different victims: Caraota Digital, Acción
Solidaria, El Pitazo, PROVEA, Correo del Caroní and the CEV. Shared campaign
context and shared reporting do not establish a common cause or make those
records COFAVIC duplicates. No comparator was re-audited.

## Boundaries and uncertainty to preserve

The words “attack,” “hack” and “cyberattack” are source-reported claims, not
technical findings. Both children should retain unknown vector and actor, no
inferred DDoS/exploitation/malware/credential theft, and unknown
confidentiality, integrity and data impact. The approximately four hours belong
only to March administrative-access recovery; they are not a measured public
outage duration. The December motive remains a qualified belief. The March
campaign context is not evidence of continuity or shared attribution.

## Minimal correction proposal (not implementation)

1. Create exactly two atomic COFAVIC records, one dated 20 December 2016 and
   one dated 20 March 2017, with the source mappings above. Do not create one
   record per article, NGO signatory, source language or campaign peer.
2. Keep the current aggregate and all of its source/chronology/relationship
   rows as an audit artifact during validation; do not delete or merge evidence.
3. After both children are present and independently validated, exclude the
   aggregate from the main registry as `duplicate_record`, with a reason that
   it is superseded by the two atomic records. This avoids double counting while
   preserving the earlier audit trail.
4. Apply the December status decision independently; the conservative default
   is pending verification, while March can retain included status. Any later
   status change must preserve the source limitations above.

Until an authorized implementation exists, the local database remains unchanged
and the current aggregate remains the only stored COFAVIC record.
