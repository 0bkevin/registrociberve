import { env } from '$env/dynamic/private';
import postgres from 'postgres';

type SqlOptions = NonNullable<Parameters<typeof postgres>[1]>;

const DEFAULT_SQL_OPTIONS: SqlOptions = {
	max: 1,
	fetch_types: false,
	prepare: true
};

class MissingDatabaseConnectionError extends Error {
	constructor() {
		super('The embedded database snapshot or DATABASE_URL is not configured.');
		this.name = 'MissingDatabaseConnectionError';
	}
}

function databaseConnectionString(platform?: App.Platform | null) {
	return (
		platform?.env?.DATABASE_URL?.trim() ||
		env.DATABASE_URL?.trim() ||
		''
	);
}

export function usesEmbeddedDatabase() {
	return env.APPWRITE_EMBEDDED_DATABASE?.trim().toLowerCase() === 'on';
}

export function hasDatabaseConnection(platform?: App.Platform | null) {
	return usesEmbeddedDatabase() || databaseConnectionString(platform).length > 0;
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
