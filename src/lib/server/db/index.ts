import { drizzle } from 'drizzle-orm/postgres-js';
import { sql as dbSql, type SQL } from 'drizzle-orm';

import * as schema from './schema';
import { createEmbeddedDb } from './embedded';
import { createSql, usesEmbeddedDatabase } from './runtime';

export function createDb(platform?: App.Platform | null) {
	if (usesEmbeddedDatabase()) {
		return {
			db: createEmbeddedDb() as unknown as ReturnType<typeof drizzle>,
			sql: { end: async () => undefined }
		};
	}

	const sql = createSql(platform, { max: 1 });
	return { db: drizzle(sql, { schema }), sql };
}

export { dbSql };
export type { SQL as DbSql };
export { schema };
