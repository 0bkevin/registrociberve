/** Read-only comparison of the embedded snapshot with a PostgreSQL test restore. */
import assert from 'node:assert/strict';
import postgres from 'postgres';
import { PGlite } from '@electric-sql/pglite';
import { embeddedDatabaseSnapshot } from '../src/lib/server/db/snapshot.generated';
import { REQUIRED_REGISTRY_VIEWS } from '../src/lib/server/db/registry-views';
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
	const actualViewNames = views.map((v) => String(v.viewname)).sort();
	const expectedViewNames = [...REQUIRED_REGISTRY_VIEWS].sort();
	assert.deepEqual(actualViewNames, expectedViewNames, 'PostgreSQL registry views must match REQUIRED_REGISTRY_VIEWS');

	const embeddedViews = await embedded.query<{ viewname: string }>(
		`SELECT viewname FROM pg_views WHERE schemaname = 'public'
		AND (viewname LIKE 'registry_incident_%' OR viewname = 'main_registry_incidents') ORDER BY viewname`
	);
	assert.deepEqual(
		embeddedViews.rows.map((v) => v.viewname).sort(),
		expectedViewNames,
		'Embedded snapshot registry views must match REQUIRED_REGISTRY_VIEWS'
	);

	const tableNames = Object.keys(manifest.tables);
	for (const relation of [...tableNames, ...actualViewNames]) {
		assert.match(relation, /^[a-z_]+$/);
		const query = `SELECT count(*)::int AS n,
			md5(COALESCE(string_agg(to_jsonb(r)::text, E'\\n' ORDER BY to_jsonb(r)::text COLLATE "C"), '')) AS hash
			FROM ${relation} r`;
		const [pg] = await sql.unsafe(query);
		const { rows: [snapshot] } = await embedded.query(query);
		assert.deepEqual(snapshot, { ...pg }, `${relation}: embedded snapshot must match PostgreSQL canonically`);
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
		UNION ALL
		SELECT ia.source_id FROM incident_assets ia LEFT JOIN incident_evidence_sources e
			ON e.id = ia.source_id AND e.incident_id = ia.incident_id WHERE ia.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT it.source_id FROM incident_attack_techniques it LEFT JOIN incident_evidence_sources e
			ON e.id = it.source_id AND e.incident_id = it.incident_id WHERE it.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT ic.source_id FROM incident_campaigns ic LEFT JOIN incident_evidence_sources e
			ON e.id = ic.source_id AND e.incident_id = ic.incident_id WHERE ic.source_id IS NOT NULL AND e.id IS NULL
	) missing`;
	assert.equal((await sql.unsafe(integrity))[0].n, 0);
	assert.equal((await embedded.query<{ n: number }>(integrity)).rows[0].n, 0);
	console.log(`PASS: all ${tableNames.length} tables and ${actualViewNames.length} registry views match PostgreSQL canonically; no dangling/cross-incident evidence references.`);
} finally {
	await sql.end();
	await embedded.close();
}
