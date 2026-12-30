/** Compile explicit Root-approved editorial decisions, never infer incident/source verdicts. */
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { baseline, reviewed, directory, tables, rows, hash, key } from './atomicity-db';
const decisions = await Bun.file(directory+'atomicity-decisions-20260908.json').json();
const childFiles = await Bun.file(directory+'atomicity-approved-children-20260908.json').json();
const content = await Bun.file(directory+'atomicity-content-20260908.json').json();
assert.equal(decisions.length,31); // Original 30 holds plus the AMB final-count follow-up.
assert.equal(new Set(decisions.map((d:any)=>d.id)).size,31);
assert.equal(childFiles.length,16);
const children:any[]=[];
for(const f of childFiles) {
	assert.equal(f.root_verdict,'accepted_with_corrections');
	const child=await Bun.file(directory+f.file).json();
	children.push({...child,...f.overrides,owner:f.owner,root_notes:f.root_notes});
	assert.ok(await Bun.file(child.owner_packet).exists());
}
assert.equal(new Set(children.map(c=>c.id)).size,16);
assert.equal(new Set(children.map(c=>c.owner)).size,16,'One dedicated owner per child');
const now=new Date().toISOString(); // Saved in the generated transaction; never a source access time.
const decider='Root: 30 atomicity findings plus AMB follow-up; individual Luna/xhigh child owners; local-only 2026-09-08';
const prior:any=Object.fromEntries(tables.map(t=>[t,rows(baseline,t)]));
const beforeHashes=Object.fromEntries(tables.map(t=>[t,hash(baseline,t)]));
for(const t of tables) assert.equal(hash(reviewed,t),beforeHashes[t],`Working clone is not pristine: ${t}`);
const operations:any[]=[];
const sourceLedger:any[]=[];
const sha=(s:string)=>createHash('sha256').update(s).digest('hex');
function insert(table:string,values:any) {
	assert.ok(tables.includes(table));
	assert.ok(!prior[table].some((r:any)=>key(table,r)===key(table,values)),`Existing key: ${table}/${key(table,values)}`);
	operations.push({kind:'insert',table,values:{...values,created_at:now,updated_at:now}});
}
function patch(table:string,k:string,id:string,values:any) {
	const before=prior[table].find((r:any)=>r[k]===id);
	assert.ok(before,`Missing ${table}/${id}`);
	assert.ok(!operations.some(o=>o.kind==='patch'&&o.table===table&&o.id===id),'Combine row patches explicitly');
	operations.push({kind:'patch',table,key:k,id,before,values:{...values,updated_at:now}});
}
function translate(id:string,field:string,es:string,en:string) {
	assert.ok(es&&en);
	insert('record_translations',{id:`atomicity-20260908-${field}-${id}`,record_type:'incident',record_id:id,field_name:field,source_locale:'es',target_locale:'en',source_hash:sha(es),source_text:es,translated_text:en,provider:'editorial'});
}
for(const d of decisions) {
	const own=children.filter(c=>c.parent_id===d.id);
	const extra=own.length?` Registros derivados: ${own.map(c=>c.id).join(', ')}.`:'';
	const extraEn=own.length?` Derived records: ${own.map(c=>c.id).join(', ')}.`:'';
	const incidentContent=content.find((p:any)=>p.table==='incidents'&&p.id===d.id);
	const values={registry_status:d.status,registry_reason_code:d.code,registry_reason:d.reason+extra,registry_decided_at:now,registry_decided_by:decider,...incidentContent?.values};
	patch('incidents','id',d.id,values);
	translate(d.id,'registry_reason',values.registry_reason,d.reason_en+extraEn);
	for(const field of ['title','description']) if(incidentContent?.values[field]) translate(d.id,field,incidentContent.values[field],incidentContent.english[field]);
	const verification=prior.incident_verifications.find((r:any)=>r.incident_id===d.id);
	patch('incident_verifications','incident_id',d.id,{
		analyst_notes:[...verification.analyst_notes,`Atomicity Root disposition 2026-09-08: ${d.reason}${extra} Historical source audits retained; this is editorial reconciliation, not fresh browser verification.`],
		review_recommendation:d.status==='excluded'?'retain_as_non_counting_context':'retain_pending_verification',verified_at:now,verified_by:decider
	});
}
for(const p of content.filter((p:any)=>p.table!=='incidents')) patch(p.table,p.key,p.id,p.values);
for(const victim of [
	{id:'atomic-victim-noticiero-digital',name:'Noticiero Digital',domain:null,website_url:null},
	{id:'atomic-victim-cnve24',name:'CNVE24',domain:null,website_url:null}
]) {
	assert.ok(!prior.victims.some((v:any)=>v.name.toLowerCase()===victim.name.toLowerCase()),'Canonical victim already exists');
	insert('victims',{...victim,entity_sector:'communication_services',industry:'Medio de comunicación digital',organization_type:'unknown',victim_kind:'organization',criticality:'unknown',public_service:false,social_links:[]});
}
for(const c of children) {
	assert.ok(decisions.some((d:any)=>d.id===c.parent_id&&d.status==='excluded'&&d.code==='aggregate_record'));
	assert.ok(['included','pending_verification'].includes(c.status));
	const reasonCode=c.status==='included'?'registry_criteria_met':'insufficient_evidence';
	insert('incidents',{id:c.id,title:c.title_es,description:c.description_es,registry_status:c.status,registry_reason_code:reasonCode,registry_reason:c.reason_es,registry_decided_at:now,registry_decided_by:decider});
	for(const [field,es,en] of [['title',c.title_es,c.title_en],['description',c.description_es,c.description_en],['registry_reason',c.reason_es,c.reason_en]]) translate(c.id,field,es,en);
	insert('incident_date_summaries',{incident_id:c.id,probable_start_date:null,publicly_reported_at:c.report_date,official_statement_date:c.official_date,attacker_claimed_at:c.attacker_date??null,ransom_deadline:null,primary_timeline_date:c.date,best_estimated_incident_date_confidence:c.date_confidence});
	const events=c.events??[{date:c.date,type:'claim',description:c.title_es,raw:`Fecha del episodio o alerta según la fuente; publicación comprobada en ${c.report_date}. No es una hora de intrusión medida.`}];
	for(const [i,e] of events.entries()) insert('incident_chronology_events',{id:`atomicity-${c.id}-event-${i+1}`,incident_id:c.id,sequence:i+1,occurred_at:e.date,event_type:e.type,description:e.description,event_date_raw:e.raw});
	const existingLink=prior.incident_victims.find((r:any)=>r.incident_id===c.parent_id&&r.victim_id===c.victim_id);
	const victim=prior.victims.find((v:any)=>v.id===c.victim_id)??operations.find(o=>o.table==='victims'&&o.values.id===c.victim_id)?.values;
	assert.ok(victim,`Missing canonical victim ${c.victim_id}`);
	const link=existingLink?{...existingLink}:{victim_id:victim.id,name:victim.name,website_url:victim.website_url,domain:victim.domain,sector:victim.entity_sector,industry:victim.industry,organization_type:victim.organization_type,victim_kind:victim.victim_kind,criticality:victim.criticality,public_service:victim.public_service,incident_victim_role:'direct_victim'};
	insert('incident_victims',{...link,incident_id:c.id,incident_victim_role:c.victim_role??link.incident_victim_role});
	const sourceMap=new Map<string,string>();
	assert.equal(new Set(c.sources.map((s:any)=>s.id)).size,c.sources.length);
	for(const [i,s] of c.sources.entries()) {
		const original=prior.incident_evidence_sources.find((r:any)=>r.id===s.id&&r.incident_id===c.parent_id);
		assert.ok(original,`Source does not belong to parent: ${c.id}/${s.id}`);
		assert.ok(typeof s.claim==='string'&&typeof s.limits==='string');
		const id=`atomic-source-${sha(c.id+'|'+s.id).slice(0,24)}`;
		sourceMap.set(s.id,id);
		const lineage={parent_incident_id:c.parent_id,parent_source_id:s.id,child_incident_id:c.id,review_scope:s.claim,owner:c.owner,root_review:'accepted_with_corrections',verification_mode:'historical_source_audit_carry_forward',owner_packet:c.owner_packet};
		insert('incident_evidence_sources',{...original,id,incident_id:c.id,display_order:i+1,evidence_purpose:s.purpose,supported_claims:s.claim?[s.claim]:[],uncertainty_explanation:original.uncertainty_explanation+'\nChild scope: '+s.limits,relevance_explanation:`Fuente delimitada al registro ${c.id}. ${s.claim||'Solo procedencia: sin contenido recuperado verificable.'}`,traceability:[...original.traceability,`Atomic child lineage: parent=${c.parent_id}; parent_source=${s.id}; child=${c.id}; owner=${c.owner}; packet=${c.owner_packet}; historical_source_audit_carry_forward; Root accepted with corrections.`]});
		sourceLedger.push({...lineage,source_id:id,url:original.url,publisher:original.publisher_name,published_at:original.published_at,publication_note:original.published_at_raw,accessed_at:original.accessed_at,accessibility:original.accessed_at_raw,source_category:original.source_category,confidence_level:original.confidence_level,purpose:s.purpose,archive:original.archived_url,historical_browser_and_source_verification:original.traceability,original_limitations:original.uncertainty_explanation,claims:s.claim?[s.claim]:[],limitations:s.limits,verdict:s.verdict??(s.claim?'supports_scoped_report_not_technical_confirmation':'unavailable_provenance_only')});
	}
	assert.ok(sourceMap.has(c.class_source_id));
	insert('incident_classifications',{id:`atomic-class-${c.id}`,incident_id:c.id,taxonomy:'ENISA_RSIT',taxonomy_version:'1003',category:c.category,subcategory:c.subcategory,is_primary:true,confidence_level:c.status==='included'?'medium':'low',rationale:'Clasificación del reporte delimitado; no certifica por sí sola el mecanismo o compromiso. '+c.reason_es,source_id:sourceMap.get(c.class_source_id)});
	insert('incident_vectors',{id:`atomic-vector-${c.id}`,incident_id:c.id,vector:c.vector??'unknown',vector_detail:c.vector_detail??'No se ha establecido públicamente un método técnico para este episodio.',is_primary:true,confidence_level:c.vector?'medium':'unknown',source_id:c.vector?sourceMap.get(c.class_source_id):null});
	insert('incident_impacts',{incident_id:c.id,impact_description:c.impact_es+(c.availability_reported?' El efecto se conserva como reportado, no como medición técnica independiente.':' Los campos desconocidos no prueban ausencia de impacto; service_disrupted=false significa que no se establece una interrupción para este hijo.'),service_disrupted:c.availability_reported??false,availability_impacted:c.availability_reported?true:null,service_availability_impacted:c.availability_reported?true:null});
	insert('incident_severity_assessments',{incident_id:c.id,rationale:'No se hereda la severidad del agregado. El expediente delimitado no permite una evaluación independiente completa; se conserva desconocida. '+c.impact_es,confidence_level:'unknown'});
	const strongest=prior.incident_evidence_sources.find((s:any)=>s.id===c.class_source_id);
	insert('incident_verifications',{incident_id:c.id,has_official_statement:c.official,strongest_source_url:strongest.url,missing_evidence_items:['Delimitación técnica y corroboración independiente del efecto, mecanismo y atribución.',...c.sources.map((s:any)=>s.limits)],conflicting_evidence_items:c.conflicts??[],analyst_notes:[`Parent preserved outside count: ${c.parent_id}`,`Individual child owner: ${c.owner}; proposal: ${c.owner_packet}`,`Root accepted with corrections: ${c.root_notes}`,'Historical individual source/browser audits carried forward with original access dates. No new live-source verification claimed.'],review_recommendation:c.status==='included'?'retain_with_corrections':'retain_pending_verification',verified_at:now,verified_by:decider});
}
const q=(v:any)=>"'"+JSON.stringify(v).replaceAll("'","''")+"'::jsonb";
const lit=(s:string)=>"'"+s.replaceAll("'","''")+"'";
let sql=`-- LOCAL ONLY. Full-content guard; no deletes; rejects repeat application.\nBEGIN;\nSET LOCAL lock_timeout='5s';\nSET LOCAL statement_timeout='120s';\nDO $$ BEGIN IF current_database() <> '${reviewed}' THEN RAISE EXCEPTION 'Wrong local database'; END IF; END $$;\nLOCK TABLE ${tables.join(', ')} IN SHARE ROW EXCLUSIVE MODE;\n`;
for(const t of tables) sql+=`DO $$ BEGIN IF (SELECT encode(sha256(convert_to(coalesce(jsonb_agg(to_jsonb(r) ORDER BY to_jsonb(r)::text COLLATE "C"),'[]')::text,'UTF8')),'hex') FROM ${t} r) <> '${beforeHashes[t]}' THEN RAISE EXCEPTION 'Baseline mismatch: ${t}'; END IF; END $$;\n`;
for(const o of operations) {
	const fields=Object.keys(o.values);
	for(const field of fields) assert.match(field,/^[a-z_]+$/);
	if(o.kind==='insert') sql+=`INSERT INTO ${o.table} (${fields.join(',')}) SELECT ${fields.join(',')} FROM jsonb_populate_record(NULL::${o.table},${q(o.values)});\n`;
	else sql+=`UPDATE ${o.table} r SET (${fields.join(',')})=(SELECT ${fields.join(',')} FROM jsonb_populate_record(r,${q(o.values)})) WHERE ${o.key}=${lit(o.id)};\n`;
}
sql+='SET CONSTRAINTS ALL IMMEDIATE;\nCOMMIT;\n';
await Bun.write(directory+'atomicity-corrections-20260908.sql',sql);
await Bun.write(directory+'atomicity-operations-20260908.json',JSON.stringify({baseline,reviewed,beforeHashes,operations,children:children.map(c=>({id:c.id,parent_id:c.parent_id,owner:c.owner,status:c.status,owner_packet:c.owner_packet,root_notes:c.root_notes})),sourceLedger},null,2)+'\n');
console.log(`Prepared explicit transaction: ${decisions.length} dispositions, ${children.length} individually owned children, ${sourceLedger.length} scoped source copies; no DML applied.`);
