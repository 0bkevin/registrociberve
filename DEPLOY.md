# Deployment runbook

The current production target is Cloudflare Workers with Hyperdrive over Workers VPC. Keep the database setup separate from the application deploy. The clean path is:

1. Prepare the production database.
2. Create or verify the private Cloudflare network path.
3. Create Hyperdrive through the VPC service.
4. Deploy the Worker with secrets.
5. Validate the live site and API routes.

For another cloud provider, keep the same database, secrets, and validation rules. Change only the SvelteKit adapter and hosting layer.

## What went wrong during the first deploy

Several unrelated issues happened in the same session. They looked like one deployment problem, but they came from different layers.

### Shell and database import issues

- The Postgres URL contained special characters. In `zsh`, unquoted `!` can trigger history expansion. Always wrap database URLs in single quotes or store them in variables with `read -s` for passwords.
- `pg_dump` 14 was used against PostgreSQL 18. `pg_dump` must be the same major version as the server or newer. Use `postgres:18-alpine` through Docker when dumping PostgreSQL 18.
- A full dump was restored into a database that already had migrations applied. That created duplicate schema, enum, table, index, constraint, and Drizzle migration errors.
- The data dump included `drizzle.__drizzle_migrations`. That table must not be imported into an already-migrated database.
- The committed migrations still created the legacy `victim_key` column, while the current app schema and dump no longer used it. This was fixed with `drizzle/0008_drop_legacy_victim_key.sql`.

### Cloudflare and networking issues

- `wrangler.jsonc` originally had `REPLACE_WITH_CLOUDFLARE_HYPERDRIVE_ID`. A deploy with that placeholder cannot work.
- The first Hyperdrive attempts used the public database path. That timed out because Cloudflare could not reach Azure Postgres through the active firewall/network setup.
- The private Hyperdrive flow was started before the Cloudflare Tunnel connector existed. A VPC service needs a healthy tunnel connector running in the network that can reach the database.
- `--sslmode require` caused Cloudflare to send an `mtls` block for Hyperdrive. Cloudflare rejects `mtls` when `--service-id` is used. For VPC service origins, TLS verification belongs on the VPC service, not on the Hyperdrive config.
- An empty database password produced `Invalid database credentials`. That was a correct Cloudflare error.

### Worker deploy issues

- The Worker did not exist yet, and `TURNSTILE_SECRET_KEY` was marked as required. Wrangler cannot pre-create a secret for a Worker that does not exist. The first deploy must pass the secret with `--secrets-file`.
- Custom domain records failed with a Cloudflare `409 Conflict`. Worker routes worked cleanly, so this project now uses:
  - `registrociberve.com/*`
  - `www.registrociberve.com/*`

## Current production shape

Cloudflare:

- Worker: `registrociberve`
- Zone: `registrociberve.com`
- Routes:
  - `registrociberve.com/*`
  - `www.registrociberve.com/*`
- Hyperdrive binding: `HYPERDRIVE`
- Hyperdrive ID: stored in `wrangler.jsonc`
- Tunnel: `registrociberve-azure-prod`
- VPC service: `registrociberve-postgres-prod`

Azure:

- PostgreSQL Flexible Server runs separately.
- The `cloudflared` connector should run in Azure, in a network path that can reach Postgres.
- The database user for the app should be `registrociberve_app`, not the admin user.

## Provider-agnostic requirements

This is not a static site. It has server-rendered routes, API endpoints, form submissions, database queries, Turnstile verification, sitemap generation, and server-side search. Any cloud provider must run a SvelteKit server target and provide secure environment variables.

### Runtime requirements

- Bun for local package scripts.
- Node 20 or newer for generic Node hosting.
- PostgreSQL reachable from the runtime.
- HTTPS on the public domain.
- Environment variables and secrets.
- A deployment target that supports server-side requests, not only static file hosting.

Static hosting alone is not enough. Do not deploy only the contents of `static/` or `.svelte-kit/output/client`.

### Required environment variables

Set these in every production environment:

```txt
PUBLIC_TURNSTILE_SITE_KEY=<public Turnstile site key>
TURNSTILE_SECRET_KEY=<private Turnstile secret>
TURNSTILE_ALLOWED_HOSTNAMES=registrociberve.com,www.registrociberve.com
```

Set one database connection mechanism:

```txt
DATABASE_URL=postgres://USER:PASSWORD@HOST:5432/registrociberve?sslmode=require
```

Cloudflare can use Hyperdrive instead of `DATABASE_URL`:

```txt
HYPERDRIVE binding with connectionString
```

The app checks database connectivity in this order:

1. `platform.env.HYPERDRIVE.connectionString`
2. `platform.env.DATABASE_URL`
3. process/runtime `DATABASE_URL`

Translation is database-backed at runtime. The app reads stored rows from
`record_translations`; external translation providers are used only by admin
scripts.

Optional admin script variables:

```txt
TRANSLATION_PROVIDER=openai
TRANSLATION_SOURCE_LOCALE=es
TRANSLATION_TARGET_LOCALES=en
OPENAI_API_KEY=
OPENAI_TRANSLATION_MODEL=gpt-5.4-mini

# Optional Google provider:
GOOGLE_TRANSLATE_API_KEY=

# Optional DeepL provider:
DEEPL_API_KEY=
DEEPL_API_URL=https://api-free.deepl.com
DEEPL_DEFAULT_EN_TARGET=EN-US

# Optional self-hosted provider:
LIBRETRANSLATE_URL=
LIBRETRANSLATE_API_KEY=
```

Run `bun run translate:db:to-es` and `bun run translate:db:en` with an admin or
migration `DATABASE_URL`, because those scripts update registry records and
upsert rows into `record_translations`.

### Database requirements

The database must be PostgreSQL-compatible and must support:

- `pgcrypto`, used for UUID generation.
- `pg_trgm`, used for trigram search indexes.
- JSONB columns.
- enum types.
- standard foreign keys and indexes.

Run migrations before importing data. Use an admin or migration user for schema changes, then run the app with a least-privilege user.

### Connection strategy by host type

Long-running Node/container hosts can usually use `DATABASE_URL` directly. Examples:

- Fly.io
- Railway
- Render
- Azure App Service
- Azure Container Apps
- Google Cloud Run
- AWS ECS or App Runner
- a VPS behind Nginx or Caddy

Serverless or edge hosts need a pooling layer because they may create many short-lived connections. Use one of these:

- Cloudflare Hyperdrive
- Neon pooled connection string
- Supabase pooler
- PgBouncer
- RDS Proxy
- provider-specific Postgres connection pooling

Do not point high-concurrency serverless functions directly at a small Postgres instance without pooling.

## Deploying outside Cloudflare

Cloudflare is the zero-change target because `svelte.config.js` currently uses `@sveltejs/adapter-cloudflare`. Other providers need an adapter change.

### Generic Node or container host

Use this path for providers that run a persistent Node process.

1. Install the Node adapter:

```bash
bun add -d @sveltejs/adapter-node
```

2. Change `svelte.config.js`:

```js
import adapter from '@sveltejs/adapter-node';
```

3. Build:

```bash
bun install --frozen-lockfile
bun run check
bun run build
```

4. Start the server:

```bash
HOST=0.0.0.0 PORT=3000 node build
```

5. Configure the host with:

```txt
DATABASE_URL
PUBLIC_TURNSTILE_SITE_KEY
TURNSTILE_SECRET_KEY
TURNSTILE_ALLOWED_HOSTNAMES
```

6. Put the app behind the provider's HTTPS load balancer or reverse proxy.

### Vercel, Netlify, and similar platforms

Use the platform adapter, not the Cloudflare adapter. Confirm server functions can reach the database through a pooler.

Examples:

- Vercel: use the SvelteKit Vercel adapter and a pooled Postgres URL.
- Netlify: use the SvelteKit Netlify adapter and a pooled Postgres URL.

Keep the same application environment variables. Run the same migrations and data import before publishing traffic.

### Docker-based deployment

A Docker deployment should use the Node adapter, build the app in the image, and run `node build`.

Minimum runtime environment:

```txt
NODE_ENV=production
HOST=0.0.0.0
PORT=<provider port>
DATABASE_URL=<production database URL>
PUBLIC_TURNSTILE_SITE_KEY=<site key>
TURNSTILE_SECRET_KEY=<secret>
TURNSTILE_ALLOWED_HOSTNAMES=<hostnames>
```

Use the provider's secret manager. Do not bake `.env` values into the image.

### Provider-neutral deployment order

Use this order on any cloud:

1. Create the production Postgres database.
2. Enable `pgcrypto` and `pg_trgm`.
3. Run migrations with an admin or migration user.
4. Import data with a data-only dump.
5. Create the app database user and grants.
6. Configure runtime secrets and public variables.
7. Build and deploy the SvelteKit server.
8. Attach the domain and HTTPS certificate.
9. Run smoke tests.
10. Remove temporary database firewall rules or setup credentials.

### Provider-neutral validation

Every provider should pass these checks:

```bash
curl -I https://YOUR_DOMAIN/
curl -I https://YOUR_DOMAIN/robots.txt
curl -I https://YOUR_DOMAIN/api/incidents
curl -I https://YOUR_DOMAIN/sitemap.xml
```

Also verify:

- Search returns results.
- Incident detail pages render.
- Victim and attacker pages render.
- Report and correction forms reject missing Turnstile tokens.
- The app database user cannot run schema-changing commands.
- Logs do not show missing `DATABASE_URL`, missing `HYPERDRIVE`, or Turnstile configuration errors.

## Production database preparation

Run database work before the Cloudflare deploy.

### Required extensions

Run as the database admin:

```sql
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
```

### App user

Run as the database admin after migrations have created the tables:

```sql
CREATE USER registrociberve_app WITH PASSWORD 'REPLACE_WITH_STRONG_PASSWORD';

GRANT CONNECT ON DATABASE registrociberve TO registrociberve_app;
GRANT USAGE ON SCHEMA public TO registrociberve_app;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO registrociberve_app;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA public TO registrociberve_app;

GRANT INSERT ON incident_submissions TO registrociberve_app;
GRANT INSERT ON record_correction_reports TO registrociberve_app;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON TABLES TO registrociberve_app;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON SEQUENCES TO registrociberve_app;
```

If the user already exists:

```sql
ALTER USER registrociberve_app WITH PASSWORD 'REPLACE_WITH_STRONG_PASSWORD';
```

### Migrations

Use the admin connection string:

```bash
DATABASE_URL='postgres://ADMIN_USER:ADMIN_PASSWORD@HOST:5432/registrociberve?sslmode=require' bun run db:migrate
```

Do not import a full database dump after migrations. Use a data-only dump.

### Data-only import

Create a data-only dump from the source database:

```bash
SOURCE_DATABASE_URL='postgres://registrociberve:registrociberve_dev_password@host.docker.internal:5432/registrociberve' bun run db:dump:data
```

Import it into the migrated production database:

```bash
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 --single-transaction < registrociberve-data.sql
```

Validate basic counts:

```bash
psql "$DATABASE_URL" -c 'select count(*) from incidents;'
psql "$DATABASE_URL" -c 'select count(*) from victims;'
psql "$DATABASE_URL" -c 'select count(*) from attackers;'
```

## Cloudflare private network setup

Use this path for production:

```txt
Worker -> Hyperdrive -> Workers VPC service -> Cloudflare Tunnel -> Azure network -> Postgres
```

### Create the tunnel

```bash
bunx wrangler tunnel create registrociberve-azure-prod
```

Keep the returned tunnel ID.

Run the tunnel connector inside Azure, in the network that can reach Postgres. A tunnel running on a laptop is not production.

Verify:

```bash
bunx wrangler tunnel info TUNNEL_ID
```

The status should be `healthy`.

### Create the Workers VPC service

```bash
bunx wrangler vpc service create registrociberve-postgres-prod \
	--type tcp \
	--tunnel-id TUNNEL_ID \
	--hostname pg-registrociberve-prod-ncus.postgres.database.azure.com \
	--tcp-port 5432 \
	--app-protocol postgresql \
	--cert-verification-mode verify_full
```

Keep the returned service ID.

Verify:

```bash
bunx wrangler vpc service get SERVICE_ID
```

## Hyperdrive setup

Create Hyperdrive with the VPC service. Do not pass `--sslmode`, mTLS, CA certificate, or a connection string when using `--service-id`.

```bash
read -s HD_DB_PASSWORD

bunx wrangler hyperdrive create registrociberve-azure-prod \
	--service-id SERVICE_ID \
	--database registrociberve \
	--origin-user registrociberve_app \
	--origin-password "$HD_DB_PASSWORD" \
	--origin-scheme postgresql \
	--binding HYPERDRIVE \
	--update-config

unset HD_DB_PASSWORD
```

Verify:

```bash
bunx wrangler hyperdrive list
```

`wrangler.jsonc` should contain:

```jsonc
"hyperdrive": [
	{
		"binding": "HYPERDRIVE",
		"id": "YOUR_REAL_HYPERDRIVE_ID"
	}
]
```

## Worker configuration

Use Worker routes rather than custom-domain records. This avoids the domain-record conflict that occurred during the first deploy.

Expected route config:

```jsonc
"routes": [
	{
		"pattern": "registrociberve.com/*",
		"zone_name": "registrociberve.com"
	},
	{
		"pattern": "www.registrociberve.com/*",
		"zone_name": "registrociberve.com"
	}
]
```

Expected public vars:

```jsonc
"vars": {
	"PUBLIC_TURNSTILE_SITE_KEY": "YOUR_PUBLIC_SITE_KEY",
	"TURNSTILE_ALLOWED_HOSTNAMES": "registrociberve.com,www.registrociberve.com"
}
```

`TURNSTILE_SECRET_KEY` must remain a secret.

## First Worker deploy

Run checks first:

```bash
bun run check
bun run build
```

If the Worker does not exist yet, deploy with a temporary secrets file:

```bash
set -e
set -a
. ./.env
set +a

secret_file="$(mktemp)"
trap 'rm -f "$secret_file"' EXIT
chmod 600 "$secret_file"
printf 'TURNSTILE_SECRET_KEY=%s\n' "$TURNSTILE_SECRET_KEY" > "$secret_file"

bunx wrangler deploy --keep-vars --secrets-file "$secret_file"
```

After the Worker exists, normal deploys can use:

```bash
bun run deploy
```

If route triggers need to be deployed separately:

```bash
bunx wrangler triggers deploy --name registrociberve
```

## Validation

Check deployment status:

```bash
bunx wrangler deployments status
bunx wrangler secret list
bunx wrangler hyperdrive list
bunx wrangler tunnel info TUNNEL_ID
```

Smoke-test the live site:

```bash
curl -I https://registrociberve.com/
curl -I https://www.registrociberve.com/
curl -I https://registrociberve.com/robots.txt
curl -I https://registrociberve.com/api/incidents
```

Expected results:

- Homepage returns `200 text/html`.
- `robots.txt` returns `200 text/plain`.
- `/api/incidents` returns `200 application/json`.
- Report and correction forms reject missing or invalid Turnstile tokens.

## Troubleshooting

### `zsh: event not found`

The password contains `!` or another shell-sensitive character. Quote the full URL:

```bash
DATABASE_URL='postgres://USER:PASSWORD@HOST:5432/registrociberve?sslmode=require'
```

### `pg_dump version mismatch`

Use a PostgreSQL 18 client:

```bash
docker run --rm -i postgres:18-alpine pg_dump "$DATABASE_URL" > registrociberve.sql
```

### Duplicate schema, type, table, or Drizzle migration errors

A full dump was restored into a migrated database. Recreate the database or truncate the app tables, then import a data-only dump that excludes the `drizzle` schema.

### `mtls cannot be used with service_id`

Remove `--sslmode`, mTLS certificate options, CA certificate options, and `--connection-string` from the Hyperdrive create command. TLS verification belongs on the VPC service when `--service-id` is used.

### `Invalid database credentials`

The user, password, or grants are wrong. Confirm that `registrociberve_app` exists, has `CONNECT`, has schema `USAGE`, and can run:

```sql
select count(*) from incidents;
```

### `Network connection timed out`

Cloudflare cannot reach Postgres. Check:

- Tunnel status is `healthy`.
- The connector is running inside Azure.
- The VPC service points to the correct host and port.
- The Azure network path from the connector to Postgres works.
- DNS inside the connector network resolves the Postgres host correctly.

### Required secrets missing on first deploy

Use `--secrets-file` for the first deploy. After the Worker exists, `wrangler secret put TURNSTILE_SECRET_KEY` also works.
