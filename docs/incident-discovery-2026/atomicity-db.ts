/** Local-only atomicity correction helpers. No network research or inferred decisions. */
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
export const baseline = 'incident_registry_scope_followup_20260908_test';
export const reviewed = 'incident_registry_atomicity_20260908_test';
export const restored = 'incident_registry_atomicity_restore_20260908_test';
export const directory = 'docs/incident-discovery-2026/';
export const tables = ['attackers','incident_attackers','incident_chronology_events','incident_classifications','incident_date_summaries','incident_evidence_sources','incident_impacts','incident_severity_assessments','incident_submissions','incident_vectors','incident_verifications','incident_victims','incidents','record_correction_reports','record_translations','victims'];
export function query(db:string, sql:string) {
	assert.ok([baseline, reviewed, restored].includes(db), 'Local database allowlist');
	return execFileSync('docker', ['exec','-i','registrociberve-incident-audit','psql','-XqAt','-v','ON_ERROR_STOP=1','-U','postgres','-d',db], { input:sql, encoding:'utf8', maxBuffer:96*1024*1024 }).trim();
}
export function rows(db:string, table:string):any[] {
	assert.match(table,/^[a-z_]+$/);
	return JSON.parse(query(db,`SELECT coalesce(jsonb_agg(to_jsonb(r) ORDER BY to_jsonb(r)::text COLLATE "C"),'[]') FROM ${table} r;`));
}
export function hash(db:string,table:string) {
	assert.match(table,/^[a-z_]+$/);
	return query(db,`SELECT encode(sha256(convert_to(coalesce(jsonb_agg(to_jsonb(r) ORDER BY to_jsonb(r)::text COLLATE "C"),'[]')::text,'UTF8')),'hex') FROM ${table} r;`);
}
export function key(table:string,row:any) {
	if(table==='incident_victims') return row.incident_id+'|'+row.victim_id;
	if(table==='incident_attackers') return row.incident_id+'|'+row.attacker_id;
	return row.id ?? row.incident_id;
}
export function counts(db:string) {
	return {
		tables:Object.fromEntries(tables.map(t=>[t,Number(query(db,`SELECT count(*) FROM ${t};`))])),
		registryStatuses:JSON.parse(query(db,`SELECT jsonb_object_agg(registry_status,n) FROM (SELECT registry_status,count(*) n FROM incidents GROUP BY registry_status) s;`)),
		publicScope:JSON.parse(query(db,`SELECT jsonb_build_object('incidents',(SELECT count(*) FROM main_registry_incidents),'sources',(SELECT count(*) FROM registry_incident_evidence_sources),'events',(SELECT count(*) FROM registry_incident_chronology_events),'victims',(SELECT count(DISTINCT victim_id) FROM registry_incident_victims),'attackers',(SELECT count(DISTINCT attacker_id) FROM registry_incident_attackers));`))
	};
}
export function integrity(db:string) {
	assert.equal(query(db,`SELECT count(*) FROM pg_constraint WHERE contype='f' AND connamespace='public'::regnamespace AND NOT convalidated;`),'0');
	assert.equal(query(db,`SELECT count(*) FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources s ON s.id=c.source_id AND s.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND s.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources s ON s.id=v.source_id AND s.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND s.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources s ON s.id=a.claim_source_id AND s.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND s.id IS NULL) missing;`),'0');
}
