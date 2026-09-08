/** Read-only local postcondition check; SQL itself checks all-table preservation. */
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import manifest from './adversarial-counts-20260908.json';
function query(sql: string) {
	return execFileSync('docker', ['exec','registrociberve-incident-audit','psql','-XqAt',
		'-v','ON_ERROR_STOP=1','-U','postgres','-d','incident_registry_scope_followup_20260908_test','-c',sql],
		{encoding:'utf8',maxBuffer:4*1024*1024}).trim();
}
for (const [table,count] of Object.entries(manifest.tables)) {
	assert.match(table,/^[a-z_]+$/);
	assert.equal(Number(query(`SELECT count(*) FROM ${table}`)),count,table);
}
const counts=JSON.parse(query(`SELECT jsonb_object_agg(registry_status,n) FROM
	(SELECT registry_status,count(*) n FROM incidents GROUP BY registry_status) s`));
assert.deepEqual(counts,manifest.registryStatuses);
assert.deepEqual(JSON.parse(query(`SELECT jsonb_build_object(
	'incidents',(SELECT count(*) FROM main_registry_incidents),
	'sources',(SELECT count(*) FROM registry_incident_evidence_sources),
	'events',(SELECT count(*) FROM registry_incident_chronology_events),
	'victims',(SELECT count(DISTINCT victim_id) FROM registry_incident_victims),
	'attackers',(SELECT count(DISTINCT attacker_id) FROM registry_incident_attackers))`)),manifest.publicScope);
assert.equal(query(`SELECT count(*) FROM record_translations t JOIN incidents i ON i.id=t.record_id
	WHERE t.id LIKE 'adversarial-20260908-%' AND t.source_text=to_jsonb(i)->>t.field_name
	AND t.source_hash=encode(sha256(convert_to(t.source_text,'UTF8')),'hex')`),'3');
assert.equal(query(`SELECT title FROM incidents WHERE id='3P32wC-JM5wnfqAxAuFJI'`),
	'Bloqueos de acceso reportados y anomalías de red afectaron a El Pitazo y Armando.info en Venezuela (agosto de 2018)');
assert.match(query(`SELECT description FROM incidents WHERE id='Dk8gkWRnjcpCqNnuRGQ7d'`),/dos orígenes/);
assert.equal(query(`SELECT count(*) FROM pg_constraint WHERE contype='f'
	AND connamespace='public'::regnamespace AND NOT convalidated`),'0');
assert.equal(query(`SELECT count(*) FROM (
	SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources s ON s.id=c.source_id AND s.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND s.id IS NULL
	UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources s ON s.id=v.source_id AND s.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND s.id IS NULL
	UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources s ON s.id=a.claim_source_id AND s.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND s.id IS NULL
) missing`),'0');
console.log('PASS: current manifest, 347/3/10 statuses, public counts, three matching translations, corrected title/BGP caveat and evidence integrity.');
