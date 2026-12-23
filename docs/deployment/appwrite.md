# Appwrite production runbook

The production target is Appwrite Cloud in the New York region. It uses the
GitHub Student Education organization and does not require the paid Appwrite
PostgreSQL add-on.

## Current release — inner pages and exposure figures (2026-12-23)

Deployment `6b2c05676584a982ba56` has been live since 2026-12-23. Appwrite built it from `prod` at commit `e375cb0`: the redesign of the inner pages (#16) and the [exposure figures](../exposure-figures-20261223/README.md) (#17), with migration `0016_exposure_figures`. The receipt is [appwrite-exposure-figures-release-20261223.json](appwrite-exposure-figures-release-20261223.json).

- **Runtime:** `runtime-exposure-figures-20261223`, SHA-256 `0034a595dd097458732670a60d40f219f0b0cbe342e7f294b59376f097357b0f`, prepared from the live `runtime-intt-confirmation-20261223`. It adds 144 amounts and corrects 98 theft flags; no other data change.
- **Archive:** `registry_exposure_figures_20261223`, 12,979 rows, read back and compared with the snapshot without differences.
- **Site variables:** `APPWRITE_SNAPSHOT_FILE_ID=runtime-exposure-figures-20261223` and `APPWRITE_ARCHIVE_TABLE_ID=registry_exposure_figures_20261223`.
- **Steps:** upload the runtime and the archive, read both back, point the variables to them, then fast-forward `prod` to `main`. The push builds and activates. If the build fails, put the variables back.
- **Next registry release:** start from `runtime-exposure-figures-20261223` and from code that includes migration 0016.

**Rollback:** reactivate deployment `6b2bcde976334086a12f` and set `APPWRITE_SNAPSHOT_FILE_ID=runtime-intt-confirmation-20261223` and `APPWRITE_ARCHIVE_TABLE_ID=registry_intt_confirmation_20261223`. Both resources are unchanged.

Two releases between this one and the taxonomy alignment were made outside `main`: `runtime-darkweb-sweep-20261222-r2` (deployment `6b2b0b638d572df28e80`) and `runtime-intt-confirmation-20261223`.

## Previous release — taxonomy alignment (2026-12-22)

Deployment `6b2ae463b5a414029eb0` has been live since 2026-12-22, about 21:01 UTC. Appwrite built it from `prod` at commit `a86e333`, which adds the CC BY 4.0 data licence to the release first activated that day at 18:44 UTC (deployment `6b2ac360deb65e4030ad`). It ships the [taxonomy alignment](../incident-taxonomy-alignment-20261219/README.md) together with migration `0015_taxonomy_alignment`. The receipt is [appwrite-taxonomy-release-20261222.json](appwrite-taxonomy-release-20261222.json).

- **Runtime:** `runtime-taxonomy-20261222`, SHA-256 `bbf4e923a5a069f9769d3301698f3e4275ea2106630f3c4f2fce9fd17b568634` (20 tables, 16 public registry views; 535 public incidents, 586 assets, 178 ATT&CK v20.1 techniques across 150 incidents, 10 campaigns / 64 links, 54 secondary RSIT rows across 51 incidents). It was prepared from `runtime-source-audit-20261222`; it also corrects the base classification, sources or text of 51 incidents and adds one.
- **Archive:** `registry_taxonomy_20261222`, 12,754 rows, read back and compared with the snapshot without differences.
- **Site variables:** `APPWRITE_SNAPSHOT_FILE_ID=runtime-taxonomy-20261222` and `APPWRITE_ARCHIVE_TABLE_ID=registry_taxonomy_20261222`.
- **Live check after activation:**
  - `/api/dataset` reports the counts above and `/api/stix` returns 2,391 objects;
  - the sitemap lists 535 incidents, and a random sample of 60 incident pages returned 200;
  - the main pages return 200 and an unknown incident returns 404;
  - the last 100 Site logs show no 5xx responses.
- **Steps:** `release/stage.ts` and `release/publish.py` in the package run each step separately: `upload`, `archive`, `verify`, `deploy`, `status`, `activate`.
- **Next registry release:** superseded, see the current release. A package built on an older runtime would undo the corrections and the coding.
- **`prod` branch:** the Site is connected to it, and a push there builds and activates that commit. `prod` was fast-forwarded to `main` for this release. Keep it that way: merge to `main` first, then fast-forward `prod`.
- **Activation gap:** for up to about 30 seconds after the switch, the site closed most connections without a response. It recovered without intervention. Wait a minute before judging a new deployment.

**Rollback:** to undo only the licence change, reactivate deployment `6b2ac360deb65e4030ad`; the variables stay the same. To undo the whole taxonomy release, reactivate deployment `6b2abdd7c6fc5dacc67e` and set `APPWRITE_SNAPSHOT_FILE_ID=runtime-source-audit-20261222` and `APPWRITE_ARCHIVE_TABLE_ID=registry_source_audit_20261222`. Both resources are unchanged.

## Previous release log (2026-11-05)

Deployment `6aebc8750c77239a7914` was activated on 2026-11-05. It ships the [classification model](../incident-classification-20261104/README.md) together with migration 0014.

- **Runtime:** `runtime-classification-20261104`, SHA-256 `b8e5645453abdbc7800c525a82a91a87a79217be48e82984ced7777552211d46`. After upload it was downloaded again and the hash matched. It was prepared by `prepare-snapshot.ts` from `runtime-followup-20261102`.
- **Archive:** `registry_classification_20261104`, 9,400 rows. Every payload was compared with the runtime, with 0 mismatches and 0 extras.
- **Site variables:** `APPWRITE_SNAPSHOT_FILE_ID=runtime-classification-20261104` and `APPWRITE_ARCHIVE_TABLE_ID=registry_classification_20261104`.
- **Live check after activation:**
  - `/api/incidents` reports 396 incidents, with IDs identical to the previous release;
  - evidence levels are 71 A, 48 B, 274 C and 3 D;
  - every validation route returns 200;
  - the Site logs show no 5xx responses.

**Rollback:**

1. Reactivate deployment `6ae91734a128280cc4fa` (2026-11-02), which embeds `runtime-followup-20261102`.
2. Set `APPWRITE_SNAPSHOT_FILE_ID=runtime-followup-20261102` and `APPWRITE_ARCHIVE_TABLE_ID=registry_followup_20261102`.

Both resources are unchanged. The two 2026-11-02 releases (thundernet, followup) were made outside this repository. Their resources are `runtime-thundernet-20261102` / `registry_thundernet_20261102` and `runtime-followup-20261102` / `registry_followup_20261102`.

The sections below describe the 2026-10-27 release and the general procedure.

## Resources

- Project: `Registro CiberVE` (`6a9a7e24002d7090b4bd`)
- Site: `Registro CiberVE` (`registrociberve`), SvelteKit SSR on Node 22
- TablesDB database: `registrociberve`
- Current reviewed archive table: `registry_exposure_figures_20261223`
- Previous archive table (rollback): `registry_intt_confirmation_20261223`
- Preserved pre-audit archive table: `postgres_rows`
- Write tables: `incident_submissions`, `record_correction_reports`
- Storage bucket: `database-backups`
- Reviewed source dump: `kfc-reviewed-20261013` (local preparation/restore artifact)
- Preserved original source dump: `prod-20260829`
- Current runtime snapshot: `runtime-exposure-figures-20261223`
- Previous runtime snapshot (rollback): `runtime-intt-confirmation-20261223`
- Pre-release backup: `backup-pre-20261008`
- Preserved original runtime snapshot: `runtime-20260829`

All database tables and storage files are private. The Site's runtime key has
only the `rows.write` scope required by the two public forms.

The 2026-10-27 release was deployment `6ae0698a551cd0ca9631`. It served runtime `runtime-kfc-20261027` (SHA-256
`00f8d776ff898863c4a6960019b65457973c46609ace170525505bcdc7a4ed33`) and archive
`registry_kfc_20261027` (8,881 rows, payload-verified). It removes the 135
reviewed victim-site sources described in the [source cleanup](../source-cleanup-20261027/README.md)
and contains 464 records, 1,951 sources and 1,597 translations: 390 included,
56 excluded and 18 pending. Its public scope contains 390 incidents, 1,662
sources, 692 events, 269 victims and 94 attackers; the live `/api/incidents`
totals matched after activation.

The previous release, deployment `6ad38c780902accaf59c` with runtime
`runtime-intech-20261017` (SHA-256
`46620781007aa14d83aa2b160c957fe402f611ed7b3f81cc46593ea8d551ef27`) and archive
`registry_intech_20261017` (464 records, 2,086 sources), remains unchanged for
rollback. Its embedded snapshot is built in, so reactivating that deployment
restores the previous data.

## Why the production database is embedded

The source database uses relational joins, views, enums, JSONB, and SQL queries
throughout the server routes. Appwrite's managed PostgreSQL product preserves
that design directly, but it is not included in the Education plan and would
add a monthly database charge.

For this read-heavy public archive, production instead loads a compressed
PGlite snapshot inside the SSR process. This preserves PostgreSQL query behavior
without a paid database. The canonical row export is also stored in TablesDB,
and user-generated submissions are written to dedicated private TablesDB
tables. Refresh the snapshot when the archive changes.

See [the 2026-10-08 release log](appwrite-release-20261008.md) for verified
production currency, backup hashes and rollback resources. Appwrite remains the
production service; PostgreSQL is used locally to prepare audited archives.

## Refreshing the archive

For the audited registry with inclusion statuses, follow
[the registry inclusion handoff](../incident-registry-inclusion.md). The old
`runtime-20260829` snapshot lacks migration 0010. Rebuild from the scoped reviewed
dump and set `APPWRITE_SNAPSHOT_FILE_ID` to the newly uploaded runtime archive
before deploying the matching application. The snapshot builder now validates
the explicit reviewed counts and inclusion totals, not the old pre-audit counts.

1. Obtain the newest PostgreSQL custom-format dump and restore it into a local
   PostgreSQL 18 database.
2. Run `scripts/build-pglite-snapshot.ts` with its documented source database
   variables. The script validates the imported row counts before writing
   `src/lib/server/db/snapshot.generated.ts`.
3. Create a new private archive table with the same columns/indexes as
   `postgres_rows`. Set `APPWRITE_ARCHIVE_TABLE_ID` explicitly and run
   `scripts/migrate-postgres-archive-to-appwrite.ts` to import the canonical rows.
   Compare every payload and count before selecting it for the release. Preserve
   the previous table: old invalidated translations/relationships must not mix
   with the reviewed export.
4. Upload the generated runtime and source dump under new private Storage file
   IDs. Download them again and verify SHA-256. Set `APPWRITE_SNAPSHOT_FILE_ID`
   and `APPWRITE_ARCHIVE_TABLE_ID` to the new version before building.
5. Deploy and validate.

The generated TypeScript snapshot is deliberately ignored by Git. The manual
packaging script includes it in the deployment archive.

Audit/research records and source/checkpoint dumps are maintained in a separate
archive PR, linked from the registry inclusion handoff. The packaging script
excludes them even when local copies remain or the archive PR has been merged.
It also excludes local research tools/caches, but retains the reviewed count
manifest needed for snapshot validation. Release SQL is not executed merely
because it is present in the source upload; data preparation is a separate step.

## Deploying

Authenticate the Appwrite CLI, select project `6a9a7e24002d7090b4bd`, then run:

```sh
bun install --frozen-lockfile
bun run build
bun run deploy
```

The Appwrite Site build uses the same Bun-only install and build commands shown
above. `bun run deploy` additionally runs the Svelte checks, packages the
snapshot with the source, creates an Appwrite deployment, and activates it only
after a successful build.

Required Site variables:

```txt
APPWRITE_EMBEDDED_DATABASE=on
APPWRITE_DATABASE_ID=registrociberve
APPWRITE_ARCHIVE_TABLE_ID=registry_classification_20261104
APPWRITE_SNAPSHOT_FILE_ID=runtime-classification-20261104
GT_RUNTIME_FALLBACK=off
PUBLIC_TURNSTILE_SITE_KEY=<public key>
TURNSTILE_SECRET_KEY=<secret>
TURNSTILE_ALLOWED_HOSTNAMES=registrociberve.com,www.registrociberve.com
```

Keep `TURNSTILE_SECRET_KEY` secret. Appwrite automatically supplies the Site
project ID, endpoint, and scoped API key to the SSR runtime.

## Validation

Before changing production DNS, verify all of these on the generated
`appwrite.network` domain:

```txt
/
/incidentes
/victimas
/atacantes
/estadisticas
/api/incidents
/api/search?q=venezuela
/sitemap.xml
/robots.txt
```

Confirm HTTP 200 responses, inspect Appwrite Site logs for runtime errors, and
test both forms on a hostname allowed by Turnstile. Keep the prior hosting route
available until Appwrite has verified the custom domain and issued TLS.

## Production DNS

Appwrite generated this active-deployment target:

```txt
6a9a8523542c53cf267d.appwrite.network
```

The registrar and authoritative DNS provider are Porkbun. The delegated
nameservers are:

```txt
curitiba.ns.porkbun.com
fortaleza.ns.porkbun.com
maceio.ns.porkbun.com
salvador.ns.porkbun.com
```

Configure Porkbun DNS with:

```txt
www   CNAME   6a9a8523542c53cf267d.appwrite.network
@     ALIAS   6a9a8523542c53cf267d.appwrite.network
@     CAA 0 issue "certainly.com"
```

Both Appwrite domain rules must show verified TLS before the cutover is treated
as complete. Preserve the Porkbun email-forwarding MX and SPF TXT records.

## Cost controls

- Keep the Education plan; do not enable native PostgreSQL without an explicit
  budget decision.
- Use the smallest Site runtime (`0.5 vCPU / 512 MB`).
- Keep inactive deployment retention at seven days.
- Keep runtime translation disabled.
- Store one current source dump and one current runtime snapshot; remove older
  backups only after confirming a newer restore.
- Review Appwrite usage after large imports or traffic spikes.
