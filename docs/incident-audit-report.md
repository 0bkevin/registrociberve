# Production incident registry audit report

## Scope and immutable baseline

- Source dump: `local-dumps/prod-full-dump.dump`
- Required and observed SHA-256: `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`
- Baseline database: `incident_audit_original` (PostgreSQL-enforced read-only default)
- Reviewed working database: `incident_audit_reviewed` (created as a separate clone of the restored baseline)
- Inventory: 360 incidents, 1,069 evidence sources, 260 victim entities, and 360 verification rows
- Audit date started: 2026-08-30 UTC

The root orchestrator runs as `gpt-5.6-sol` with xhigh reasoning on the Fast service tier. Every incident is assigned to one and only one `gpt-5.6-luna` owner with xhigh reasoning on the Fast service tier. Up to 50 subagents may run concurrently subject only to the runtime's enforced hard limit, with slots continuously replenished. This runtime currently exposes four total slots and therefore enforces three concurrent delegated workers while the root remains active. Additional Luna/xhigh/Fast workers may each investigate one difficult evidence source while the unique incident owner synthesizes the incident. Every attached source receives a separate documented result covering URL, accessibility, actual claim support, publisher/account identity, date, source quality, archive/corroboration, and verdict. Reviewers perform research and return recommendations only; the root orchestrator alone reconciles source and owner proposals, applies transactional SQL to the reviewed database, validates source-reference integrity, exports and clean-restores the checkpoint dump, and commits and pushes durable artifacts.

## Currency verification against `origin/main`

Currency was re-established on 2026-08-30 UTC on `t3code-agents` before any new incident assignment:

- Both required refs were fetched. `origin/main` is `c01020ef04cbe8613926ace441cd4cd4ca78df0f`; `origin/t3code/review-incident-registries` and the checked-out checkpoint were `a3f627cadddf42f9eecebae741dd8a4c7a457a4e`.
- The merge base is exactly `c01020ef04cbe8613926ace441cd4cd4ca78df0f`, the current `origin/main` tip. Therefore main has no commits after the audit branch diverged.
- `origin/main:local-dumps/prod-full-dump.dump`, the audit branch's immutable original, and the checked-out original are byte-identical at SHA-256 `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`.
- The reviewed checkpoint matches its required SHA-256 `4064676bab251f70a60642d9e62d1151c85d8af32a53cc7a4218db544f0148a9`.
- The source archive is PostgreSQL custom format 1.16-0 with gzip compression, created 2026-08-10 19:57:21 UTC from database `registrociberve` by PostgreSQL 18.4. The reviewed archive is the same format and compression, created 2026-08-30 22:00:02 UTC from `incident_audit_reviewed` by PostgreSQL 18.6.
- Clean PostgreSQL 18.6 restores of the original and reviewed checkpoint each contain 360 incidents, 1,069 evidence sources, 260 victims, and 360 verification rows. All 16 public tables have matching row counts and canonical, order-independent row-content hashes.
- Both restores have schema fingerprint `f5601139d399296282675bd176445f51` across 587 normalized column, constraint, index, enum, and extension definitions. The `drizzle.__drizzle_migrations` table has 11 applied rows.
- Incident timestamps match in both restores: latest `created_at` 2026-07-06 20:10:10.691456 UTC and latest `updated_at` 2026-07-08 19:19:31.216318 UTC. Evidence timestamps also match: latest publication date 2026-07-04, latest access 2026-07-06 23:34:37.130619 UTC, and latest `updated_at` 2026-07-08 19:29:29.337004 UTC. The primary incident timeline spans 2011-07-29 through 2026-07-03, with two undated records.
- There are no diffs between main and the audit branch in `drizzle/`, `docker/postgres/init/`, `drizzle.config.ts`, `src/lib/server/db/`, `package.json`, or `bun.lock`; the audit branch adds only the three audit documents and reviewed checkpoint dump.
- The dangling classification/vector/attacker evidence-reference query returns zero.

Conclusion: `origin/main` has no newer authoritative production dump, migration, schema, or database-data change to incorporate. The audit resumes directly from the reviewed in-progress dump; rebuilding the 360-row ledger would discard audit-trail context without changing its inventory.

## Integrity control

After every applied transaction, the dangling-source query from `docs/incident-audit-handoff.md` must return zero. The original dump hash is checked before each checkpoint commit. Changed records and changed child rows have their cached translations invalidated.

## Checkpoint history

| Batch | Incidents | Reviewed | Corrections applied | Dangling source refs | Original SHA-256 | Reviewed dump | Commit |
|---:|---|---:|---|---:|---|---|---|
| Handoff checkpoint | `FxsgaGcmW9GkdNHNtYNLa`; `n33-berenice-gomez-twitter-2011-09`; `n33-ibeyise-pacheco-twitter-2011-09` assigned but interrupted | 0 | None | 0 | Match | `local-dumps/prod-full-dump.reviewed-in-progress.dump` (`4064676bab251f70a60642d9e62d1151c85d8af32a53cc7a4218db544f0148a9`) | This checkpoint |
| Currency verification | All 360 remain pending; no incident assigned during verification | 0 | None | 0 | Match | Existing checkpoint hash matches; clean-restored | Pre-batch currency checkpoint |
| 1 | `FxsgaGcmW9GkdNHNtYNLa`; `n33-berenice-gomez-twitter-2011-09`; `n33-ibeyise-pacheco-twitter-2011-09` | 3 | 3 retain-with-corrections transactions composed as one atomic batch; 4 evidence rows added; 91 stale translations invalidated | 0 | `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd` | `local-dumps/prod-full-dump.reviewed-in-progress.dump` (`7655087d1f73d6bf098b734163dbe9884c9550e028dc21b8276af54dec0bfa07`); clean-restored | Batch 1 checkpoint |

## Batch 1 adjudication and source-level results

The unique Luna/xhigh/Fast owners were `inc_001_fxsga`, `inc_002_berenice`, and `inc_003_ibeyise`. Each owner reviewed exactly one incident. The Sol/xhigh/Fast root then inspected the source content and relational rows, rejected unsupported strengthening, and applied the accepted corrections with [`batch-001.sql`](incident-audit-sql/batch-001.sql). All evidence rows that were attached before review, plus every new row attached during adjudication, have a distinct result below.

### `FxsgaGcmW9GkdNHNtYNLa`

Verdict: **retain with corrections**. The public SwichSmoke claim and Pastebin disclosure are verifiable, but neither DataBreaches nor another technical or official source authenticates the material as CANTV/Movilnet data or verifies the claimed access. The record therefore remains claim-based. Movilnet is an indirect victim because the actor alleged that Movilnet messages were present but did not establish a separate compromise of Movilnet systems.

| Evidence ID and URL | Accessibility | Actual content and claim support | Publisher/account and date | Quality | Archive/corroboration | Verdict |
|---|---|---|---|---|---|---|
| `6yqphLgYJuPjfi4_CEMDU` — [Pastebin 2dJa9WPL](https://pastebin.com/2dJa9WPL) | Live page and raw paste inspected | `smoke_ve` claims CANTV access since 25 July, publishes a visible sample it attributes to CANTV users, mentions proxy material and Movilnet messages, and links an announced 5.6 MB archive. It does not prove provenance, scope, or technical access. | Pastebin account `smoke_ve`, linked on-page to SwichSmoke; displayed 28 July 2011 21:04 CDT, 29 July UTC | Primary threat-actor claim; high confidence that the claim/sample were published, not that the asserted breach occurred | No stored archive; live page. Linked MediaFire package returned 403 and was unusable. DataBreaches repeats the release. | Retain as primary claim evidence with claim-aware supported fields and raw date. |
| `FgtE-Bgs3YRr9dnoxfiU-` — [Pastebin CHF4hg28](https://pastebin.com/CHF4hg28) | Live page and raw paste inspected | Broader Operación Venezuela claim; CANTV and Movilnet appear as companies served by Servisystem, not as independently established targets in this incident. | Same `smoke_ve` account; created 7 August 2011 20:44 CDT, text marked `EDIT 9/AGO/2011` | Primary actor context from the same account; not independent corroboration | Live; embedded Megaupload/MediaFire packages unavailable | Retain only as campaign context; publication and edit dates separated and the prior target claim removed. |
| `IeIlLCtjQxexPpCXTYb2K` — [DataBreaches CANTV report](https://databreaches.net/2011/07/29/cantv-venezuelas-largest-company-hacked-by-swichsmoke/) | Direct page blocked by Cloudflare; official WordPress REST representation and archived article inspected | Reports the actor's CANTV claim, announced 5.6 MB archive, and claimed CANTV/Movilnet contents. It reproduces the release and does not technically validate it. | DataBreaches.net, Lee J; 29 July 2011 | Contemporaneous secondary report, medium confidence for public reporting | [Wayback capture](https://web.archive.org/web/20230605095551id_/https://www.databreaches.net/cantv-venezuelas-largest-company-hacked-by-swichsmoke/) and publisher REST content corroborate page/date | Retain as corroboration of the public claim, not confirmation of authenticity. |
| `coMLtBnASR-ikLCha2UTX` — [DataBreaches campaign update](https://databreaches.net/2011/08/19/3-sites-hacked-and-data-leaked-in-operation-venezuela-by-swichsmoke/) | Direct page blocked; official WordPress REST content and archived copy inspected | Covers later Operación Venezuela claims and TSJ-related material; it does not mention CANTV or Movilnet. | DataBreaches.net, Lee J; 19 August 2011 | Secondary campaign context from the same publisher | [Wayback capture](https://web.archive.org/web/20250805073143id_/https://databreaches.net/2011/08/19/3-sites-hacked-and-data-leaked-in-operation-venezuela-by-swichsmoke/) plus publisher REST content | Retain as context only; not target-specific corroboration. |
| `3byjpQppfgD0GAU7qblkY` — [Anonymous Hispano post](https://alittledelightful.com/2011/07/antisec-hackeos-paginas-venezolanas.html) | Live canonical content inspected after the stored-domain redirect | Uses rumor-qualified language and includes CANTV.NET among claimed or pending SwichSmoke targets. It does not verify a compromise. | Anonymous Hispano Blog; actual metadata 19 July 2011, not stored 1 July | Low-quality contemporaneous secondary context | No stored archive; live page. It predates the specific Pastebin claim. | Retain as low-confidence context; date/title and uncertainty corrected. |

No stored evidence URL is an X/Twitter post. The legacy profile link embedded in Pastebin was not used as evidence. A whole-inventory comparison found no duplicate; later CANTV and Movilnet records describe different events. Accepted changes include a claim-aware title and description, source dates and purposes, chronology, medium classification/attribution confidence, unknown vector, unconfirmed exfiltration/impact, medium severity, Movilnet's indirect-victim role, and complete verification limitations. No deletion is proposed.

### `n33-berenice-gomez-twitter-2011-09`

Verdict: **retain with corrections**. Espacio Público's annual registry dates the affected Twitter and two email accounts to 3 September 2011; its 5 September article records the CICPC complaint. CPJ independently places Gómez in the N33 campaign and documents subsequent threats and the need for a new account. N33 remains a claimed actor, not a forensically established operator.

| Evidence ID and URL | Accessibility | Actual content and claim support | Publisher/account and date | Quality | Archive/corroboration | Verdict |
|---|---|---|---|---|---|---|
| `audit-src-n33-berenice-gomez-twitter-2011-09-1` — [CPJ report](https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/) | Live and fully readable | Names Berenice Gómez in the N33 campaign, reports threatening calls from people identifying as N33, and says she later opened a new account. It does not prove an exact vector, private-message access, or forensic/state attribution. | Committee to Protect Journalists, John Otis; actual date 29 August 2012, not stored 1 August | High-quality secondary/investigative reporting | Live official page; CPJ's broader annual coverage is consistent | Retain as corroborating evidence; original English title/date and uncertainty corrected. |
| `audit-src-n33-berenice-gomez-twitter-2011-09-2` — [Espacio Público contemporaneous article](https://espaciopublico.ong/irregularidades-provocan-zozobra-entre-usuarios-venezolanos-de-la-red-social-twitter/) | Live and fully readable | Names Gómez among affected people, records the public N33 claim, and says Gómez and Leonardo Padrón reported loss of their accounts to CICPC. No victim-specific method or private-data proof. | Espacio Público; 5 September 2011 | Strong contemporaneous Venezuelan civil-society reporting | CPJ, the annual registry, Knight Center, and other campaign reporting corroborate the occurrence | Added as high-confidence corroborating/attribution evidence. |
| `audit-src-n33-berenice-gomez-twitter-2011-09-3` — [Espacio Público 2011 annual registry](https://espaciopublico.ong/situacion-de-la-libertad-de-expresion-en-venezuela-2011/) | Live report and embedded incident table inspected in the collaborative browser | Table records `3 de septiembre`, Berenice Gómez, journalist, and `Correo electrónico (2) y twitter`. It establishes date/accounts but not method, private-data access, or forensic attribution. | Espacio Público; page published 7 May 2012, underlying incident dated 3 September 2011 | High-quality Venezuelan monitoring/public record based on documented cases | Consistent with the contemporaneous article and CPJ | Added as the primary date/system source and strongest verification source. |

There was no stored X URL. The current `@berenicegomez52` profile was visibly inspected through the collaborative browser and displayed as suspended; that current status does not prove the 2011 event and was not used for a factual field. The exact victim-specific vector was changed from high-confidence email phishing to unknown; potential private-message exposure was removed; confidentiality remains unknown. The victim name, title, date, impact, severity, attribution, verification, and source metadata were corrected. The aggregate N33 record is a same-campaign relation, not a duplicate. No deletion is proposed.

### `n33-ibeyise-pacheco-twitter-2011-09`

Verdict: **retain with corrections**. Espacio Público's registry identifies the Twitter/email intervention on 31 August 2011, and multiple independent reports corroborate the victim and N33's public campaign claim. The individual vector, any private-data access, and state attribution remain unverified.

| Evidence ID and URL | Accessibility | Actual content and claim support | Publisher/account and date | Quality | Archive/corroboration | Verdict |
|---|---|---|---|---|---|---|
| `audit-src-n33-ibeyise-pacheco-twitter-2011-09-1` — [CPJ report](https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/) | Live and fully readable | Names Ibéyise Pacheco among N33 campaign victims and documents the 2 September communiqué/public claim. It does not establish her exact takeover date, phishing, private-message access, or forensic/state attribution. | Committee to Protect Journalists, John Otis; actual date 29 August 2012 | High-quality secondary/investigative reporting | Live official page and official CPJ PDF; corroborated by Venezuelan and international sources | Retain as corroboration; title/date/purpose/limitations corrected. |
| `audit-src-n33-ibeyise-pacheco-twitter-2011-09-2` — [Espacio Público contemporaneous article](https://espaciopublico.ong/irregularidades-provocan-zozobra-entre-usuarios-venezolanos-de-la-red-social-twitter/) | Live and fully readable | Names Pacheco among affected accounts and records N33's public campaign claim. No victim-specific technical method, data exposure, or forensic attribution. | Espacio Público; 5 September 2011 | Strong contemporaneous Venezuelan civil-society reporting | Consistent with CPJ, Espacio Público's annual table, OAS/IACHR, AP, Knight Center, EFE, and Diário de Notícias | Added as high-confidence contemporaneous corroboration. |
| `audit-src-n33-ibeyise-pacheco-twitter-2011-09-3` — [Espacio Público 2011 annual registry](https://espaciopublico.ong/situacion-de-la-libertad-de-expresion-en-venezuela-2011/) | Live report and embedded table inspected in the collaborative browser | Table records `31 de agosto`, Ibéyise Pacheco, journalist, and `Twitter y correo electrónico`. It establishes victim/date/accounts but not the vector, private-data access, or attribution. | Espacio Público; page 7 May 2012, underlying incident 31 August 2011 | High-quality Venezuelan monitoring/public record | Consistent with CPJ and other contemporaneous/institutional reporting | Added as primary date/system evidence and strongest verification source. |

Additional individually researched corroboration included the accessible Knight Center article and its Portuguese edition, the accessible CPJ-derived Americas Quarterly item, the browser-accessible OAS/IACHR annual-report PDF, the accessible CBS/AP report, an accessible AP reprint, accessible EFE and Diário de Notícias reports, and accessible Global Voices campaign context. The underlying La Patilla and Últimas Noticias pages cited by Knight Center could not be directly inspected and were treated only as attributed/inaccessible sources. No stored X post exists. The current `@ibepacheco` and backup `@ibeyisepacheco` profiles were visibly inspected, but historical posts were login-gated and the profiles served only as identity/context, not event evidence.

The title/victim accent, 31 August date, source metadata, vector, impact, severity, claimed-actor language, and verification fields were corrected. The aggregate N33 record is a same-campaign relation, not a duplicate; a separate 2015 Pacheco incident found during research is a different event. No deletion is proposed.

### Batch 1 transaction and restore checks

- One SQL transaction updated the three incidents, corrected the seven pre-existing source rows, added four independently inspected Espacio Público rows, and invalidated 91 translations for changed records/children.
- Post-transaction counts: 360 incidents, 1,073 evidence rows, 260 victims, 360 verification rows, and 12,193 cached translations.
- The dangling classification/vector/attacker source-reference query returned zero before commit and again after commit.
- The reviewed database was exported as PostgreSQL custom archive SHA-256 `7655087d1f73d6bf098b734163dbe9884c9550e028dc21b8276af54dec0bfa07` and clean-restored into `incident_audit_batch001_verify`.
- The clean restore returned the same counts and zero dangling references. Canonical row counts and order-independent content hashes matched exactly between all 16 public tables in `incident_audit_reviewed` and the clean restore.
- The immutable source dump remained SHA-256 `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`.

## Resumed environment state

The earlier thread was stopped on 2026-08-30 because it was running in the wrong environment (`vm-t3code-dev`). The audit is now resumed on the required `t3code-agents` machine from the durable checkpoint.

The first three historical Terra/high one-incident reviewers were interrupted before any completed report was returned. Their incident IDs remain pending in the ledger and will be reassigned to Luna/xhigh/Fast workers. Because no completed reviewer evidence was available, the prior root orchestrator applied no corrections, verification stamps, source-access timestamps, or deletion-candidate decisions. No incident was deleted.

The PostgreSQL container `registrociberve-incident-audit` on `t3code-agents` contains:

- `incident_audit_original`: restoration of the immutable production dump, with `default_transaction_read_only=on`;
- `incident_audit_reviewed`: separate clone made from that restoration; no audit DML was applied before the stop;
- PostgreSQL 18.6, which clean-restored both archives and is the current local audit runtime.

The portable authority for continuing elsewhere is the committed `local-dumps/prod-full-dump.reviewed-in-progress.dump`, together with this report, the applied batch SQL, and `docs/incident-audit-ledger.md`. The next environment must restore that reviewed dump, leave `local-dumps/prod-full-dump.dump` untouched, and continue from the earliest `Pending` ledger row. Rows 1–3 are complete at the Batch 1 checkpoint.

## Checkpoint archive and restore verification

- Reviewed archive: `local-dumps/prod-full-dump.reviewed-in-progress.dump`
- Reviewed archive SHA-256: `7655087d1f73d6bf098b734163dbe9884c9550e028dc21b8276af54dec0bfa07`
- Immutable original SHA-256 rechecked: `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`
- Format: PostgreSQL custom archive, dump format 1.16-0, gzip compression
- Producer and tested server: PostgreSQL 18.6
- Clean verification database: `incident_audit_batch001_verify`
- Clean-restore counts: 360 incidents, 1,073 evidence sources, 260 victims, 360 verification rows, 12,193 translations
- Dangling classification/vector/attacker evidence references after clean restore: 0
- Logical comparison: canonical, order-independent row-content hashes and row counts matched across all 16 public tables between `incident_audit_reviewed` and `incident_audit_batch001_verify`. The original intentionally differs after Batch 1 audit DML and remains immutable.

Restore on another machine with PostgreSQL 18:

```sh
docker run --name registrociberve-incident-audit-next \
  -e POSTGRES_PASSWORD=choose_a_local_password \
  -d postgres:18-alpine
docker cp local-dumps/prod-full-dump.reviewed-in-progress.dump \
  registrociberve-incident-audit-next:/tmp/prod-full-dump.reviewed-in-progress.dump
docker exec registrociberve-incident-audit-next \
  createdb -U postgres incident_audit_reviewed
docker exec registrociberve-incident-audit-next \
  pg_restore -U postgres -d incident_audit_reviewed \
  --no-owner --no-privileges --exit-on-error \
  /tmp/prod-full-dump.reviewed-in-progress.dump
```

After restoration, run the dangling-source SQL in `docs/incident-audit-handoff.md` and require zero before continuing.

## Deletion candidates requiring explicit user approval

No reviewed candidates have been accepted into this report yet. Entries in the handoff remain unconfirmed leads until their own individual reviews are completed.

No incident is deleted during the audit unless the user explicitly approves that exact deletion.
