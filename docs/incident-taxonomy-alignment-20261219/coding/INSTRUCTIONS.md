# Coding instructions — assets, ATT&CK techniques, campaigns, secondary effects

You are coding incidents of RegistroCiberVE, a public academic registry of cyber
incidents affecting Venezuela. Each incident already has a public type, an
ENISA RSIT pair and an A–D evidence level. Do **not** change those. You add four
new dimensions, using **only the stored dossier text** you are given (no web
access, no outside knowledge about the incident). The guiding rule of the
registry: never code more than the sources say. "Unknown" is a valid, expected
answer. Later rules in `../../incident-classification-20261104/GUIDE.md` §10–12
(`T1531`, "fuerza bruta", "ransomware", containment, fraud from hijacked
accounts) take precedence over this file.

Each dossier has: `id`, `title`, `description` (registry-written summary),
`incident_type`, `rsit`, `legacy_vector`, `impact` (`systems`, `data`,
`summary`…), `actors`, `sources[]` (each with `id`, `title`, `publisher`,
`origin`, `claims[]`, `relevance`).

## Evidence objects

Every coded value except `unknown` assets needs an `evidence` object:

```json
{ "where": "source", "source_id": "<id of a source of THIS incident>", "quote": "<verbatim substring>" }
```

- `where` is `source` (quote from that source's `title`, one of its `claims`,
  or its `relevance`), `description` (quote from the incident `description`),
  or `impact` (quote from `impact.summary` or one `impact.systems` entry).
- `quote` must be an exact, contiguous substring (5–200 characters) of that
  field. A validator checks this mechanically; paraphrases fail.
- ATT&CK techniques and campaigns require `where: "source"`.

## 1. Assets (`assets`, at least one, exactly one `primary: true`)

What asset did the sources say was affected or targeted? Allowed `asset_type`:

| value | use for |
|---|---|
| `website` | public website, web portal, web application, online platform's web front end |
| `database` | database, records system, data store, dataset explicitly described as a database/records |
| `internal_system` | internal/administrative/corporate systems, ERP, intranet, servers or network of the organisation without more detail |
| `email` | e-mail accounts or mail servers |
| `social_account` | social-media or messaging accounts (X/Twitter, Instagram, Facebook, Telegram, WhatsApp, YouTube channel) |
| `user_device` | end-user computers or mobile phones |
| `network_infrastructure` | telecom networks, ISP infrastructure, routing/BGP, DNS, mobile network platforms |
| `ot_ics` | industrial control / SCADA / operational technology |
| `cloud_hosting` | hosting provider, cloud storage/service, third-party SaaS used by the victim |
| `documents` | documents or files (PDFs, spreadsheets, paper or media) without a system described |
| `people` | people manipulated directly (social engineering, impersonation aimed at individuals) |
| `unknown` | the sources do not say which asset |

Rules: a data leak is `database` only when a source or the description says
database/records system/"base de datos"; documents offered for sale without a
system are `documents`; otherwise `unknown`. A defacement is `website`. A
DDoS/outage of a portal is `website`; of a mobile/telecom network is
`network_infrastructure`. An account takeover is `social_account` or `email`.
Add a second asset only when sources describe a second affected asset.
`unknown` may stand alone and needs no evidence.

## 2. ATT&CK techniques (`techniques`, may be empty)

MITRE ATT&CK Enterprise **v20.1**. Code a technique only when a source
**states the method or the effect in words that match the technique**. Never
infer the method from the type alone, from the actor's reputation or from what
is "typical". Use the most specific (sub-)technique the text supports, else the
parent. Give `attack_id`, `tactic` (the ATT&CK tactic shortname under which the
technique was used, which must be one of that technique's tactics), and
`evidence` (`where: "source"`).

Common mappings (only when the text says so):

- website defacement → `T1491.002` External Defacement / `impact`
- altered content inside the organisation → `T1491.001` / `impact`
- DDoS / flooding / "ataque de denegación de servicio" → `T1498` Network Denial of Service / `impact`
  (`T1498.001` Direct Network Flood only when flooding is described; `T1499` Endpoint DoS only when application/server exhaustion is described)
- ransomware encryption → `T1486` Data Encrypted for Impact / `impact`
- wiping / destroying data → `T1485` Data Destruction / `impact`
- manipulating stored or transmitted data → `T1565` (+ sub-technique if stated) / `impact`
- phishing e-mail/link/attachment used for access → `T1566` (`.001` attachment, `.002` link, `.003` via service) / `initial-access`
- exploited vulnerability in a public web app, SQL injection, CVE in an exposed service → `T1190` / `initial-access`
- valid/stolen/leaked credentials used to log in → `T1078` / `initial-access`
- brute force / password guessing / credential stuffing → `T1110` (+ `.001`/`.003`/`.004`) / `credential-access`
- infected USB / removable media spreading → `T1091` / `initial-access`
- third-party / supplier / provider compromise leading to the victim → `T1199` Trusted Relationship or `T1195` Supply Chain / `initial-access`
- web shell → `T1505.003` / `persistence`
- remote access services (VPN, RDP exposed) → `T1133` / `initial-access`
- account access removed / locked out (takeover locking owner out) → `T1531` / `impact`
- financial theft / fraudulent transfers → `T1657` / `impact`
- data exfiltrated to cloud/web service when stated → `T1567` / `exfiltration`

Any other valid v20.1 technique is allowed if the text clearly states it. A
claim made only by the actor is still codable (the build derives a low
confidence from the source origin) but say so in `note`.

## 3. Campaigns (`campaigns`, may be empty)

A campaign is a named, coordinated operation that groups several incidents:
a hashtag operation (`#OpVenezuela`, `#Op15O`), a named operation ("Operación
David"), or a campaign that a source names and attributes ("campaña de The
Binary Guardians contra portales gubernamentales"). Link the incident to a
campaign **only if** a source of this incident ties **this victim/incident** to
the campaign (the claim uses the hashtag, a source lists this target as part of
the operation, or the source describes this incident as part of the named
campaign). If the stored text says the campaign source does **not** mention
this victim ("no menciona", "general"), do **not** link; mention it in `note`.
Give `name` (canonical name as written, e.g. `#OpVenezuela`), and `evidence`
(`where: "source"`).

## 4. Secondary effects (`secondary_rsit`, usually empty)

The primary RSIT pair stays. Add a secondary official RSIT pair only when a
source reports a **second distinct effect** of the same incident (e.g., a
defacement that also published data; a ransomware attack that also caused an
outage). Use official pairs only, written `category/subcategory` as in the
dossiers, e.g. `information_content_security/data_leak`,
`availability/outage`, `availability/ddos`, `availability/dos`,
`information_content_security/unauthorised_information_modification`,
`intrusions/system_compromise`, `intrusions/unprivileged_account_compromise`,
`fraud/phishing`, `fraud/masquerade`, `malicious_code/infected_system`.
Do not repeat an existing pair. Evidence required.

## Output

Write a JSON array, one object per dossier, in the same order, to the output
path you are given:

```json
{ "id": "...",
  "assets": [{ "asset_type": "website", "primary": true, "evidence": {...} }],
  "techniques": [{ "attack_id": "T1491.002", "tactic": "impact", "evidence": {...}, "note": "optional" }],
  "campaigns": [{ "name": "#Op15O", "evidence": {...} }],
  "secondary_rsit": [{ "pair": "availability/outage", "evidence": {...} }],
  "note": "optional, one sentence, Spanish or English" }
```

Then run the validator and fix every error until it prints `OK`:

```sh
bun run docs/incident-taxonomy-alignment-20261219/coding/validate.ts <dossier batch path> <your output path>
```

Work through every dossier carefully; do not template answers. Return a short
summary: counts of assets by type, techniques by ID, campaigns by name, number of
secondary effects, and any incidents you found hard to code.
