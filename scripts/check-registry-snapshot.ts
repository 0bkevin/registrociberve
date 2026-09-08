/** Read-only comparison of the embedded snapshot with a PostgreSQL test restore. */
import assert from 'node:assert/strict';
import postgres from 'postgres';
import { PGlite } from '@electric-sql/pglite';
import { embeddedDatabaseSnapshot } from '../src/lib/server/db/snapshot.generated';
import manifest from '../docs/incident-registry-counts.json';

const url = process.env.REGISTRY_TEST_DATABASE_URL;
if (!url || !new URL(url).pathname.endsWith('_test')) throw new Error('Use REGISTRY_TEST_DATABASE_URL with a disposable _test database');
const sql = postgres(url, { max: 1 });
const embedded = await PGlite.create(undefined, {
	loadDataDir: new Blob([Buffer.from(embeddedDatabaseSnapshot, 'base64')])
});
try {
	await sql`SET TIME ZONE 'UTC'`;
	await embedded.exec("SET TIME ZONE 'UTC'");
	const views = await sql`SELECT viewname FROM pg_views WHERE schemaname = 'public'
		AND (viewname LIKE 'registry_incident_%' OR viewname = 'main_registry_incidents') ORDER BY viewname`;
	assert.equal(views.length, 13);
	for (const table of [...Object.keys(manifest.tables), ...views.map(v => v.viewname)]) {
		assert.match(table, /^[a-z_]+$/);
		const query = `SELECT count(*)::int AS n,
			md5(COALESCE(string_agg(to_jsonb(r)::text, E'\\n' ORDER BY to_jsonb(r)::text COLLATE "C"), '')) AS hash
			FROM ${table} r`;
		const [pg] = await sql.unsafe(query);
		const { rows: [snapshot] } = await embedded.query(query);
		assert.deepEqual(snapshot, { ...pg }, `${table}: embedded snapshot must match PostgreSQL canonically`);
	}
	const integrity = `SELECT count(*)::int AS n FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e
			ON e.id = c.source_id AND e.incident_id = c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e
			ON e.id = v.source_id AND e.incident_id = v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e
			ON e.id = a.claim_source_id AND e.incident_id = a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) missing`;
	assert.equal((await sql.unsafe(integrity))[0].n, 0);
	assert.equal((await embedded.query<{n:number}>(integrity)).rows[0].n, 0);
	console.log('PASS: all 16 tables and 13 registry views match PostgreSQL canonically; no dangling/cross-incident evidence references.');
} finally {
	await sql.end();
	await embedded.close();
}
