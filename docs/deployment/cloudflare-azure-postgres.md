# Cloudflare + Azure Postgres Deployment

This app deploys to Cloudflare Workers with SvelteKit and connects to Azure
Database for PostgreSQL through Cloudflare Hyperdrive.

## Target Budget

- Azure service: Azure Database for PostgreSQL Flexible Server
- Region: East US
- PostgreSQL: 18
- Tier/SKU: Burstable `Standard_B2s`
- Compute: 2 vCores, 4 GiB RAM
- Storage: 32 GiB
- Backup retention: 14 days
- Backup redundancy: Locally redundant
- High availability: Off
- Estimated database cost: about USD 53/month in East US

Storage starts at 32 GiB on Azure Flexible Server. The main cost driver is
compute, not storage.

## Azure Provisioning

Create the server with a dedicated resource group and admin account:

```sh
az group create \
	--name rg-registrociberve-prod \
	--location eastus

az postgres flexible-server create \
	--resource-group rg-registrociberve-prod \
	--name pg-registrociberve-prod \
	--location eastus \
	--version 18 \
	--tier Burstable \
	--sku-name Standard_B2s \
	--storage-size 32 \
	--backup-retention 14 \
	--high-availability Disabled \
	--public-access Disabled \
	--database-name registrociberve \
	--admin-user <admin_user> \
	--admin-password '<strong_admin_password>'
```

If East US does not expose PostgreSQL 18 in the Azure portal or CLI, choose the
latest available PostgreSQL version and run the full migration/build check
before production cutover.

Prefer private access for production. If Hyperdrive cannot reach the database
through a private path, enable public access only with firewall rules restricted
to the Cloudflare Hyperdrive IP ranges, and remove temporary setup IP rules after
migrations complete.

## Least-Privilege App User

Use the admin connection only for migrations and grants. The app should use a
separate database role:

```sql
CREATE USER registrociberve_app WITH PASSWORD '<strong_app_password>';

GRANT CONNECT ON DATABASE registrociberve TO registrociberve_app;
GRANT USAGE ON SCHEMA public TO registrociberve_app;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO registrociberve_app;

GRANT INSERT ON incident_submissions TO registrociberve_app;
GRANT INSERT ON record_correction_reports TO registrociberve_app;
```

Run translation maintenance scripts with the admin URL, not the app role:

```sh
DATABASE_URL='postgres://<admin_user>:<strong_admin_password>@pg-registrociberve-prod.postgres.database.azure.com:5432/registrociberve?sslmode=require' \
	bun run translate:db:en
```

Run migrations with the admin URL:

```sh
DATABASE_URL='postgres://<admin_user>:<strong_admin_password>@pg-registrociberve-prod.postgres.database.azure.com:5432/registrociberve?sslmode=require' \
	bun run db:migrate
```

Use the app URL for Hyperdrive:

```text
postgres://registrociberve_app:<strong_app_password>@pg-registrociberve-prod.postgres.database.azure.com:5432/registrociberve?sslmode=require
```

## Cloudflare Hyperdrive

Create a Hyperdrive config from the app-user connection string:

```sh
wrangler hyperdrive create registrociberve-azure-prod \
	--connection-string 'postgres://registrociberve_app:<strong_app_password>@pg-registrociberve-prod.postgres.database.azure.com:5432/registrociberve?sslmode=require'
```

Copy the returned Hyperdrive ID into [wrangler.jsonc](../../wrangler.jsonc):

```jsonc
"hyperdrive": [
	{
		"binding": "HYPERDRIVE",
		"id": "<returned-hyperdrive-id>"
	}
]
```

For local Worker testing, do not commit a real cloud connection string. Export
the local binding connection instead:

```sh
export CLOUDFLARE_HYPERDRIVE_LOCAL_CONNECTION_STRING_HYPERDRIVE="$DATABASE_URL"
bun run build
bun run cf:dev
```

When public database networking is unavoidable, keep the Azure firewall scoped to
the published Hyperdrive IP ranges. Do not leave `0.0.0.0/0` or temporary admin
IP rules in production.

## Cloudflare Secrets And Public Build Vars

Turnstile has one public site key and one private secret:

```sh
wrangler secret put TURNSTILE_SECRET_KEY
```

Set `PUBLIC_TURNSTILE_SITE_KEY` in the build environment before `bun run build`.
If the same deployment can be reached through multiple hostnames, set
`TURNSTILE_ALLOWED_HOSTNAMES` to a comma-separated list of the extra allowed
hostnames. The runtime always allows the current request hostname and rejects
Turnstile responses with a blank or unexpected hostname.

For a local deploy:

```sh
PUBLIC_TURNSTILE_SITE_KEY='<site_key>' bun run deploy
```

For Cloudflare dashboard builds, add `PUBLIC_TURNSTILE_SITE_KEY` as a plain
environment variable and `TURNSTILE_SECRET_KEY` as a secret.

## Azure Budget Alerts

Create Azure Cost Management budgets for the subscription or resource group:

- Alert at USD 60
- Alert at USD 75
- Alert at USD 100

Scope the alerts to `rg-registrociberve-prod` if possible, so unrelated Azure
credit usage does not hide database spend.

## Cloudflare Security Defaults

Configure these in the Cloudflare dashboard after the domain is proxied:

- Enable Cloudflare proxy on the site DNS record.
- Enable the Cloudflare Free Managed Ruleset.
- Keep Browser Integrity Check enabled.
- Enable HSTS at Cloudflare after HTTPS is confirmed for the production host.
- Add one rate limiting rule for API endpoints:
  - Match: `http.request.uri.path wildcard "/api/*"` or equivalent
  - Limit: start at 60 requests per 10 seconds per IP
  - Action: Managed Challenge
- Add stricter rate limiting rules for expensive or write-heavy paths:
  - Match: `http.request.uri.path wildcard "/api/reports/*"`
  - Limit: start at 5 requests per 10 minutes per IP
  - Action: Managed Challenge or Block after confidence from logs
  - Match: `http.request.uri.path eq "/imagen-compartir/registro.svg"`
  - Limit: start at 20 requests per minute per IP
  - Action: Managed Challenge
- Treat the in-app limiter as a local safety net only. Workers isolates and
  colos do not share its memory, so the Cloudflare rules above are the
  production enforcement point.
- Add WAF custom rules for scanner noise:
  - `/.env`
  - `/wp-login.php`
  - `/xmlrpc.php`
  - common PHP probe paths
- Do not enable Bot Fight Mode by default. Use it only during an active bot flood,
  because it is broad and less tunable on the free plan.

## Validation

Before production DNS cutover:

```sh
bun run check
bun run build
```

Then validate:

- Homepage, incidents, attackers, victims, statistics, sitemap, and robots routes load.
- `/api/search` returns results.
- `/api/incidents` pagination returns results.
- Report/correction POST without Turnstile fails.
- Report/correction POST with valid Turnstile succeeds.
- Honeypot-filled submissions fail.
- Too-fast submissions fail.
- Cloudflare Security Events show WAF/rate-limit matches during synthetic abuse tests.
