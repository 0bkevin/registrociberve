/** Integration checks against a disposable PostgreSQL database, never production.
 * REGISTRY_TEST_DATABASE_URL=... bun run scripts/check-registry.ts
 * Empty database: tests fresh migration. Restored reviewed database: also tests
 * the explicit decisions, evidence preservation, scopes and repeat protection.
 */
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import postgres from 'postgres';
import { drizzle } from 'drizzle-orm/postgres-js';
import { migrate } from 'drizzle-orm/postgres-js/migrator';

const url = process.env.REGISTRY_TEST_DATABASE_URL;
if (!url || !new URL(url).pathname.endsWith('_test')) {
	throw new Error('Provide REGISTRY_TEST_DATABASE_URL pointing to a disposable database ending in _test.');
}
const sql = postgres(url, { max: 1, onnotice: () => {} });
const excluded = [
	'ZOwEqnbK63nHE7LiUxpR8', 'TOOkbj2cZAwK894SMniaH', 'S0g7rEt8ONiUsG1p7zbUn',
	'IUeoBfj5zimDjHx88totF', 'GnyVTR6fkOJCKE2zgnFtE', 'esZJ-HeGTrF-4CoKzRqjS'
];
const pending = ['KMOTtP5b7zIPSWQwOa2uP', '8pTQQTWU42StNDDDoTFqd'];
const children = [
	'incident_evidence_sources', 'incident_date_summaries', 'incident_chronology_events',
	'incident_victims', 'incident_attackers', 'incident_classifications', 'incident_vectors',
	'incident_impacts', 'incident_severity_assessments', 'incident_verifications',
	'victims', 'attackers', 'record_translations'
];

async function fingerprint(table: string) {
	const [row] = await sql.unsafe(`SELECT count(*)::int AS n,
		md5(COALESCE(string_agg(to_jsonb(r)::text, E'\\n' ORDER BY to_jsonb(r)::text), '')) AS hash
		FROM ${table} r ${table === 'record_translations' ? "WHERE id NOT LIKE 'registry-decision-reason-%'" : ''}`);
	return row;
}

try {
	const [existing] = await sql`SELECT to_regclass('public.incidents') IS NOT NULL AS present`;
	const before = new Map<string, unknown>();
	if (existing.present) {
		for (const table of children) before.set(table, await fingerprint(table));
		assert.equal((await sql`SELECT count(*)::int AS n FROM incidents`)[0].n, 360);
	}
	await migrate(drizzle(sql), { migrationsFolder: './drizzle' });
	assert.equal((await sql`SELECT count(*)::int AS n FROM main_registry_incidents`)[0].n, 0,
		'Migration must not automatically publish existing records');
	if (existing.present) {
		const decisions = await readFile('docs/incident-registry-decisions.sql', 'utf8');
		await sql.unsafe(decisions);
		const rows = await sql`SELECT registry_status, count(*)::int AS n FROM incidents GROUP BY registry_status`;
		assert.deepEqual(Object.fromEntries(rows.map(r => [r.registry_status, r.n])), {
			included: 352, pending_verification: 2, excluded: 6
		});
		for (const id of excluded) assert.equal((await sql`SELECT registry_status FROM incidents WHERE id = ${id}`)[0].registry_status, 'excluded');
		for (const id of pending) assert.equal((await sql`SELECT registry_status FROM incidents WHERE id = ${id}`)[0].registry_status, 'pending_verification');
		for (const table of children) assert.deepEqual(await fingerprint(table), before.get(table), `${table} must be preserved byte-for-byte canonically`);
		assert.equal((await sql`SELECT count(*)::int AS n FROM record_translations WHERE id LIKE 'registry-decision-reason-%'`)[0].n, 8);
		await assert.rejects(sql.unsafe(decisions), /Existing registry decisions found/);
		await sql`ROLLBACK`;
		console.log('PASS: 352 included / 6 excluded / 2 pending; all evidence and related rows preserved; repeat application rejected.');
	}
	const views = await sql`SELECT viewname FROM pg_views WHERE schemaname = 'public' AND viewname LIKE 'registry_incident_%'`;
	assert.equal(views.length, 12);
	for (const { viewname } of views) {
		const [row] = await sql.unsafe(`SELECT count(*)::int AS n FROM ${viewname} r
			JOIN incidents i ON i.id = r.incident_id WHERE i.registry_status <> 'included'`);
		assert.equal(row.n, 0, `${viewname} must not leak non-included records`);
	}
	// Exercise transitions inside a rollback, including brand-new records and
	// evidence following their parent immediately on both inclusion and exclusion.
	await sql`BEGIN`;
	await sql`INSERT INTO incidents (id, title) VALUES ('registry-scope-fixture', 'Registry fixture')`;
	assert.equal((await sql`SELECT registry_status FROM incidents WHERE id = 'registry-scope-fixture'`)[0].registry_status, 'pending_verification');
	assert.equal((await sql`SELECT count(*)::int AS n FROM main_registry_incidents WHERE id = 'registry-scope-fixture'`)[0].n, 0);
	await sql`INSERT INTO incident_evidence_sources (id, incident_id, display_order, title)
		VALUES ('registry-source-fixture', 'registry-scope-fixture', 1, 'Fixture evidence')`;
	await sql`SAVEPOINT invalid_decision`;
	await assert.rejects(sql`UPDATE incidents SET registry_status = 'included', evidence_level_reason = 'Test evidence reason'
		WHERE id = 'registry-scope-fixture'`, /incidents_registry_decision_check/);
	await sql`ROLLBACK TO SAVEPOINT invalid_decision`;
	// Migration 0014: a published record must explain its evidence level.
	await sql`SAVEPOINT missing_evidence_reason`;
	await assert.rejects(sql`UPDATE incidents SET registry_status = 'included', registry_reason_code = 'registry_criteria_met',
		registry_reason = 'Test decision', registry_decided_at = now(), registry_decided_by = 'integration test'
		WHERE id = 'registry-scope-fixture'`, /incidents_evidence_reason_check/);
	await sql`ROLLBACK TO SAVEPOINT missing_evidence_reason`;
	await sql`UPDATE incidents SET registry_status = 'included', registry_reason_code = 'registry_criteria_met',
		registry_reason = 'Test decision', registry_decided_at = now(), registry_decided_by = 'integration test',
		evidence_level_reason = 'Test evidence reason'
		WHERE id = 'registry-scope-fixture'`;
	// Only official RSIT class/type pairs, and claim-only attribution stays low confidence.
	await sql`SAVEPOINT invalid_rsit`;
	await assert.rejects(sql`INSERT INTO incident_classifications (id, incident_id, category, subcategory)
		VALUES ('registry-classification-fixture', 'registry-scope-fixture', 'availability', 'unverified_ddos_claim')`,
		/incident_classifications_rsit_pair_check/);
	await sql`ROLLBACK TO SAVEPOINT invalid_rsit`;
	await sql`INSERT INTO incident_classifications (id, incident_id, category, subcategory, is_primary)
		VALUES ('registry-classification-fixture', 'registry-scope-fixture', 'availability', 'ddos', true)`;
	await sql`INSERT INTO attackers (id, name) VALUES ('registry-attacker-fixture', 'Fixture actor')`;
	await sql`SAVEPOINT invalid_attribution`;
	await assert.rejects(sql`INSERT INTO incident_attackers (incident_id, attacker_id, incident_role, attribution_basis, attribution_confidence)
		VALUES ('registry-scope-fixture', 'registry-attacker-fixture', 'perpetrator', 'actor_claim', 'medium')`,
		/incident_attackers_attribution_check/);
	await sql`ROLLBACK TO SAVEPOINT invalid_attribution`;
	await sql`INSERT INTO incident_attackers (incident_id, attacker_id, incident_role, attribution_basis, attribution_confidence)
		VALUES ('registry-scope-fixture', 'registry-attacker-fixture', 'perpetrator', 'actor_claim', 'low')`;
	assert.equal((await sql`SELECT count(*)::int AS n FROM main_registry_incidents WHERE id = 'registry-scope-fixture'`)[0].n, 1);
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_evidence_sources WHERE id = 'registry-source-fixture'`)[0].n, 1);
	await sql`UPDATE incidents SET registry_status = 'excluded', registry_reason_code = 'outside_scope' WHERE id = 'registry-scope-fixture'`;
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_evidence_sources WHERE id = 'registry-source-fixture'`)[0].n, 0);
	assert.equal((await sql`SELECT count(*)::int AS n FROM incident_evidence_sources WHERE id = 'registry-source-fixture'`)[0].n, 1);
	await sql`ROLLBACK`;
	console.log('PASS: all 12 related scopes, pending-by-default, decision and classification constraints, reversible inclusion and evidence preservation.');
} finally {
	await sql.end();
}
