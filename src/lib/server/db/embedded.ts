import { PGlite } from '@electric-sql/pglite';
import { drizzle } from 'drizzle-orm/pglite';

import { embeddedDatabaseSnapshot } from './snapshot.generated';
import { REQUIRED_TAXONOMY_VIEWS } from './registry-views';
import * as schema from './schema';

type SqlQuery = Parameters<ReturnType<typeof drizzle>['execute']>[0];

let databasePromise: ReturnType<typeof createDatabase> | undefined;

async function createDatabase() {
	if (!embeddedDatabaseSnapshot) {
		throw new Error('The embedded database snapshot was not prepared before build.');
	}

	const bytes = Buffer.from(embeddedDatabaseSnapshot, 'base64');
	const archive = new Blob([bytes], { type: 'application/gzip' });
	const client = await PGlite.create(undefined, { loadDataDir: archive });
	await client.exec('SET search_path TO public, drizzle');
	// Never serve this release against a pre-inclusion snapshot. Migrations are
	// applied to the reviewed source before snapshot generation, not at runtime.
	const taxonomyChecks = REQUIRED_TAXONOMY_VIEWS.map(
		(view) => `to_regclass('public.${view}') IS NOT NULL`
	).join(' AND ');
	const { rows } = await client.query<{ ready: boolean; classified: boolean; aligned: boolean }>(`
		SELECT
			to_regclass('public.main_registry_incidents') IS NOT NULL AS ready,
			EXISTS (
				SELECT 1 FROM information_schema.columns
				WHERE table_schema = 'public' AND table_name = 'main_registry_incidents' AND column_name = 'evidence_level'
			) AS classified,
			(${taxonomyChecks}) AS aligned
	`);
	if (!rows[0]?.ready) {
		await client.close();
		throw new Error('The embedded snapshot predates registry inclusion. Rebuild it from the reviewed database after migration 0010 and the approved decisions.');
	}
	if (!rows[0]?.classified) {
		await client.close();
		throw new Error('The embedded snapshot predates the classification model. Prepare it with docs/incident-classification-20261104/prepare-snapshot.ts (migration 0014).');
	}
	if (!rows[0]?.aligned) {
		await client.close();
		throw new Error('The embedded snapshot predates the taxonomy alignment. Prepare it with docs/incident-taxonomy-alignment-20261219/prepare-snapshot.ts (migration 0015).');
	}

	return drizzle(client, { schema });
}

function database() {
	databasePromise ??= createDatabase();
	return databasePromise;
}

export function createEmbeddedDb() {
	return {
		execute: async <TRow extends Record<string, unknown>>(query: SqlQuery) => {
			const result = await (await database()).execute<TRow>(query);
			return result.rows;
		},
		insert: (table: Parameters<ReturnType<typeof drizzle>['insert']>[0]) => ({
			values: async (values: Record<string, unknown> | Record<string, unknown>[]) =>
				(await database()).insert(table).values(values)
		})
	};
}
