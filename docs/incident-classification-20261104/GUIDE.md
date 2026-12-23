# Incident classification guide (2026-11-04)

This guide defines the public classification model introduced by migration
`0014_incident_classification_model`. It separates three questions that were
previously mixed into free-text subcategories:

1. **What happened?** `incidents.incident_type` (8 public values) plus the
   detailed ENISA RSIT `category`/`subcategory` pair.
2. **How strong is the evidence that it happened?** `incidents.evidence_level`
   (A–D), justified by `evidence_level_reason` and by each source's
   `evidence_origin`.
3. **Who did it?** Actor links with `incident_role`, `attribution_basis` and
   `attribution_confidence`. Attribution never raises or lowers the evidence
   level, and the evidence level never implies attribution.

Classify the incident by what the **actor claimed or the sources report as the
objective/effect**, even when it is unverified. Uncertainty belongs in the
evidence level, never in the type. "Presunta filtración de datos" is type
`data_leak`, evidence `claimed`, not `undetermined`.

## 1. Public type (`incident_type`)

| Value | Spanish label | Use when |
|---|---|---|
| `data_leak` | Filtración o venta de datos | Data was (or is claimed to have been) stolen, published, offered for sale, or exposed. Includes credential dumps and databases offered on forums. |
| `service_disruption` | Interrupción de servicio | A service, website, network or platform was (or is claimed to have been) made unavailable or degraded: DDoS, DoS, outage, take-down, sabotage, deletion that makes a service unusable. |
| `ransomware` | Ransomware o extorsión | Ransomware encryption, or extortion by a ransomware/extortion brand (including leak-site listings of a victim). |
| `defacement` | Desfiguración o alteración | Public content was altered without authorisation: website defacement, injected messages, tampered public files. |
| `account_takeover` | Toma de cuentas | Social-media, e-mail, messaging or other user accounts were hijacked (including SIM-swap takeovers). |
| `intrusion` | Intrusión o acceso no autorizado | Unauthorised access to systems, panels, repositories or networks, malware infections, or sale of initial access, **without** publication of data as the main effect. |
| `fraud` | Fraude o suplantación | Phishing, brand/domain impersonation, fraudulent transactions or misuse of resources. |
| `undetermined` | Sin determinar | The sources do not say what happened (e.g., a generic "ciberataque" with no effect described, or a target list with no claimed effect). Use sparingly. |

Precedence when several apply: choose the actor's main objective/most
significant effect. Ransomware brands → `ransomware`. Defacement + DDoS
campaign → the effect documented for this victim. Data published after an
intrusion → `data_leak`. Access sale with no data → `intrusion`.

## 2. RSIT detail (`incident_classifications`)

`taxonomy = 'ENISA_RSIT'`, `taxonomy_version = '1003'`. Only official RSIT
class/type pairs are allowed (machine values with `_` instead of `-`).
Typical pairs per public type:

| Public type | RSIT category / subcategory |
|---|---|
| `data_leak` | `information_content_security` / `data_leak` (or `unauthorised_information_access`) |
| `service_disruption` | `availability` / `ddos`, `dos`, `outage`, `sabotage`, `misconfiguration` |
| `ransomware` | `information_content_security` / `unauthorised_information_modification` (encryption) or `data_leak` (leak-site extortion only) |
| `defacement` | `information_content_security` / `unauthorised_information_modification` |
| `account_takeover` | `intrusions` / `unprivileged_account_compromise` or `privileged_account_compromise` |
| `intrusion` | `intrusions` / `system_compromise`, `application_compromise`, `*_account_compromise`; `malicious_code` / `infected_system`, `malware_distribution`, `c2_server`; `intrusion_attempts` / `exploit`, `brute_force` |
| `fraud` | `fraud` / `phishing`, `masquerade`, `unauthorised_use_of_resources` |
| `undetermined` | `other` / `undetermined` |

Availability subtypes follow the RSIT definitions:

- `ddos`: a distributed denial-of-service is stated by the victim, an authority or the claimant itself (flooding from many sources). A monitor's or aggregator's "DDoS" label alone is not enough.
- `dos`: a denial-of-service *attack* is claimed or acknowledged ("derribado", "tumbado", #TangoDown, "ciberataque"), but no distributed flooding is stated.
- `sabotage`: deliberate physical or logical sabotage, such as wiping a service or cutting infrastructure.
- `outage`: unavailability whose cause is non-malicious or unknown, such as a power or equipment failure, or an outage reported with no attack claimed. Do not use it for claimed takedowns.

An interruption that the operator attributes to its own protective measures after a failed attempt is `outage`, with the attempt as a secondary effect. An attack that the victim says it stopped without effect is type `intrusion` (`intrusion_attempts`), not `service_disruption`.

A ransomware listing on a leak site with no other evidence is `data_leak`, never `malicious_code/infected_system`.

Forum sellers: an account that only offers, sells, shares or "acquired" a dataset is a `facilitator`. It is a `perpetrator` only when it claims, or a source alleges, that it carried out the intrusion or extraction.

Full allowed list (enforced by a CHECK constraint):
`abusive_content`: spam, harmful_speech, violence · `malicious_code`:
infected_system, c2_server, malware_distribution, malware_configuration ·
`information_gathering`: scanner, sniffing, social_engineering ·
`intrusion_attempts`: exploit, brute_force, ids_alert · `intrusions`:
privileged_account_compromise, unprivileged_account_compromise,
application_compromise, system_compromise, burglary · `availability`: dos,
ddos, misconfiguration, sabotage, outage · `information_content_security`:
unauthorised_information_access, unauthorised_information_modification,
data_loss, data_leak · `fraud`: unauthorised_use_of_resources, copyright,
masquerade, phishing · `vulnerable`: weak_crypto, ddos_amplifier,
potentially_unwanted_accessible, information_disclosure, vulnerable_system ·
`other`: other, undetermined.

## 3. Source origin (`incident_evidence_sources.evidence_origin`)

| Value | Meaning |
|---|---|
| `victim_or_authority` | Statement, notice or record from the victim (or its official spokesperson/parent body) or a competent authority (government, regulator, CSIRT, police, prosecutor, court). Acknowledgements **and** denials. |
| `independent` | A third party that observed or verified something **independently of the actor's claim**: archived capture of a defacement or outage, network measurement, journalist or researcher who checked sample data or affected people, technical analysis, affected users' first-hand reports with evidence. |
| `relay` | A third party that repeats or summarises the actor's claim without independent verification: claim aggregators (Ransomware.live, RansomLook, Ransomfeed, HackManac, FalconFeeds, DailyDarkWeb, BreachSense, HackNotice, VECERT Analyzer…), media articles that only report "X claims…", reposts. |
| `actor` | Published by the claiming actor itself: leak site, Telegram/X/forum post, defacement message, extortion note. |
| `context` | Background that does not bear on whether this incident happened: actor profiles, general campaign or legal context, victim background. |

Judge each source by its stored title, publisher, category, purpose,
supported claims and relevance/uncertainty notes. A media article that states
it verified data samples or contacted the victim is `independent`; one that
only cites the actor's post is `relay`.

## 4. Evidence level (`incidents.evidence_level`)

| Level | Letter | Rule |
|---|---|---|
| `confirmed` | A · Confirmado | At least one `victim_or_authority` source acknowledges the incident or its effects (not merely "we are investigating" unless effects are acknowledged). |
| `corroborated` | B · Corroborado | No acknowledgement, but at least one `independent` source observed or verified the effect. |
| `claimed` | C · No verificado | Only the actor's claim (`actor`) and/or `relay` sources, or reports that do not verify anything. |
| `disputed` | D · Disputado | The victim or an authority denied it, or credible independent analysis found the data recycled/fabricated or the claim false, and nothing stronger confirms it. |

Notes:

- An authority confirming that an attack happened confirms occurrence, not the
  authority's attribution of it.
- A partial confirmation (e.g., outage acknowledged, data theft not) is
  `confirmed`; the reason must say what was confirmed.
- `evidence_level_reason` is one or two plain sentences in Spanish (with an
  English translation) naming the strongest source class, e.g. "La alcaldía
  confirmó la caída del portal; la autoría sólo consta en la reivindicación."
- The scale is the registry's own. It adapts the certainty levels of the
  CyberPeace Institute (confirmed, probable, possible) and differs in three ways:
  the victim's words quoted by an outlet are `confirmed` here and probable
  there; claims without proof are published here as `claimed`, while that
  database leaves them out; and `disputed` has no equivalent there.
- The derived checks: `confirmed` requires ≥1 `victim_or_authority` source;
  `corroborated` requires ≥1 `independent` or `victim_or_authority` source;
  `disputed` requires ≥1 `victim_or_authority` or `independent` source.

## 5. Attribution (`incident_attackers`)

- `incident_role`: `perpetrator` (claimed or alleged to have carried out the
  incident) or `facilitator` (broker, reseller, re-publisher of an earlier
  leak, forum/bot account that posted it, group named as data holder).
- `attribution_basis` (who attributes): `actor_claim`, `victim_statement`,
  `authority_statement` (government, police, prosecutor, court, CSIRT),
  `researcher_assessment` (security firm/researcher with analysis),
  `media_report`, `contested` (sources disagree).
- `attribution_confidence`: `low` / `medium` / `high`.
  - `actor_claim` and `contested` are always `low`.
  - `medium`: an independent researcher, victim or authority attributes it with
    some published reasoning.
  - `high`: government legal action (indictment, sanctions, takedown) or
    several converging technical assessments.
  - Authority statements without published evidence are `low`.
- Placeholder actors ("Actor desconocido", "No atribuido …") are removed.
  Unattributed incidents have no actor link. Their notes move to
  `incidents.attribution_note`.

## 6. Actors (`attackers`)

- `actor_type`: unchanged (`criminal`, `hacktivist`, `state_linked`,
  `insider`, `unknown`).
- `actor_form`: `group`, `individual` (single alias / forum user), `brand`
  (umbrella label used by many operators: Anonymous, ransomware brands,
  markets), `unknown`.
- `motivation`: `financial`, `political` (political/ideological),
  `espionage`, `notoriety`, `unknown`.

## 7. Victim sectors (`victim_sector`)

`government` (Gobierno y administración pública: ministries, agencies,
legislative, judiciary, electoral, tax, local/regional government) ·
`defense_security` (armed forces, police, intelligence) · `finance` (banks,
insurers, central bank, payments, exchanges) · `telecommunications`
(telecom operators, ISPs) · `media` (news outlets, broadcasters, journalists'
outlets) · `energy_utilities` (oil, gas, electricity, water) · `health` ·
`education` (schools, universities, research) · `commerce_industry` (retail,
food, manufacturing, pharma distribution, hospitality, services) ·
`transport` (airlines, ports, logistics, transit) · `technology` (software,
IT services, hosting, platforms) · `civil_society` (NGOs, human-rights groups,
political parties, unions, religious orgs) · `individuals` (natural persons) ·
`other` · `unknown`.

## 8. Source-origin rules settled during adversarial review

- **Preserved words.** An outlet that quotes a named victim or authority verbatim, or embeds or preserves its post, counts as `victim_or_authority` for that statement.
- **Monitors.** An established press-freedom or human-rights monitor (IPYS, Espacio Público, SNTP and similar) that documents the case after contacting the victim, but paraphrases the victim's words, counts as `independent`. A monitor that only repeats public claims counts as `relay`.
- **Press notes.** An article that publishes the victim's press note or communiqué counts as `victim_or_authority`, even when the outlet rewords parts of it. A second-hand report that the victim "confirmed" the incident to another outlet, without its words, does not; the source keeps its own origin.
- **Observed defacements.** An outlet that describes the altered page as its reporters saw it, transcribes the message shown or publishes a capture counts as `independent`, and one such source is enough for `corroborated`. An outlet that only cites another outlet's report is `relay`.
- **Self-reported attempts.** When the only evidence is the affected party's statement that an attack was attempted or stopped, and no effect was observed, the level is `claimed` although the source is `victim_or_authority`. The same applies when the party's statement does not settle whether there was an intrusion at all (for example a platform suspension, or a wrong figure on its own website).
- **Disputed cause.** When the effect is real but the cyber cause is the contested part of the record (for example a blackout blamed on an attack), the level reflects the cyber claim: `disputed`, not `confirmed`.

---

# Addendum (2026-12-19): assets, techniques, campaigns and crosswalks

Migration `0015_taxonomy_alignment` adds four dimensions. The coding protocol,
coded batches, adjudication and build are in
`docs/incident-taxonomy-alignment-20261219/`. The rule from this guide still
applies: never code more than the sources say. `unknown` and an empty list are
valid, expected answers. Every ATT&CK technique and campaign link carries a
same-incident `source_id` and a verbatim `evidence_quote` from that stored
source record (title, relevance, or supported claim). Affected assets (except
`unknown`) and secondary RSIT effects also require a verbatim quote, sourced
either from a same-incident evidence source (`evidence_location = 'source'`,
with `source_id`) or from registry-written `description`/`impact` fields
(`evidence_location = 'description' | 'impact'`, with `source_id = NULL`, and
recorded with a `[source]` / `[registry description]` / `[registry impact]`
prefix in `incident_classifications.rationale`).

## 9. Affected assets (`incident_assets`)

One row per affected asset type, exactly one `is_primary` per public incident.
Values: `website`, `database`, `internal_system`, `email`, `social_account`,
`user_device`, `network_infrastructure`, `ot_ics`, `cloud_hosting`,
`documents`, `people`, `unknown`. Definitions and decision rules are in
`coding/INSTRUCTIONS.md` §1. Key rules: a leak is `database` only when a source
says database or records system; documents offered without a system are
`documents`; a defacement is `website`; a takedown of a mobile or telecom
network is `network_infrastructure`. The values follow VERIS asset categories
in spirit; the crosswalk to VERIS 1.4 varieties is in §13.

## 10. ATT&CK techniques (`incident_attack_techniques`)

MITRE ATT&CK Enterprise **v20.1** technique or sub-technique, with the tactic
under which it was used (one of that technique's v20.1 tactics, including the
v20 tactics `stealth` TA0005 and `defense-impairment` TA0112). Code a
technique only when a source states the method or effect in matching words;
never infer it from the type, the actor or what is "typical". Use the most
specific technique the text supports.

This replaces the free vector (`incident_vectors`), which followed the NIST SP
800-61 Rev. 2 vector list. Rev. 2 was withdrawn on 2025-04-03; Rev. 3 (April
2025) has no vector taxonomy and points to frameworks such as ATT&CK. The
vector table stays in the database for provenance but is no longer shown.

`confidence_level` is derived, not judged: `medium` when the quoted source is
`victim_or_authority` or `independent`, `low` when it is `actor`, `relay` or
`context`. Adjudication may lower it (see `adjudication.json`). `high` is
reserved for converging technical analyses and is not used yet.

Rules settled when batch 9 was coded (2026-12-22), applied to old and new
incidents alike:

- **`T1531` in account takeovers** needs a source saying that the owner lost
  access or control, had to recover the account, or that the account was
  deleted. "Hacked" alone is not enough. It is not coded when the loss is
  disputed or may be a platform suspension.
- **"Fuerza bruta" for an outage** is not `T1110` unless the source mentions
  passwords or accounts.
- **"Ransomware" as a label** is not `T1486`; the source must say that data was
  encrypted or locked.

## 11. Campaigns (`campaigns`, `incident_campaigns`)

A campaign is a named, coordinated operation that groups several incidents
(a hashtag operation, a named operation, or a campaign a source names and
attributes). An incident is linked only when one of **its** sources ties this
victim or incident to the campaign. Coder variants are merged into one
canonical record (`adjudication.json`). An operation that is not a cyber
operation is not a campaign: "Operación David", a military operation, was
dropped. Campaigns are STIX 2.1 `campaign` objects in the export.

## 12. Secondary effects (`incident_classifications`, `is_primary = false`)

The primary RSIT pair stays as the main effect. An additional official RSIT
pair (`taxonomy_version = '1003'`) is added only when a source reports a
second, distinct effect of the same incident, for example a defacement that
also published data. Confidence follows the cited source's origin, as in §10.

Taking a site offline in response to an attack is containment, not a second
effect. A hijacked account used to ask its contacts for money adds
`fraud/masquerade`; a promotion posted from it (for example of a
cryptocurrency) does not, unless a source calls it a fraud.

## 13. Crosswalks to external standards

The registry keeps its own public labels; exports carry the closest external
equivalent (`src/lib/taxonomy/crosswalks.ts`). A crosswalk is an
approximation, not an identity.

| Registry field | Standard | Mapping notes |
|---|---|---|
| `actor_type` | STIX 2.1 `threat-actor-type-ov` | `criminal`→`criminal`, `hacktivist`→`activist`, `state_linked`→`nation-state`, `unknown`→`unknown`; `insider`→`insider` (custom open-vocabulary value: STIX only has accidental/disgruntled insiders and the registry does not code intent). |
| `motivation` | STIX 2.1 `attack-motivation-ov` | `financial`→`personal-gain`, `political`→`ideology`, `notoriety`→`notoriety`, `espionage`→`organizational-gain` (espionage is a goal in STIX, not a motivation), `unknown`→none. |
| `victim_sector` | STIX 2.1 `industry-sector-ov`; NIS2 (EU) 2022/2555 Annex I/II | See the file for the full table. Sectors outside NIS2 or spanning multiple distinct NIS2 subsectors/non-NIS2 entities (such as `finance` — which mixes banks, insurers, exchanges, and payment firms — and `energy_utilities` — which mixes energy and non-energy utilities — alongside defence, media, natural persons, and education) map to `null` rather than inferring an unsupported subsector. ISIC was not adopted because its Rev. 5 section letters could not be verified from a primary source. |
| `asset_type` | VERIS 1.4.0 `asset.assets.variety` | e.g. `website`→`S - Web application`, `database`→`S - Database`, `email`→`S - Mail`, `ot_ics`→`S - ICS`, `documents`→`M - Documents`; others map to the category's `Unknown`. |
| `evidence_level` | Admiralty code, information credibility (1–6) | `confirmed`→1, `corroborated`→2, `disputed`→4, `claimed`→6 ("truth cannot be judged"). |
| ENISA RSIT pair | ENISA RSIT v1.3 (MISP machinetag 1003) | Unchanged; exported as-is. |

**A–D is not the Admiralty code.** The registry letters grade how well the
*occurrence* is supported by the sources (see §4). In the Admiralty
system, letters A–F grade the reliability of a *source* and
digits 1–6 grade the credibility of a piece of *information*. The registry
letters therefore correspond, approximately, to the Admiralty *digits*, never
to its letters. Exports carry the digit as `x_rcve_admiralty_credibility`, and
the public site must not present A–D as Admiralty grades.

Attribution confidence (`low`/`medium`/`high`) is a qualitative judgement in
the sense of ICD 203 confidence levels. The registry does not express
likelihood with ICD 203 estimative terms ("almost certain"…"almost no
chance") and does not claim to.

## 14. Severity

The registry no longer publishes a composite severity level. CISA's National
Cyber Incident Scoring System (NCISS) needs victim-internal information
(functional and information impact, recoverability, observed activity location)
that open sources rarely provide. In November 2026 CISA also announced a
revision of it. The public site shows only observable impact: affected scope and
whether a critical service was affected.

## 15. Amount of exposed data (`incident_exposure_figures`)

One row per incident, basis and unit. The full coding instructions are in
`docs/exposure-figures-20261223/coding/INSTRUCTIONS.md`.

| Field | Meaning |
|---|---|
| `basis` | `confirmed`: the victim or an authority states the amount. `counted`: a third party that had the data counted it. `claimed`: the actor says it, or someone repeats it. |
| `unit` | `records` (rows, lines, entries), `people`, `accounts` or `files`. |
| `amount` | Size of the whole data set, never of a sample. When the seller separates the size of the source from what was taken, what was taken. |
| `in_total` | False when the amount includes other countries or its meaning is unclear. |
| `overlap_group` | Incidents that describe the same database or population, so they may hold the same data. It states a possibility, not a proven link. Claims about the same institution share a group unless the records show that the data are different. |

Rules:

- Gigabytes, prices and the victim's number of customers are not amounts.
- The three bases are never added together, and a confirmed exposure does not
  confirm the actor's amount: Cashea confirmed the first, not the second.
- For a total, each incident counts with its largest amount that is not a
  number of files. The claimed total is published in two ways: in full, and
  counting only the largest incident of each overlap group. The site also says
  what remains without the largest claim.
- Incidents at level D (disputed) never enter a total. A claim that the victim
  denies in an incident of another level stays in the claimed total, and the
  record says that it was denied.
- A total is a number of records, never of people, even when some of its claims
  count people or accounts. Only the amount of a single incident keeps its unit.
  The typical size is the median, not the mean.

`exfiltration_claimed` is true when someone says that data were taken, published
or offered. A listing on an extortion site, or a phishing page that asks for
data, does not say so by itself. `exfiltration_confirmed` is true when the
victim or an authority says that outsiders obtained **or saw** data. The public
site calls it "exposición confirmada por el afectado o una autoridad", not theft.
This is stricter than `data_disclosure = Yes` in VERIS, which only needs some
indication that an outsider accessed the data, whoever reports it.

The three bases and the overlap groups are the registry's own: no standard was
found for adding up data that are only claimed to be stolen.
