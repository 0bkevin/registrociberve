# RDN / four-media WhatsApp alerts — atomicity resolution (2026-09-08)

## Decision

This is a bounded review of exactly `rdn-whatsapp-phishing-2023-07-21` in
`incident_registry_scope_followup_20260908_test`. The existing row is a
four-victim aggregate, not one evidenced underlying incident. Four
target-specific reported phishing/impersonation slices are supportable:

1. Red Digital Noticias (RDN), 21 July 2023.
2. Correo del Caroní, 14 August 2023.
3. Radio Fe y Alegría Noticias, 14 August 2023.
4. Qué Pasa En Venezuela (QPEV), 16 August 2023.

The current parent should be retained as an audit artifact but excluded from
the counted registry as `excluded / aggregate_record` after the four children
are independently represented. This is not `duplicate_record`: the parent is
not equivalent to one child, and no common operator or common intrusion is
established. Do not create children for Venezuela Al Minuto or Noticia y
Punto, which IPYS mentions outside this graph.

Each child is supportable as an in-scope reported attempt under the current
admission rule and may be `included / registry_criteria_met`, with
claim-aware wording. Inclusion means the reported social-engineering attempt
is recorded; it does not mean that a code was delivered, an account was
taken, or a system was compromised. No child ID is invented here; Root should
assign stable IDs only in a separately authorized implementation.

## Read-only graph checkpoint

The current row is `included / registry_criteria_met` with the title
“Intentos reportados de suplantación de cuatro medios venezolanos en WhatsApp
para solicitar códigos (21 de julio–16 de agosto de 2023)”. It has:

| Graph part | Current value / boundary |
|---|---|
| Victims | Four direct organizations: `victim-rdn-venezuela` (RDN, `rdnvenezuela.com`), `victim-correo-del-caroni` (Correo del Caroní, `correodelcaroni.com`), `victim-radio-fe-alegria-noticias` (Radio Fe y Alegría Noticias, `radiofeyalegrianoticias.com`), and `victim-qpev` (QPEV, no stored domain). |
| Evidence | Five rows, listed below; all were historically inspected on 2026-09-01. |
| Chronology | Four rows: RDN disclosure `audit-event-media-whatsapp-phishing-20230721`; Correo/Radio disclosure `audit-event-media-whatsapp-phishing-20230814-correo-radio`; QPEV disclosure `audit-event-media-whatsapp-phishing-20230816-qpev`; IPYS publication `audit-event-media-whatsapp-phishing-20230823`. The last is reporting, not a fifth incident. |
| Date summary | `probable_start_date`, public/official/primary date all `2023-07-21`, confidence medium. This is valid for the first reported slice only, not for the 14/16 August slices. |
| Classification/vector | Primary `fraud / phishing`, high; primary `impersonation_spoofing`, high; both source-linked to `audit-src-rdn-whatsapp-phishing-2023-07-21-1`. Recompute or source-link these per child. |
| Impact/severity | WhatsApp is the affected context; people targeted is true; no confirmed data, credential, account, system, availability, outage or financial effect; low severity, sector scope, medium confidence. Keep these limits per child. |
| Verification/actor | Official statement present; missing caller identity, phone/technical records, unique recipient count, delivered codes and account takeover evidence. Actor `UFclUDqtixWulbmulGaQ-` is unknown with no attribution. |
| Other graph rows | No incident submission or correction report. Four preserved English victim-industry translations exist; no incident translation was found. |

The current description already correctly says that the sources do not
confirm code delivery, takeover, compromise, leak, interruption or actor. The
aggregate description and chronology must not be copied unchanged into a
child.

## Atomic children and individually assessed status

| Child slice (provisional title) | Date-kind and named victim | Status | Exact source IDs and source-scoped support/limits |
|---|---|---|---|
| **RDN reportó intentos de suplantación por WhatsApp para pedir datos o códigos (21 de julio de 2023)** | `2023-07-21`; victim public-warning / reported-attempt date (`disclosure`), not a measured first-call date. `victim-rdn-venezuela` — Red Digital Noticias. | `included / registry_criteria_met`; medium evidence confidence. | `audit-src-rdn-whatsapp-phishing-2023-07-21-1`: IPYS says RDN published the 21 July warning and that unknown callers used outlet identities to request data/codes. `audit-row122-ipys-x-1691953755669901803`: later IPYS card names RDN among outlets reporting WhatsApp impersonation. These are one IPYS source family, not independent confirmation; neither establishes delivery, takeover, technical access, count or operator. No direct RDN source row is attached. |
| **Correo del Caroní reportó llamadas de suplantación que solicitaron confirmación de código (14 de agosto de 2023)** | `2023-08-14`; recipient-reported call / reported-attempt date (`disclosure`). The 15 August local publication (16 August UTC metadata) is not the event date. `victim-correo-del-caroni` — Correo del Caroní. | `included / registry_criteria_met`; high target-specific evidence confidence. | `audit-row122-correo-20230815`: first-party article says group members reported 14 August calls impersonating the outlet and requesting code confirmation; the outlet denied the calling numbers and supplied its contact number. `audit-src-rdn-whatsapp-phishing-2023-07-21-1`: dependent IPYS synthesis also dates Correo reports to 14 August. Neither reports a delivered code, account loss, technical compromise or caller identity. |
| **Radio Fe y Alegría Noticias reportó llamadas de suplantación para solicitar códigos (14 de agosto de 2023)** | `2023-08-14`; IPYS-cited recipient report / reported-attempt date (`disclosure`). `victim-radio-fe-alegria-noticias` — Radio Fe y Alegría Noticias. The 8 September article is later confirmation/recurrence context, not a new child. | `included / registry_criteria_met`; high evidence for the outlet's warning, medium for the specific 14 August date. | `audit-src-rdn-whatsapp-phishing-2023-07-21-1`: IPYS dates Radio reports to 14 August and describes code/information requests. `audit-row122-radio-20230908`: first-party source confirms recurring calls, logo use and the outlet's denial; its later date does not prove the August calls succeeded or were the same operation. `audit-row122-ipys-x-1691953755669901803`: dependent IPYS naming/date context. No source establishes delivery, takeover, technical compromise or common operator. |
| **QPEV alertó sobre un perfil que usaba su identidad para llamar a usuarios (16 de agosto de 2023)** | `2023-08-16`; exact first-party warning/publication date (`disclosure`), official X timestamp `15:34:09 UTC`. `victim-qpev` — Qué Pasa En Venezuela. | `included / registry_criteria_met`; high target-specific evidence confidence. | `audit-row122-qpev-x-1691835745034523006`: exact QPEV post says an unaffiliated number used the outlet identity/profile and called users, and asks the public to take precautions. “Calling to hack” is purpose language, not proof of success. `audit-src-rdn-whatsapp-phishing-2023-07-21-1`: dependent synthesis of the 16 August warning. `audit-row122-ipys-x-1691953755669901803`: dependent IPYS card names QPEV among the reporting outlets. No code delivery, takeover, operator or technical access is documented. |

For all four children, retain `fraud / phishing` and
`impersonation_spoofing` only as source-qualified reported-attempt fields;
keep actor, delivered credentials, account/system access, data exposure,
recipient count and financial loss unknown. `people_impacted` can remain true
for reported recipients/targeted audiences; confirmed confidentiality,
integrity, availability, service disruption and data impact remain unknown or
false where the schema requires an explicit absence of a reported effect.

## Historical audit carry-forward and source allocation

The per-source findings in [Batch 106, Row 122 of the historical audit](../incident-audit-report.md#batch-106--rows-121123-el-nacional-whatsapp-phishing-2023-06-12-rdn-whatsapp-phishing-2023-07-21-vzt55fukojw3ylicagotp) remain authoritative. The article, exact embedded posts, thread context and substantive images were rendered/read on 2026-09-01; no new browser or source audit is claimed here. HTTP status, search snippets and the generic article imagery are not evidence of compromise.

| Source ID | Exact source and allocation rule |
|---|---|
| `audit-src-rdn-whatsapp-phishing-2023-07-21-1` | [Voces del Sur / IPYS report](https://vocesdelsurunidas.org/incidentes/medios-de-comunicacion-fueron-victimas-de-suplantacion-de-identidad-a-traves-de-whatsapp/). Reuse only for its four individually stated slices: RDN 21 July, Correo/Radio 14 August, QPEV 16 August, and unknown callers requesting codes/information. Its general account-loss language is modus-operandi context, not an outcome. It is a synthesis, not four independent confirmations. |
| `audit-row122-ipys-x-1691953755669901803` | [IPYS exact post](https://x.com/ipysvenezuela/status/1691953755669901803). Supports IPYS's 16 August naming/provenance for the four outlets (and two out-of-graph outlets), not the event dates or successful access. |
| `audit-row122-qpev-x-1691835745034523006` | [QPEV exact post](https://x.com/QPEV_/status/1691835745034523006). QPEV child only: unaffiliated profile/number used QPEV identity and called users; no success or actor. |
| `audit-row122-correo-20230815` | [Correo del Caroní first-party article](https://correodelcaroni.com/sociedad/correo-del-caroni-alerta-no-estamos-solicitando-datos-personales-a-usuarios-de-grupos-whatsapp/). Correo child only: 14 August reported calls and code-confirmation request; publication is 15 August local / 16 August UTC. |
| `audit-row122-radio-20230908` | [Radio Fe y Alegría first-party article](https://www.radiofeyalegrianoticias.com/no-caiga-en-estafa-radio-fe-y-alegria-no-esta-solicitando-codigos-de-whatsapp/). Radio child only: recurring calls, logo use and official denial in the later article; do not use it as proof of an August date, success or shared operator. |

Because `incident_evidence_sources.incident_id` is single-valued, a future
guarded implementation must preserve the original parent graph and source
provenance while allocating or carefully cloning source rows with narrowed
claims. It must not count the IPYS synthesis or its X post as four independent
corroborators. The parent publication chronology remains contextual and is not
copied as a child attack.

## Implementation guardrails (not executed)

1. Create exactly four child records with the titles, dates, victims, source
   scopes and statuses above. Do not create a campaign child, a fifth event, or
   children for VAM/Noticia y Punto.
2. Give each child one reported-attempt/disclosure date. Preserve publication
   dates as publication metadata; do not infer a common attack start from the
   parent range.
3. Exclude the current parent only after child graph validation, using
   `aggregate_record` and a reason that names all four child slices. Preserve
   the full old graph and audit trail; exclusion is non-counting, not deletion.
4. Keep the unknown actor and all unknown success/impact fields child-local.
   Rebuild counts, translations, snapshots or production data only in a
   separately authorized release task.

No database DML, source reassignment, child insertion, deletion, production
write or deployment was performed.
