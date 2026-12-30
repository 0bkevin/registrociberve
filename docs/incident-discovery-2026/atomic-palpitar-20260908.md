# Palpitar Trujillano — atomic incident proposal, 2026-09-08

## Decision requested

This is a narrow follow-up for the existing record `zyDNUoQJEOExpIjuG2rSY`
(audit row 105), not a new eight-source audit or a production change. The
record currently has `pending_verification / insufficient_evidence` in the
local preparation database. Under the user's one-underlying-incident rule,
the mixed record should be narrowed into **three atomic, separately reported
account-loss/compromise allegations**, with a continuity note but no claim of
one common intrusion:

1. 15 December 2022 — `@palpitartrujillano1` reportedly hacked and removed.
2. 20 December 2022 — `@PalpitarTrujillanoOficial` reportedly hacked.
3. 25 December 2022 — `@palpitartrujillanoficial` reportedly hacked and removed
   from search; the formal statement was published on 26 December.

Each proposed child is **`pending_verification / insufficient_evidence`**.
The sources establish a concrete victim-reported allegation and the loss of a
successor account, but do not establish an unauthorized login, access method,
credential compromise, Meta telemetry, data access, or a common responsible
party. `included` would overstate the technical evidence. A whole-record
`outside_scope` decision would discard the three specific malicious-activity
allegations, so it is also too broad.

This document is a proposal only. It performs no split, insert, reassignment,
merge, deletion, source import, production write, or deployment.

### Read-only graph checkpoint

The local database `incident_registry_scope_followup_20260908_test` was queried
read-only. The parent graph contains 8 evidence sources, 6 chronology events,
1 date summary, 2 victim links, 1 unknown-actor link, 2 classifications, 2
vectors, 1 impact, 1 severity assessment, 1 verification row and 3 linked
translations. Its current status is `pending_verification / insufficient_evidence`;
the proposed children do not yet exist in the database.

## Why three children, not one pack or one proven campaign

The decisive Espacio Público interview says that, after Meta suspended the
main account on 10 December, the team converted a Palpitar Merideño account
into “Palpitar Trujillano 1”; that account was reported hacked on 15 December.
The team then opened “Palpitar Trujillano Oficial,” reported hacked on 20
December, and later reported that the fourth account opened was vulnerable on
25 December. The article groups four December account-related events, including
the out-of-scope suspension, but does not provide login records, a mechanism, or
an actor. See the live
interview: <https://espaciopublico.ong/hackean-cuenta-en-instagram-del-medio-palpitar-trujillano/>.

IPYS's account-level wording names the three alternative handles as
`@palpitartrujillano1`, `@PalpitarTrujillanoOficial`, and
`@palpitartrujillanoficial`, and describes the later losses as “eliminadas o
hackeadas.” That wording, the source's distinction between “suspension” and
“hackeo,” and the absence of platform evidence require uncertainty. The IPYS
annual-report text was consulted only to resolve handle identity for this
atomicity proposal; it was not imported as a new evidence row.

The dates and newly created successor accounts show a repeated operational
sequence, not three unrelated discovery leads. They do **not** prove that the
same intruder, credentials, technique, or campaign caused all three events.
Therefore:

- represent each date/account/outcome as one underlying incident;
- retain “successor-account sequence, reported by the victim” as contextual
  continuity, not as a fourth incident or a common-actor assertion;
- do not create a campaign/pack parent record;
- keep the mechanism and common source explicitly unknown and unproven.

The 26 December communiqué is a disclosure of the 25 December event and the
sequence, not a fourth child. The CICPC complaint reported after the 20
December event is unverified process context, not a separate incident.

## Proposed atomic children and source mapping

The account spellings below preserve the handle forms in the decisive IPYS
wording. The existing Spanish chronology uses the same dates but does not
store every handle; this table supplies the event-to-account identity needed
for a future authorized split.

| Proposed child | Atomic event and account | Status | Existing source rows that support this child |
|---|---|---|---|
| P1 | **2022-12-15** — `@palpitartrujillano1`, the first alternative account (formed from a Palpitar Merideño account), reportedly hacked and deleted “de raíz.” | `pending_verification / insufficient_evidence` | `_pVmJzgTqSFFuQFkgtxvv` (Espacio Público interview, sequence); `yBtkswIQ__YONf8FByYS0` (IPYS combined alert, sequence); `audit-row105-palpitar-x-1603560741398880256` (first-party replacement-channel post, aftermath/timeline). |
| P2 | **2022-12-20** — `@PalpitarTrujillanoOficial`, the replacement opened after P1, reportedly hacked; Palpitar's post/communiqué calls this the third attack in ten days. | `pending_verification / insufficient_evidence` | `_pVmJzgTqSFFuQFkgtxvv` (direct interview); `yBtkswIQ__YONf8FByYS0` (IPYS combined alert); `audit-row105-palpitar-x-1605343924419182593` (first-party post and communiqué). |
| P3 | **2022-12-25** — `@palpitartrujillanoficial`, the last profile created by the medium, reportedly hacked and no longer searchable; the formal statement was posted 2022-12-26. | `pending_verification / insufficient_evidence` | `_pVmJzgTqSFFuQFkgtxvv` (direct interview); `yBtkswIQ__YONf8FByYS0` (IPYS combined alert); `audit-row105-palpitar-x-1607472675877707779` (first-party official communiqué). |

Source mapping is claim-scoped. The interview and IPYS alert cover the
sequence as a whole and may be referenced by more than one child with their
supported claim narrowed to that child; they are not independent technical
confirmation. The three exact Palpitar X rows provide the event-specific
first-party material. If a future schema migration requires child evidence
rows, preserve the original URL/source identity and provenance rather than
inventing three new source discoveries. Do not count the same aggregate source
as three independent corroborators.

## Context that must not become a child

| Context | Disposition | Existing graph material |
|---|---|---|
| **10 December 2022 — `@palpitartrujillano` main account** reportedly suspended by Meta after third-party reports. | `excluded / outside_scope`: platform-policy enforcement/suspension alone is not a cyber incident and is not evidence of credential compromise. Retain as labeled chronology context. | The first chronology event; `_pVmJzgTqSFFuQFkgtxvv`, `yBtkswIQ__YONf8FByYS0`; no child mapping. |
| **22–23 December 2022 — Noticia y Punto / `noticiaypunto.com`** possible DNS blocking on Cantv, Digitel and Movistar, with an OONI result dated 23 December. | `excluded / outside_scope`: standalone ISP access filtering, with an OONI false-positive warning, is a separate victim/context thread. It does not support any Palpitar account claim or common operation. | Victim `victim-noticia-y-punto`; chronology event 4; classification `availability / dns_blocking_or_selective_website_blocking`; vector `web`; `audit-row105-ipys-x-1606334698090815488`, plus derivative context rows `EX5CV5K1IIL7CGLeAPMES` and `o6hxZE-N-AhYWpPo0urMM`. |
| **26 December 2022 communiqué** describing the prior-day event and active alternate channels. | Disclosure evidence for P3 and sequence context, not a fourth incident. | `audit-row105-palpitar-x-1607472675877707779`; chronology event 6. |

The Noticia y Punto victim link, DNS classification/vector, ISP source rows and
derivative summaries must remain visibly labeled context in the preserved audit
trail. They must not be copied into a Palpitar child as a second attack vector,
second victim, or corroboration. No provider intent, DDoS, or causal relation is
inferred.

## Pending evidence boundary

The three child allegations are specific enough to remain pending rather than
outside scope: an identified victim and contemporaneous first-party statements
report account loss using hack/attack language, followed by creation of a
successor account. They remain pending because no reviewed source supplies:

- Meta account records, recovery notices, login alerts or platform telemetry;
- the access method, compromised credential, or evidence of unauthorized login;
- a forensic artifact or independent technical confirmation for any child;
- the CICPC complaint file or outcome;
- an actor identity or evidence that one actor/technique linked P1, P2 and P3;
- evidence of internal-system, credential-store, personal-data or financial
  impact.

The primary claimed classification may remain
`ENISA_RSIT 1003 / intrusions / unprivileged_account_compromise` at medium
confidence for each pending allegation, with primary vector `unknown`, only if
the claim is explicitly qualified as reported and unverified. The DNS
classification/vector is not a child classification. Impact should be limited
to reported social-account channel loss; data, credentials, internal systems,
actor, duration and technical cause remain unknown. The existing medium
severity is provisional and not an admission finding; any future child severity
must be recomputed from child-local account availability effects.

## Historical source-audit carry-forward

All eight existing source rows and their prior findings are carried forward from
[`followup-palpitar-20260908.md`](followup-palpitar-20260908.md). The prior
Chromium checks of the four exact X posts and attached media were performed on
**2026-09-01 UTC** and are **historical**, not fresh 2026-09-08 verification.
No X status, HTTP result or search snippet is being used as proof. The source
roles are retained as follows:

| Source ID | Historical role in this proposal |
|---|---|
| `_pVmJzgTqSFFuQFkgtxvv` — Espacio Público | Strongest direct interview; supports the victim-reported P1/P2/P3 sequence, not technical takeover. |
| `EX5CV5K1IIL7CGLeAPMES` — Efecto Cocuyo | Derivative annual-sector context; no child-specific confirmation. |
| `yBtkswIQ__YONf8FByYS0` — IPYS Venezuela alert | Institutional report covering the Palpitar sequence and the separate Noticia y Punto section; no common cause. |
| `o6hxZE-N-AhYWpPo0urMM` — Infobae | Derivative Noticia y Punto blocking context only. |
| `audit-row105-palpitar-x-1603560741398880256` | Historical first-party P1 aftermath/replacement-channel timeline; not technical proof. |
| `audit-row105-palpitar-x-1605343924419182593` | Historical first-party P2 characterization and communiqué; not platform logs or common-actor proof. |
| `audit-row105-palpitar-x-1607472675877707779` | Historical first-party P3 official communiqué; strongest statement of what Palpitar reported, not technical proof. |
| `audit-row105-ipys-x-1606334698090815488` | Historical IPYS/OONI Noticia y Punto access anomaly; out-of-scope context only, with false-positive limitation. |

For this atomicity question only, the Espacio Público interview was re-opened
on 2026-09-08; this was a decisive-source confirmation, not a fresh audit of
the eight rows. The handle identity was cross-checked against the published
IPYS annual-report text without adding that report to the database. The prior
source limitations, historical access labels, media hashes and missing-evidence
list remain authoritative.

## Identity-only duplicate inventory

The local database was queried read-only across all 360 incidents, including
pending and excluded records. Identity checks covered titles/descriptions,
victim names/domains, the three account handles, the 15/20/25 December dates,
and all eight exact source URLs. Only `zyDNUoQJEOExpIjuG2rSY` has the Palpitar
Trujillano or `noticiaypunto.com` victim identity and the reviewed source set;
no existing record reproduces this three-account sequence. Similar Instagram,
media, ISP or account records are unrelated. This was an identity comparison
only; no additional incident review was performed.

## Future implementation guardrails (not executed)

If a separately authorized data change is later approved, it should:

1. Create exactly three child records, one per date/account above, and no
   fourth aggregate/campaign record.
2. Set each child to `pending_verification / insufficient_evidence`, with
   child-local dates 15, 20 and 25 December respectively; retain the 26
   December disclosure on P3.
3. Link Palpitar Trujillano as the direct victim for all three. Do not link
   Noticia y Punto to any child. Do not assign an actor or replicate a common
   unknown actor as if attribution were established.
4. Preserve the eight source rows and original audit trail. Allocate only the
   P1/P2/P3 claim slices above; keep Meta/ISP material as labeled provenance,
   never as child evidence of compromise.
5. Preserve the unknown mechanism/common-source limitation, missing evidence,
   historical X labels and the distinction between reported loss and proven
   unauthorized access. Rebuild counts/snapshots only in a separate release
   task; this proposal does not change the local or production dataset.
