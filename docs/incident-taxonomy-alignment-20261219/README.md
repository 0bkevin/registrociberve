# Taxonomy alignment (2026-12-19)

This package aligns the registry's classification model with current external
standards. It also adds four dimensions to the 440 public incidents: affected
assets, MITRE ATT&CK techniques, campaigns and secondary effects. The coding
rules are in the codebook addendum,
[`../incident-classification-20261104/GUIDE.md`](../incident-classification-20261104/GUIDE.md)
§9–14. The schema is migration `drizzle/0015_taxonomy_alignment.sql`.

## Standards verified

Each standard was checked against its primary publication on 2026-12-19,
before any coding.

| Standard | Version / status checked | Use in the registry |
|---|---|---|
| NIST SP 800-61 | Rev. 3 final (April 2025); Rev. 2 withdrawn 2025-04-03. Rev. 3 drops the attack-vector list and the impact tables. | The legacy vector, a Rev. 2 list, is retired from the public site. |
| CISA NCISS | Still published. Levels Emergency…Baseline-Negligible; half of its inputs need victim-internal information. CISA announced a revision in November 2026. | No composite severity is published (GUIDE §14). |
| MITRE ATT&CK Enterprise | v20.1, 706 active techniques. Tactics include Stealth (TA0005) and Defense Impairment (TA0112), which replace Defense Evasion. | Techniques (`incident_attack_techniques`). |
| ENISA RSIT | v1.3, MISP machinetag `1003` | Unchanged primary pair, plus secondary pairs. |
| STIX 2.1 | OASIS Standard; `threat-actor-type-ov`, `attack-motivation-ov` (no `threat-actor-motivation-ov` exists), `industry-sector-ov` | Export crosswalks. |
| VERIS | 1.4.0 (2025-11-26), `asset.assets.variety` | Asset crosswalk. |
| NIS2 | Directive (EU) 2022/2555: 11 Annex I and 7 Annex II sectors | Sector crosswalk. |
| Admiralty code | A–F source reliability, 1–6 information credibility (MISP `admiralty-scale`) | Credibility digit for the A–D evidence level. A–D are **not** Admiralty letters. |
| ICD 203 | 7 estimative-likelihood terms | Not used for likelihood; attribution confidence is qualitative. |
| EuRepoC | Codebook 1.2 | Reference for attribution bases and the separation of incident type from intensity. |
| Krippendorff's α | ≥ .800 reliable; ≥ .667 tentative | Inter-coder reliability. |

ISIC was considered for sectors but not adopted: its Rev. 5 section letters
could not be confirmed from a primary source. Sectors map to STIX and NIS2
only.

## Method

1. **Dossiers.** Run `export-dossiers.ts RUNTIME.tar.gz OUT_DIR` against the
   production runtime `runtime-vecert-20261219-r2` (SHA-256 `df27ff42…`). It writes
   one dossier per public incident: the registry description, type, RSIT pair,
   legacy vector, impact, actors and stored sources with their claims. It also
   splits the 440 incidents into 8 batches of 55. The output is
   reproducible byte for byte and is not committed.
2. **Coding.** Each batch was coded by an AI coder (Claude) following
   `coding/INSTRUCTIONS.md`. The coders worked only from the dossier text,
   without web access or outside knowledge. Every ATT&CK technique and campaign
   link requires a same-incident `source_id` and a verbatim quote from that
   stored source record; affected assets (except `unknown`) and secondary RSIT
   effects require a verbatim quote from a stored source (`where: "source"`,
   172/403 known assets and 42/45 added secondary RSIT rows) or from the
   registry-written `description`/`impact` fields (`source_id = NULL`,
   explicitly recorded in `incident_assets.evidence_location` and
   `incident_classifications.rationale`).
3. **Validation.** `coding/validate.ts` checks that:
   - each quote is an exact case-sensitive, whitespace-preserving contiguous
     substring of the cited field;
   - the source belongs to the incident;
   - the ATT&CK ID exists in v20.1 (`coding/attack-20.1-techniques.json`,
     extracted from the official bundle) and the tactic belongs to that
     technique;
   - the RSIT pair is an official one;
   - there is exactly one primary asset.

   All 8 outputs in `coding/output/` pass it.
4. **Adjudication.** A reviewer read every campaign link and every technique
   whose quote was weak or interpretive. `adjudication.json` records each
   ruling with its reason:
   - campaign variants were merged into 10 canonical campaigns, each with a
     Spanish and an English description;
   - "Operación David" was dropped, because it was a military raid, not a
     cyber operation;
   - 4 techniques were dropped (including `T1078` on El Diario, where the source
     documents unauthorized profile access without establishing credential-based
     initial access);
   - 8 secondary `availability/outage` assignments describing claimed or
     acknowledged malicious takedowns were remapped to `availability/dos` under
     `GUIDE.md` §2;
   - 1 technique's confidence was lowered.
5. **Build.** `build-apply-sql.ts` generates `apply-taxonomy.sql`. The script
   runs as a single transaction and asserts the expected counts and that every
   cited source belongs to its incident. Technique and secondary-effect
   confidence is derived from the cited source's `evidence_origin`. Asset
   evidence location (`source` / `description` / `impact`) and secondary RSIT
   evidence rationales (`[source|registry description|registry impact] <quote>`)
   are persisted in the database.
6. **Snapshot.** `prepare-snapshot.ts IN.tar.gz OUT.tar.gz` performs these
   steps:
   - checks the input hash;
   - applies migration 0015 and the SQL;
   - proves that no existing row changed, so only new rows were inserted;
   - reloads the archive and compares the counts with
     `docs/incident-registry-counts.json`.

   Pass `WRITE_MANIFEST=1` to record a new manifest. The run is in
   `prepare-report.json`; the output was `runtime-taxonomy-20261219-r2`
   (SHA-256 `df36e514…`). The archive bytes differ on every run, so the count
   manifest, not the hash, is the reproducibility check.

```sh
bun docs/incident-taxonomy-alignment-20261219/export-dossiers.ts .tmp/runtime-vecert-20261219-r2.tar.gz .tmp/dossiers-r2
for b in 1 2 3 4 5 6 7 8; do bun docs/incident-taxonomy-alignment-20261219/coding/validate.ts .tmp/dossiers-r2/batch-$b.json docs/incident-taxonomy-alignment-20261219/coding/output/batch-$b.json; done
bun docs/incident-taxonomy-alignment-20261219/build-apply-sql.ts
bun docs/incident-taxonomy-alignment-20261219/prepare-snapshot.ts .tmp/runtime-vecert-20261219-r2.tar.gz .tmp/runtime-taxonomy-20261219-r2.tar.gz
```

## Results (440 public incidents)

| Dimension | Rows | Incidents covered |
|---|---|---|
| Assets | 486 (one primary each; 172 source-backed, 231 registry-text, 83 unknown) | 440 |
| ATT&CK techniques | 120 (32 distinct; 76 medium, 44 low confidence) | 94 |
| Campaigns | 10 campaigns, 62 links | 61 |
| Secondary RSIT effects | 47 (45 new + 2 pre-existing) | 43 |

- **Primary asset:**

  | Asset | Incidents |
  |---|---|
  | website | 158 |
  | database | 85 |
  | unknown | 83 |
  | internal_system | 38 |
  | documents | 34 |
  | social_account | 19 |
  | network_infrastructure | 9 |
  | people | 7 |
  | email | 5 |
  | cloud_hosting | 1 |
  | ot_ics | 1 |

- **Incidents per tactic:**

  | Tactic | Incidents |
  |---|---|
  | impact | 74 |
  | initial-access | 14 |
  | reconnaissance | 9 |
  | stealth | 6 |
  | collection | 2 |
  | credential-access | 2 |
  | persistence | 2 |
  | resource-development | 2 |
  | exfiltration | 1 |
  | lateral-movement | 1 |

- **Top techniques:**

  | Technique | Incidents |
  |---|---|
  | T1491.002 External Defacement | 25 |
  | T1498 Network Denial of Service | 20 |
  | T1531 Account Access Removal | 11 |
  | T1190 Exploit Public-Facing Application | 7 |
  | T1485 Data Destruction | 6 |
  | T1684.001 Impersonation | 6 |

  The full list is in `prepare-report.json`.

Most incidents (346 of 440) have no documented technique. That is expected:
open sources usually report the effect, not the method. Technique coverage
must be read with that denominator, and techniques must not be extrapolated to
uncoded incidents.

## Judgement calls and limitations

- **AI coders.** The coding was done by AI coders under a mechanical validator,
  and adjudicated by an AI reviewer; no trained human analyst has coded or
  reviewed them yet. Reliability is
  being measured separately (see `reliability/` when present); until a human
  second coder is compared, inter-coder reliability is not claimed.
- **`documents` vs `unknown`.** For leaks of files without a described system,
  coders chose between `documents` and `unknown` from the wording.
- **Interpretive techniques** were kept because the quotes support them:
  - T1550.001 and T1119 (Kontigo/Cashea);
  - T1531 and T1485 for hijacked or deleted social accounts;
  - T1598 and T1684.001 for WhatsApp impersonation.
- **Inter / n0n.** T1486 was dropped: the source shows encryption scripts (a
  capability), not encryption at Inter. The outage is kept as a secondary effect
  because a later SOCRadar profile reports it, although the registry
  description has not been updated to mention it.
- **INEA.** Linked to Operación Hecatombe only in the registry description,
  not in a source, so it was not linked.
- **Boilerplate secondary effects.** Seven secondary `system_compromise`
  effects in batch 4 rest on "estructura comprometida" wording in the sources.
  They are kept but are weak.
- **Legacy data.** The legacy vector (`incident_vectors`) and the NCISS-style
  severity rows (`incident_severity_assessments`) remain in the database for
  provenance. They are no longer shown publicly.
