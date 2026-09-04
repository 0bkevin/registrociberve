# sv

Everything you need to build a Svelte project, powered by [`sv`](https://github.com/sveltejs/cli).

## Creating a project

If you're seeing this, you've probably already done this step. Congrats!

```sh
# create a new project
npx sv create my-app
```

To recreate this project with the same configuration:

```sh
# recreate this project
bun x sv@0.15.2 create --template minimal --types ts --add tailwindcss="plugins:none" --install bun .
```

## Developing

Install dependencies with Bun, then start a development server:

```sh
bun install
bun run dev

# or start the server and open the app in a new browser tab
bun run dev -- --open
```

## Database

This project includes a local PostgreSQL database powered by Docker Compose.

```sh
cp .env.example .env
bun run db:up
```

The local connection string is:

```sh
postgres://registrociberve:registrociberve_dev_password@localhost:5432/registrociberve
```

Useful commands:

```sh
bun run db:logs
bun run db:psql
bun run db:down
```

## Translations

Database free-text fields are kept in Spanish as the source language. English
text is stored in `record_translations` and read by the app when `lang=en`.

```sh
# Preview the fields that would be normalized to Spanish.
bun run translate:db:to-es -- --dry-run

# Translate source fields in place to Spanish.
bun run translate:db:to-es

# Fill Spanish-to-English rows in record_translations.
bun run translate:db:en
```

For production, start with `--limit 20`. Long runs print update progress every
100 fields by default; use `--update-progress 25` for more frequent output.
English translation rows are saved in DB chunks of 1,000 rows by default; use
`--db-batch-size 500` if the production database or network is sensitive.

The default script provider is OpenAI via `OPENAI_API_KEY`. You can also set:

```sh
TRANSLATION_PROVIDER=google
GOOGLE_TRANSLATE_API_KEY=...

TRANSLATION_PROVIDER=deepl
DEEPL_API_KEY=...
DEEPL_API_URL=https://api-free.deepl.com
```

`TRANSLATION_PROVIDER=libretranslate` with `LIBRETRANSLATE_URL` is still
available for a self-hosted translation service.

## Building

To create a production version of your app:

```sh
bun run build
```

You can preview the production build with `bun run preview`.

## Deployment

This app is configured for Cloudflare Workers with Azure PostgreSQL through
Cloudflare Hyperdrive.

```sh
bun run build
bun run cf:dev
```

See [docs/deployment/cloudflare-azure-postgres.md](docs/deployment/cloudflare-azure-postgres.md)
for Azure B2s provisioning, Hyperdrive, Turnstile, Cloudflare WAF, and budget
alerts.
