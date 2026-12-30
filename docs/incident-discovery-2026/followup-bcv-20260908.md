# Aggregate BCV report — targeted follow-up (8 September 2026)

## Decision recommendation

Candidate: `7jYdB8McRD6ph_fz_jilY` (audit row 215).

| Field | Current local value | Proposed value |
|---|---|---|
| `registry_status` | `included` | `pending_verification` |
| `registry_reason_code` | `registry_criteria_met` | `insufficient_evidence` |

This row preserves a specific, sourced allegation: Radio Miraflores reproduced
Minister Gabriela Jiménez's statement that named the BCV among several
organizations affected by cyberattacks. The three sources do not establish a
discrete BCV technical event. The allegation is insufficiently supported, but
it is not disproven. A missing distinct technical event is not proof that this
row is identical to another BCV record; no merge or deletion is recommended.

**Minimal Spanish status reason (proposed):**

> La fuente decisiva sólo reproduce una mención ministerial agregada del BCV; el
> problema de pagos descrito corresponde al Banco de Venezuela, entidad
> distinta. No demuestra un evento técnico individual, fecha de ataque, técnica,
> actor ni impacto específico del BCV. La alegación no está refutada: queda
> pendiente por evidencia insuficiente y no se estableció identidad con otro
> registro (8 de septiembre de 2026).

**Minimal English status reason / translation to add if applied:**

> The decisive source only reproduces an aggregate ministerial mention of the
> BCV; the payment problem described concerns Banco de Venezuela, a different
> entity. It does not establish a discrete technical event, attack date,
> technique, actor, or BCV-specific impact. The allegation is not disproven: set
> it to pending for insufficient evidence, and no identity with another record
> was established (8 September 2026).

This is a targeted scope follow-up, not a repeat deep audit. I read
`AGENTS.md`, `docs/incident-registry-inclusion.md`, and
`docs/incident-discovery-2026/remaining-records-screen-20260908.md`. I then
read the complete target graph, linked entity fields, translations, and all
three evidence rows with read-only `SELECT` queries through
`docker exec registrociberve-incident-audit psql -XqAt -U postgres -d
incident_registry_scope_followup_20260908_test`. No database, production,
incident, source, merge, deletion, or translation write was made.

## Fresh decisive-source check

The [Radio Miraflores article](https://radiomiraflores.net.ve/ataques-ciberneticos-afectan-bolsillo-de-los-venezolanos/)
was freshly opened in the browser on 2026-09-08 UTC. Its live page still shows
the heading *Ataques cibernéticos afectan bolsillo de los venezolanos*,
publication date 14 August 2024, and byline Carlos Carreño. The article says
that authorities reported attacks affecting internet-service servers,
international links, 25 government institutions and State platforms. It then
lists the CNE, MP, Seniat, CICPC, PDVSA, BCV, TSJ and Conviasa as organizations
named by the minister.

The article's concrete payment example is different: it says Banco de
Venezuela's customer payment system was slow or unavailable on Sunday 11
August, with a merchant reporting payment failures on 10–12 August. Banco de
Venezuela is not the Banco Central de Venezuela (BCV). The article does not
describe a BCV outage, DDoS, access, data loss, technical artifact, duration,
or target-specific impact. Its “since 28 July” and other campaign-level
statements are national context and must not be converted into a BCV event
date.

The stored [Wayback replay](https://web.archive.org/web/20240815034857id_/https://radiomiraflores.net.ve/ataques-ciberneticos-afectan-bolsillo-de-los-venezolanos/)
and its prior complete inspection are carried forward as historical archive
support. No X source is attached to this incident, so the exact-post browser
gate does not apply.

## Complete local graph read

The target currently contains:

- one incident row, `included` / `registry_criteria_met`;
- one chronology event, `publication`, dated 2024-08-14 and explicitly described
  as a reporting date rather than a verified incident date;
- one date-summary row with `publicly_reported_at=2024-08-14`, no probable start
  date, and `primary_timeline_date=2024-08-14`;
- three evidence sources, one direct BCV victim link, no attacker relation, one
  low-confidence `undetermined / unconfirmed_aggregate_report` classification,
  and one primary `unknown` vector;
- an impact row with no established service disruption, access, data,
  credentials, people, systems, money, or operational impact;
- a low-confidence, low-severity assessment with unknown functional,
  information, recoverability, scope and critical-service dimensions; and
- a verification row with no official statement, missing BCV-specific technical
  and impact evidence, and a historical
  `conditional_deletion_or_consolidation_candidate` recommendation.

There are no incident-local translations for the title, description, sources,
chronology, classification, vector, impact, severity, or verification. The
linked BCV entity has one preserved translation, `bancos centrales` → `central
banks`; it adds no incident evidence. If this recommendation is later applied,
add only the English decision explanation keyed to the new Spanish reason hash.

## Source 1 of 3 — Radio Miraflores (decisive)

| Field | Finding |
|---|---|
| URL | [https://radiomiraflores.net.ve/ataques-ciberneticos-afectan-bolsillo-de-los-venezolanos/](https://radiomiraflores.net.ve/ataques-ciberneticos-afectan-bolsillo-de-los-venezolanos/) |
| Access / freshness | **Fresh:** live article, heading, byline, date and body inspected in the browser on 2026-09-08 UTC. The stored complete live-page inspection and authenticated extraction from 2026-09-04 are historical corroborating checks. |
| Content | Reproduces the minister's aggregate list including BCV. Separately describes Banco de Venezuela payment failures; does not report an analogous BCV outage or any BCV-specific technical event. |
| Publisher / date | Carlos Carreño / Radio Miraflores; 14 August 2024. |
| Quality | Stored `media_report` / `primary` / `medium`: good evidence that the report and ministerial mention circulated; not an official ministry or BCV statement and not technical validation. |
| Archive | Complete [2024-08-15 Wayback replay](https://web.archive.org/web/20240815034857id_/https://radiomiraflores.net.ve/ataques-ciberneticos-afectan-bolsillo-de-los-venezolanos/) carried forward. Stored replay size 259,290 bytes, SHA-256 `56853523bffc2b87796ae5cc896f948cfa2e57eb203e2657df891a7409130a65`. |
| Corroboration | Koeyú and Noti Veraz repeat the aggregate list, but no direct ministry transcript, BCV statement, target telemetry, actor post or independent BCV-specific validation is attached. |
| Verdict | **Fresh report-provenance confirmation; historical archive corroboration.** Supports only that the BCV was named in an aggregate allegation. Keep Banco de Venezuela's payment issue separate and do not infer a BCV event date, DDoS, outage or impact. |

## Source 2 of 3 — Koeyú Digital (derivative aggregate report)

| Field | Finding |
|---|---|
| URL | [https://koeyudigital.com/eeuu-enfila-ciberfascismo-contra-venezuela-como-nuevo-intento-de-golpe](https://koeyudigital.com/eeuu-enfila-ciberfascismo-contra-venezuela-como-nuevo-intento-de-golpe) |
| Access / freshness | **Historical:** complete live article, metadata and generic hero image were inspected by the owner and Root on 2026-09-04; authenticated extraction and the archive replay are carried forward. Not re-fetched in this bounded pass. |
| Content | Repeats a government-reported list including BCV and states that 65.52% of attacks in the national aggregate were DDoS. It does not connect that percentage to BCV or provide a BCV-specific event, date, actor post, outage measurement or artifact. |
| Publisher / date | Carlos Martin / Koeyú Digital; 17 August 2024. |
| Quality | Stored `media_report` / `corroborating` / `low`: derivative, politically framed aggregate reporting; useful for circulation provenance only. |
| Archive | Complete [2024-10-09 Wayback replay](https://web.archive.org/web/20241009104747id_/https://koeyudigital.com/eeuu-enfila-ciberfascismo-contra-venezuela-como-nuevo-intento-de-golpe) carried forward. Stored replay size 109,932 bytes, SHA-256 `59af11e71bd8dfddc7ea4fa1f60ae2c7378ebf359f2fee0f23c97fd3c58d95c2`. |
| Corroboration | Derivative repetition of the Radio Miraflores/government list; no independent BCV-specific support. The 65.52% figure remains national aggregate context only. |
| Verdict | **Historical only.** Corroborates circulation of the aggregate BCV mention, not a distinct BCV incident. Never attribute the national DDoS percentage to BCV. |

## Source 3 of 3 — Noti Veraz 360 (derivative context)

| Field | Finding |
|---|---|
| URL | [https://notiveraz.com/venezuela-enfrenta-ciberataques-en-todas-las-modalidades](https://notiveraz.com/venezuela-enfrenta-ciberataques-en-todas-las-modalidades) |
| Access / freshness | **Historical:** complete live interview, publication metadata and text were inspected by the owner and Root on 2026-09-04; authenticated extraction and the archive replay are carried forward. Not re-fetched in this bounded pass. |
| Content | Names BCV among several institutional/critical-infrastructure sites said in an interview to face cyberattacks and repeats aggregate modality percentages attributed to the minister. It does not establish BCV DDoS, downtime, compromise or impact. |
| Publisher / date | veraz / Noti Veraz 360; 19 August 2024. |
| Quality | Stored `media_report` / `context` / `low`: later derivative commentary, not independent technical or target-specific evidence. |
| Archive | Complete [2024-08-20 Wayback replay](https://web.archive.org/web/20240820043702id_/https://notiveraz.com/venezuela-enfrenta-ciberataques-en-todas-las-modalidades/) carried forward. Stored replay size 61,488 bytes, SHA-256 `ab36a19e059517d9cae88ce7d3b160adfaa5bf08884248a8af0d2bccc7b48911`. |
| Corroboration | Repeats the same aggregate narrative; no direct ministry/BCV statement, actor artifact, telemetry, or independent target-specific confirmation. |
| Verdict | **Historical only.** Weak context for the aggregate list, not independent corroboration of a discrete BCV event. |

## Related BCV records — identity comparison only

The same BCV victim link does not establish event identity. I compared dates,
claimants, allegations and strongest-source identities only; I did not merge,
transfer evidence, or re-audit these records.

| Related record | Distinct identity finding |
|---|---|
| `auiyx7h1shYu4_2vVqrYG` — VenariX / INPC claim, 9 Aug 2024 | A separate VenariX post alleging an Anonymous hack of the INPC, with an attachment tied to the April GlorySec/BCV claim. Different claimant, exact post and allegation; not this aggregate list. |
| `LJetAACb3KZJYjG8EnCsG` — Cyber Hunters wallet/BCV scrutiny claim, 13 Aug 2024 | A separate `@White_Hunters` post alleging access to a government wallet and putting BCV under observation. Different account, post, claim and evidence chain; not a duplicate merely because it is two days earlier and names BCV. |
| `N7IDaXgWTh6i_gqZASVYK` — GlorySec BCV access claim, 21 Apr 2024 | An April actor-access/credential claim with different claimant and sources. It is not the August ministerial aggregate report. |
| `bNj0BhOusDCN5Ju0lkGDc` — BCV webmail claim, 10 Feb 2026 | A later DarkForums/VECERT webmail-access allegation with apparent screenshots. Different year, claimant, system and source chain. |
| `YG6r6aiURg85ffqxLrVbe` — Sovereign Gold Platform claim, 18 Jun 2026 | A later VECERT/CriptoNoticias report concerning a different BCV platform and alleged dataset. Different date, system, claim and evidence. |

No related record supplies a proven identity for this row. Conversely, the
absence of a distinct technical event in this row is evidence for
`insufficient_evidence`, not proof of duplication.

## Necessary content corrections (proposed, no write)

1. Apply the proposed `pending_verification` / `insufficient_evidence`
   disposition only in a separately authorized editorial transaction. Preserve
   the existing record, all three source rows, the BCV relationship, and the
   prior decision trail.
2. The current title is broadly qualified, but the following is more exact and
   prevents an aggregate mention from reading like a confirmed BCV incident:

   ```text
   title = 'El BCV fue nombrado en una lista ministerial agregada de instituciones presuntamente afectadas (14 de agosto de 2024)'
   ```

   Suggested English title if a translation is later needed:

   ```text
   The BCV was named in an aggregate ministerial list of allegedly affected institutions (14 August 2024)
   ```

3. Replace the description with wording that keeps the allegation and the
   separate payment example distinct:

   ```text
   description = 'El 14 de agosto de 2024, Radio Miraflores reprodujo una declaración de la ministra Gabriela Jiménez que nombró al Banco Central de Venezuela (BCV) entre varios organismos presuntamente afectados por ciberataques. La misma nota describe lentitud o fallas en los pagos del Banco de Venezuela, una entidad distinta, pero no reporta un evento análogo del BCV. Koeyú Digital y Noti Veraz repitieron después la lista y estadísticas de modalidades en el agregado nacional. Ninguna fuente demuestra para el BCV un evento técnico individual, fecha de ataque, técnica, actor, DDoS específico, error 503, medición de indisponibilidad, acceso, filtración o impacto material. Se conserva la alegación como pendiente por evidencia insuficiente; esto no concluye que sea falsa.'
   ```

4. Keep the chronology row as a `publication` event only. Do not present
   `2024-08-14` or “since 28 July” as the BCV's exact event date. If
   `primary_timeline_date=2024-08-14` is rendered as an incident date, clear it
   or map it explicitly to the publication date; retain `publicly_reported_at`
   and the chronology's “reporting date, not verified incident date” wording.
5. Keep the national DDoS percentage only in Koeyú's source-level context with
   an explicit “national aggregate, not BCV-specific” qualifier. Do not put that
   percentage in the incident title, description, vector, impact, severity, or
   BCV claim summary.
6. Replace the verification recommendation with
   `pending_verification / insufficient_evidence` if the status decision is
   applied. Do not use `duplicate_record`, deletion, or consolidation as the
   reason code absent new evidence establishing event identity.

This packet is evidence-bounded: fresh browser inspection was limited to the
decisive Radio Miraflores article, while the two derivative-source checks and
archive inspections are explicitly historical carry-forwards. No production
currency, new incident admission, source correction, merge, deletion, or
deployment is implied.
