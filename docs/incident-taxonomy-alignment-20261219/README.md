# Taxonomy alignment (2026-12-19, rebased on current production on 2026-12-22)

This package aligns the registry's classification model with current external
standards. It also adds four dimensions to the 535 public incidents: affected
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

1. **Base corrections.** Before coding, the type, RSIT pair, evidence level and
   source origins of the public incidents were checked against the GUIDE.
   `base-corrections/corrections.json` lists the 51 incidents that did not
   follow it, with the old value, the new value and the reason for each change:
   45 source rows, 12 evidence levels, 9 RSIT pairs, 4 types and the
   text of 2 incidents. `base-corrections/additions.json` adds one incident: the
   database leak claimed by «ctf», which was only context in the record of the
   attack on the INPSASEL portal. Where a claim
   was added to a stored source, `checkedAgainst` holds the URL, the date and
   the exact words read there. `base-corrections/apply.ts` refuses to run if a
   previous value differs from the listed one, and afterwards checks the
   evidence-level and type↔RSIT rules on every public incident.
2. **Dossiers.** `export-dossiers.ts` writes one dossier per public incident
   from the corrected runtime: the registry description, type, RSIT pair,
   legacy vector, impact, actors and stored sources with their claims. The
   output is not committed.
3. **Coding.** Each batch was coded by an AI coder (Claude) following
   `coding/INSTRUCTIONS.md`, from the dossier text only.
   - Batches 1–8 are the 440 incidents of `runtime-vecert-20261219-r2`. They are
     kept as they were coded.
   - Batch 9 is the 92 incidents added in production up to r4.
   - `coding/revisions-r4.json` replaces the coding of 17 incidents from batches
     1–8, with a reason for each: sources edited in production after the first
     coding, corrected base types, and omissions found when applying the rules
     settled in batch 9.

   - Batch 10 is the 6 incidents added on 2026-12-22 (Order403, Grupo Principal,
     La Ponderosa, Punta Larga, Dragasur and the INPSASEL database claim).
   - `coding/revisions-20261222.json` follows the source audit of that day: it
     cites the new source of the Movilnet incident and withdraws the coding of 3
     incidents that went back to pending.

   `coding/load.ts` merges them. Every ATT&CK technique and campaign link
   requires a same-incident `source_id` and a verbatim quote from that stored
   source record. Affected assets (except `unknown`) and secondary RSIT effects
   require a verbatim quote from a stored source or from the registry-written
   `description`/`impact` fields; the second case is recorded in
   `incident_assets.evidence_location` and
   `incident_classifications.rationale`.
4. **Validation.** `coding/validate.ts` checks that:
   - each quote is an exact case-sensitive, whitespace-preserving contiguous
     substring of the cited field;
   - the source belongs to the incident;
   - the ATT&CK ID exists in v20.1 (`coding/attack-20.1-techniques.json`,
     extracted from the official bundle) and the tactic belongs to that
     technique;
   - the RSIT pair is an official one;
   - there is exactly one primary asset.

   The merged coding of the 535 incidents passes it. Batches 1–8 on their own no
   longer do, because some of the source text they quote changed in production.
5. **Adjudication.** `adjudication.json` records each ruling with its reason:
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
6. **Build.** `build-apply-sql.ts` generates `apply-taxonomy.sql`. The script
   runs as a single transaction and asserts the expected counts, that every
   cited source belongs to its incident and that every public incident is
   coded. Technique and secondary-effect confidence is derived from the cited
   source's `evidence_origin`.
7. **Snapshot.** `prepare-snapshot.ts IN.tar.gz OUT.tar.gz` performs these
   steps:
   - checks the input hash (`runtime-source-audit-20261222`, SHA-256 `4ba8ea97…`);
   - applies the base corrections, migration 0015 and the SQL;
   - proves that the only existing rows that changed are the listed corrections
     and the only new ones are the listed additions and the coding;
   - rewrites the tables and drops the old write-ahead log, because Appwrite
     takes the file only as a single upload of under 9.5 MB;
   - reloads the archive and compares the counts with
     `docs/incident-registry-counts.json`.

   Pass `WRITE_MANIFEST=1` to record a new manifest. The run is in
   `prepare-report.json`. The archive bytes differ on every run, so the count
   manifest, not the hash, is the reproducibility check.

```sh
P=docs/incident-taxonomy-alignment-20261219
bun $P/base-corrections/apply.ts .tmp/runtime-source-audit-20261222.tar.gz .tmp/runtime-corrected.tar.gz
bun $P/export-dossiers.ts .tmp/runtime-corrected.tar.gz .tmp/dossiers --allow-unpinned-snapshot
bun $P/coding/load.ts .tmp/dossiers/all.json .tmp/dossiers/coded.json
bun $P/coding/validate.ts .tmp/dossiers/all.json .tmp/dossiers/coded.json
bun $P/build-apply-sql.ts
bun $P/prepare-snapshot.ts .tmp/runtime-source-audit-20261222.tar.gz .tmp/runtime-taxonomy.tar.gz
```

## Results (535 public incidents)

| Base classification | Before | After |
|---|---|---|
| Evidence level A / B / C / D | 131 / 59 / 339 / 5 | 127 / 71 / 332 / 5 |
| `service_disruption` | 127 | 128 |
| `defacement` | 62 | 60 |
| `intrusion` | 32 | 33 |

`data_leak` also gains the added incident (170 to 171). The other type totals
did not change.

| Dimension | Rows | Incidents covered |
|---|---|---|
| Assets | 586 (one primary each; 173 source-backed, 323 registry-text, 90 unknown) | 535 |
| ATT&CK techniques | 178 (32 distinct; 114 medium, 64 low confidence) | 150 |
| Campaigns | 10 campaigns, 64 links | 63 |
| Secondary RSIT effects | 54 (52 new + 2 pre-existing) | 51 |

- **Primary asset:**

  | Asset | Incidents |
  |---|---|
  | website | 200 |
  | unknown | 90 |
  | database | 86 |
  | social_account | 57 |
  | internal_system | 42 |
  | documents | 35 |
  | network_infrastructure | 9 |
  | email | 7 |
  | people | 7 |
  | cloud_hosting | 1 |
  | ot_ics | 1 |

- **Incidents per tactic:**

  | Tactic | Incidents |
  |---|---|
  | impact | 129 |
  | initial-access | 15 |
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
  | T1491.002 External Defacement | 43 |
  | T1531 Account Access Removal | 36 |
  | T1498 Network Denial of Service | 28 |
  | T1485 Data Destruction | 9 |
  | T1190 Exploit Public-Facing Application | 8 |
  | T1684.001 Impersonation | 6 |

  The full list is in `prepare-report.json`.

Most incidents (385 of 535) have no documented technique. That is expected:
open sources usually report the effect, not the method. Technique coverage
must be read with that denominator, and techniques must not be extrapolated to
uncoded incidents.

## Judgement calls and limitations

- **AI coders.** The coding was done by AI coders under a mechanical validator,
  and adjudicated by an AI reviewer; no trained human analyst has coded or
  reviewed them yet. Until a human
  second coder is compared (`reliability/`), inter-coder reliability is not
  claimed. The 88-incident sample was drawn from the first 440 incidents, so
  it does not represent the 98 added later.
- **Base corrections were not blind.** Unlike the coding, they used the original
  articles and posts where the stored text was not enough. The article of
  Alberto News (`relay` to `independent`) could not be opened; that change
  rests on the claim stored in the registry.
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
