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

Once you've created a project and installed dependencies with `npm install` (or `pnpm install` or `yarn`), start a development server:

```sh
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
