# Plataforma Patria August 2024 — targeted follow-up (8 September 2026)

## Decision

Candidate: `iDKUp2AqJZ74hN_hRyyTQ` — Plataforma Patria appeared in a report of
allegedly down sites.

| Field | Current local value | Proposed value |
|---|---|---|
| `registry_status` | `included` | `pending_verification` |
| `registry_reason_code` | `registry_criteria_met` | `insufficient_evidence` |
| `registry_decided_at/by` | 2026-09-08 / user-approved scope decision implemented by Root | Root adjudication after this targeted follow-up, 2026-09-08 |

### Proposed decision reason — Español

> CW+ sólo respalda que el 1 de agosto de 2024 publicó un reporte indirecto:
> “en redes sociales se ha reportado” que el portal de Plataforma Patria había
> sido derribado durante una campaña asociada con Cyber Hunter y Anonymous. La
> nota no identifica la cuenta o publicación target-specific, ni aporta captura
> del portal, medición independiente, declaración de Plataforma Patria,
> telemetría, mecanismo, duración o restauración. Sus dos publicaciones X y sus
> imágenes se refieren a la Presidencia o a solidaridad general, no a
> `patria.org.ve`. Check Point documenta una campaña más amplia, pero no nombra
> Plataforma Patria ni `patria.org.ve`; su figura sobre `carteramovil.gob.ve`
> corresponde a otro objetivo y no prueba la caída de este portal. Es una
> alegación específica de posible actividad maliciosa de terceros, pero la
> evidencia es insuficiente; se conserva pendiente de verificación. Esto no
> concluye que la alegación sea falsa.

### English companion

> CW+ supports only that, on 1 August 2024, it published an indirect report that
> “social media had reported” the Plataforma Patria portal had been taken down
> during a campaign associated with Cyber Hunter and Anonymous. The article does
> not identify the target-specific account or post and supplies no portal
> capture, independent measurement, Plataforma Patria statement, telemetry,
> mechanism, duration, or restoration evidence. Its two X posts and images
> concern the Presidency or general solidarity, not `patria.org.ve`. Check Point
> documents a broader campaign but does not name Plataforma Patria or
> `patria.org.ve`; its `carteramovil.gob.ve` figure concerns another target and
> does not prove this portal was down. This is a specific allegation of possible
> malicious third-party activity, but the evidence is insufficient; retain it
> pending verification. This is not a finding that the allegation was false.

This is not `excluded` / `outside_scope`: the article makes a specific allegation
of a possible malicious takedown of a named public portal. It is not
`included` under the clarified rule because the only target-specific support is
an unidentified social-media report with no independent site evidence or
technical corroboration. `pending_verification` records the evidentiary gap; it
does not assert a hoax, a confirmed DDoS, or a confirmed outage.

No database write, deletion, merge, source reassignment, production action,
translation write, or new incident import is authorized by this packet.

## Review scope and method

I read `AGENTS.md`, `docs/incident-registry-inclusion.md`, and
`docs/incident-discovery-2026/remaining-records-screen-20260908.md`. This was
one bounded owner-level follow-up, not a restart of the completed 360-record
audit. The complete target graph, both attached source rows (including
`supported_claims`, `traceability`, uncertainty and relevance fields),
verification, dates, chronology, classifications, vector, impact, severity,
victim/attacker relationships, and translations were read with read-only
`SELECT` queries against `incident_registry_scope_followup_20260908_test` in
the `registrociberve-incident-audit` container.

The decisive CW+ page was freshly inspected on 2026-09-08 UTC. The prior
complete media/X audit recorded 2026-09-03 is carried forward where identified
below; it is not represented as a new browser check. No fresh X inspection was
needed because the two X cards embedded by CW+ are not Patria-specific. The
historical audit also records that the X embed host was unavailable and neither
status was independently browser-verified; no curl or status-only result is
used as evidence.

## Fresh CW+ passage

Fresh page: [CW+ Noticias — Anonymous y Cyber Hunter le declaran la guerra a Maduro para atacar las páginas del gobierno de Venezuela](https://cwmas.com.co/internacional/2024/08/01/anonymous-y-cyber-hunter-le-declaran-la-guerra-a-maduro-para-atacar-las-paginas-del-gobierno-de-venezuela).

The live article is dated Thursday, 1 August 2024 and identifies Esly Gonzalez
as the byline. It says Cyber Hunter communicated in an image that it had
attacked 25 Venezuelan government pages between 29 and 31 July. It then makes
the decisive Patria statement: **“en redes sociales se ha reportado”** that the
Gran Polo Patriótico site and the Plataforma Patria portal had also been taken
down. The sentence identifies neither a social-media account nor a post, and
the page does not show a Patria URL test, response, screenshot, duration,
restoration, victim statement, or technical cause. The wording is therefore
evidence that CW+ published an indirect report, not independent evidence that
`patria.org.ve` was unavailable or attacked.

The two embedded X cards and their images do not cure that gap. The Antonetti
card and two associated images concern `presidencia.gob.ve`; the Anonymous TV
card is a general solidarity message and does not name Patria. A fresh CW+
page load is current publication access, not fresh evidence about the 2024
event.

## Complete local graph read

The target has one incident row, currently `included` / `registry_criteria_met`,
with the existing claim-qualified title and description. The preserved graph
contains:

- one chronology event, `2024-08-01`, `disclosure`, recording CW+'s report of
  an unidentified social-media claim;
- one date-summary row, with `publicly_reported_at` and
  `primary_timeline_date` both `2024-08-01`, no probable start date, and low
  date confidence;
- two attached evidence sources: one primary low-confidence media report and
  one high-confidence security-research context source;
- one direct-victim link to Plataforma Patria (Carnet de la Patria),
  `patria.org.ve`, a government platform/public service with potential
  essential criticality;
- one `Actor desconocido` relation, with low attribution confidence and
  `media_report` basis. The stored actor profile explicitly says no trusted
  actor was identified;
- one low-confidence `undetermined / reported_campaign_target`
  classification, one unknown primary vector, and one unknown primary vector
  detail stating that no target-specific DDoS, attrition, exploitation,
  credential, or other technique evidence exists;
- one impact row with no confirmed disruption, access, data, duration, or
  affected persons. The stored `service_disrupted=false` is a required schema
  value and is not proof that the service was normally available;
- one low-confidence unknown severity assessment. `critical_service_impact`
  is only potential because victim sensitivity does not establish that the
  event occurred; and
- one verification row with `has_official_statement=false`, strongest source
  set to the CW+ URL, a missing-evidence list covering the target-specific
  primary post, independent DNS/HTTP/TLS measurement, timing/duration,
  telemetry/mechanism, official statement, and impact evidence. Its historical
  recommendation is `retain_as_unverified_media_report; deletion candidate
  under a verified-only inclusion policy; no automatic deletion or merge`.

There are no incident-local, source, chronology, classification, vector,
impact, severity, or verification translations. Two attached entity
translations are preserved: the victim industry (`agencias gubernamentales` →
`government agencies`) and the unknown-actor profile summary. They add no
event evidence and must not be regenerated or deleted.

## Per-source findings

### Source 1 of 2 — CW+ Noticias

URL: [https://cwmas.com.co/internacional/2024/08/01/anonymous-y-cyber-hunter-le-declaran-la-guerra-a-maduro-para-atacar-las-paginas-del-gobierno-de-venezuela](https://cwmas.com.co/internacional/2024/08/01/anonymous-y-cyber-hunter-le-declaran-la-guerra-a-maduro-para-atacar-las-paginas-del-gobierno-de-venezuela)

| Item | Finding |
|---|---|
| Local source row | `NKbm8O3q8q7cYKlPA-ct6`; `media_report` / `primary` / `low`; Spanish; International scope. |
| Claim actually supported | CW+ published that unspecified social-media users reportedly said the Gran Polo Patriótico site and Plataforma Patria portal had been taken down. The page does not identify the Patria post/account or provide target evidence. Its Antonetti material concerns the Presidency, and its Anonymous TV card is general solidarity. |
| Publisher and date | Esly Gonzalez / CW+ Noticias; normalized `2024-08-01`; stored raw metadata `2024-08-01T11:53:30-05:00` / `16:53:30Z`, modified one second later. |
| Fresh access | Fresh live-page inspection on 2026-09-08 UTC: article, byline/date, exact Patria passage, embeds and page context read. This confirms the publication's wording, not the 2024 outage. |
| Historical media/X checks | Complete live article, metadata, two embedded X cards, hero and three substantive images were inspected on 2026-09-03. The two embed statuses were `1818829517265240138` and `1818978794264576064`; the prior record says the T3 host was unavailable, so neither was marked independently browser-verified. No fresh X check is claimed here. |
| Archive | `archived_url` is null. The prior Wayback CDX query for 2024–2025 returned no HTTP-200 capture. Historical media hashes remain in the source traceability and are not an archive URL. |
| Corroboration | None target-specific. No Patria post, account, capture, DNS/HTTP/TLS measurement, official statement, technical report, telemetry, duration, or independent availability confirmation was recovered. |
| Verdict | High provenance for the existence and wording of an indirect contemporary media report; low support for occurrence, attack mechanism, outage, attribution, or impact. Preserve as the provenance source, but it cannot alone support `included`. |

### Source 2 of 2 — Check Point Research

URL: [https://blog.checkpoint.com/research/hacktivisms-role-in-political-conflict-the-renewed-campaign-of-opvenezuela](https://blog.checkpoint.com/research/hacktivisms-role-in-political-conflict-the-renewed-campaign-of-opvenezuela)

| Item | Finding |
|---|---|
| Local source row | `1CESpKUcG40QSwcSj8zfn`; `security_research` / `context` / `high`; English; International scope. |
| Claim actually supported | Check Point documents the broader post-election `#OpVenezuela` campaign and Anonymous/Cyber Hunters ecosystem. It does not name Plataforma Patria or `patria.org.ve`. Figure 3 concerns an actor claim against `carteramovil.gob.ve` and says many account identities may belong to Carnet Patria users; that is a different host/service and not evidence about the Plataforma Patria portal. The other figures concern the Presidency, SAIME, an airport, and PCV/GlorySec. |
| Publisher and date | Tomer Spungin / Check Point Research; normalized `2024-08-13`; stored raw metadata `2024-08-13T14:34:18Z`, modified at `16:42:00Z`. |
| Access and quality state | **Historical carry-forward, checked 2026-09-03:** complete report and all six substantive figures inspected; prior authenticated extraction returned HTTP 200 with 8,507 Markdown characters. No new Check Point inspection is needed for this narrow decision. |
| Archive | [Wayback capture, 19 August 2024](https://web.archive.org/web/20240819121253/https://blog.checkpoint.com/research/hacktivisms-role-in-political-conflict-the-renewed-campaign-of-opvenezuela/), also stored in `archived_url`. Historical figure hashes are preserved in traceability. |
| Corroboration | High-quality campaign context only. There is no Check Point statement that Patria was targeted, down, compromised, or affected. The `carteramovil.gob.ve` claim cannot be transferred to `patria.org.ve` merely because the figure mentions users of Carnet Patria. |
| Verdict | Useful context and a negative target-specific check; not corroboration of this incident. Keep attached to document the boundary and prevent target conflation. |

The two rows therefore establish publication of an indirect allegation and
background campaign context, but no independent Patria-site evidence. The
source-quality labels should not be read as event confirmation: Check Point's
high quality applies to its campaign report, while CW+'s low quality reflects
the lack of a recoverable target-specific primary source.

## Scope and duplicate reconciliation

The alleged takedown is specific enough to remain potentially in scope: it
names Plataforma Patria and alleges malicious availability impact in a defined
campaign window. Its support is inadequate for inclusion because the only
target-specific sentence is an unattributed second-hand social-media report.
There is no basis to classify it as a generic outage, an ISP-filtering event, or
a hoax. The proposed pending disposition preserves that distinction.

The previous full inventory comparison, recorded in the verification metadata
on 2026-09-03, found no exact duplicate of the same target/event. The local
graph search also keeps separate Patria-related records for the 2017 Carnet de
la Patria access/data claim, the 2023 Sistema Patria exposure claim, the 2025
BDV/Patria phishing operation, and a distinct October 2025 alleged data-sale
report. Different dates, targets, mechanisms, actors, and source sets do not
establish identity with this August 2024 site-down report. The 2024
`carteramovil.gob.ve` figure is likewise not a duplicate or corroboration of
`patria.org.ve`.

No merge, source transfer, deletion, or relationship change is proposed.
Retain the incident row, both sources, all chronology/date/impact/classification/
vector/severity/verification rows, victim and unknown-actor links, provenance,
and the two entity translations even if the decision is later applied.

## Necessary content corrections (proposed, no write)

The current title and description are already materially claim-safe: they say
that Plataforma Patria appeared in a report of allegedly down sites, identify
CW+ as the indirect source, state that the target-specific social-media source
is not identified, distinguish the Presidency images and the Check Point
campaign, and explicitly say that attack, unavailability, DDoS, duration,
internal access, and data impact are unconfirmed. No factual rewrite is
necessary for this follow-up.

If a later editorial pass wants the title to expose the provenance more
directly, the minimal optional title is:

```text
CW+ reportó una alegación no verificada de caída del portal Plataforma Patria (1 de agosto de 2024)
```

That is a clarity refinement, not a new factual finding. Preserve the existing
description and all unknown/low-confidence fields. If the proposed decision is
authorized, change only the five registry decision fields (plus the ordinary
`updated_at`) and add a hash-keyed English decision translation using the
companion above. Do not change the source rows, chronology, victim/actor links,
or evidence graph merely to express the pending status.

This packet records a targeted editorial recommendation only. It makes no
production or database change and does not claim that the August 2024 Patria
portal was definitely available, definitely attacked, or fabricated.
