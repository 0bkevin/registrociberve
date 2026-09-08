# Correo del Caroní WhatsApp impersonation — 14 August 2023 child packet

## Assignment and review boundary

This is one bounded child review of the aggregate parent
`rdn-whatsapp-phishing-2023-07-21`. It covers only the Correo del Caroní
reported calls on **14 August 2023**. The first-party article was displayed
15 August 20:00 local and carries structured metadata for 16 August 00:00:32
UTC; those are publication timestamps, not the date of the reported calls.

The historical source/browser audit from 2026-09-01 is carried forward. No new
browser research, paid research, source audit, DML, source reassignment,
database insertion, production write or deployment was performed. This packet
does not create an operation/campaign record and does not map any other outlet
or brand incident into this child.

## Child verdict and atomic scope

**Propose `included / registry_criteria_met` as a reported phishing and
impersonation attempt.** The evidence is specific to Correo del Caroní:
members of its WhatsApp groups reported calls using the outlet's identity and
requesting confirmation of a code. Inclusion records the reported
social-engineering attempt only. It does not establish that a code was
delivered, an account was taken, systems were accessed, data were exposed, or
that the callers were part of a common operation.

**Spanish title:** Correo del Caroní reportó llamadas de suplantación que
solicitaron confirmación de código (14 de agosto de 2023)

**English title:** Correo del Caroní reported impersonation calls requesting
code confirmation (14 August 2023)

**Spanish description:**

> El 14 de agosto de 2023, integrantes de grupos de WhatsApp de Correo del Caroní reportaron llamadas que suplantaban al medio y solicitaban confirmar un código. El medio negó que los números pertenecieran a su equipo y publicó un número oficial de contacto. La evidencia documenta un intento reportado de phishing y suplantación, pero no confirma que algún código fuera entregado, que una cuenta fuera tomada, que hubiera acceso técnico, fuga de datos, interrupción, pérdida financiera o identidad del responsable. El artículo de primera parte fue publicado el 15 de agosto en hora local (16 de agosto en UTC); esa fecha no sustituye la fecha reportada de las llamadas.

**English description:**

> On 14 August 2023, members of Correo del Caroní WhatsApp groups reported calls impersonating the outlet and requesting confirmation of a code. The outlet denied that the numbers belonged to its team and published an official contact number. The evidence documents a reported phishing and impersonation attempt, but does not confirm that any code was delivered, an account was taken, technical access occurred, data were exposed, service was interrupted, money was lost, or who was responsible. The first-party article was published on 15 August local time (16 August in UTC); that publication date does not replace the reported call date.

## Proposed fields and date semantics

| Field | Proposed value and boundary |
|---|---|
| Child ID | `correo-caroni-whatsapp-impersonation-2023-08-14` |
| Parent | `rdn-whatsapp-phishing-2023-07-21` |
| Victim | `victim-correo-del-caroni` — Correo del Caroní |
| Status / reason | `included` / `registry_criteria_met`; a dated, first-party, target-specific report of impersonation calls requesting a code. The status is qualified and does not imply success or compromise. |
| Event date (`date`) | `2023-08-14`; recipient-reported call / attempted-social-engineering date (`disclosure`), not a technically measured onset. |
| Public report date (`report_date`) | `2023-08-15`; displayed local publication date. The source's structured timestamp is `2023-08-16T00:00:32Z`. |
| Official statement date | `2023-08-15`; first-party Correo warning/publication date in local display terms. |
| Date confidence | `medium`; the source is target-specific and first-party, but the call date is reported retrospectively in the next-day article. |
| Classification | `fraud / phishing`; source-qualified reported attempt, not a confirmed account compromise. Classification source: `audit-row122-correo-20230815`. |
| Vector | `impersonation_spoofing`; callers used the outlet's identity in WhatsApp to request code confirmation. No technical delivery or access mechanism is established. |
| Impact | Reported targeting of WhatsApp-group members and a request for confirmation of a code. Code delivery, account takeover, technical access, data exposure, service disruption, financial loss, unique recipient count and operator remain unknown or unconfirmed. |
| Official | `true`; the direct Correo del Caroní article is a first-party warning and denial. |

No shared operator, common campaign, delivered credential, account takeover or
technical compromise is inferred from the fact that other media appear in the
preserved parent report. Those other reports are outside this child.

## Historical source allocation

Only the three requested existing source rows are allocated below. The source
inspection details are historical audit carry-forward from 2026-09-01; no
repeated paid research or fresh browser claim is made.

| Source ID and canonical URL | Scoped support | Purpose and limits |
|---|---|---|
| `audit-row122-correo-20230815` — [Correo del Caroní](https://correodelcaroni.com/sociedad/correo-del-caroni-alerta-no-estamos-solicitando-datos-personales-a-usuarios-de-grupos-whatsapp/) | The first-party article says members of the outlet's WhatsApp groups reported calls on 14 August, callers impersonated Correo del Caroní and requested confirmation of a code, and the outlet denied the calling numbers and supplied its official contact number. The complete article and both images were historically rendered and inspected. | `primary`, high target-specific evidence. It does not report a delivered code, account loss, technical access, data leak, caller identity or a common operator. Displayed 15 August local / structured 16 August UTC is publication metadata, not the event date. |
| `audit-src-rdn-whatsapp-phishing-2023-07-21-1` — [Voces del Sur / IPYS](https://vocesdelsurunidas.org/incidentes/medios-de-comunicacion-fueron-victimas-de-suplantacion-de-identidad-a-traves-de-whatsapp/) | The IPYS synthesis dates the Correo reports to 14 August and describes the code/information requests. | `dependent`, medium. It is a synthesis of victim reports, not independent technical corroboration. Its general account-loss language is modus-operandi context and does not establish delivery, takeover, access, data impact, caller identity or one operation. |
| `audit-row122-ipys-x-1691953755669901803` — [IPYS exact post](https://x.com/ipysvenezuela/status/1691953755669901803) | The exact IPYS post, published 16 August 2023, names Correo del Caroní among outlets reporting WhatsApp impersonation by unknown persons. | `context`, same IPYS source family; the 16 August post is provenance for the IPYS naming/reporting context, not the exact date of Correo's calls and not independent confirmation. It does not establish code delivery, takeover, technical access, data impact or an operator. The exact card/thread and attached warning/profile images were historically inspected. |

The Correo article is the `class_source_id` because it is the strongest direct
evidence for this target-specific slice. The IPYS rows remain provenance and
dependent context; they must not be counted as separate corroborators of a
successful compromise or as evidence of a shared operation.

## Root handoff and guardrails

1. Preserve the parent as an excluded aggregate audit artifact until all four
   target-specific children are validated; this packet alone does not change
   parent status or database state.
2. If materialized in a separately authorized migration, copy only the three
   source scopes above and preserve their historical publication/access notes.
3. Keep `fraud / phishing` and `impersonation_spoofing` source-qualified;
   retain unknown success, account access, data, recipient count, financial
   impact and actor fields.
4. Do not add a chronology event for the article's 15 August local / 16 August
   UTC publication as a second incident. It is report provenance for the
   14-August child.
5. No DML or repeated paid research was performed for this review.
