# VenApp — targeted follow-up (8 September 2026)

## Decision for Root adjudication

Candidate: `6fGx1zfSylVhFQbf8ODGM` (`VenApp`). This is one targeted scope and
evidence follow-up, not a repeat of the 360-record audit. No database write,
deletion, merge, new incident or production action was performed.

| Field | Current local value | Proposed value |
|---|---|---|
| `registry_status` | `included` | `pending_verification` |
| `registry_reason_code` | `registry_criteria_met` | `insufficient_evidence` |

The exact Telegram post is a specific malicious-activity allegation: the
public channel says that `CyberHuntersOp` brought down `app.venapp.com`. That
claim is evidence that the allegation was published. It is not evidence that
DDoS occurred, that the service was unavailable, or that the claimant caused
the visible result. The sole attachment shows a responsive Firebase
`Invalid Dynamic Link` error, with no request-volume data, duration, baseline,
independent observation, victim statement or other causal evidence. Under the
current registry rule, this is an alleged in-scope attack with inadequate
support, so it belongs in pending verification rather than being called false
or automatically excluded.

### Proposed exact reason

**Español**

> El canal público @AnonymousVzla afirmó el 1 de agosto de 2024 que
> CyberHuntersOp había derribado app.venapp.com. La publicación prueba la
> existencia de una alegación específica contra un servicio, pero no prueba
> DDoS, indisponibilidad, duración, causalidad ni impacto. Su única imagen
> muestra que app.venapp.com respondió con una página de Firebase «Invalid
> Dynamic Link», un error compatible con un enlace, ruta o configuración
> inválidos. No se encontró telemetría, medición independiente, declaración de
> VenApp ni confirmación técnica. Se conserva la fuente y la alegación como
> procedencia; queda pendiente de verificación y esta decisión no determina
> que el reclamo sea falso.

**English**

> The public @AnonymousVzla channel claimed on 1 August 2024 that
> CyberHuntersOp had taken down app.venapp.com. The post proves that a specific
> allegation against a service was published, but it does not prove DDoS,
> unavailability, duration, causality or impact. Its only image shows
> app.venapp.com responding with a Firebase “Invalid Dynamic Link” page, an
> error compatible with an invalid link, route or configuration. No telemetry,
> independent measurement, VenApp statement or technical confirmation was
> found. Preserve the source and allegation as provenance; keep the record
> pending verification, and do not treat this decision as a finding that the
> claim was false.

The English text is supplied for the later hash-keyed translation if Root
accepts the proposed decision. It was not inserted into the database here.

## Review scope and method

I read `AGENTS.md`, `docs/incident-registry-inclusion.md`, and
`docs/incident-discovery-2026/remaining-records-screen-20260908.md`. I used
read-only `SELECT` queries through
`docker exec registrociberve-incident-audit psql -XqAt -U postgres -d
incident_registry_scope_followup_20260908_test`. The complete local graph,
the one attached source, all attached evidence fields, and all translations
for the target graph were read.

The exact [Telegram message 196](https://t.me/AnonymousVzla/196) was freshly
opened in the real browser on 8 September 2026. Its exact channel rendition
([`/s/AnonymousVzla/196`](https://t.me/s/AnonymousVzla/196)) and the attachment
were rendered and visually inspected. The historical audit is carried forward
only where identified below; it is not represented as a fresh check.

## Complete local graph reviewed

The target has one incident row, one source, one chronology event, one claimed
actor relationship, one victim relationship, one classification, one vector,
one impact row, one severity assessment and one verification row:

| Graph part | Local value and evidence limit |
|---|---|
| Incident | Title: `Anonymous Venezuela afirmó que CyberHuntersOp derribó app.venapp.com; no hay prueba de DDoS ni caída`. The description preserves the 1-August claim, the Firebase error and the absence of technical confirmation. |
| Date summary | `publicly_reported_at`, `attacker_claimed_at` and `primary_timeline_date` are `2024-08-01`; `probable_start_date` and official statement are unknown; date confidence is `low`. |
| Chronology | `Vx5lAj-d0wKEG3246ZTn4`, sequence 1, event type `claim`, 2024-08-01. It records the public assertion and says the screenshot does not demonstrate outage or DDoS. |
| Actor | `Y6U2rKAq9xx95wyOVClM8`, Anonymous; aliases include Cyber Hunters, CyberHuntersOp and Anonymous Venezuela; role `claimed_actor`, attribution basis `actor_claim`, confidence `medium`. This preserves the channel's attribution, not authenticated operational control. |
| Victim | `8MkdQJmK_-FQpYGCKKs_k`, VenApp, `app.venapp.com`, government digital service, `direct_victim`; the nominal criticality does not establish material impact. |
| Classification | `c5f6544a-d896-4258-a63c-eb5f24953542`: ENISA `undetermined / unverified_actor_claim`, high confidence in the classification rationale, because the post does not state DDoS and the image is only a Firebase error. |
| Vector | `f1f12728-099d-4460-a222-ed1487d1e966`: `unknown`; no requests, botnet, protocol, exploitation, access, vulnerability or other method is described. |
| Impact | The actor claims a takedown, but `service_disrupted` and confirmed availability impact are false/unknown as stored; no data, confidentiality, integrity, people, systems or financial impact is confirmed. |
| Severity | `unknown` with low confidence; functional, information, recoverability, scope and critical-service impact remain unknown, with only limited public-confidence impact recorded. |
| Verification | No official statement. Strongest URL is the exact Telegram post. Missing evidence includes independent availability measurement, baseline, telemetry, duration, user/function impact, VenApp records and proof of CyberHuntersOp control. Conflicts include the takedown wording versus the responsive Firebase error. |

The target has exactly two translation rows: one pre-existing English
`attacker.profile_summary` for the shared Anonymous entity and one English
`victim.industry` translation (`government digital services`). There are no
translations attached to the incident, source, chronology, classification,
vector, impact, severity or verification. These entity translations do not
add evidence and should be preserved.

## Source 1 — exact Telegram claim and sole attachment

Source ID: `audit-src-anonymousvzla-venapp-20260704`
URL: [https://t.me/AnonymousVzla/196](https://t.me/AnonymousVzla/196)
Publisher/account: `Anonymous Venezuela (@AnonymousVzla) / Telegram`
Stored category/purpose/confidence: `threat_actor_claim` / `primary` / `medium`.

### Fresh browser inspection (8 September 2026)

The exact post and its `/s` channel rendition visibly show the account name
`ANONYMOUS VENEZUELA`, the text:

> ATENCIÓN! 📢
>
> El sitio web de VenApp (app.venapp.com) ha sido DERRIBADO por
> #CyberHuntersOp. #AnonymousVenezuela

The browser's exact time element is
`2024-08-01T10:44:58+00:00`, displayed as `06:44` on 1 August 2024 in
Venezuela. The visible account profile says it is an Anonymous Venezuela
channel and links to `@AnonymousVene10`; that is account self-description, not
independent authentication of the operator.

The sole attachment rendered as a 627×800 image. It shows a mobile Safari
address bar for `app.venapp.com` and a Firebase page headed **Invalid Dynamic
Link**, stating that the requested URL must be a parsable and complete
DynamicLink and that the developer should check the Dynamic Links domain and
path configuration. This is a returned application error. It does not show a
timeout, traffic measurement, request volume, attack tool, duration, full
service functionality, or a victim statement. A responsive error can be
consistent with a bad deep link or route/configuration problem; it neither
proves a takedown nor, by itself, disproves a short or partial incident.

The adjacent Telegram card links to X status `1818799039602999570` concerning
`mpprijp.gob.ve`, not VenApp. The historical audit records that card as
browser-inspected and excluded from VenApp support. It was not used as fresh
VenApp evidence here, and no unrelated campaign source was re-audited.

### Historical source record carried forward

The local source row records the exact publication time above, the source
title, the sole 627×800 JPEG's SHA-256
`152e6bbc5b65d7195e5e125173fe7090217a172d15cad1d693275edae5113564`, and the
same Firebase-error interpretation. It also records the following historical
checks from 3 September 2026:

- The exact Telegram page, account, text, timestamp and sole attachment were
  inspected; the authenticated Firecrawl extraction returned HTTP 200 with
  198 Markdown characters, complete OG claim/image metadata and
  `creditsUsed=1` after a prior key returned HTTP 402. Root and the prior owner
  made one request each (one cache miss and one cache hit); no further retry was
  made.
- A Wayback CDX result indexed one 27-March-2025 HTTP-200 capture, but replay
  timed out. It is not treated as verified archived content.
- Targeted corroboration searches found material about VenApp's app-store
  removal and political/surveillance use, not independent evidence that
  `app.venapp.com` was attacked or unavailable.

### Source verdict

Fresh inspection confirms that this is a real, dated public actor-channel
allegation with a real attached image. The source is medium quality for
provenance of what the channel claimed and low quality for proving technical
truth, causality, DDoS or outage. Retain it as the primary source, but classify
the incident as pending verification / insufficient evidence under the current
rule.

## Duplicate and related-campaign check

A read-only global check of the 360 local incidents, sources and victim domains
found no other incident or source naming `VenApp` or `app.venapp.com`. The
closest campaign comparator is `pQcmzVHdaOhBiJ1COLl7h`, which concerns a
different victim and is not a duplicate:

| Dimension | VenApp candidate | Carabobo comparator |
|---|---|---|
| Exact primary post | `@AnonymousVzla/196`, 1 Aug 2024 06:44 VET; VenApp takedown claim and Firebase error | `@AnonymousVzla/188`, 31 Jul 2024 23:24 VET; `carabobo.gob.ve` claim with Check-Host/browser screenshots |
| Victim/domain | VenApp / `app.venapp.com` | Gobernación de Carabobo / `carabobo.gob.ve` |
| Artifact | Responsive `Invalid Dynamic Link` page | Actor-controlled timeout and developer-tools images |
| Evidence chain | One Telegram source | One different Telegram source and two different attachments |

They share a channel and broad `#CyberHuntersOp` campaign context only. The
target's exact post, victim, domain and attachment are absent from the
comparator, and the comparator's target/artifacts are absent from this row.
Other campaign records likewise name different targets. Shared actor context
is not proof of identity, so no merge, duplicate reason or cross-record
attribution is inferred.

## Necessary content corrections

The historical full audit already corrected the stored date from 31 July to the
exact 1-August Telegram timestamp, removed the unsupported DDoS wording as a
fact, set classification to `undetermined / unverified_actor_claim`, set the
vector and material impacts to unknown, and preserved the Firebase limitation.
Fresh inspection confirms those corrections. No additional incident, source,
chronology or graph correction is necessary.

If Root accepts this follow-up, change only the registry decision fields and
store the Spanish reason above (plus its English translation through the normal
hash-keyed translation workflow). Preserve the existing source metadata, sole
attachment hash, date correction, graph, two entity translations and prior
historical audit trail. Do not delete or merge the record. Pending verification
is an evidence state, not a finding that the allegation was false.
