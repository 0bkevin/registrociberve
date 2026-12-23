/** Integration checks against a disposable PostgreSQL database, never production.
 * REGISTRY_TEST_DATABASE_URL=... bun run scripts/check-registry.ts
 * Empty database: tests fresh migration through migration 0015 and all constraints/views.
 * Restored classified database (migration 0014+): tests migration idempotency, view
 * isolation, cross-incident source integrity, and reversible inclusion/exclusion.
 */
import assert from 'node:assert/strict';
import postgres from 'postgres';
import { drizzle } from 'drizzle-orm/postgres-js';
import { migrate } from 'drizzle-orm/postgres-js/migrator';
import { RELATED_REGISTRY_VIEWS, REQUIRED_REGISTRY_VIEWS } from '../src/lib/server/db/registry-views';

const url = process.env.REGISTRY_TEST_DATABASE_URL;
if (!url || !new URL(url).pathname.endsWith('_test')) {
	throw new Error('Provide REGISTRY_TEST_DATABASE_URL pointing to a disposable database ending in _test.');
}
const sql = postgres(url, { max: 1, onnotice: () => {} });

try {
	const [existing] = await sql`
		SELECT
			to_regclass('public.incidents') IS NOT NULL AS present,
			EXISTS (
				SELECT 1 FROM information_schema.columns
				WHERE table_schema = 'public' AND table_name = 'incidents' AND column_name = 'registry_status'
			) AS has_registry_status,
			EXISTS (
				SELECT 1 FROM information_schema.columns
				WHERE table_schema = 'public' AND table_name = 'incidents' AND column_name = 'evidence_level_reason'
			) AS has_classification_model
	`;
	if (existing.present && !existing.has_classification_model) {
		throw new Error(
			'Pre-0014 restored fixtures cannot be replayed directly through docs/incident-registry-decisions.sql after migration 0014 (incidents_evidence_reason_check). Test historical inclusion on a pre-0014 checkout or restore a classified fixture.'
		);
	}

	await migrate(drizzle(sql), { migrationsFolder: './drizzle' });

	if (!existing.present) {
		assert.equal(
			(await sql`SELECT count(*)::int AS n FROM main_registry_incidents`)[0].n,
			0,
			'Fresh migration must not automatically publish records'
		);
	}

	const allViews = await sql`
		SELECT viewname FROM pg_views
		WHERE schemaname = 'public'
			AND (viewname LIKE 'registry_incident_%' OR viewname = 'main_registry_incidents')
		ORDER BY viewname
	`;
	assert.deepEqual(
		allViews.map((v) => String(v.viewname)).sort(),
		[...REQUIRED_REGISTRY_VIEWS].sort(),
		'Public registry views must match REQUIRED_REGISTRY_VIEWS'
	);

	for (const viewname of RELATED_REGISTRY_VIEWS) {
		const [row] = await sql.unsafe(`SELECT count(*)::int AS n FROM ${viewname} r
			JOIN incidents i ON i.id = r.incident_id WHERE i.registry_status <> 'included'`);
		assert.equal(row.n, 0, `${viewname} must not leak non-included records`);
	}

	const [dangling] = await sql`
		SELECT count(*)::int AS n FROM (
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
		) missing
	`;
	assert.equal(dangling.n, 0, 'No dangling or cross-incident source references allowed');

	// Exercise transitions inside a rollback, including brand-new records and
	// evidence/taxonomy rows following their parent immediately on inclusion and exclusion.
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
	// Migration 0015 taxonomy tables follow public scope immediately.
	await sql`INSERT INTO incident_assets (incident_id, asset_type, is_primary, source_id, evidence_location, evidence_quote)
		VALUES ('registry-scope-fixture', 'website', true, 'registry-source-fixture', 'source', 'Fixture evidence')`;
	await sql`INSERT INTO incident_attack_techniques (id, incident_id, attack_id, attack_name, tactic, attack_version, source_id, evidence_quote, confidence_level)
		VALUES ('registry-technique-fixture', 'registry-scope-fixture', 'T1498', 'Network Denial of Service', 'impact', '20.1', 'registry-source-fixture', 'Fixture evidence', 'low')`;
	await sql`INSERT INTO campaigns (id, name, description) VALUES ('registry-campaign-fixture', 'Fixture Campaign', 'Fixture description')`;
	await sql`INSERT INTO incident_campaigns (incident_id, campaign_id, source_id, evidence_quote)
		VALUES ('registry-scope-fixture', 'registry-campaign-fixture', 'registry-source-fixture', 'Fixture evidence')`;
	// Migration 0016: an amount needs its quote, and follows public scope.
	await sql`SAVEPOINT unquoted_figure`;
	await assert.rejects(sql`INSERT INTO incident_exposure_figures (incident_id, basis, unit, amount, evidence_location, evidence_quote)
		VALUES ('registry-scope-fixture', 'claimed', 'records', 1000, 'description', ' ')`, /incident_exposure_figures_quote_check/);
	await sql`ROLLBACK TO SAVEPOINT unquoted_figure`;
	await sql`INSERT INTO incident_exposure_figures (incident_id, basis, unit, amount, source_id, evidence_location, evidence_quote)
		VALUES ('registry-scope-fixture', 'claimed', 'records', 1000, 'registry-source-fixture', 'source', '1,000 records')`;
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_exposure_figures WHERE incident_id = 'registry-scope-fixture'`)[0].n, 1);
	assert.equal((await sql`SELECT count(*)::int AS n FROM main_registry_incidents WHERE id = 'registry-scope-fixture'`)[0].n, 1);
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_evidence_sources WHERE id = 'registry-source-fixture'`)[0].n, 1);
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_assets WHERE incident_id = 'registry-scope-fixture'`)[0].n, 1);
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_attack_techniques WHERE id = 'registry-technique-fixture'`)[0].n, 1);
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_campaigns WHERE incident_id = 'registry-scope-fixture'`)[0].n, 1);
	await sql`UPDATE incidents SET registry_status = 'excluded', registry_reason_code = 'outside_scope' WHERE id = 'registry-scope-fixture'`;
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_evidence_sources WHERE id = 'registry-source-fixture'`)[0].n, 0);
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_assets WHERE incident_id = 'registry-scope-fixture'`)[0].n, 0);
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_attack_techniques WHERE id = 'registry-technique-fixture'`)[0].n, 0);
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_campaigns WHERE incident_id = 'registry-scope-fixture'`)[0].n, 0);
	assert.equal((await sql`SELECT count(*)::int AS n FROM registry_incident_exposure_figures WHERE incident_id = 'registry-scope-fixture'`)[0].n, 0);
	assert.equal((await sql`SELECT count(*)::int AS n FROM incident_evidence_sources WHERE id = 'registry-source-fixture'`)[0].n, 1);
	await sql`ROLLBACK`;
	console.log(`PASS: all ${RELATED_REGISTRY_VIEWS.length} related scopes, pending-by-default, decision/classification/taxonomy constraints, reversible inclusion and evidence preservation.`);
} finally {
	await sql.end();
}
