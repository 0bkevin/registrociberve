import { env } from '$env/dynamic/private';
import postgres from 'postgres';

export type Sql = ReturnType<typeof postgres>;
export type SqlOptions = NonNullable<Parameters<typeof postgres>[1]>;

const DEFAULT_SQL_OPTIONS: SqlOptions = {
	max: 1,
	fetch_types: false,
	prepare: true
};

export class MissingDatabaseConnectionError extends Error {
	constructor() {
		super('DATABASE_URL or HYPERDRIVE binding is not configured.');
		this.name = 'MissingDatabaseConnectionError';
	}
}

export function databaseConnectionString(platform?: App.Platform | null) {
	return (
		platform?.env?.HYPERDRIVE?.connectionString?.trim() ||
		platform?.env?.DATABASE_URL?.trim() ||
		env.DATABASE_URL?.trim() ||
		''
	);
}

export function hasDatabaseConnection(platform?: App.Platform | null) {
	return databaseConnectionString(platform).length > 0;
}

export function createSql(platform?: App.Platform | null, options: SqlOptions = {}) {
	const connectionString = databaseConnectionString(platform);

	if (!connectionString) {
		throw new MissingDatabaseConnectionError();
	}

	return postgres(connectionString, {
		...DEFAULT_SQL_OPTIONS,
		...options
	});
}
