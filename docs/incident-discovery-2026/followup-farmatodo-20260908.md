# Farmatodo payment outage — targeted follow-up (8 September 2026)

## Decision

Candidate: `O740EjEPPUgOUv0LihwoI` — Farmatodo payment-channel outage.

| Field | Current local value | Proposed value |
|---|---|---|
| `registry_status` | `included` | `pending_verification` |
| `registry_reason_code` | `registry_criteria_met` | `insufficient_evidence` |
| `registry_decided_at/by` | 2026-09-08 / prior user-approved scope decision | Root adjudication after this targeted follow-up, 2026-09-08 |

The outage itself is specifically and contemporaneously reported: Sumarium says
it observed a cash-only morning and external-POS fallback, while Tecnochui and
Naldoxx report particular payment channels down. Three media pages call or
report it as a hack, so this is not an out-of-scope generic-outage-only record.
However, no source supplies a Farmatodo statement, telemetry, IOC, forensic
analysis, ransomware artifact, access evidence, or unequivocal actor claim.
Under the clarified mission, this is a specific third-party cyber allegation
with insufficient support, therefore pending rather than included. The exact
actor-linked X post asks a question only and does not change that assessment.

No database write, deletion, merge, source reassignment, production action, or
new incident is authorized by this packet.

### Proposed decision reason

**Español (recommended `registry_reason`):**

> Las fuentes contemporáneas respaldan una interrupción específica de varios
> canales de pago de Farmatodo el 27 de junio de 2024: Sumarium dijo haber
> observado la contingencia de efectivo y puntos de venta externos, y los
> estados de Tecnochui y Arnaldo Espinoza describieron canales concretos fuera
> de servicio. Tres medios la presentaron como hackeo, pero no hay comunicado
> de Farmatodo, telemetría, IOC, análisis forense, artefacto de ransomware,
> evidencia de acceso ni reclamo inequívoco del responsable. El estado exacto
> de @x00x01x01 sólo dice “@Farmatodo Is everything okay?” y no reclama
> responsabilidad. Es una alegación específica de ataque de terceros con
> evidencia cibernética insuficiente; se conserva pendiente de verificación,
> sin afirmar hackeo, ransomware, Medusa, alcance nacional ni afectación de
> datos.

**English companion:**

> Contemporary sources support a specific disruption of several Farmatodo
> payment channels on 27 June 2024: Sumarium said it observed the cash-only
> and external-POS contingency, and Tecnochui and Arnaldo Espinoza described
> particular channels as unavailable. Three media reports presented it as a
> hack, but there is no Farmatodo statement, telemetry, IOC, forensic analysis,
> ransomware artifact, access evidence, or unequivocal responsibility claim.
> The exact @x00x01x01 post only says “@Farmatodo Is everything okay?” and does
> not claim responsibility. This is a specific alleged third-party attack with
> insufficient cyber evidence; retain it pending verification without stating
> that hacking, ransomware, Medusa, national scope, or data impact occurred.

## Review scope and method

I read `AGENTS.md`, `docs/incident-registry-inclusion.md`, and
`docs/incident-discovery-2026/remaining-records-screen-20260908.md`. I used
read-only `SELECT` queries against
`incident_registry_scope_followup_20260908_test` in the
`registrociberve-incident-audit` container. The complete target incident graph,
all six attached source rows (including supported claims, traceability,
uncertainty and relevance fields), verification, date summary, chronology,
relationships, and translations were read. This is one owner-level follow-up,
not a wholesale audit of the remaining inventory.

The decisive X posts were checked in real Chromium through the official
`platform.twitter.com/embed/Tweet.html?id=...` pages on 2026-09-08. No HTTP
status was used as proof of X content. The article checks below distinguish
fresh 2026-09-08 checks from historical source checks carried forward from the
2026-09-03 audit. A fresh page retrieval is not fresh evidence about the 2024
event.

## Current graph read

- Incident: current title is `Farmatodo sufrió una interrupción de canales de pago; causa cibernética no confirmada`; the description is already claim-safe and expressly says no hack, ransomware, Medusa, access, encryption, extraction, data impact, or national scope was confirmed.
- Chronology: four 27-June events — Sumarium's morning observation; the 1:39 PM exact X question; afternoon external-POS fallback; and Naldoxx's 10:30 PM status update. None is a confirmed compromise event.
- Victim: one direct-victim link, Farmatodo C.A. (`farmatodo.com.ve`).
- Actor: one `Medusa` suspected-actor relation, low confidence and media-report basis. Its stored summary expressly says the exact Farmatodo post did not name Medusa, claim responsibility, or show ransomware/access/technical proof.
- Classification/vector: one medium-confidence `availability / outage` classification; one primary `unknown` vector. The rationale limits the evidence to channel availability and says cyber cause, intrusion, ransomware, and attribution are unsubstantiated.
- Impact/severity: service disruption and availability impact are supported; cash and external/portable POS provided partial continuity. No confirmed data loss, access, credentials, exfiltration, financial loss, geographic scope, or exact duration. Severity is medium / degraded non-critical.
- Verification: no official statement; strongest source is Sumarium. Missing items include Farmatodo's cause/scope/recovery record, technical evidence, an unequivocal actor claim or independent Medusa link, and confirmation of ransomware/access/data effects.
- Translations: zero incident, source, chronology, classification, vector, or verification translation rows. Two unrelated entity translations are attached to the graph (`victim.industry → banks` and `attacker.profile_summary → en`) and must be preserved.

### Source counts

There are 6 attached sources: 3 media reports and 3 social-media posts; 2 are
primary, 3 corroborating, and 1 attribution; 5 are medium confidence and 1 is
low confidence. The local graph has 4 chronology rows, 1 victim link, 1 actor
link, 1 classification, 1 vector, 1 impact, 1 severity row, and 1 verification
row. No child row is proposed for deletion.

## Per-source findings

| Source / URL | Actual claim in the source | Publisher, date, quality | Check state and limitations |
|---|---|---|---|
| `audit-row138-sumarium-20240627` — [Sumarium](https://sumarium.info/2024/06/27/grupo-de-cibercriminales-hackea-farmatodo-y-deja-a-la-cadena-sin-pagos-electronicos/) | Says it directly observed Farmatodo accepting only cash in the morning, then cards through external POS, while mobile payment, delivery-card payment, and prepaid reloads remained unavailable. Its headline/prose labels this a hack and links the account to Medusa, without technical proof or a responsibility claim. | Sumarium house byline; stored date 2024-06-27 (page visibly dated 28 June; metadata `2024-06-27T20:26:15Z`); contemporaneous media, medium, primary outage source. | **Historical carry-forward:** complete live article, dates, links, and two substantive images inspected 2026-09-03; authenticated exact-page extraction returned HTTP 200. **Fresh attempt 2026-09-08:** browser reached the Cloudflare “One moment, please...” page and the web fetch returned 403; no new article claim was taken from that failure. Limitation: direct operational observation supports outage/contingency, not cyber cause, Medusa, scope, or duration. |
| `0_pTnioTuKYQfNadoDg3V` — [La Red](https://lared.com.ve/farmatodo-sin-pagos-electronicos-hackeada-cadena-de-farmacias/) | Reports cash-only service in the morning, external-POS card processing later, and mobile payment/prepaid reload, delivery, self-checkout, and integrated POS failures. It says Medusa ransomware was used and embeds Tecnochui's “possibly” attribution, but supplies no technical or victim evidence. | La Red / `laredcom`; 2024-06-28 (JSON-LD `2024-06-28T10:09:35Z`); contemporaneous media, medium, corroborating. | **Historical carry-forward:** complete page, links, and substantive media inspected 2026-09-03; exact-page extraction succeeded. **Fresh check 2026-09-08:** current page retrieval visibly preserved the same date, contingency details, Medusa assertion, and Tecnochui embed. Limitation: largely repeats the report lineage; its Medusa/ransomware wording is unsupported and its photo is illustrative. |
| `QMUEiizKEFoaOfsPTkPNJ` — [Diario 2001](https://2001online.com/nacionales/reportan-hackeo-a-los-sistemas-de-pago-de-farmatodo-detalles) | Reports that users and news outlets described delivery, self-checkout, and integrated-POS failures; explicitly says Farmatodo had issued no official report. It presents Tecnochui's attribution as possible and repeats the exact question to Farmatodo; it does not establish that the account caused the outage. | Selene Rivera / Diario 2001; 2024-06-27, 5:00 PM; contemporaneous media, medium, corroborating. | **Historical carry-forward:** canonical page, full text, metadata, and embedded-post reference inspected 2026-09-03 using page/HTML extraction after heavy-page timeout. **Fresh check 2026-09-08:** current page retrieval preserved the no-official-report statement and “possible” social-media attribution. Limitation: social-report lineage only; generic image is not evidence and no technical/victim confirmation is supplied. |
| `audit-row138-naldoxx-x-1806515783176016275` — [exact X post](https://x.com/Naldoxx/status/1806515783176016275) | At 10:30 PM on 27 June, integrated POS and self-checkout still did not work; integrated-card payment, Biopago, Zelle, mobile-payment change, and the online gateway were unavailable while portable POS remained available. No cause diagnosis or responsibility claim. | Arnaldo Espinoza / `@Naldoxx`; exact visible timestamp 10:31 PM, 2024-06-27; social media, medium, primary operational observation. | **Historical carry-forward:** exact post text/account/time rendered and inspected 2026-09-03. **Fresh check 2026-09-08:** official X embed visibly rendered the account, timestamp, Farmatodo mention, and late-day unavailable-channel report; the post's “Show more” UI does not add cyber attribution. Limitation: named observer, not Farmatodo or forensic authority; supports status only. |
| `audit-row138-tecnochui-x-1806413621746176425` — [exact X post](https://x.com/tecnochui/status/1806413621746176425) | States that delivery, self-checkout, and integrated POS were down and says the attack was “possibly” by the known criminal associated with Banco de Venezuela and Digitel. Its only image is a screenshot of the separate x01x00 question. | Jesús Andrade — Tecnochui / `@tecnochui`; exact visible timestamp 3:45 PM, 2024-06-27; social media, medium, corroborating. | **Historical carry-forward:** exact post and screenshot inspected in the browser 2026-09-03. **Fresh check 2026-09-08:** official X embed visibly rendered the complete text, account, timestamp, and image. Limitation: “possibly” is speculation; screenshot is not a responsibility claim or technical evidence. |
| `audit-row138-x00-x-1806381772684574909` — [exact X post](https://x.com/x00x01x01/status/1806381772684574909) | Visible text is exactly `@Farmatodo Is everything okay?` at 1:39 PM on 27 June 2024. It contains no Medusa/ransomware name, demand, technical detail, proof, media, or responsibility claim. | x01x00 / `@x00x01x01`; exact visible timestamp 1:39 PM, 2024-06-27; social media, low, attribution provenance only. | **Historical carry-forward:** exact post rendered and independently inspected 2026-09-03. **Fresh check 2026-09-08:** official X embed visibly rendered `x01x00`, `@x00x01x01`, the exact question, timestamp, and no media. Limitation: timing and prior media associations motivate scrutiny but cannot establish actor, access, causation, or ransomware. |

## Scope and duplicate reconciliation

The exact evidence supports a reported availability disruption, but a generic
outage alone would not satisfy the registry mission. The media allegation is
specific (Farmatodo, payment systems, 27 June 2024), so the appropriate
uncertainty state is `pending_verification`, not `excluded / outside_scope`.
Pending does not confirm the alleged hack; the current claim-safe title,
description, unknown vector, cleared attacker-claim date, and low-confidence
Medusa relation should remain qualified.

A read-only search across the local incident table finds exactly three
Farmatodo records: the 2017 public-portal availability report, this 2024
payment-channel event, and the 2025 Akira target listing. The 2017 and 2025
records have different dates, claims, source sets, and event shapes. A global
exact-URL lookup for all six attached URLs returns only this incident. The
same-victim organization is not duplicate proof; no source, chronology, or
description establishes that any of the three events is the same episode.
Therefore no duplicate finding, merge, or deletion is proposed.

## Exact content corrections

No title or description correction is necessary: the current stored wording is
already bounded to a reported payment-channel outage and explicitly denies
confirmation of hacking, ransomware, Medusa, access, encryption, extraction,
data impact, and national scope. Preserve the four chronology descriptions,
`attacker_claimed_at = NULL`, the `availability / outage` classification, the
`unknown` vector, the partial-fallback impact, the medium severity, all six
source rows and their provenance, and the two unrelated entity translations.

Only the five registry decision fields need a separately authorized editorial
transaction: set status to `pending_verification`, reason code to
`insufficient_evidence`, and use the Spanish reason above (with the English
companion retained by the release workflow if bilingual decision text is
required). This packet itself performs no write.
