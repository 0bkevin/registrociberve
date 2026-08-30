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
| 2 | `n33-leonardo-padron-twitter-2011-09`; `n33-luis-carlos-diaz-twitter-2011-09`; `n33-nelson-bocaranda-twitter-2011-09` | 3 | 3 retain-with-corrections adjudications in one transaction; 3 evidence rows added; 62 stale translations invalidated | 0 | `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd` | `local-dumps/prod-full-dump.reviewed-in-progress.dump` (`a3564195070c8e8ae5a5e0b4fe8e1999e150c9892aeb8b80aa1ce19967bdf186`); clean-restored | Batch 2 checkpoint |
| 3 | `n33-rocio-san-miguel-twitter-2011-09`; `tCJ7XuydwX_ysN_I_Eg8c` | 2 | 2 retain-with-corrections adjudications in one transaction; 3 evidence rows added; 81 stale translations invalidated | 0 | `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd` | `local-dumps/prod-full-dump.reviewed-in-progress.dump` (`d00604b510ecdbcae62464fd587287995e9819e18d1b314ecfa1a8e21f53bd0b`); clean-restored | Batch 3 checkpoint |
| 4 | `anonvz-atmb-op15o-defacement-2013-10-16` | 1 | Retain-with-corrections adjudication; 2 mirror rows added; 28 stale translations invalidated | 0 | `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd` | `local-dumps/prod-full-dump.reviewed-in-progress.dump` (`101244b23d941980d95c2a79830148e6cb1f35e2218c1ca247d4fb9a4d3a4f2e`); clean-restored | `366870e42035ef974752079c4a5d2dbcafcf02b1` |
| 5 | `anonvz-policia-vargas-op15o-defacement-2013-10-16`; `lulzsecperu-psuv-twitter-takeover-2014-02-14` | 2 | 2 retain-with-corrections adjudications; 4 evidence rows and 1 chronology row added; 51 stale translations invalidated | 0 | `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd` | `local-dumps/prod-full-dump.reviewed-in-progress.dump` (`62bfc8eff2b7600718b04f7f2c48d78db106dee35ead504e73dac955db4e5872`); clean-restored | `129785f0e28fe589096a90c51893fa8200492a6b` |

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

## Batch 2 adjudication and source-level results

The unique Luna/xhigh/Fast owners were `inc_004_leonardo`, `inc_005_luis_carlos`, and `inc_006_nelson`, each assigned exactly one incident. Root adjudication is captured in [`batch-002.sql`](incident-audit-sql/batch-002.sql). The root accepted cautious retention for all three but did not accept campaign-level phishing as a victim-specific vector. Every attached source, including the three added during adjudication, has its own result below.

### `n33-leonardo-padron-twitter-2011-09`

Verdict: **retain with corrections**. AP's direct interview and IPYS's monitoring report establish the 1 September 2011 account takeover, stolen password, unauthorized posts, lockout, email-account recovery, and CICPC complaint. N33's public claim is supported, but no forensic or state attribution is available. Campaign-level phishing remained too weak for a victim-specific vector and was changed to unknown.

| Evidence ID and URL | Accessibility | Actual content and support | Publisher/account and date | Quality | Archive/corroboration | Verdict |
|---|---|---|---|---|---|---|
| `audit-src-n33-leonardo-padron-twitter-2011-09-1` — [CPJ report](https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/) | Live official article inspected | Names Padrón as a victim, says N33 took credit, and documents the wider campaign/threats. Does not give his exact date, vector, private-data access, or forensic attribution. | Committee to Protect Journalists, John Otis; actual date 29 August 2012 | High-quality secondary/investigative source | Official CPJ PDF and independent AP/IPYS reporting corroborate the victim/campaign | Retain as corroboration; date/title/purpose/claims/limitations corrected. |
| `audit-src-n33-leonardo-padron-twitter-2011-09-2` — [CBS/AP report](https://www.cbsnews.com/news/chavez-critics-find-themselves-under-hack-attack/) | Live article visibly inspected in T3 collaborative browser; body/date/identity verified | Direct Padrón interview: stolen password, lockout, unauthorized posts, three days to block the account, and recovery of email accounts. Twitter/Google call phishing likely for the campaign, not forensically proven for Padrón. | Associated Press carried by CBS News; 27 September 2011 | High-quality primary/secondary hybrid with direct victim testimony | Consistent with IPYS, CPJ, Espacio Público, and OAS/IACHR; AP syndications are not independent from one another | Added as primary victim/impact source; strongest source. |
| `audit-src-n33-leonardo-padron-twitter-2011-09-3` — [IPYS annual report PDF](https://ipysvenezuela.org/wp-content/uploads/2013/05/Ipys_Informe_2010_2011.pdf) | PDF downloaded; pages 247–248/case 178 extracted and inspected | Records the hack on 1 September, an intimidating call, and Padrón/Gómez's CICPC complaint on 4 September. Does not provide technical logs or vector proof. | IPYS Venezuela; report 2010–2011, PDF created April 2013; incident case dated 4 September 2011 | Authoritative Venezuelan press-freedom monitoring with victim input | Espacio Público's 5 September article and annual table corroborate the chronology | Added as high-confidence timeline source. |

No X/Twitter URL is stored and no historical post was recovered; no HTTP status was used as X proof. Accepted corrections include `Leonardo Padrón`, 1 September chronology, claim-aware attribution, supported credential/integrity/availability effects, medium severity with non-critical denial and extended recovery, and explicit uncertainty over private-data access. The aggregate N33 record is a campaign relation, not a duplicate. No deletion is proposed.

### `n33-luis-carlos-diaz-twitter-2011-09`

Verdict: **retain with corrections**. The only stored source contains Díaz's direct retrospective statement that N33 hacked his Twitter account several times during the prior year. That supports a repeated reported intrusion but not the previous 2 September 2011 date, a specific actor communiqué, or documented impact details.

| Evidence ID and URL | Accessibility | Actual content and support | Publisher/account and date | Quality | Archive/corroboration | Verdict |
|---|---|---|---|---|---|---|
| `audit-src-n33-luis-carlos-diaz-twitter-2011-09-1` — [CPJ report](https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/) | Live English/Spanish pages and official PDF inspected | Díaz tells CPJ that N33 hacked his Twitter account several times over the past year. Generic discussion of possible profile/DM access is not Díaz-specific. The source does not give dates, artifacts, duration, vector, data access, or forensic attribution. | Committee to Protect Journalists, John Otis; actual date 29 August 2012 | High-quality investigative report containing direct victim testimony; retrospective | Spanish/PDF versions corroborate metadata but are the same source. Knight Center, Espacio Público, IPYS, OAS/IACHR and AP were checked as threat/campaign context; AQ is CPJ-derived. | Retain as primary testimony; date/title/claims/uncertainty corrected. |

No X post is attached or used. Root accepted an undated, victim-attributed title and changed the actor relation from `claimed_actor`/media report to `attributed_actor`/victim statement. Classification confidence is medium; vector, availability, integrity, private-data access, and recovery are unknown; the schema-required `service_disrupted=false` is expressly qualified. This is a distinct campaign-linked statement, not a duplicate. No deletion is proposed.

### `n33-nelson-bocaranda-twitter-2011-09`

Verdict: **retain with corrections at low incident confidence**. CPJ later calls Bocaranda another hacking victim; the strongest contemporaneous item located says only that N33 announced he would be attacked in coming days. The registry now exposes that tension instead of treating the 2 September campaign communiqué as a confirmed victim-specific takeover date.

| Evidence ID and URL | Accessibility | Actual content and support | Publisher/account and date | Quality | Archive/corroboration | Verdict |
|---|---|---|---|---|---|---|
| `audit-src-n33-nelson-bocaranda-twitter-2011-09-1` — [CPJ report](https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/) | Live and rendered successfully in the collaborative browser | Describes Bocaranda as another hacking victim in the N33 campaign. It gives no date, direct victim statement, artifact, unauthorized content, recovery, vector, private-data proof, or forensic attribution. | Committee to Protect Journalists, John Otis; actual date 29 August 2012 | Authoritative secondary reporting | CPJ Spanish/PDF and CPJ-derived AQ are not independent; contemporaneous IPYS supports targeting but not completion | Retain as the primary reported-victim source, with corrected metadata and limits. |
| `audit-src-n33-nelson-bocaranda-twitter-2011-09-2` — [IPYS annual report PDF](https://ipysvenezuela.org/wp-content/uploads/2013/05/Ipys_Informe_2010_2011.pdf) | PDF downloaded; pages 247–248/case 178 extracted and inspected | Records that on 4 September N33 announced it would attack Nelson Bocaranda and Alberto Federico Ravell in coming days. It proves targeting/intent, not a completed takeover, and does not rule out a later event. | IPYS Venezuela; report 2010–2011, PDF created April 2013; case dated 4 September 2011 | Strong contemporaneous Venezuelan monitoring; contradiction/context for completion timing | Espacio Público's 30-case table omits Bocaranda and AP does not name him; these are limitations, not proof of non-occurrence | Added as a contradiction source and claim source for suspected-actor context. |

No historical X URL is stored. The current `@nelsonbocaranda` profile was visibly checked only for identity; X historical search was login-gated and provided no event evidence. The exact date was removed, classification confidence reduced, vector and operational/data impacts made unknown, severity lowered, and N33 changed from claimed actor for a completed event to suspected actor supported by its future-target announcement. The 2016 Bocaranda incident is distinct; the N33 aggregate is a campaign relation. No deletion is proposed.

### Batch 2 transaction and restore checks

- One SQL transaction corrected six pre-existing attached source/incident sets, added three independently inspected AP/IPYS rows, and invalidated 62 stale translations.
- Post-transaction counts: 360 incidents, 1,076 evidence rows, 260 victims, 360 verification rows, and 12,131 cached translations.
- The dangling classification/vector/attacker source-reference query returned zero before commit and after commit.
- The reviewed database was exported as PostgreSQL custom archive SHA-256 `a3564195070c8e8ae5a5e0b4fe8e1999e150c9892aeb8b80aa1ce19967bdf186` and clean-restored into `incident_audit_batch002_verify`.
- The restore returned matching counts and zero dangling references. All 16 public tables matched exactly by canonical row count and order-independent content hash between the working database and clean restore.
- The immutable source dump remained SHA-256 `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`.

## Batch 3 adjudication and source-level results

The unique Luna/xhigh/Fast owners were `inc_007_rocio` and `inc_008_n33_campaign`. The root independently inspected every existing attached page and the proposed local corroborators before applying [`batch-003.sql`](incident-audit-sql/batch-003.sql). Both records were retained with corrections; no campaign allegation was promoted to forensic/state attribution.

### `n33-rocio-san-miguel-twitter-2011-09`

Verdict: **retain with corrections**. AP directly reports that Rocío San Miguel's Twitter account was taken and that personal photographs/documents, insults, and threats against her appeared in the N33 feed. Espacio Público's annual table dates her case to 6 September 2011. The exact vector, recovery, origin of the documents, operator identity, and state attribution remain unknown.

| Evidence ID and URL | Accessibility | Actual support/limits | Publisher/account and date | Quality | Archive/corroboration | Verdict |
|---|---|---|---|---|---|---|
| `audit-src-n33-rocio-san-miguel-twitter-2011-09-1` — [CBS/AP](https://www.cbsnews.com/news/chavez-critics-find-themselves-under-hack-attack/) | Live; article/byline/date/victim paragraphs visibly inspected in T3 | Supports target-specific account takeover, direct victim testimony, and personal photos/documents plus threats in the N33 feed. Phishing is only a campaign hypothesis; no recovery, document provenance, or forensic actor. | CBS News republication of Associated Press by Fabiola Sánchez; 27 September 2011 | High-quality contemporaneous wire report with direct testimony | No stored archive. Other AP republications are duplicates, not independent corroboration. | Retain as primary and strongest source; original English metadata and accurate limitations recorded. |
| `audit-src-n33-rocio-san-miguel-twitter-2011-09-2` — [Espacio Público annual registry](https://espaciopublico.ong/situacion-de-la-libertad-de-expresion-en-venezuela-2011/) | Live report/table visibly inspected | Table names Rocío San Miguel and dates the case to 6 September. Its affected-account cell is malformed/repeats the date, so it does not independently establish the Twitter surface. | Espacio Público; report published 7 May 2012; underlying case 6 September 2011 | High-quality Venezuelan monitoring for victim/date; limited row data | AP independently establishes the Twitter takeover; no stored archive | Added only as timeline evidence with the malformed field explicitly documented. |

There is no stored X status URL. `@Cain_Supremo` visibly displays as suspended now and historical search is login-gated; those present-day states were not used as proof. Root accepted a personal-data leak/publication but kept `exfiltration_confirmed=NULL` because AP does not establish where the documents came from. The vector is unknown and N33 remains a medium-confidence claimed actor. The aggregate record is a parent/campaign relation, not a duplicate. No deletion is proposed.

### `tCJ7XuydwX_ysN_I_Eg8c`

Verdict: **retain the campaign aggregate with corrections**. Multiple local and independent sources establish a multi-victim account-takeover campaign and N33's public claim. Published counts describe documented scope, not necessarily a deduplicated victim total. SEBIN/state involvement and the Juan Almeida Morgado identity remain allegations.

| Evidence ID and URL | Accessibility | Actual support/limits | Publisher/account and date | Quality | Archive/corroboration | Verdict |
|---|---|---|---|---|---|---|
| `ZTvPA4nxIakv-Eg7nagso` — [CPJ special report](https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/) | Live official page inspected | Supports 2 September communiqué, N33 denial of government links, named victims, roughly 30 Espacio Público cases in 2011/14 in 2012, and reports of alleged SEBIN links. No forensic/judicial attribution. | CPJ, John Otis; actual date 29 August 2012, not 1 August | High-quality investigative secondary source with interviews | Official CPJ variants; AP and Espacio Público independently corroborate core campaign | Retain as strongest scope/attribution-limits source; date and claims corrected. |
| `QVayenqWByB35V3fh7egp` — [Global Voices](https://globalvoices.org/2011/12/06/venezuela-government-opponents-twitter-accounts-hacked/) | Live page/body inspected | Describes the months-long wave, N33 statement/denial, affected groups, and pro-revolution posts. No technical validation. | Global Voices, Laura Vidal; 6 December 2011 | Medium-quality contemporaneous citizen-media synthesis | Historical links/screenshots; CPJ/AP/Espacio Público corroborate broader occurrence | Retain as medium corroboration with claim-aware wording. |
| `_IR265Gc8uf2wk6MoFz_K` — [Americas Quarterly](https://www.americasquarterly.org/blog/venezuelan-journalists-threatened-by-pro-government-hackers/) | Live page/body inspected | Repeats victims/counts/threats and unconfirmed CANTV/SEBIN allegations, and explicitly says it was drawn from the CPJ special report. | Americas Quarterly, John Otis; actual date 29 August 2012, not 1 January | Derivative secondary context; not independent | Same author/report as CPJ | Retain only as context; date, purpose, confidence, and dependence corrected. |
| `jI6xHvT-XWO4XUyabFu6g` — [CBS/AP](https://www.cbsnews.com/news/chavez-critics-find-themselves-under-hack-attack/) | Live and visibly inspected in T3 | Supports at least nine critics, Padrón/San Miguel testimony, N33's 2 September claim/denial, account/email impacts, and phishing/keylogging only as probable/expert-suggested methods. No state attribution. | Associated Press via CBS; actual date 27 September 2011, not 1 September | High-quality contemporaneous independent reporting | NBC is the same AP wire, not another independent source | Retain; date and method certainty corrected. |
| `mMpF3H-mvnEVM_MY5JyGX` — [NBC/AP](https://www.nbcnews.com/id/wbna44689342) | Live page, metadata, and body inspected | Substantially the same AP account, victims, impacts, and probable methods as CBS. | NBC News / Associated Press, Fabiola Sánchez; actual date 27 September 2011 | Medium corroboration, zero independence from CBS/AP | Duplicate wire copy improves availability only | Retain as duplicate-wire corroboration; date/title/dependence corrected. |
| `5Zr-Olt85G6N8gwn3LDnr` — [La Patilla 2023 attribution report](https://www.lapatilla.com/2023/04/06/sebin-habria-detenido-a-juan-almeida-alias-n33-presunto-hacker-del-chavismo-y-cercano-a-el-aissami/) | Worker initially met access restrictions; root loaded the canonical live page and inspected text/embedded claims | Reports extraofficial/social-media allegations that Juan Almeida Morgado was alias N33 and linked to El Aissami/chavismo/SEBIN. No official, court, or forensic confirmation. | La Patilla; 6 April 2023 | Low-quality attribution context based on secondary/social claims | No usable archive; later allegation only | Retain only as low-confidence alleged attribution; definitive identity/state claims removed. |
| `audit-src-n33-campaign-2011-2012-7` — [Espacio Público, 5 September](https://espaciopublico.ong/irregularidades-provocan-zozobra-entre-usuarios-venezolanos-de-la-red-social-twitter/) | Live and visibly inspected in T3 | Names six initial victims, reports their account loss, N33's claim and denial of official links, and the Padrón/Gómez CICPC complaint. No vector/operator proof. | Espacio Público; 5 September 2011 | Strong contemporaneous Venezuelan civil-society reporting | Consistent with AP, IPYS, annual registry, and CPJ | Added as primary early campaign source and claim source. |
| `audit-src-n33-campaign-2011-2012-8` — [Espacio Público annual registry](https://espaciopublico.ong/situacion-de-la-libertad-de-expresion-en-venezuela-2011/) | Live report, methodology, and 30-case table visibly inspected | Provides dates, victims, and heterogeneous Twitter/email/blog surfaces for 30 documented 2011 cases. Count may include overlapping cases/surfaces and is not a forensic deduplicated total. | Espacio Público; 7 May 2012 | Strong Venezuelan monitoring/public record | CPJ cites the count; IPYS/AP support parts of the campaign | Added as high-confidence scope/timeline evidence with count limitations. |

No attached URL is an X/Twitter post, so exact-post verification is not applicable. The campaign now starts on 31 August, uses the 2 September communiqué as its timeline anchor, and orders chronology correctly. Aggregate phishing is medium-confidence probable, while victim-specific vectors remain separate. Personal-data publication is confirmed in at least one case, but uniform campaign-wide exfiltration is not. The aggregate remains the parent context for six individually reviewed records and other documented victims; the 2016 Bocaranda case is separate. No deletion is proposed.

### Batch 3 transaction and restore checks

- One transaction corrected seven pre-existing evidence rows and both incident graphs, added three individually inspected Espacio Público rows, and invalidated 81 stale translations.
- Post-transaction counts: 360 incidents, 1,079 evidence rows, 260 victims, 360 verification rows, and 12,050 translations.
- Dangling classification/vector/attacker evidence references: zero before commit and after commit.
- The reviewed database was exported as PostgreSQL custom archive SHA-256 `d00604b510ecdbcae62464fd587287995e9819e18d1b314ecfa1a8e21f53bd0b` and clean-restored into `incident_audit_batch003_verify`.
- The clean restore returned matching counts, zero dangling references, and exact canonical row-count/order-independent content-hash matches across all 16 public tables.
- The immutable source dump remained SHA-256 `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`.

## Batch 4 adjudication and source-level results

The unique Luna/xhigh/Fast owner was `inc_009_atmb`, assigned only `anonvz-atmb-op15o-defacement-2013-10-16`. The Sol/xhigh/Fast root independently inspected the corrected forum publication, direct mirror content and archived metadata before applying [`batch-004.sql`](incident-audit-sql/batch-004.sql). The incident is retained with its scope limited to the observed public website.

### `anonvz-atmb-op15o-defacement-2013-10-16`

Verdict: **retain with corrections**. A Zone-H record and visible reconstruction directly document altered content on `etm.mil.ve` on 16 October 2013. They establish the public-site defacement and the displayed reivindication, not the intrusion method, the real operator, access to internal military systems, data theft, or operational disruption. A separately cited `www.atmb.mil.ve/robots.txt` mirror is dated 24 July 2013 and must not be conflated with the October event.

| Evidence ID and URL | Accessibility | Actual support/limits | Publisher/account and date | Quality | Archive/corroboration | Verdict |
|---|---|---|---|---|---|---|
| `audit-src-anonvz-atmb-op15o-defacement-2013-10-16-1` — [HackRead report](https://hackread.com/anonymous-defaces-venezuela-army-sites/) | Current page blocked by Cloudflare; archived article inspected | Reports Anonymous Venezuela's `#Op15O` claim, lists `etm.mil.ve` and `atmb.mil.ve`, links Zone-H, and says no data theft was reported. It does not independently prove the exploit, operator, or internal-system impact. | HackRead, Waqas; 16 October 2013 | Contemporaneous secondary report; high confidence for the published claim and target list | [19 October 2013 Wayback capture](https://web.archive.org/web/20131019035344id_/http://hackread.com/anonymous-defaces-venezuela-army-sites/); direct October mirror is stronger | Retain as corroboration, not primary technical proof; metadata and limitations corrected. |
| `audit-src-anonvz-atmb-op15o-defacement-2013-10-16-2` — [elhacker.net forum post](https://foro.elhacker.net/noticias/sitios_web_del_ejercito_y_el_gobierno_de_venezuela_fueron_hackeados_por-t400773.0.html) | The originally stored `/trucos_google15.html` visibly returned 404; corrected live forum post inspected | Lists the ATMB domains and other alleged campaign targets and says sites remained altered at publication. It is a repost linked to an unavailable Softpedia España item, not an independent technical account. | `wolfbcn` on Foro elhacker.net; 16 October 2013 13:36 | Low-quality secondary repost | Live forum copy; dependency on unavailable Softpedia page disclosed | Correct the broken URL and retain only as context. |
| `audit-src-anonvz-atmb-op15o-defacement-2013-10-16-3` — [October `etm.mil.ve` mirror](https://zonehmirrors.org/defaced/2013/10/16/etm.mil.ve/) | Live reconstructed artifact visibly inspected; archived original record metadata inspected | Shows an Anonymous Venezuela defacement page and `Hacked by R4lph`; Zone-H record 20993267 identifies `etm.mil.ve`, ColombianH as notifier, and save time 16 October 2013 05:57:49. It does not establish initial access or operator identity. | Zone-H / zonehmirrors.org; saved 16 October 2013 | Primary archive artifact; high confidence for altered public content/date | [Archived original Zone-H record](https://web.archive.org/web/20131022102903id_/http://zone-h.org/mirror/id/20993267); both media rows align | Add as primary and strongest evidence; classification/vector/claim references point here. |
| `audit-src-anonvz-atmb-op15o-defacement-2013-10-16-4` — [July `www.atmb.mil.ve/robots.txt` mirror](https://zonehmirrors.org/defaced/2013/07/24/www.atmb.mil.ve/robots.txt) | Mirror artifact and archived original metadata inspected | Zone-H record 20349344 concerns `www.atmb.mil.ve/robots.txt` and was saved 24 July 2013. It documents another historical artifact, not an October second-domain impact. | Zone-H / zonehmirrors.org; 24 July 2013 | Primary archive for a contradiction/date-boundary | [Archived original Zone-H record](https://web.archive.org/web/20131022110510id_/http://zone-h.org/mirror/id/20349344) | Add as contradiction evidence so the two events remain separated. |

No evidence row is an X/Twitter URL. Identifiers embedded in the defacement page were not treated as verified posts. The title, description, dates, victim accent and criticality, website-defacement rationale, web-surface vector, public-content impact, low severity, claimed-actor language, chronology, and verification limits were corrected. The Police Vargas record is a distinct victim in the same campaign; the July ATMB artifact is a separate event. No deletion is proposed.

### Batch 4 transaction and restore checks

- One transaction corrected both pre-existing source rows and the incident graph, added two separately inspected mirror rows, and invalidated 28 stale translations.
- Post-transaction counts: 360 incidents, 1,081 evidence rows, 260 victims, 360 verification rows, and 12,022 translations.
- Dangling classification/vector/attacker evidence references: zero inside the transaction and after clean restore.
- The reviewed database was exported as PostgreSQL custom archive SHA-256 `101244b23d941980d95c2a79830148e6cb1f35e2218c1ca247d4fb9a4d3a4f2e` and clean-restored into `incident_audit_batch004_verify`.
- The clean restore returned matching counts, zero dangling references, and exact canonical row-count/order-independent content-hash matches across all 16 public tables.
- The immutable source dump remained SHA-256 `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`.

## Batch 5 adjudication and source-level results

The unique Luna/xhigh/Fast owners were `inc_010_policia_vargas` and `inc_011_psuv_twitter`, each assigned exactly one incident. Root independently inspected all seven stored URLs, the two proposed exact X responses, both unavailable historical PSUV status IDs, publication metadata, and relational graphs before applying [`batch-005.sql`](incident-audit-sql/batch-005.sql).

### `anonvz-policia-vargas-op15o-defacement-2013-10-16`

Verdict: **retain with corrections at medium confidence**. Several contemporaneous articles identify `policiamunicipalvargas.gob.ve` and say it displayed a defacement page during `#Op15O`, but no target-specific mirror, technical record, official confirmation, or verified actor post was recovered. The event therefore remains a carefully scoped reported public-site defacement. It does not establish data theft, internal police-system access, or public-safety disruption.

| Evidence ID and URL | Accessibility | Actual support/limits | Publisher/account and date | Quality | Archive/corroboration | Verdict |
|---|---|---|---|---|---|---|
| `audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-1` — [HackRead report](https://hackread.com/anonymous-defaces-venezuela-army-sites/) | Current page Cloudflare-blocked; archived article inspected | Explicitly lists the police domain, identifies the victim, reports that it showed a defacement page at publication, and attributes the campaign publicly to Anonymous Venezuela. Its Zone-H links cover military domains, not this police target. | HackRead, Waqas; 16 October 2013 | Medium-quality contemporaneous secondary report | [19 October 2013 Wayback copy](https://web.archive.org/web/20131019035344id_/http://hackread.com/anonymous-defaces-venezuela-army-sites/); other reports repeat the target | Retain as strongest available target-specific report, with claim-aware language and medium confidence. |
| `audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-2` — [stored elhacker.net URL](https://www.elhacker.net/trucos_google15.html) | Visibly displays `Error 404 - Página no encontrada`; no exact Wayback capture found | Contains no incident content and supports none of its former metadata or claims. | elhacker.net; no verifiable publication/account/date at this URL | Unusable as evidence | The intended live forum post is attached separately rather than silently replacing provenance | Preserve as an audited broken-link trace only; supported claims emptied and confidence lowered. |
| `audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-3` — [exact elhacker.net forum post](https://foro.elhacker.net/noticias/sitios_web_del_ejercito_y_el_gobierno_de_venezuela_fueron_hackeados_por-t400773.0.html) | Live and visibly inspected | Lists the police domain and other campaign targets and says sites remained altered, but is a repost of an unavailable Softpedia España article without technical proof. | `wolfbcn`, Foro elhacker.net; 16 October 2013 13:36 | Low-quality derivative corroboration | Live; dependency explicitly recorded | Add as the intended context/corroboration, separate from the broken row. |
| `audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-4` — [TechWorm report](https://www.techworm.net/2013/10/military-ploice-and-other-government.html) | Live body and JSON-LD inspected | Lists the police domain, says affected sites displayed a defacement page and most remained altered, and attributes the campaign to Anonymous Venezuela. The image is generic, not a target-specific mirror. | TechWorm, Abhishek Kumar Jha; JSON-LD published 16 October 2013, visibly modified 13 September 2018 | Medium secondary target-list corroboration, technical independence limited | Live; datePublished/dateModified separated | Add as corroborating report; never treat its generic image as direct domain evidence. |

No evidence row is an X/Twitter post; generic references to actor social accounts were not treated as post verification. The date is a medium-confidence report/claim date rather than a proved compromise start. The accented victim name, source metadata, medium-confidence classification/web surface, integrity-only reported impact, low severity, claimed actor, chronology, and missing evidence were corrected. The ATMB record is a distinct same-campaign victim. No deletion is proposed.

### `lulzsecperu-psuv-twitter-takeover-2014-02-14`

Verdict: **retain with corrections**. Exact official response posts and three contemporaneous articles establish that the PSUV account was taken over and used for unauthorized political content on the Venezuelan evening of 14 February. LulzSecPeru was named in the PSUV communiqué and media coverage, but no exact actor post, access method, or forensic attribution survives.

| Evidence ID and URL | Accessibility | Actual support/limits | Publisher/account and date | Quality | Archive/corroboration | Verdict |
|---|---|---|---|---|---|---|
| `audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-1` — [La Voz](https://diariolavoz.net/2014/02/14/hackean-cuenta-en-twitter-del-partido-psuv/) | Live body/metadata rendered and archived copy checked | Reports the official account hack and reproduces a PSUV communiqué dated 14 February that names `@LulzSecPeru`. It does not report recovery or prove the operator/method. | Redacción La Voz; 14 February 2014, metadata 23:25:40Z | Strong contemporaneous Venezuelan media carrying an institutional statement | 2019 Wayback copy checked; official X responses independently corroborate takeover | Retain as primary institutional/attribution report; unsupported recovery claim removed. |
| `audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-2` — [Diario Correo](https://diariocorreo.pe/mundo/hackers-peruanos-capturan-twitter-del-partid-50419/) | Live and visibly inspected in T3 | Reports `@LulzSecPeru` control, a video posted at 20:42 local, hashtags, mobilization calls, and hostile political text. No method, recovery, or forensic attribution. | Redacción Correo; visible 14 February 2014 22:42, UTC metadata 15 February 03:42:10Z | High-support independent contemporaneous secondary account | Official responses and the two other reports align on takeover/date | Retain; replace fragmentary claims with descriptive, timezone-aware findings. |
| `audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-3` — [SocialGeek](https://socialgeek.co/noticias/hackean-twitter-del-partido-partido-socialista-unido-venezuela-psuv/) | Live article inspected; linked status IDs `434512997172527104` and `434517661012078595` each visibly load `Post Not Found` in X | Reports account/profile changes and preserves text attributed to two unauthorized posts, including hashtags and an alleged Cabello-email link. The alleged archive was not validated and the posts are not directly recoverable. | Luis C. C. Rodríguez; 14 February 2014, metadata `-05:00`, modified 16 February | Medium secondary preservation of now-unavailable posts | Exact X unavailability documented; other media/official posts corroborate takeover, not alleged email authenticity | Retain with explicit X and archive limitations. |
| `audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-4` — [Tareck El Aissami X response](https://x.com/TareckPSUV/status/434508192350240770) | Exact status visibly loaded in T3 with account, text, and time | Says `@PartidoPSUV` was hacked and all information being disseminated through it was false. Does not identify LulzSecPeru or the method/recovery. | Tareck El Aissami, `@TareckPSUV`; visible 21:33 on 14 February Venezuela, snowflake 15 February 02:03:20.485Z | Primary official contemporary response; high confidence | Live exact post; consistent with Héctor Rodríguez and PSUV communiqué | Add as strongest source and exact browser-verified X evidence. |
| `audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-5` — [Héctor Rodríguez X response](https://x.com/HectoRodriguez/status/434510829531451392) | Exact status visibly loaded in T3 with account, text, and time | Says the account was hacked and frames it politically as a war against the Revolution. The political explanation is an allegation, not actor proof. | Héctor Rodríguez C., `@HectoRodriguez`; visible 21:43 on 14 February Venezuela, snowflake 15 February 02:13:49.238Z | Primary official corroboration; high confidence for takeover statement | Live exact post; independent official response | Add as corroboration; do not promote its political framing to attribution. |

The local date is 14 February; UTC representations cross midnight. The two live official X responses were inspected as specific posts, while the two unavailable PSUV IDs were recorded separately and not treated as live proof. The current `@LulzSecPeru` profile was identity context only. The incident now has an unknown vector, account-only integrity/availability impact, unknown recovery, low severity, and medium-confidence claimed-actor attribution. It is a child/specific event of the broader `tAywzFCALYrs94_kFuqHZ` campaign record, not a duplicate; later PSUV incidents are distinct. No deletion is proposed.

### Batch 5 transaction and restore checks

- One transaction corrected five pre-existing evidence rows and both incident graphs, added four separately inspected evidence rows plus one official-response chronology event, and invalidated 51 stale translations (24 Police Vargas; 27 PSUV).
- Post-transaction counts: 360 incidents, 1,085 evidence rows, 609 chronology rows, 260 victims, 360 verification rows, and 11,971 translations.
- Dangling classification/vector/attacker evidence references: zero inside the transaction and after clean restore.
- The reviewed database was exported as PostgreSQL custom archive SHA-256 `62bfc8eff2b7600718b04f7f2c48d78db106dee35ead504e73dac955db4e5872` and clean-restored into `incident_audit_batch005_verify`.
- The clean restore returned matching counts, zero dangling references, and exact canonical row-count/order-independent content-hash matches across all 16 public tables.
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
- Reviewed archive SHA-256: `62bfc8eff2b7600718b04f7f2c48d78db106dee35ead504e73dac955db4e5872`
- Immutable original SHA-256 rechecked: `0c46e287a59ed7948dfb97e1719d9e2be4693fc94f4795c866d87a4ed9003efd`
- Format: PostgreSQL custom archive, dump format 1.16-0, gzip compression
- Producer and tested server: PostgreSQL 18.6
- Clean verification database: `incident_audit_batch005_verify`
- Clean-restore counts: 360 incidents, 1,085 evidence sources, 609 chronology rows, 260 victims, 360 verification rows, 11,971 translations
- Dangling classification/vector/attacker evidence references after clean restore: 0
- Logical comparison: canonical, order-independent row-content hashes and row counts matched across all 16 public tables between `incident_audit_reviewed` and `incident_audit_batch005_verify`. The original intentionally differs after accepted audit DML and remains immutable.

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
