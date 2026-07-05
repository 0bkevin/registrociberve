import { drizzle } from 'drizzle-orm/postgres-js';

import * as schema from './schema';
import { createSql } from './runtime';

export function createDb(platform?: App.Platform | null) {
	const sql = createSql(platform, { max: 1 });
	return { db: drizzle(sql, { schema }), sql };
}

export { schema };
