# Atomicity findings — applied local reconciliation, 2026-09-08

All **30 original holds** have an explicit non-counting disposition. The final identity check also caught an unrecoverable AMB claim, producing **31 existing-record decisions**. This closes the editorial handling of the findings, not the factual uncertainty of pending claims or a new forensic certification of every unflagged record.

## Final prepared data

**376 records: 314 included, 32 pending, 30 excluded/context.** There are 1,470 sources,745 chronology rows,1,311 translations,263 canonical victims and87 actors. Public scope is314 incidents/1,199 sources/596 events/231 linked victims/76 linked actors.

Six aggregate parents retain their full graphs outside counting and yield **16 individually reviewed children:11 included,5 pending**. Fifteen existing rows were assigned excluded/context and16 pending;29 had previously been included and2 already pending. No row was deleted. All1,411 old sources and all old relationships/translations remain; three BNC source rows have bounded wording/uncertainty corrections. Fifty-nine evidence copies contain child-specific claims and original access metadata, not new URLs or independent corroborators.

No production write, deployment, snapshot replacement, schema migration or paid research call occurred. Two canonical media identities were added (Noticiero Digital,CNVE24); unverified website/domain fields remain null.

## Existing-record decisions

The [explicit decisions](atomicity-decisions-20260908.json) contain each reason in Spanish and English. The [content manifest](atomicity-content-20260908.json) specifies every additional title, description, chronology and source correction.

| ID | Record | Applied status / reason |
|---|---|---|
| `Fa_h1SB76ewehMBM1payZ` | COFAVIC, 2016/2017 | `excluded / aggregate_record` |
| `ouYF7Tgq8eNV7ELw2xNY7` | Conviasa, August 2024 | `excluded / aggregate_record` |
| `zyDNUoQJEOExpIjuG2rSY` | Palpitar, December 2022 | `excluded / aggregate_record` |
| `5TNJ_DuGmxQY47w57QT0Q` | Freedom House media aggregate, 2019/2020 | `excluded / aggregate_record` |
| `rdn-whatsapp-phishing-2023-07-21` | Four media WhatsApp alerts, 2023 | `excluded / aggregate_record` |
| `tCJ7XuydwX_ysN_I_Eg8c` | N33 campaign, 2011/2012 | `excluded / aggregate_record` |
| `tAywzFCALYrs94_kFuqHZ` | #OpVenezuela, 2014 | `excluded / aggregate_record` |
| `_Sv247H41DZLCE3n6F8l6` | Packrat regional campaign | `excluded / aggregate_record` |
| `vnNnWMyZEUs-2cdl6WPkO` | Bandidos/Bandook campaign | `excluded / aggregate_record` |
| `A01ZZ1ybmAzWdvwCA1GjZ` | GlorySec 50-site claim | `excluded / aggregate_record` |
| `LAnRXIoRdrXP4aAWAreyh` | GlorySec 100-company USB claim | `excluded / aggregate_record` |
| `T9lpRuxr4raFg57LPuaoA` | Los Ciberandinos phishing operation | `excluded / aggregate_record` |
| `n33-luis-carlos-diaz-twitter-2011-09` | Luis Carlos Diaz repeated N33 intrusions | `excluded / aggregate_record` |
| `MrCwXMMNRaaUBHlX8KWno` | CONATEL portal reports | `pending_verification / event_identity_unresolved` |
| `z1UOTv9AWk0dA6BlG_-sY` | MPPRIJP claim and criminal-records outage | `pending_verification / insufficient_evidence` |
| `kntYvGJCHQ9uzqYrbLQaB` | Porlamar and Maiquetia screens | `excluded / aggregate_record` |
| `y3gqgb0mfajM5DddGQAF4` | Hecatombe SAIME/SAREN/border claim | `pending_verification / event_identity_unresolved` |
| `bM7j28catjesPY-EESLxi` | 31-institution payroll claim | `pending_verification / event_identity_unresolved` |
| `tu67M26YKuaan8PUYVc5t` | Education/Defense/Health payroll claim | `pending_verification / event_identity_unresolved` |
| `rPyrjUP4sQsDUrxICc576` | FANB400GB September2025 | `pending_verification / possible_duplicate` |
| `XkeMKxe-WacUJAUTbJGry` | FANB420GB January2026 | `pending_verification / possible_duplicate` |
| `bGTC2o7fJirGLxWk_LbO4` | Milicia October2025 | `pending_verification / possible_duplicate` |
| `QiWTnt3SIbbREle1aoa5r` | VTV August2024 | `pending_verification / event_identity_unresolved` |
| `4XKtXAr3gHUFGizbrZLXs` | MINHVI10/11August2024 | `pending_verification / insufficient_evidence` |
| `jij-WkePpLZNm6fcbuDmE` | CANTV postelection official claims | `pending_verification / event_identity_unresolved` |
| `7jYdB8McRD6ph_fz_jilY` | BCV aggregate August2024 | `pending_verification / event_identity_unresolved` |
| `el-pitazo-whatsapp-phishing-2023-05-26` | El Pitazo WhatsApp attempts2023 | `excluded / aggregate_record` |
| `lEYcKC9qiUkcrX7Fg-uky` | CFG15/16August2024 | `pending_verification / event_identity_unresolved` |
| `AdGPxFaW1lzp3ODk2XZFQ` | BNCJuly2025 outage/ransomware allegation | `pending_verification / possible_duplicate` |
| `ZIJpwH6ybmc9xcCj7aE3s` | BNCQilinApril2026 listing | `pending_verification / possible_duplicate` |
| `Fa9VLCaHV-Kxy55gRytle` | AMB unrecoverable2August claim; additional final-count finding | `pending_verification / insufficient_evidence` |

GlorySec aggregate overlap with TuTicket `2bhI3LRJ6nTy07BbhPWuI` and King Bike `YvNY4Ytg7xzP5-S27OeHl` no longer adds to their counts. FANB/Milicia and BNC remain unresolved relationships, not forced merges. AMB data-publication record `38mBgBtIPdLiMlBsVbFBR` remains separate in scope from the unavailable web-claim lead; no distinct underlying intrusion is asserted from dates alone.

## Dedicated child owners

Each child had one dedicated `gpt-5.6-luna`/`xhigh` owner and separate Root reconciliation. The runtime allowed Root plus3 workers. No service-tier selector was exposed, so a Fast override is not claimed. Owners carried forward historical individual source/browser audits, inspected their claim allocations, and made no DML. This was not a repeated live-web audit.

| Child | Parent | Status | Owner / packet | Sources |
|---|---|---|---|---:|
| `cofavic-web-attack-2016-12-20` | `Fa_h1SB76ewehMBM1payZ` | pending_verification | [/root/child_cofavic_dec](child-cofavic-dec-20260908.md) | 2 |
| `cofavic-web-attack-2017-03-20` | `Fa_h1SB76ewehMBM1payZ` | included | [/root/child_cofavic_mar](child-cofavic-mar-20260908.md) | 5 |
| `conviasa-portal-claim-2024-08-02` | `ouYF7Tgq8eNV7ELw2xNY7` | included | [/root/child_conviasa_aug2](child-conviasa-aug2-20260908.md) | 6 |
| `conviasa-portal-claim-2024-08-11` | `ouYF7Tgq8eNV7ELw2xNY7` | included | [/root/child_conviasa_aug11](child-conviasa-aug11-20260908.md) | 4 |
| `palpitar-instagram-claim-2022-12-15` | `zyDNUoQJEOExpIjuG2rSY` | pending_verification | [/root/child_palpitar_dec15](child-palpitar-dec15-20260908.md) | 3 |
| `palpitar-instagram-claim-2022-12-20` | `zyDNUoQJEOExpIjuG2rSY` | pending_verification | [/root/child_palpitar_dec20](child-palpitar-dec20-20260908.md) | 3 |
| `palpitar-instagram-claim-2022-12-25` | `zyDNUoQJEOExpIjuG2rSY` | pending_verification | [/root/child_palpitar_dec25](child-palpitar-dec25-20260908.md) | 3 |
| `noticiero-digital-ddos-2019-08-30` | `5TNJ_DuGmxQY47w57QT0Q` | included | [/root/child_noticiero_2019](child-noticiero-2019-20260908.md) | 2 |
| `cnve24-attack-report-2019-09-14` | `5TNJ_DuGmxQY47w57QT0Q` | included | [/root/child_cnve_2019](child-cnve-2019-20260908.md) | 4 |
| `el-pitazo-ddos-2019-09-30` | `5TNJ_DuGmxQY47w57QT0Q` | included | [/root/child_pitazo_2019](child-pitazo-2019-20260908.md) | 2 |
| `rdn-whatsapp-impersonation-2023-07-21` | `rdn-whatsapp-phishing-2023-07-21` | included | [/root/child_rdn_july](child-rdn-july-20260908.md) | 2 |
| `correo-caroni-whatsapp-impersonation-2023-08-14` | `rdn-whatsapp-phishing-2023-07-21` | included | [/root/child_correo_aug](child-correo-aug-20260908.md) | 3 |
| `radio-fe-alegria-whatsapp-impersonation-2023-08-14` | `rdn-whatsapp-phishing-2023-07-21` | included | [/root/child_radio_aug](child-radio-aug-20260908.md) | 3 |
| `qpev-whatsapp-impersonation-2023-08-16` | `rdn-whatsapp-phishing-2023-07-21` | included | [/root/child_qpev_aug](child-qpev-aug-20260908.md) | 3 |
| `porlamar-flight-screen-claim-2021-07-06` | `kntYvGJCHQ9uzqYrbLQaB` | included | [/root/child_porlamar_2021](child-porlamar-20260908.md) | 6 |
| `maiquetia-flight-screen-claim-2021-07-06` | `kntYvGJCHQ9uzqYrbLQaB` | pending_verification | [/root/child_maiquetia_2021](child-maiquetia-2021-20260908.md) | 8 |

[Root's approval manifest](atomicity-approved-children-20260908.json), not the unmodified owner proposals, controls implementation. Important reconciliations:

- COFAVIC December uses only the retrospective FLD claim and its dependent translation, pending. March is independently scoped. Four hours describes administrative-access recovery, not measured public downtime.
- Conviasa has2-August and explicitly new11-August reports. Root corrected the actor timestamp to10August VET/11August UTC. Recovery is an update, not a third incident; Metro effects, data access and flight effects are not inherited.
- Palpitar has three specifically dated successor-account allegations, all pending because access compromise is not sufficiently distinguished from removal/policy action. Included does not mean forensically proven. The15-December replacement-channel X warning is not an explicit hack report; Root uses29December IPYS as the first allocated explicit-report anchor.
- Noticiero Digital's reported August–September interval is distinct from the5October interview publication. CNVE24 uses broader reported availability, not a forensic DDoS finding. Claimed request/attack totals do not generate incidents. El Pitazo's September episode uses IPYS and dependent preservation, not the disputed July/2018 passage.
- Four WhatsApp children represent dated warnings about reported attempts against readers, not counts of calls, unique recipients or successful takeovers. The media brands are indirect victims, not proven compromised organizations. Radio's September article stays later context, not proof of an August common operation.
- Porlamar's first allocated specific report is8July, not Maiquetía's7July post. Accused-person names were omitted from the new narrative while original judicial provenance and the December release follow-up remain.
- Maiquetía retains IAIM's contradiction. Exact post metadata is8July UTC/7July VET; photos establish the photographed screens' condition, not continuous operation or retrospective disproof. The unavailable TeamHDP URL has no positive supported claims; secondary reporting remains attached to its own source.
- MPPRIJP and MINHVI have narrowed titles/descriptions; unrelated or mis-targeted follow-ups are explicitly `other` context.
- BNC text no longer presents the2025/2026 publications as proven separate compromises.
- No aggregate actor aliases, impact counts or severity were inherited automatically. New severity assessments remain unknown where the bounded material does not support a full assessment.

## Source and assignment provenance

[The operation/source ledger](atomicity-operations-20260908.json) records all59 allocations individually: new ID,parent/source IDs,URL,publisher,publication metadata,historical accessibility,quality/purpose,archive,full original browser/source traceability,scoped claims,limitations,owner and Root disposition.

The159 evidence rows attached to the31 existing findings retain their historical individual audits and provenance. All original `accessed_at` values are preserved; correction time is not a browser-access time. Translations, syndicated copies and dependent reports are not independent confirmations. No HTTP status is treated as X verification. Unavailable posts remain unavailable; no blanket fresh reachability claim is made.

The earlier [review](atomicity-review-20260908.md) and [hold manifest](atomicity-holds-20260908.json) remain immutable historical artifacts. This new result supersedes their not-applied state rather than rewriting it.

## Validation

Input DB: `incident_registry_scope_followup_20260908_test`.
Working clone: `incident_registry_atomicity_20260908_test`.
Clean restore: `incident_registry_atomicity_restore_20260908_test`.

[The compiler](prepare-atomicity.ts) consumes explicit approved decisions, not research heuristics. [Generated SQL](atomicity-corrections-20260908.sql) checks the exact local DB and16 input table hashes, locks tables, applies specified updates/inserts, and contains no deletions.

Passed:

1. Full rollback rehearsal;16 baseline hashes unchanged.
2. One applied transaction; repeat application rejected by the baseline guard.
3. [Read-only validation](check-atomicity.ts):31 exact dispositions; all30 original holds addressed;16 unique child owners;59 scoped source copies; one scoped victim and primary class/vector per child; current bilingual content/hashes; all original rows retained without unapproved changes.
4. No cross-incident evidence references; validated foreign keys; no held aggregate/possible-duplicate/unresolved-boundary rows in included views.
5. Zero exact included-title duplicates and zero same-canonical-victim/primary-date collisions after AMB reconciliation. These are candidate checks, not proof that undiscovered semantic duplicates cannot exist; the previous full-inventory review remains the basis for other relationships.
6. One final export/clean restore with matching canonical SHA-256 data hashes for all16 public tables and13 registry views. Drizzle migration history unchanged and restored identically.
7. Prior follow-up checkpoint still passes all29 published hashes; original/prior dump hashes unchanged.
8. Three new reason labels pass Spanish/English assertions; correction scripts compile with Bun; whitespace checks pass.

A validator initially read the historical hold object as an array; it was corrected to read `issues`, then full and final-only checks passed. No DML or data loss resulted from that check failure.

`bun run check` still fails on the pre-existing invalid/zero-byte `node_modules/tinyglobby/package.json` (`ERR_INVALID_PACKAGE_CONFIG`). No full-app validation pass is claimed.

## Portable checkpoint

| Dump | SHA-256 |
|---|---|
| Immutable `prod-full-dump.dump` | `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd` |
| Previous `prod-full-dump.followups-final-20260908.dump` | `4d7b4a275e19eece1e892276a355b753545c7bd37a1acf71a60bcdf0a3a46801` |
| Latest `prod-full-dump.atomicity-final-20260908.dump` | `826c359d6debb59e85dbe156cb572ddb37ffd0168f6974a3746e9df8c8609f7c` |

All are under `local-dumps/`. Latest archive:2026-09-08 13:20:04UTC,PostgreSQL18.6,custom format,151 TOC entries. Use [current counts](atomicity-counts-20260908.json) and [29 hashes](atomicity-canonical-hashes-20260908.json), not earlier fixture manifests.

For fresh local preparation, restore the full dump into a **new/empty** DB named `incident_registry_atomicity_20260908_test`; never overwrite a DB or replay historical deltas. Obtain `atomicity-db.ts`, `check-atomicity.ts`, operation/count/hash manifests and original holds. Run:

```sh
ATOMICITY_FINAL_ONLY=1 bun run docs/incident-discovery-2026/check-atomicity.ts
```

In this exact environment, the preserved-baseline/restore check is:

```sh
ATOMICITY_CHECK_RESTORE=1 bun run docs/incident-discovery-2026/check-atomicity.ts
```

Production currency, snapshot integration, full application validation and explicit release authorization remain separate gates. Do not run local-only SQL against production. Merging either PR does not import records or deploy them.
