/** Read-only checks for the final 15-record follow-up, against one local baseline. */
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import decisions from './followups-decisions-20260908.json';
import manifest from './followups-counts-20260908.json';
import contentChanges from './followups-content-changes-20260908.json';
import canonical from './followups-canonical-hashes-20260908.json';

const baseline='incident_registry_followups_baseline_20260908_test';
const reviewed='incident_registry_scope_followup_20260908_test';
const restored='incident_registry_followups_final_restore_20260908_test';
const finalOnly=process.env.FOLLOWUPS_FINAL_ONLY==='1';
type Decision = { id:string; status:string; code:string; reason:string; reason_en:string; expected_sources:number; title?:string; title_en?:string; description?:string; description_en?:string };
const approved:Decision[]=decisions;
const ids=new Set(approved.map(d=>d.id));
assert.equal(ids.size,15);
assert.equal(approved.reduce((n,d)=>n+d.expected_sources,0),46);
function query(db:string,sql:string) {
	assert.ok([baseline,reviewed,restored].includes(db));
	return execFileSync('docker',['exec','registrociberve-incident-audit','psql','-XqAt',
		'-v','ON_ERROR_STOP=1','-U','postgres','-d',db,'-c',sql],{encoding:'utf8',maxBuffer:32*1024*1024}).trim();
}
function rows(db:string,table:string): Record<string,unknown>[] {
	assert.match(table,/^[a-z_]+$/);
	return JSON.parse(query(db,`SELECT coalesce(jsonb_agg(to_jsonb(r) ORDER BY
		COALESCE(to_jsonb(r)->>'id',to_jsonb(r)->>'incident_id',to_jsonb(r)::text) COLLATE "C"),'[]') FROM ${table} r`));
}
const allowed=new Map(approved.map(d=>[d.id,d]));
const incidentRows=rows(reviewed,'incidents');
const sourceRows=rows(reviewed,'incident_evidence_sources');
const translationRows=rows(reviewed,'record_translations');
for(const d of approved) {
	assert.equal(sourceRows.filter(r=>r.incident_id===d.id).length,d.expected_sources,`${d.id}: source coverage`);
	const incident=incidentRows.find(r=>r.id===d.id)!;
	assert.match(String(incident.registry_decided_by),/Root: 15 individual Luna follow-ups/);
	assert.ok(incident.registry_decided_at);
	for(const [field,english] of [['registry_reason',d.reason_en],['title',d.title_en],['description',d.description_en]]) {
		if(!english) continue;
		const tr=translationRows.find(r=>r.id===`followups-20260908-${field}-${d.id}`);
		assert.ok(tr,`${d.id}/${field}: missing English explanation`);
		assert.equal(tr.source_text,incident[field!]);
		assert.equal(tr.translated_text,english);
		assert.equal(tr.target_locale,'en');
	}
}
for(const [table,expected] of Object.entries(manifest.tables)) {
	const current=rows(reviewed,table);
	assert.equal(current.length,expected,`${table}: count`);
	if(finalOnly) continue;
	const previous=rows(baseline,table);
	if(table==='record_translations') {
		const map=new Map(current.map(r=>[r.id,r]));
		for(const row of previous) assert.deepEqual(map.get(row.id),row,'Existing translation changed');
		continue;
	}
	assert.equal(current.length,previous.length,`${table}: row count changed`);
	for(let n=0;n<previous.length;n++) {
		const before=previous[n],after=current[n];
		const id=String(before.id ?? before.incident_id);
		let fields:string[]=[];
		if(table==='incidents' && ids.has(id)) {
			fields=['registry_status','registry_reason_code','registry_reason','registry_decided_at','registry_decided_by','updated_at'];
			const decision=allowed.get(id)!;
			if(decision.title) fields.push('title');
			if(decision.description) fields.push('description');
			assert.equal(after.registry_status,decision.status);
			assert.equal(after.registry_reason_code,decision.code);
			assert.equal(after.registry_reason,decision.reason);
			if(decision.title) assert.equal(after.title,decision.title);
			if(decision.description) assert.equal(after.description,decision.description);
		}
		const change=contentChanges.find(c=>c.table===table && String(before[c.key])===c.id);
		if(change) {
			fields.push(...Object.keys(change.values),'updated_at');
			if(table==='incident_evidence_sources') fields.push('accessed_at');
			for(const [field,value] of Object.entries(change.values)) assert.deepEqual(after[field],value,`${table}/${id}/${field}`);
		}
		const omit=(r:Record<string,unknown>)=>Object.fromEntries(Object.entries(r).filter(([k])=>!fields.includes(k)));
		assert.deepEqual(omit(after),omit(before),`${table}/${id}: unapproved change`);
	}
}
assert.deepEqual(JSON.parse(query(reviewed,`SELECT jsonb_object_agg(registry_status,n) FROM
	(SELECT registry_status,count(*) n FROM incidents GROUP BY registry_status) s`)),manifest.registryStatuses);
assert.deepEqual(JSON.parse(query(reviewed,`SELECT jsonb_build_object(
	'incidents',(SELECT count(*) FROM main_registry_incidents),
	'sources',(SELECT count(*) FROM registry_incident_evidence_sources),
	'events',(SELECT count(*) FROM registry_incident_chronology_events),
	'victims',(SELECT count(DISTINCT victim_id) FROM registry_incident_victims),
	'attackers',(SELECT count(DISTINCT attacker_id) FROM registry_incident_attackers))`)),manifest.publicScope);
assert.equal(Number(query(reviewed,`SELECT count(*) FROM record_translations t JOIN incidents i ON i.id=t.record_id
	WHERE t.id LIKE 'followups-20260908-%' AND t.source_text=to_jsonb(i)->>t.field_name
	AND t.source_hash=encode(sha256(convert_to(t.source_text,'UTF8')),'hex')`)),
	approved.reduce((n,d)=>n+1+(d.title?1:0)+(d.description?1:0),0));
assert.equal(query(reviewed,`SELECT count(*) FROM pg_constraint WHERE contype='f' AND connamespace='public'::regnamespace AND NOT convalidated`),'0');
assert.equal(query(reviewed,`SELECT count(*) FROM (
	SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources s ON s.id=c.source_id AND s.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND s.id IS NULL
	UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources s ON s.id=v.source_id AND s.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND s.id IS NULL
	UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources s ON s.id=a.claim_source_id AND s.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND s.id IS NULL) missing`),'0');
if(finalOnly) {
	for(const expected of canonical.objects) {
		assert.match(expected.name,/^[a-z_]+$/);
		const sql=`SELECT encode(sha256(convert_to(coalesce(jsonb_agg(to_jsonb(r) ORDER BY to_jsonb(r)::text COLLATE "C"),'[]')::text,'UTF8')),'hex') FROM ${expected.name} r`;
		assert.equal(query(reviewed,sql),expected.sha256,`${expected.name}: published final canonical hash`);
	}
	console.log('PASS: final data matches all 29 published canonical hashes; no baseline clone required.');
}
if(process.env.FOLLOWUPS_CHECK_RESTORE==='1') {
	const views=JSON.parse(query(reviewed,`SELECT jsonb_agg(viewname ORDER BY viewname) FROM pg_views WHERE schemaname='public' AND (viewname='main_registry_incidents' OR viewname LIKE 'registry_incident_%')`)) as string[];
	assert.equal(views.length,13);
	for(const table of [...Object.keys(manifest.tables),...views]) {
		assert.match(table,/^[a-z_]+$/);
		const sql=`SELECT encode(sha256(convert_to(coalesce(jsonb_agg(to_jsonb(r) ORDER BY to_jsonb(r)::text COLLATE "C"),'[]')::text,'UTF8')),'hex') FROM ${table} r`;
		assert.equal(query(restored,sql),query(reviewed,sql),`${table}: clean-restore canonical hash`);
	}
	console.log('PASS: exact clean-restore canonical hashes for 16 tables and 13 registry views.');
}
console.log(finalOnly ? 'PASS: final source coverage, decision translations, counts/views and evidence integrity.' : 'PASS: 15 explicit decisions, approved content changes only, all source rows/relationships/previous translations preserved, current translations/counts/views and evidence integrity.');
