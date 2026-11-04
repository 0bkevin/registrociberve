import { PGlite } from '@electric-sql/pglite';
import { drizzle } from 'drizzle-orm/pglite';

import { embeddedDatabaseSnapshot } from './snapshot.generated';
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
	const { rows } = await client.query<{ ready: boolean }>(
		"SELECT to_regclass('public.main_registry_incidents') IS NOT NULL AS ready"
	);
	if (!rows[0]?.ready) {
		await client.close();
		throw new Error('The embedded snapshot predates registry inclusion. Rebuild it from the reviewed database after migration 0010 and the approved decisions.');
	}

	return drizzle(client, { schema });
}

function database() {
	// A failed load (e.g. memory pressure while unpacking the snapshot) must not
	// be memoized, or every later request would fail until the process restarts.
	databasePromise ??= createDatabase().catch((cause) => {
		databasePromise = undefined;
		throw cause;
	});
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
