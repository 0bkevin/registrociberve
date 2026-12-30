# Individual follow-up: PSUV website availability claim (10 August 2024)

**Incident:** `IVfFcoFxxwxCkZ9zYcpSj`  
**Review date:** 2026-09-08 UTC  
**Dedicated owner:** `followup_psuv` (one incident owner)  
**Database:** local read-only `registrociberve-incident-audit`,
`incident_registry_scope_followup_20260908_test`  
**Scope:** this incident and its evidence graph; `hAsK2KN8_jZWSVyXbT7bv` was
consulted only to test the suspected duplicate relationship. No database,
production, source, merge, deletion, or incident write was performed.

## Recommended disposition

| Field | Current local value | Recommendation |
|---|---|---|
| `registry_status` | `included` | **`pending_verification`** |
| `registry_reason_code` | `registry_criteria_met` | **`insufficient_evidence`** |

### Razón propuesta en español

**`pending_verification` / `insufficient_evidence`.** El canal Telegram
`@AnonymousVzla` publicó el 10 de agosto de 2024 una alegación específica de
que `www.psuv.org.ve` había sido derribado. La publicación y sus imágenes
adjuntas son evidencia primaria de que el reclamo fue publicado, pero están
controladas por el actor y no prueban por sí solas indisponibilidad real,
duración, causalidad, DDoS o desfiguración. No hay medición independiente,
telemetría, confirmación del PSUV, archivo contemporáneo del estado del sitio
ni evidencia de acceso o modificación. Las otras tres fuentes sólo aportan
contexto de la campaña y no nombran el sitio PSUV. El registro debe mantenerse
separado del reporte del 4 de agosto sobre una supuesta extracción de base de
datos (`hAsK2KN8_jZWSVyXbT7bv`).

### Proposed reason in English

**`pending_verification` / `insufficient_evidence`.** The
`@AnonymousVzla` Telegram channel published a specific allegation on 10 August
2024 that `www.psuv.org.ve` had been taken down. The post and its attached
images are primary evidence that the claim was published, but they are
actor-controlled and do not by themselves prove actual unavailability,
duration, causality, DDoS, or defacement. There is no independent measurement,
telemetry, PSUV confirmation, contemporaneous site-state archive, or evidence
of access or modification. The other three sources provide campaign context
only and do not name the PSUV site. Keep this record separate from the 4 August
database-extraction report (`hAsK2KN8_jZWSVyXbT7bv`).

This recommendation records a specific alleged malicious availability event
under verification; it does not find that the site was operational or down,
and it does not attribute a technical method to Anonymous.

## Complete local graph checked

The incident has one row in each of `incidents`,
`incident_date_summaries`, `incident_verifications`, `incident_impacts`,
`incident_severity_assessments`, `incident_classifications`,
`incident_vectors`, `incident_victims`, and `incident_attackers`; one
chronology row; and four attached evidence rows. It has no incident submission
or correction-report row. It has **zero incident-local or source translations**.
The shared entity graph has two unchanged translations: the victim's industry
(`partido político` → `political party`) and the Anonymous profile summary
(`deepl`). No translation was changed or deleted.

The current fields correctly identify the victim as PSUV, the claimed actor as
Anonymous / Anonymous Venezuela / `#CyberHuntersOp`, the primary date as
2024-08-10, classification as low-confidence `undetermined /
unconfirmed_actor_claim`, and vector as unknown. Impact and severity fields do
not confirm downtime, data access, exfiltration, or losses. The chronology's
exact raw time is `2024-08-10T23:30:50Z` / 19:30:50 VET.

One stale assertion needs correction: the incident description currently says
that this row materially overlaps the canonical row and that the canonical row
already represents the 10-August claim. The verification currently calls this
a “strong merge/delete candidate.” The comparison below shows why that is not
supported.

## Attached-source review

“Supports” means supports the publication or context stated, not independent
proof of the alleged attack. The access date below distinguishes a new browser
check from the earlier audit carried forward in the local evidence metadata.

| Evidence row and URL | Content and quality | Availability / provenance | Verdict for this incident |
|---|---|---|---|
| `audit-psuv-telegram-322` — <https://t.me/AnonymousVzla/322> | The exact post says: “Sitio Web del #PSUV derribado por #CyberHuntersOp y #Anonymous,” `#TangoDown`, and names `www.psuv.org.ve`; it expands the allegation as a cyberattack. It is an actor-controlled primary claim, low quality for proving the underlying event. A fresh browser rendering also shows attached media: one 800×465 image visibly depicts a PSUV page and a multi-location check with many “Server error” / `403 (Forbidden)` entries; a second attached image is present. Neither image has independently authenticated timestamp, probe identity, or causal evidence. | **Fresh browser, 2026-09-08:** direct Telegram wrapper loaded with limited widget text; the channel rendering at <https://t.me/s/AnonymousVzla/322> was available and visibly showed the exact post, timestamp, links and media. The post has a Wayback capture dated 2024-08-21 in the stored metadata. | **Supports publication of the 10-August allegation only.** The stored claim that there was “no screenshot” is stale; the correction should say that actor-supplied images are present but unverified. The screenshot is not independent outage telemetry. |
| `owV-tv-Mqyg7vA_3b5gVT` — <https://www.thegatewaypundit.com/2024/08/hacker-group-anonymous-venezuela-breaks-maduros-communist-party/> | Reports an Anonymous claim about extraction of a PSUV/party database in early August. Its three embedded X posts concern the Presidency, alleged DGCIM personnel data, and faces of officials; they do not concern a PSUV website defacement or the 10-August Telegram post. Partisan secondary reporting, low quality and unattributed for the database claim. | **Historical audit carried forward:** the exact article, metadata, media and three X cards were inspected on 2026-09-04; the article had a 28,759-character authenticated extraction and same-day Wayback captures in the stored traceability. A new browser open was not completed (automation timed out), so no newer article-content claim is made here. | **Context / comparison only.** It does not support this site's availability allegation. Its database subject and 4-August publication date are evidence against treating the two rows as one event. |
| `_sDHVkKgiF-_ZsYVQKYpU` — <https://peoplesdispatch.org/2024/08/18/cyber-attacks-against-venezuela-their-scope-and-technical-dimensions> | Describes the broader Venezuelan campaign and reported aggregate figures: DDoS, information theft, DNS/BGP activity and defacement; it discusses CANTV and a telecom network hosting infrastructure of the party that claimed victory. It does not name PSUV, `psuv.org.ve`, this Telegram post, or a 20-August event. Secondary campaign narrative, low confidence and not target-specific. | **Fresh browser, 2026-09-08:** the current page loaded in full, dated 18 August 2024 and attributed to Misión Verdad. The stored historical Firecrawl extraction (HTTP 200, 16,319 characters) and 2024-08-18 Wayback capture are also retained. | **Context only; does not corroborate PSUV site downtime or the actor claim.** |
| `9P3SaArrQBp2Ai9qUug0q` — <https://blog.checkpoint.com/research/hacktivisms-role-in-political-conflict-the-renewed-campaign-of-opvenezuela/> | Documents the wider #OpVenezuela campaign, actor claims about government websites and a separate claim involving Venezuelan Communist Party accounts/data. It does not name PSUV, `psuv.org.ve`, the recorded subdomains, `nel00d`, or this 10-August site claim. Reputable campaign research, medium quality for context but not target-specific. | **Fresh browser, 2026-09-08:** the current Check Point page loaded in full, dated 13 August 2024, with article text and figures. The stored historical complete replay and six-figure inspection from 2026-09-04 remain available. | **Context only; cannot validate this incident or connect it to the database-extraction claim.** |

### Fresh Telegram observation and the stored wording

The channel page visibly identifies `ANONYMOUS VENEZUELA`, `@AnonymousVzla`,
and the exact post as `AnonymousVzla/322`. The post time is
`2024-08-10T23:30:50+00:00` and the post body is the target-specific PSUV
availability allegation. The first attached image is a screenshot-like
rendering of the PSUV site with an error-check panel; the panel contains
multiple locations and server-error/403 results. That is materially different
from “no screenshot,” but it remains an untrusted artifact supplied by the
same channel. It does not establish when the checks ran, whether the results
were reproducible, whether the site was attacked, or whether the image was
altered. The attached media should be described, not silently treated as
independent technical evidence.

The current target website itself could not be used to infer the historical
event: a fresh browser navigation to `https://www.psuv.org.ve/` ended in a
Chrome error page after timeout. Current accessibility is not evidence about
10 August 2024.

No new X verification was required. The X posts embedded in Gateway Pundit
remain **historical source-audit evidence** from 2026-09-04, when the exact
cards were rendered individually; none mentioned PSUV. No X claim is inferred
from an HTTP status or search snippet.

## Duplicate comparison and uncertainty

`hAsK2KN8_jZWSVyXbT7bv` is the record titled “The Gateway Pundit reportó una
supuesta extracción de la base de datos del PSUV (agosto de 2024).” Its single
chronology row is a **2024-08-04 publication** of a secondary report; its
primary source says Anonymous allegedly extracted a database but supplies no
database, sample, hash, primary actor post, or independent confirmation. Its
three sources are Peoples Dispatch (context), Anonymous Hackers (a late 2025
general repetition), and Gateway Pundit (the database report).

The rows share PSUV, a claimed Anonymous relationship, and two contextual
article URLs (Gateway Pundit and Peoples Dispatch). That is not duplicate proof:

| Dimension | `IVfFcoFxxwxCkZ9zYcpSj` | `hAsK2KN8_jZWSVyXbT7bv` |
|---|---|---|
| Public claim | Exact actor-controlled allegation that the public PSUV site was down | Secondary report of alleged PSUV database extraction |
| Object / security property | `psuv.org.ve` availability; possible disruption, unconfirmed | Party database confidentiality / extraction, unconfirmed |
| Date evidence | Telegram timestamp 10 Aug 2024 23:30:50Z | Gateway Pundit publication 4 Aug 2024 08:45:05−05:00; actor post not recovered |
| Target-specific primary evidence | Exact Telegram post and actor-supplied screenshots | No exact database claim, artifact, sample, or hash recovered |
| Common technical proof | None | None |

The date difference is not a mere metadata variation: the two rows describe
different alleged outcomes and different evidence chains. They could be
related to the same broad campaign, but the current graph cannot establish
that relationship. Shared context URLs and actor name are insufficient to
merge. Preserve both records and do not transfer or delete evidence without a
separate explicit decision.

The prior stored duplicate recommendation and the sentence that the canonical
row “already represents the 10-August claim” should remain in the historical
audit trail, but they should no longer be treated as the current finding. This
report corrects the identity inference; it does not erase the earlier review.

## Minimal supported corrections

Apply only through a separately authorized correction transaction; this packet
does not apply them.

1. Change the registry disposition to `pending_verification` with reason code
   `insufficient_evidence`, using the Spanish and English reasons above.
2. Replace the incident description's stale overlap sentence with: “Comparte
   PSUV, Anonymous y dos URL de contexto con `hAsK2KN8_jZWSVyXbT7bv`, pero no es
   la misma alegación: esa fila registra un reporte del 4 de agosto sobre una
   supuesta extracción de base de datos; esta fila conserva el reclamo
   target-specific de disponibilidad del sitio del 10 de agosto. No hay prueba
   suficiente para fusionarlas.”
3. Optionally reduce the title's asserted tone to **“Anonymous Venezuela alegó
   la caída del sitio web del PSUV (10 de agosto de 2024)”**. Keep the exact
   date and URL; do not restore unsupported 20-August defacement, subdomain, or
   `nel00d` details.
4. In `incident_verifications`, replace the merge/delete recommendation with
   “retain separately as a low-confidence 10-August site-availability
   allegation; pending verification; not a duplicate of
   `hAsK2KN8_jZWSVyXbT7bv`.” Replace the last conflicting-evidence item with
   the precise date/object distinction above.
5. In `audit-psuv-telegram-322`, replace “no screenshot” with the fresh media
   observation: two attached images are visible, including a screenshot-like
   PSUV/error-check image; provenance, measurement time, reproducibility and
   causality are unverified. Keep source category `threat_actor_claim`,
   evidence purpose `primary`, and low confidence.
6. Append to `analyst_notes` (without deleting the old note) that the earlier
   claim that `hAsK...` represented the same 10-August site event was a stale
   duplicate inference; the current comparison finds database extraction on
   4 August versus site availability on 10 August. No incident-local
   translations currently require invalidation.

No change is proposed to the canonical `hAsK2KN8_jZWSVyXbT7bv` graph in this
single-incident packet. No merge, deletion, source transfer, or production
release is recommended.
