# Appwrite production runbook

The production target is Appwrite Cloud in the New York region. It uses the
GitHub Student Education organization and does not require the paid Appwrite
PostgreSQL add-on.

## Resources

- Project: `Registro CiberVE` (`6a9a7e24002d7090b4bd`)
- Site: `Registro CiberVE` (`registrociberve`), SvelteKit SSR on Node 22
- TablesDB database: `registrociberve`
- Current reviewed archive table: `registry_kfc_20261013`
- Preserved pre-audit archive table: `postgres_rows`
- Write tables: `incident_submissions`, `record_correction_reports`
- Storage bucket: `database-backups`
- Reviewed source dump: `kfc-reviewed-20261013` (local preparation/restore artifact)
- Preserved original source dump: `prod-20260829`
- Current runtime snapshot: `runtime-kfc-20261013`
- Pre-release backup: `backup-pre-20261008`
- Preserved original runtime snapshot: `runtime-20260829`

All database tables and storage files are private. The Site's runtime key has
only the `rows.write` scope required by the two public forms.

The October 14 promotion preserves the October 13 production dataset: **463
records, 2,082 sources, and 1,595 stored translations**, including **389 incidents**
in the public registry, 56 excluded/contextual records, and 18 pending records.
The public scope contains 1,760 sources, 691 chronology events, 268 victims,
and 94 actors. The count manifest matches the active source deployment
`6acebe43273176f76df5`; its embedded runtime was compared by SHA-256 with the
private Storage file `runtime-kfc-20261013`:
`42f5b61d58987c225c370873878e762b079c5fade3743ce2c098a9bb91e7d43b`.

**Pending release (not live):** The approved source cleanup removes 123 victim
website/profile entries. The prepared runtime `runtime-kfc-20261027` has 463
records, 1,959 sources, 1,595 translations, and 1,662 public sources; all
other manifest counts remain unchanged. Its local SHA-256 is
`26ffc4e8b61fd4753330fb56f2e943d5392e467c8f55ef4c0f884f5f947867c4`.
The matching manifest and fetch default target this pending release; do not
build against the current runtime with them. The live resources above remain in
place until the separately authorized release. Prepare and verify a matching
new archive table (for example `registry_kfc_20261027`) before promotion; see
[the cleanup instructions](../source-cleanup-20261027/README.md).

The same deployment supplied the existing evidence details and migrations
0011–0013 now recorded in Git. Those migrations already apply to the selected
snapshot; the promotion does not run database migrations or reimport data.
The preserved October 8 resources and release log below describe that historical
release rather than the current dataset. The initial October 14 build of `main` was rejected by the snapshot count guard;
this promotion synchronizes the manifest with the dataset already serving.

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
APPWRITE_ARCHIVE_TABLE_ID=registry_kfc_20261013
APPWRITE_SNAPSHOT_FILE_ID=runtime-kfc-20261013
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
