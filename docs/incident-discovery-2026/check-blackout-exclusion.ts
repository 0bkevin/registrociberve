/** Read-only comparison against the preserved pre-amendment clean restore. */
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import manifest from './scope-counts-20260908.json';
const before = 'incident_registry_scope_followup_restore_20260908_test';
const after = 'incident_registry_scope_followup_20260908_test';
function query(db: string, sql: string) {
	return execFileSync('docker', ['exec', 'registrociberve-incident-audit', 'psql', '-XqAt',
		'-v', 'ON_ERROR_STOP=1', '-U', 'postgres', '-d', db, '-c', sql],
		{ encoding: 'utf8', maxBuffer: 32 * 1024 * 1024 }).trim();
}
for (const table of Object.keys(manifest.tables)) {
	assert.match(table, /^[a-z_]+$/);
	const sql = `SELECT jsonb_agg(to_jsonb(r) ORDER BY COALESCE(to_jsonb(r)->>'id', to_jsonb(r)::text) COLLATE "C") FROM ${table} r`;
	const oldRows = JSON.parse(query(before, sql) || '[]');
	const newRows = JSON.parse(query(after, sql) || '[]');
	assert.equal(newRows.length, oldRows.length);
	let changes = 0;
	for (let n = 0; n < oldRows.length; n++) {
		const a = oldRows[n], b = newRows[n];
		assert.equal(a.id, b.id);
		if (JSON.stringify(a) === JSON.stringify(b)) continue;
		changes++;
		const fields = table === 'incidents' && a.id === 'VJP6uzzISiTQmDVWfIijq'
			? ['registry_status', 'registry_reason_code', 'registry_reason', 'registry_decided_at', 'registry_decided_by', 'updated_at']
			: table === 'record_translations' && a.id === 'scope-review-20260908-reason-VJP6uzzISiTQmDVWfIijq'
				? ['source_text', 'source_hash', 'translated_text', 'updated_at'] : [];
		for (const field of fields) { delete a[field]; delete b[field]; }
		assert.deepEqual(b, a, `${table}: unexpected change`);
	}
	assert.equal(changes, ['incidents', 'record_translations'].includes(table) ? 1 : 0);
}
assert.equal(query(after, `SELECT string_agg(registry_status || ':' || n, ',' ORDER BY registry_status::text COLLATE "C")
	FROM (SELECT registry_status, count(*) n FROM incidents GROUP BY registry_status) s`),
	'excluded:10,included:347,pending_verification:3');
assert.equal(query(after, `SELECT count(*) FROM incident_evidence_sources WHERE incident_id='VJP6uzzISiTQmDVWfIijq'`), '8');
assert.equal(query(after, `SELECT count(*) FROM record_translations t JOIN incidents i ON i.id=t.record_id
	WHERE t.id='scope-review-20260908-reason-VJP6uzzISiTQmDVWfIijq'
	AND t.source_text=i.registry_reason AND t.source_hash=encode(sha256(convert_to(i.registry_reason,'UTF8')),'hex')`), '1');
console.log('PASS: one disposition and its English explanation changed; all other rows preserved across 16 tables; 347 included/3 pending/10 excluded; all eight blackout sources retained.');
