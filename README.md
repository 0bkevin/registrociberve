<img src="static/brand/favicon.svg" width="64" height="64" alt="" />

# RegistroCiberVE

Registro público de incidentes de ciberseguridad relacionados con Venezuela. La
aplicación usa SvelteKit, TypeScript, Tailwind CSS, PostgreSQL para desarrollo y
Appwrite para producción.

Bun is the only supported package manager for this repository. Keep the
committed `bun.lock` in sync and use `bun install`, `bun run ...`, and `bunx ...`
for project commands.

## Licencia y cita

Los datos se publican con licencia [CC BY 4.0](LICENSE-DATA.md); el código no
tiene una licencia abierta. Para citar el registro, usa
[CITATION.cff](CITATION.cff).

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

## Building

To create a production version of your app:

```sh
bun run build
```

You can preview the production build with `bun run preview`.

## Production deployment

Production runs as an SSR Appwrite Site. Its read-only PostgreSQL snapshot is
embedded with PGlite, while new incident submissions and correction reports are
written privately to Appwrite TablesDB. The source dump and runtime snapshot are
stored in an encrypted Appwrite Storage bucket.

```sh
bun run deploy
```

See [docs/deployment/appwrite.md](docs/deployment/appwrite.md) for the resource
IDs, snapshot refresh procedure, validation checklist, and cost controls.
