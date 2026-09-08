/** Read-only validation of this specific local scope correction and clean restore.
 * Run from any directory with Bun; uses only named local Docker test databases.
 * No environment credentials, migrations, DML, exports or network research.
 */
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import manifest from './scope-counts-20260908.json';

const baseline = 'incident_registry_restore_test';
const reviewed = 'incident_registry_scope_followup_20260908_test';
const restored = 'incident_registry_scope_followup_restore_20260908_test';
const targets = new Set([
	'OsFmNS2GkwW0_LCeDJBr9', '3P32wC-JM5wnfqAxAuFJI', 'VJP6uzzISiTQmDVWfIijq',
	'qpev-false-copyright-restriction-2023-03-04', 'Dk8gkWRnjcpCqNnuRGQ7d'
]);

function query(database: string, sql: string) {
	assert.ok([baseline, reviewed, restored].includes(database));
	return execFileSync('docker', ['exec', 'registrociberve-incident-audit', 'psql',
		'-XqAt', '-v', 'ON_ERROR_STOP=1', '-U', 'postgres', '-d', database, '-c', sql
	], { encoding: 'utf8', maxBuffer: 32 * 1024 * 1024 }).trim();
}

const viewNames = query(reviewed, `SELECT viewname FROM pg_views WHERE schemaname='public'
	AND (viewname = 'main_registry_incidents' OR viewname LIKE 'registry_incident_%') ORDER BY viewname`).split('\n');
assert.equal(viewNames.length, 13);
for (const table of [...Object.keys(manifest.tables), ...viewNames]) {
	assert.match(table, /^[a-z_]+$/);
	const sql = `SELECT count(*), md5(COALESCE(string_agg(to_jsonb(r)::text, chr(10)
		ORDER BY to_jsonb(r)::text COLLATE "C"), '')) FROM ${table} r`;
	const live = query(reviewed, sql);
	assert.equal(query(restored, sql), live, `${table}: clean restore differs`);
	if (table in manifest.tables) {
		assert.equal(Number(live.split('|')[0]), manifest.tables[table as keyof typeof manifest.tables]);
	}
	if (!['incidents', 'record_translations', 'incident_evidence_sources'].includes(table)
		&& table in manifest.tables) assert.equal(query(baseline, sql), live, `${table}: protected data changed`);
}

function rows(database: string, table: string): Record<string, unknown>[] {
	assert.ok(['incidents', 'incident_evidence_sources', 'record_translations'].includes(table));
	return JSON.parse(query(database, `SELECT jsonb_agg(to_jsonb(r) ORDER BY id) FROM ${table} r`));
}
function omit(row: Record<string, unknown>, keys: string[]) {
	return Object.fromEntries(Object.entries(row).filter(([key]) => !keys.includes(key)));
}

for (const table of ['incidents', 'incident_evidence_sources']) {
	const previous = rows(baseline, table), current = rows(reviewed, table);
	assert.equal(current.length, previous.length);
	let changed = 0;
	for (let n = 0; n < previous.length; n++) {
		const before = previous[n], after = current[n];
		assert.equal(before.id, after.id);
		if (JSON.stringify(before) !== JSON.stringify(after)) changed++;
		const permitted = table === 'incidents' && targets.has(String(before.id))
			? ['registry_status', 'registry_reason_code', 'registry_reason', 'registry_decided_at', 'registry_decided_by', 'updated_at']
			: table === 'incident_evidence_sources' && before.id === 'G-0kxWVw8o6vHUFN7ASKT'
				? ['url', 'traceability', 'accessed_at', 'accessed_at_raw', 'updated_at'] : [];
		assert.deepEqual(omit(after, permitted), omit(before, permitted), `${table}/${before.id}: unauthorized field change`);
	}
	assert.equal(changed, table === 'incidents' ? 5 : 1);
}

const translations = new Map(rows(reviewed, 'record_translations').map(row => [row.id, row]));
for (const row of rows(baseline, 'record_translations')) assert.deepEqual(translations.get(row.id), row);
const added = [...translations.values()].filter(row => String(row.id).startsWith('scope-review-20260908-reason-'));
assert.equal(added.length, 5);
assert.deepEqual(new Set(added.map(row => String(row.record_id))), targets);
assert.equal(query(reviewed, `SELECT count(*) FROM record_translations t JOIN incidents i ON i.id=t.record_id
	WHERE t.id LIKE 'scope-review-20260908-reason-%' AND t.source_text=i.registry_reason
	AND t.source_hash=encode(sha256(convert_to(i.registry_reason,'UTF8')),'hex')`), '5');

const statusCounts = JSON.parse(query(reviewed, `SELECT jsonb_object_agg(registry_status,n)
	FROM (SELECT registry_status,count(*) AS n FROM incidents GROUP BY registry_status) s`));
assert.deepEqual(statusCounts, manifest.registryStatuses);
const publicScope = JSON.parse(query(reviewed, `SELECT jsonb_build_object(
	'incidents',(SELECT count(*) FROM main_registry_incidents),
	'sources',(SELECT count(*) FROM registry_incident_evidence_sources),
	'events',(SELECT count(*) FROM registry_incident_chronology_events),
	'victims',(SELECT count(DISTINCT victim_id) FROM registry_incident_victims),
	'attackers',(SELECT count(DISTINCT attacker_id) FROM registry_incident_attackers))`));
assert.deepEqual(publicScope, manifest.publicScope);
assert.equal(query(restored, `SELECT count(*) FROM pg_constraint WHERE contype='f'
	AND connamespace='public'::regnamespace AND NOT convalidated`), '0');
assert.equal(query(restored, `SELECT count(*) FROM (
	SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources s
		ON s.id=c.source_id AND s.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND s.id IS NULL
	UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources s
		ON s.id=v.source_id AND s.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND s.id IS NULL
	UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources s
		ON s.id=a.claim_source_id AND s.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND s.id IS NULL
) missing`), '0');
console.log('PASS: 16 tables/13 views match clean restore; exactly 5 dispositions and 1 source repaired; 5 translations added, all previous data preserved; 347 included/4 pending/9 excluded; no dangling evidence or unvalidated foreign keys.');
