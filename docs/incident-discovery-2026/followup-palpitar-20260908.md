# Palpitar Trujillano / Noticia y Punto — focused scope follow-up, 2026-09-08

## Assignment and disposition

- Candidate: `zyDNUoQJEOExpIjuG2rSY` (audit row 105).
- Local database inspected read-only: `incident_registry_scope_followup_20260908_test` in `registrociberve-incident-audit`.
- Review boundary: one bounded follow-up of this mixed record. This is not a new discovery pass and does not repeat the 360-record audit.
- Current stored decision: `included` / `registry_criteria_met`.
- Proposed decision: **`pending_verification` / `insufficient_evidence`**, limited to the separately reported Palpitar Trujillano account-compromise allegation.
- Database action in this packet: none. No source or incident was split, reassigned, merged, deleted, imported, or written to the database.

The record contains two contemporaneous but explicitly non-causal threads. Palpitar Trujillano reported a Meta suspension of its main Instagram account on 10 December 2022 and later reported that alternative Instagram accounts were attacked, removed, or no longer searchable on 15, 20, and 25 December. Separately, IPYS reported possible DNS access blocking of `noticiaypunto.com` through Cantv, Digitel, and Movistar beginning 22 December, with an OONI result dated 23 December. The first event in the Palpitar sequence is a platform-policy suspension, and the Noticia y Punto thread is standalone ISP access filtering; both are outside the current editorial scope. The later Palpitar account events are a specific, victim-reported unauthorized-access allegation, but the sources do not establish the access method, credential compromise, technical account takeover, or a responsible actor. That is the reason to retain the row as pending rather than include it as a technically established incident or exclude the whole row.

### Proposed decision wording

**Spanish `registry_reason`**

> Se conserva únicamente como una alegación específica de actividad no autorizada contra cuentas de Instagram de Palpitar Trujillano, reportada por el medio y por IPYS en diciembre de 2022. Las fuentes públicas confirman la denuncia y la secuencia de pérdida, eliminación o indisponibilidad de cuentas, pero no demuestran el método de acceso, credenciales comprometidas, telemetría de Meta ni una persona responsable común. La suspensión inicial tras denuncias de terceros y los posibles bloqueos DNS de `noticiaypunto.com` son hechos separados fuera del alcance del registro; se preservan como contexto etiquetado y no fundamentan esta admisión pendiente.

**English wording / translation**

> Retained only as a specific allegation of unauthorized activity against Palpitar Trujillano Instagram accounts, reported by the outlet and IPYS in December 2022. Public sources confirm the report and the sequence of account loss, removal, or unavailability, but do not establish the access method, compromised credentials, Meta telemetry, or a common responsible person. The initial suspension after third-party reports and the possible DNS blocking of `noticiaypunto.com` are separate events outside the registry scope; they are preserved as labeled context and do not support this pending admission.

`outside_scope` would be too broad because the three later Palpitar account events are a concrete allegation of malicious activity against accounts. `included` would overstate the evidence because the direct statements establish what Palpitar reported, not that an unauthorized login occurred. `pending_verification` is therefore a decision about insufficient support for the in-scope allegation, not a finding that the allegation is false.

## Proposed narrowed record

**Spanish title**

`Palpitar Trujillano reportó actividad no autorizada y pérdida de cuentas de Instagram (diciembre de 2022)`

**English title**

`Palpitar Trujillano reported unauthorized activity and loss of Instagram accounts (December 2022)`

**Spanish description**

`Palpitar Trujillano reportó que varias cuentas alternativas de Instagram fueron hackeadas, eliminadas o dejaron de estar disponibles los días 15, 20 y 25 de diciembre de 2022. Las publicaciones y comunicados del medio, junto con el informe de IPYS, documentan la denuncia y la secuencia, pero no establecen el método de acceso, credenciales comprometidas, telemetría de Meta, datos internos afectados ni la identidad de los responsables. Contexto separado fuera de alcance: Meta suspendió la cuenta principal tras denuncias de terceros el 10 de diciembre, y IPYS reportó posibles bloqueos DNS de noticiaypunto.com en redes de Cantv, Digitel y Movistar.`

**English description**

`Palpitar Trujillano reported that several alternative Instagram accounts were hacked, removed, or became unavailable on 15, 20, and 25 December 2022. The outlet's posts and communiqués, together with IPYS's report, document the allegation and sequence, but do not establish the access method, compromised credentials, Meta telemetry, affected internal data, or the identity of those responsible. Separate out-of-scope context: Meta suspended the main account after third-party reports on 10 December, and IPYS reported possible DNS blocking of noticiaypunto.com on Cantv, Digitel, and Movistar networks.`

The title and first paragraph should describe only the in-scope Palpitar branch. The last sentence preserves the supported Meta and ISP facts as context, with an explicit scope label. Do not call any account event a confirmed hack or imply that the Meta and ISP events were part of one operation.

## Full current graph read

The candidate has **8 evidence sources**, **6 chronology events**, **1 date summary**, **2 direct-victim links**, **1 unknown-actor link**, **2 classifications**, **2 vectors**, **1 impact**, **1 severity assessment**, **1 verification row**, and **3 linked translations**. All eight evidence rows belong only to this incident; no source row is shared with another incident under the exact URLs. The current row is included and currently contributes to the main scope, which is why the mixed wording needs correction before a release.

### Chronology and date summary

| Seq. | Stored date/type | Stored event and scope reading |
|---|---|---|
| 1 | 2022-12-10 / `other` | Main Palpitar Instagram account reportedly suspended by Meta after third-party reports. Platform enforcement; **outside scope**, not evidence of compromise. |
| 2 | 2022-12-15 / `compromise` | Palpitar reported an alternative account hacked and removed; exact first-party X post directs readers to another account. Specific allegation; access records absent. |
| 3 | 2022-12-20 / `compromise` | Palpitar publicly called the event a third attack against its Instagram account; exact first-party communiqué visible. Specific allegation; method/actor unknown. |
| 4 | 2022-12-22 / `other` | Separate IPYS narrative reports possible DNS blocking of `noticiaypunto.com` on Cantv, Digitel, and Movistar; **standalone ISP filtering, outside scope**. |
| 5 | 2022-12-25 / `compromise` | Palpitar reported a fourth Instagram account hacked and removed from search; communiqué published 26 December. Specific allegation; technical outcome unverified. |
| 6 | 2022-12-26 / `disclosure` | Palpitar published the formal communiqué and said other publication channels remained active. Disclosure, not a new attack. |

Current `incident_date_summaries` values are `probable_start_date = 2022-12-10`, `publicly_reported_at = 2022-12-15`, `official_statement_date = 2022-12-26`, `primary_timeline_date = 2022-12-10`, and date confidence `medium`. For a narrowed pending record, change only the scope-facing start/primary date to **2022-12-15**; retain the 10 December Meta event in chronology as labeled out-of-scope context. Keep the 15–25 December account-event range and 26 December disclosure. No date proves when an unauthorized login occurred.

### Victims and actor

The two stored direct-victim links are:

- `fM1ULVP7vZ8I04b-OUZ6C` — Palpitar Trujillano, communication services / medios de comunicación, private organization, important criticality, not a public service.
- `victim-noticia-y-punto` — Noticia y Punto, `noticiaypunto.com`, communication services / medios digitales, private organization, important criticality, not a public service.

The second link is retained for the separate ISP context; it must not make Noticia y Punto appear to be the victim of the Palpitar account allegation. The only linked actor is `UFclUDqtixWulbmulGaQ-`, `Actor desconocido`, role `unknown`. It has no aliases, malware, vector, or attribution basis. Its profile states that no trusted actor was identified and that a prior captured value was an interface/automated-extraction artifact, not a confirmed alias. No actor should be inferred from the Meta reports, IPYS, or the account sequence.

### Classifications and vectors

- Primary classification `ENISA_RSIT 1003 / intrusions / unprivileged_account_compromise`, confidence `medium`, rationale: the category describes Palpitar's reported unauthorized-account outcomes, while the Meta suspension and lack of technical records prevent treating all four events as confirmed compromises. Source: final Palpitar communiqué `audit-row105-palpitar-x-1607472675877707779`.
- Secondary classification `availability / dns_blocking_or_selective_website_blocking`, confidence `medium`, source: IPYS/OONI post `audit-row105-ipys-x-1606334698090815488`. Preserve it only as a labeled, out-of-scope context classification; it is not a second attack vector for Palpitar.
- Primary vector `unknown`, detail: the access method or technical cause of the Instagram account outcomes was not published.
- Secondary vector `web`, detail: possible DNS manipulation observed for Noticia y Punto. It describes an access-filtering mechanism, not an intrusion vector, and should remain secondary/context only.

The primary account-compromise classification can remain attached for a pending claim, with its medium confidence and source limitation. Keep the DNS classification/vector relationships and evidence for provenance, but do not let them support inclusion or describe a common operation.

### Impact, severity, and verification

The current impact row says Palpitar repeatedly lost its main Instagram channel and opened alternative accounts, while IPYS/OONI separately reported probable access blocking to Noticia y Punto. It records no exposed data types, files, record count, affected-person count, financial impact, CVE, or credentials; `service_disrupted` is true and the confidentiality/integrity/availability/system/service-availability flags are true where stored. The current impact description correctly says there is no proof of internal intrusion, exfiltration, financial loss, total duration, or common cause. Narrow the scope-facing description to the reported loss of Palpitar account availability and leave all data/credential fields unknown; preserve the Noticia y Punto sentence as labeled context.

The stored severity is `medium`, `degraded_non_critical`, information impact `integrity_loss`, recoverability `unknown`, affected scope `sector`, critical-service impact `none`, public-confidence impact `limited`, confidence `medium`. Its rationale combines both media effects and says no internal systems/data/common cause is shown. For the narrowed pending record, `medium` is not an admission decision and should not be used to imply confirmed compromise. If severity is recalculated, it should be based only on the reported social-account channel disruption and the uncertainty should remain explicit; do not infer severity from the word “attack.”

The verification row has `has_official_statement = true` and strongest source `https://x.com/PalpitarT/status/1607472675877707779`. It lists missing Meta records/recovery data, access method and telemetry, actor identity/common link, CICPC complaint file, raw OONI measurements and temporal network coverage, and provider responses. Conflicts include the Meta suspension being a suspension rather than a demonstrated hack, the director-name spelling discrepancy, the 22 versus 23 December IPYS/OONI date distinction, and more categorical wording in derivative summaries. Analyst notes preserve that the row is an explicit aggregate of two non-causal threads, that all four exact X posts/media were historically inspected in Chromium, and that Efecto Cocuyo/Infobae are derivative rather than independent technical confirmation. Replace or append the recommendation with: `pending_verification; narrow admission to Palpitar's reported 15/20/25 December account-compromise allegations; Meta suspension and Noticia y Punto ISP filtering are outside scope; no access method, credentials, telemetry, data impact, actor or common cause confirmed.`

### Translations

There are no incident-level `record_translations` rows for this ID. The three linked translations are preserved:

- `victim` `fM1ULVP7vZ8I04b-OUZ6C`, field `industry`: `medios de comunicación` → `media`.
- `victim` `victim-noticia-y-punto`, field `industry`: `medios digitales` → `digital media`.
- `attacker` `UFclUDqtixWulbmulGaQ-`, field `profile_summary`: no trusted actor identified; prior value is an extraction/interface artifact, not a confirmed alias.

If the proposed decision is later applied, add hash-keyed English translations for the narrowed title, description, and decision reason through the normal release workflow. Do not overwrite these three existing translations and do not invent translations for unsupported technical claims.

## Individual source reviews

Historical audited source/media checks are carried forward explicitly as permitted for this focused follow-up. The live pages and exact X material below were individually inspected and recorded by Root on **2026-09-01 UTC**; this packet makes no claim of a fresh 2026-09-08 browser verification. For X, the historical record specifically says the exact status, account, text, timestamp and substantive attached media were rendered in Chromium or through the official embed; no HTTP status or search snippet is being treated as proof. Access labels therefore distinguish content availability in the historical audit from current freshness.

### 1. Espacio Público — direct interview and communiqué

- Source ID: `_pVmJzgTqSFFuQFkgtxvv`
- Canonical URL: https://espaciopublico.ong/hackean-cuenta-en-instagram-del-medio-palpitar-trujillano/
- Publisher/quality: Espacio Público, `media_report`, evidence purpose `primary`, confidence `high`; direct interview with Palpitar's director plus first-party communiqué media.
- Publication/event dates: published 2023-01-02; discusses 10, 15, 20, and 25 December events and the later CICPC complaint.
- Content and claim supported: the director reports Meta suspension after third-party reports on 10 December, alternative-account hack/deletion outcomes on 15, 20, and 25 December, a CICPC complaint, and unidentified responsible persons. It is the strongest direct interview for the Palpitar branch.
- Availability/inspection: historically available as a full live page; Root read the article and direct interview, the exact embedded status `1607472675877707779`, and its substantive communiqué media on 2026-09-01. No archive URL is stored.
- Limitations: a victim interview establishes the report and chronology, not four technically proven takeovers, access method, common authorship, internal-data compromise, or Meta telemetry. The article's byline spells the director `Andrés Briceño Sulbarán`, while visible communiqués show `Andrés Brisbarán`.
- Freshness: historical carried-forward; no fresh check claimed.
- Verdict: **partial support** for the reported Palpitar allegation and chronology; it also documents an out-of-scope Meta suspension.

### 2. Efecto Cocuyo — annual digital-rights summary

- Source ID: `EX5CV5K1IIL7CGLeAPMES`
- Canonical URL: https://efectococuyo.com/la-humanidad/bloqueos-desconexiones-y-censura-el-informe-de-ipys-venezuela-sobre-los-derechos-digitales-en-2022/
- Publisher/quality: Efecto Cocuyo, `media_report`, evidence purpose `context`, confidence `medium`; derivative summary of IPYS's annual report.
- Publication/event dates: visible publication 25 May 2023 (metadata 2023-05-26T01:23:55Z); it summarizes 2022 events.
- Content and claim supported: reports IPYS annual totals, includes Noticia y Punto among blocked media, and mentions Palpitar within a broader summary of cyberattacks against media. It does not give target-specific technical evidence.
- Availability/inspection: full exact article text, metadata, and generic hero were historically available and read by Root on 2026-09-01. No archive URL is stored.
- Limitations: broad derivative reporting; no Palpitar event chronology, common actor, account-access mechanics, or target-specific DNS measurement. The generic hero is not a target artifact.
- Freshness: historical carried-forward; no fresh check claimed.
- Verdict: **context/partial support** for annual-sector context only; not independent corroboration of account compromise or DNS cause.

### 3. IPYS Venezuela — combined two-target alert

- Source ID: `yBtkswIQ__YONf8FByYS0`
- Canonical URL: https://ipysvenezuela.org/alerta/alerta-ipysve-plataformas-digitales-de-dos-medios-se-vieron-vulnerados-en-diciembre/
- Publisher/quality: IPYS Venezuela, `media_report`, evidence purpose `primary`, confidence `high`; institutional monitoring source covering both explicitly separate victim sections.
- Publication/event dates: published 29 December 2022; embedded events/posts span 15–26 December. Its narrative places the possible Noticia y Punto restriction from 22 December.
- Content and claim supported: reports Palpitar account outcomes on 10, 15, 20, and 25 December and a CICPC complaint; separately reports possible DNS blocking affecting Noticia y Punto from Cantv, Digitel, and Movistar; and includes the exact OONI image showing a probable DNS-manipulation result on Cantv on 23 December with a false-positive warning.
- Availability/inspection: full live alert, both target sections, all four exact X cards, and all target-specific media were historically inspected on 2026-09-01. No archive URL is stored.
- Limitations: IPYS is neither Meta, an ISP, nor either victim; it reports the allegations and monitoring. Its wording is “possible” blocking, and the OONI artifact itself warns of false positives. It does not establish provider intent, an account login, a common operation, or causal relation between threads.
- Freshness: historical carried-forward; no fresh check claimed.
- Verdict: **partial support** for both reported threads; decisive provenance for the account allegation but only out-of-scope context for ISP filtering.

### 4. Infobae — later IPYS blocking summary

- Source ID: `o6hxZE-N-AhYWpPo0urMM`
- Canonical URL: https://www.infobae.com/venezuela/2023/05/25/censura-en-venezuela-el-instituto-prensa-y-sociedad-denuncio-40-casos-de-bloqueo-a-medios-digitales-en-2022/
- Publisher/quality: Infobae, `media_report`, evidence purpose `context`, confidence `medium`; later derivative reporting based on IPYS.
- Publication/event dates: published 25 May 2023 (metadata 2023-05-25T12:49:16Z); describes December 2022 blocking.
- Content and claim supported: reports IPYS's blocking totals and specifically says Noticia y Punto was blocked in December, attributing DNS methodology and provider names to IPYS.
- Availability/inspection: full exact live article, metadata, and generic press/censorship media were historically read on 2026-09-01. No archive URL is stored.
- Limitations: no Palpitar account evidence; no independent measurement; no provider intent; no connection to the account events. Generic media is not a target artifact.
- Freshness: historical carried-forward; no fresh check claimed.
- Verdict: **partial support for out-of-scope context only**; does not support pending account admission.

### 5. Palpitar X post, 15 December 2022

- Source ID: `audit-row105-palpitar-x-1603560741398880256`
- Canonical URL: https://x.com/PalpitarT/status/1603560741398880256
- Publisher/quality: Palpitar Trujillano (`@PalpitarT`), `social_media`, evidence purpose `timeline`, confidence `medium`; first-party contemporaneous post.
- Publication/event dates: visible local post time 9:20 PM on 15 December 2022 in Valera (UTC 2022-12-16 01:20:48Z).
- Content and claim supported: the post directs Palpitar's audience to the alternative account `@palpitartrujillanooficial`; its 1:49 video/poster shows Palpitar staff. It supports the replacement-channel chronology after the reported loss of an account.
- Availability/inspection: exact post, text, video, and poster were visibly rendered in Chromium on 2026-09-01; no status-only inference. No archive URL is stored.
- Limitations: the post does not prove a hack, deletion mechanism, unauthorized login, credentials, actor, or data impact. The poster is not platform telemetry.
- Freshness: historical actual-browser check carried forward; no fresh check claimed.
- Verdict: **partial support** for first-party chronology; insufficient alone for technical compromise.

### 6. Palpitar X post and communiqué, 20 December 2022

- Source ID: `audit-row105-palpitar-x-1605343924419182593`
- Canonical URL: https://x.com/PalpitarT/status/1605343924419182593
- Publisher/quality: Palpitar Trujillano (`@PalpitarT`), `social_media`, evidence purpose `primary`, confidence `medium`; first-party characterization and attached communiqué.
- Publication/event dates: visible local post time 7:26 PM on 20 December 2022 in Valera (UTC 23:26:32Z).
- Content and claim supported: the post publicly characterizes the event as a third attack in ten days; the attached communiqué says the Instagram channel was temporarily silenced and identifies Palpitar staff. This supports the victim's reported account-attack allegation.
- Availability/inspection: exact post text and full attached communiqué were visibly rendered/read in Chromium on 2026-09-01; no status-only inference. No archive URL is stored.
- Limitations: first-party characterization is not Meta logs or proof of a shared intruder, method, credential theft, or data access. The communiqué signs `Andrés Brisbarán`, differing from the Espacio Público byline.
- Freshness: historical actual-browser check carried forward; no fresh check claimed.
- Verdict: **partial support** for a specific reported account attack; technically insufficient for inclusion.

### 7. Palpitar X post and official communiqué, 26 December 2022

- Source ID: `audit-row105-palpitar-x-1607472675877707779`
- Canonical URL: https://x.com/PalpitarT/status/1607472675877707779
- Publisher/quality: Palpitar Trujillano (`@PalpitarT`), `official_statement`, evidence purpose `primary`, confidence `high`; strongest first-party source for the final event and formal response.
- Publication/event dates: visible local post time 4:25 PM on 26 December 2022 in Valera (UTC 20:25:25Z); communiqué describes the prior-day 25 December event.
- Content and claim supported: the visible communiqué says the `@palpitartrujillanoficial` Instagram account was hacked and removed from search on 25 December, describes it as the fourth event in twenty days, and says other publication channels remained active. This is the decisive separately sourced account-compromise allegation.
- Availability/inspection: exact status, account, text, timestamp, and full communiqué were visibly rendered in Chromium on 2026-09-01 through the historical browser/official embed check; no status-only inference. No archive URL is stored.
- Limitations: it proves what Palpitar publicly reported, not technical access, credentials, Meta confirmation, common authorship, internal compromise, or data exfiltration. A formal victim communiqué remains an allegation absent platform or forensic records.
- Freshness: historical actual-browser check carried forward; no fresh check claimed.
- Verdict: **supports the existence of a specific victim-reported allegation, with insufficient technical evidence for `included`; supports `pending_verification`.**

### 8. IPYS X post and OONI result, 23 December 2022

- Source ID: `audit-row105-ipys-x-1606334698090815488`
- Canonical URL: https://x.com/ipysvenezuela/status/1606334698090815488
- Publisher/quality: IPYS Venezuela (`@ipysvenezuela`), `social_media`, evidence purpose `primary`, confidence `high`; institutional monitoring post with attached OONI result.
- Publication/event dates: visible 1:03 PM on 23 December 2022 in Venezuela (UTC 17:03:30Z); IPYS narrative begins the possible restriction on 22 December.
- Content and claim supported: IPYS says OONI methodology detected potential DNS blocks affecting `noticiaypunto.com` from Cantv, Digitel, and Movistar. The attached OONI mobile result marks the site probably blocked by DNS manipulation on Cantv on 23 December and warns that false positives can occur.
- Availability/inspection: exact post text and attached OONI result were visibly rendered/read in Chromium on 2026-09-01; no status-only inference. No raw OONI measurement URL is exposed in the reviewed source, and no archive URL is stored.
- Limitations: supports a probable access anomaly only; it does not establish provider intent, duration, universal reach, an account intrusion, or a causal relation to Palpitar. Standalone ISP filtering is outside the editorial scope even if intentional.
- Freshness: historical actual-browser check carried forward; no fresh check claimed.
- Verdict: **partial support for labeled out-of-scope ISP context; irrelevant to the pending account-compromise admission.**

## Scope and duplicate reconciliation

### Scope boundary

1. The 10 December Meta suspension followed third-party reports and is platform-policy enforcement. Loss of access to an account is not proof of credential compromise; this event is outside scope.
2. The 15, 20, and 25 December Palpitar reports are separate first-party allegations of unauthorized activity against accounts. They are specific enough to avoid a whole-row `outside_scope` disposition, but the public record lacks method, telemetry, credentials, forensic confirmation, or a named actor. They meet the pending-verification shape of the current rule.
3. The 22–23 December Noticia y Punto thread is possible DNS/ISP access filtering, not a malicious intrusion against a system, service, account, or data. It is outside scope as a standalone ISP-filtering event. The OONI false-positive warning and absence of raw measurements make it unsuitable as technical confirmation of anything else.
4. The two threads were intentionally stored together by IPYS, but the current description and verification explicitly say no actor, operation, common cause, or causal relation is inferred. Keep that non-causal boundary.

### Duplicate check

A read-only search was made across all 360 records, including pending and excluded statuses, comparing titles/descriptions, victim aliases/domains, dates, source URLs and related social-account incidents. Only this row has a direct victim link for Palpitar Trujillano or `noticiaypunto.com`. No other incident contains any of the eight exact source URLs. Other records mention unrelated media, ISP anomalies, or Noticia y Punto as a source/subject of a different availability report, but none reproduces the December 2022 Palpitar account sequence and no candidate duplicate was identified. This is a mixed-scope correction, not a duplicate case.

## Minimal corrections for Root adjudication

1. Set only the candidate decision fields to `registry_status = 'pending_verification'` and `registry_reason_code = 'insufficient_evidence'`, with the Spanish reason above, a 2026-09-08 decision timestamp, and a Root decision-maker string. Do not mark the entire row `outside_scope`.
2. Narrow title and description to the Palpitar 15/20/25 December account allegation and append the explicitly labeled Meta/Noticia y Punto context. Preserve uncertainty words (`reportó`, `alegación`, `posibles`, `no establece`) and do not state that an account was technically hacked as fact.
3. Set the scope-facing date summary start/primary date to 2022-12-15 while retaining all six chronology events and their raw dates; keep 10 December as Meta context, 15–25 December as reported account events, and 26 December as disclosure.
4. Keep the account-compromise classification as the primary, medium-confidence pending claim and the primary vector `unknown`. Keep the DNS classification/vector, Noticia y Punto victim link, and all source relationships as preserved, secondary/context provenance; they must not be used as an attack vector or as support for the account claim.
5. Narrow the impact and severity rationale to the reported social-account channel loss, leave credentials/data/internal systems/actor/duration unknown, and label the Noticia y Punto access observation as out-of-scope context. Do not infer DDoS, provider intent, or common cause.
6. Append the reconciled pending recommendation and the missing-evidence list to verification metadata without erasing the prior audit trail. The historical Chromium inspection of the four exact X posts is sufficient for publication-of-claim provenance; no X status-only proof is being used.
7. Preserve all eight evidence rows, two victim links, unknown actor link, classifications, vectors, impact, severity, verification and three existing translations. No physical split, source reassignment, incident merge, deletion, source import, production write, or deployment is authorized by this packet.

This packet recommends a pending, narrowly framed Palpitar account-activity claim. It does not confirm that unauthorized access occurred, does not admit the Meta suspension or ISP filtering into scope, and does not find either out-of-scope event false.
