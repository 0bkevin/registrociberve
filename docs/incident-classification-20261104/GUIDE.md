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
- **Disputed cause.** When the effect is real but the cyber cause is the contested part of the record (for example a blackout blamed on an attack), the level reflects the cyber claim: `disputed`, not `confirmed`.
