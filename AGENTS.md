# Repository Guidelines

## Project Structure & Module Organization

This is a SvelteKit app using TypeScript, Vite, Tailwind CSS, and shadcn-svelte.

- `src/routes/` contains routed Svelte pages and route-level styles.
- `src/lib/` holds reusable code. UI primitives live in `src/lib/components/ui/`, helpers in `src/lib/utils.ts`, and library assets in `src/lib/assets/`.
- `static/` contains public files served as-is.
- `docker/postgres/init/` contains PostgreSQL initialization SQL for Docker Compose.
- Root config lives in `svelte.config.js`, `vite.config.ts`, `tsconfig.json`, `components.json`, and `.env.example`.

## Build, Test, and Development Commands

Use Bun for package scripts because this repo includes `bun.lock`.

- `bun run dev` starts the local Vite development server.
- `bun run build` creates a production build.
- `bun run preview` serves the built app locally for smoke testing.
- `bun run check` runs SvelteKit sync and `svelte-check`.
- `bun run check:watch` runs type/component checks continuously.
- `cp .env.example .env && bun run db:up` prepares local config and starts PostgreSQL.
- `bun run db:logs`, `bun run db:psql`, and `bun run db:down` inspect, connect to, and stop the database.

## Coding Style & Naming Conventions

Use TypeScript and Svelte 5 runes mode for project code. Match existing formatting: tabs for indentation in Svelte, TypeScript, JavaScript, JSON, and CSS files. Use PascalCase for Svelte components, camelCase for functions/variables, and lowercase route directories. Prefer shadcn-svelte primitives from `src/lib/components/ui/` and Tailwind utilities before custom CSS.

## Testing Guidelines

There is no dedicated unit or end-to-end test suite yet. Run `bun run check` before opening a PR and `bun run build` for routing, configuration, or dependency changes. When adding tests, colocate them near the covered code or use `tests/`, and name files by subject, such as `incident-card.test.ts`.

## Commit & Pull Request Guidelines

The current history uses short, imperative messages such as `build - initial commit with first page added`. Keep commits concise and descriptive, using a prefix when it clarifies scope, for example `ui - add incident timeline filters`.

Pull requests should include a summary, validation commands run, linked issue or task when applicable, and screenshots for visual UI changes. Note database or environment changes explicitly.

## Security & Configuration Tips

Do not commit `.env` files or real credentials. Keep local secrets derived from `.env.example`. Treat incident source URLs and cybersecurity records as user-facing evidence: preserve provenance fields and avoid unsupported claims.
