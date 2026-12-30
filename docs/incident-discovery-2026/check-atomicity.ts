/** Read-only exhaustive preservation, explicit-change, source-lineage and clean-restore checks. */
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { baseline, reviewed, restored, directory, tables, rows, hash, key, counts, query, integrity } from './atomicity-db';
const manifest=await Bun.file(directory+'atomicity-operations-20260908.json').json();
const finalOnly=process.env.ATOMICITY_FINAL_ONLY==='1';
assert.equal(manifest.children.length,16);
assert.equal(new Set(manifest.children.map((c:any)=>c.owner)).size,16);
const ops=manifest.operations;
const originalHolds=(await Bun.file(directory+'atomicity-holds-20260908.json').json()).issues;
assert.equal(originalHolds.length,30);
const incidentPatches=ops.filter((o:any)=>o.kind==='patch'&&o.table==='incidents');
assert.equal(incidentPatches.length,31);
for(const h of originalHolds) assert.ok(incidentPatches.some((o:any)=>o.id===h.incident_id&&o.values.registry_status!=='included'),`Unresolved counted hold: ${h.incident_id}`);
const current:any=Object.fromEntries(tables.map(t=>[t,rows(reviewed,t)]));
function normal(value:any) {
	if(Array.isArray(value)) return value.map(normal);
	if(value&&typeof value==='object') return Object.fromEntries(Object.entries(value).map(([k,v])=>[k,normal(v)]));
	if(typeof value==='string'&&/^\d{4}-\d\d-\d\dT\d\d:\d\d:[\d.]+(?:Z|[+-]\d\d:\d\d)$/.test(value)) return new Date(value).toISOString();
	return value;
}
for(const table of tables) {
	const inserted=ops.filter((o:any)=>o.kind==='insert'&&o.table===table);
	const patches=ops.filter((o:any)=>o.kind==='patch'&&o.table===table);
	const map=new Map(current[table].map((r:any)=>[key(table,r),r]));
	assert.equal(map.size,current[table].length,`${table}: unique row identity`);
	if(!finalOnly) {
		assert.equal(hash(baseline,table),manifest.beforeHashes[table],`${table}: baseline unchanged`);
		const before=rows(baseline,table);
		assert.equal(current[table].length,before.length+inserted.length,`${table}: exact row delta`);
		for(const row of before) {
			const patch=patches.find((o:any)=>row[o.key]===o.id);
			assert.deepEqual(normal(map.get(key(table,row))),normal({...row,...patch?.values}),`${table}/${key(table,row)}: unauthorized change or lost row`);
		}
	}
	for(const op of [...inserted,...patches]) {
		const after:any=op.kind==='insert'?map.get(key(table,op.values)):current[table].find((r:any)=>r[op.key]===op.id);
		assert.ok(after);
		for(const [field,value] of Object.entries(op.values)) assert.deepEqual(normal(after[field]),normal(value),`${table}/${key(table,after)}/${field}`);
	}
}
const children=manifest.children;
for(const c of children) {
	assert.equal(current.incidents.find((r:any)=>r.id===c.parent_id).registry_status,'excluded','Parent must not double count');
	assert.equal(current.incidents.find((r:any)=>r.id===c.id).registry_status,c.status);
	for(const table of ['incident_classifications','incident_vectors']) assert.equal(current[table].filter((r:any)=>r.incident_id===c.id&&r.is_primary).length,1);
	assert.equal(current.incident_victims.filter((r:any)=>r.incident_id===c.id).length,1,'Child must have exactly its scoped victim');
	assert.equal(current.incident_verifications.filter((r:any)=>r.incident_id===c.id).length,1);
	const childSources=current.incident_evidence_sources.filter((s:any)=>s.incident_id===c.id);
	assert.equal(childSources.length,manifest.sourceLedger.filter((s:any)=>s.child_incident_id===c.id).length);
	for(const s of childSources) {
		const ledger=manifest.sourceLedger.find((l:any)=>l.source_id===s.id);
		assert.ok(ledger);
		assert.equal(s.url,ledger.url);
		assert.deepEqual(s.supported_claims,ledger.claims);
		assert.equal(s.accessed_at,ledger.accessed_at,'Must not fake fresh access');
		assert.ok(s.traceability.some((t:any)=>typeof t==='string'&&t.includes(`parent_source=${ledger.parent_source_id}; child=${c.id};`)));
	}
}
for(const t of current.record_translations.filter((t:any)=>t.id.startsWith('atomicity-20260908-'))) {
	const i=current.incidents.find((r:any)=>r.id===t.record_id);
	assert.equal(t.source_text,i[t.field_name]);
	assert.equal(t.source_hash,createHash('sha256').update(t.source_text).digest('hex'));
}
assert.equal(query(reviewed,`SELECT count(*) FROM main_registry_incidents WHERE registry_reason_code IN ('aggregate_record','possible_duplicate','event_identity_unresolved');`),'0');
assert.equal(query(reviewed,`SELECT count(*) FROM (SELECT lower(title) FROM main_registry_incidents GROUP BY lower(title) HAVING count(*)>1) d;`),'0','Exact included-title duplicate check');
integrity(reviewed);
const published=await Bun.file(directory+'atomicity-counts-20260908.json');
if(await published.exists()) assert.deepEqual(counts(reviewed),await published.json());
const canonicalFile=await Bun.file(directory+'atomicity-canonical-hashes-20260908.json');
if(finalOnly) {
	const canonical=await canonicalFile.json();
	assert.equal(canonical.objects.length,29);
	for(const o of canonical.objects) assert.equal(hash(reviewed,o.name),o.sha256,`${o.name}: published hash`);
}
if(process.env.ATOMICITY_CHECK_RESTORE==='1') {
	const views=JSON.parse(query(reviewed,`SELECT jsonb_agg(viewname ORDER BY viewname) FROM pg_views WHERE schemaname='public' AND (viewname='main_registry_incidents' OR viewname LIKE 'registry_incident_%');`));
	assert.equal(views.length,13);
	for(const name of [...tables,...views]) assert.equal(hash(restored,name),hash(reviewed,name),`${name}: clean restore`);
	integrity(restored);
}
console.log('PASS: 31 dispositions and explicit content corrections; 16 unique child owners; scoped sources and historical access; bilingual current content; no deleted/unauthorized rows; no counting of held aggregates/possible duplicates; integrity'+(process.env.ATOMICITY_CHECK_RESTORE==='1'?'; exact 29-object clean restore.':'.'));
