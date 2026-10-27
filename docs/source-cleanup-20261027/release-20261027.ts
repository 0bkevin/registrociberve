import { Client, TablesDB, Storage, Sites, Query } from 'node-appwrite';
import { InputFile } from 'node-appwrite/file';
import { PGlite } from '@electric-sql/pglite';
import { createHash } from 'node:crypto';
import { mkdirSync, chmodSync, readFileSync } from 'node:fs';

const work = '/tmp/registrociberve-release-20261027';
const auth = await Bun.file(`${work}/auth.json`).json();
const client = new Client().setEndpoint(auth.endpoint).setProject(auth.project).setKey(auth.key);
const tables = new TablesDB(client), storage = new Storage(client), sites = new Sites(client);
const db = 'registrociberve', bucket = 'database-backups', siteId = 'registrociberve';
const baseTable = 'registry_intech_20261017', baseFile = 'runtime-intech-20261017';
const targetTable = 'registry_kfc_20261027', targetFile = 'runtime-kfc-20261027';
const baseRuntime = '.tmp/source-cleanup-20261027/runtime-intech-20261017.tar.gz';
const targetRuntime = '.tmp/source-cleanup-20261027/runtime-kfc-20261027.tar.gz';
const removedIds = new Set<string>(await Bun.file('docs/source-cleanup-20261027/final-removal-ids.json').json());
const sha = (bytes: any) => createHash('sha256').update(bytes).digest('hex');
const names = ['attackers','incident_attackers','incident_chronology_events','incident_classifications','incident_date_summaries','incident_evidence_sources','incident_impacts','incident_severity_assessments','incident_submissions','incident_vectors','incident_verifications','incident_victims','incidents','record_correction_reports','record_translations','victims'];
mkdirSync(work, { recursive: true, mode: 0o700 });
async function save(path: string, data: any) { await Bun.write(`${work}/${path}`, JSON.stringify(data, null, 2) + '\n'); chmodSync(`${work}/${path}`, 0o600); }
async function allRows(tableId: string) { const out: any[] = []; let cursor: string | undefined; while (true) { const page = await tables.listRows({ databaseId: db, tableId, queries: [Query.limit(500), Query.orderAsc('$id'), ...(cursor ? [Query.cursorAfter(cursor)] : [])] }); out.push(...page.rows); if (page.rows.length < 500) break; cursor = page.rows.at(-1)!.$id; } return out; }
function keys(table: string, row: any) { return table === 'incident_victims' ? ['incident_id','victim_id'] : table === 'incident_attackers' ? ['incident_id','attacker_id'] : 'id' in row ? ['id'] : ['incident_id']; }
async function transform(path: string) {
	const pg = await PGlite.create({ loadDataDir: new Blob([readFileSync(path)]) });
	await pg.exec(`SET TIME ZONE 'UTC'`);
	const out: any[] = [];
	for (const source_table of names) {
		const r = await pg.query<{ j: string }>(`SELECT coalesce(json_agg(row_to_json(r)),'[]')::text j FROM public.${source_table} r`);
		for (const row of JSON.parse(r.rows[0].j)) { const source_key = keys(source_table, row).map((k) => `${k}=${row[k] ?? ''}`).join('|'); out.push({ $id: sha(`${source_table}:${source_key}`).slice(0, 36), source_table, source_key, payload: JSON.stringify(row) }); }
	}
	await pg.close();
	return out;
}
function canonical(value: any): string { if (Array.isArray(value)) return JSON.stringify(value.map((x) => JSON.parse(canonical(x)))); if (value && typeof value === 'object') return JSON.stringify(Object.fromEntries(Object.keys(value).sort().map((k) => [k, JSON.parse(canonical(value[k]))]))); return JSON.stringify(value); }
const same = (a: any, b: any) => a.source_table === b.source_table && a.source_key === b.source_key && canonical(JSON.parse(a.payload)) === canonical(JSON.parse(b.payload));
const mode = process.argv[2];

if (mode === 'backup') {
	const site = await sites.get({ siteId });
	await save('site.json', site); await save('variables.json', await sites.listVariables({ siteId }));
	await save('deployment.json', await sites.getDeployment({ siteId, deploymentId: site.deploymentId }));
	for (const t of [baseTable, 'incident_submissions', 'record_correction_reports']) { const rows = await allRows(t); await save(`${t}.json`, rows); console.log(`Backed up ${t}: ${rows.length}`); }
	const base = await storage.getFileDownload({ bucketId: bucket, fileId: baseFile });
	console.log(`Production ${baseFile} SHA256 ${sha(Buffer.from(base))}; local ${sha(readFileSync(baseRuntime))}`);
	console.log(`Live deployment ${site.deploymentId}`);
}
if (mode === 'plan') {
	const cloud = await Bun.file(`${work}/${baseTable}.json`).json();
	const base = await transform(baseRuntime), target = await transform(targetRuntime);
	const cloudMap = new Map(cloud.map((r: any) => [r.$id, r])), targetMap = new Map(target.map((r) => [r.$id, r]));
	const drift = base.filter((r) => !cloudMap.has(r.$id) || !same(r, cloudMap.get(r.$id)));
	const extraCloud = cloud.length - base.length;
	const changed = target.filter((r) => !cloudMap.has(r.$id) || !same(r, cloudMap.get(r.$id)));
	const obsolete = cloud.filter((r: any) => !targetMap.has(r.$id));
	const obsoleteOk = obsolete.every((r: any) => r.source_table === 'incident_evidence_sources' && removedIds.has(JSON.parse(r.payload).id)) && obsolete.length === removedIds.size;
	const summary = { cloudRows: cloud.length, baseRows: base.length, targetRows: target.length, drift: drift.length, extraCloud, changedOrAdded: changed.length, obsolete: obsolete.length, obsoleteMatchesApprovedIds: obsoleteOk };
	await Bun.write(`${work}/plan.json`, JSON.stringify({ summary, target }, null, 2)); chmodSync(`${work}/plan.json`, 0o600);
	console.log(JSON.stringify(summary, null, 2));
}
if (mode === 'stage') {
	const plan = await Bun.file(`${work}/plan.json`).json();
	const s = plan.summary;
	if (s.drift || s.extraCloud || s.changedOrAdded || !s.obsoleteMatchesApprovedIds) throw new Error('Plan does not match the reviewed cleanup');
	await tables.createTable({ databaseId: db, tableId: targetTable, name: 'Reviewed Registry — 2026-10-27 source cleanup', permissions: [], rowSecurity: false, columns: [{ key: 'source_table', type: 'varchar', size: 64, required: true }, { key: 'source_key', type: 'varchar', size: 512, required: true }, { key: 'payload', type: 'longtext', required: true }] as any, indexes: [{ key: 'source_table_idx', type: 'key', attributes: ['source_table'] }, { key: 'source_key_idx', type: 'key', attributes: ['source_key'] }] as any });
	for (let attempt = 0; ; attempt++) { const t: any = await tables.getTable({ databaseId: db, tableId: targetTable }); if (t.columns.every((c: any) => c.status === 'available') && t.indexes.every((i: any) => i.status === 'available')) break; if (attempt > 60) throw new Error('Columns not ready'); await Bun.sleep(1000); }
	for (let i = 0; i < plan.target.length; i += 100) { await tables.createRows({ databaseId: db, tableId: targetTable, rows: plan.target.slice(i, i + 100) }); if (i % 1000 === 0) console.log(`Imported ${Math.min(i + 100, plan.target.length)}/${plan.target.length}`); }
	const cloud = await allRows(targetTable);
	if (cloud.length !== plan.target.length) throw new Error('Row count mismatch');
	const map = new Map(cloud.map((r) => [r.$id, r]));
	for (const r of plan.target) { const a = map.get(r.$id); if (!a || !same(a, r)) throw new Error('Payload mismatch ' + r.$id); }
	await save('stage-verification.json', { tableId: targetTable, rows: cloud.length, verifiedAt: new Date().toISOString() });
	console.log(`PASS: all ${cloud.length} rows in ${targetTable} match the reviewed runtime.`);
}
if (mode === 'upload') {
	const local = readFileSync(targetRuntime);
	await storage.createFile({ bucketId: bucket, fileId: targetFile, file: InputFile.fromPath(targetRuntime, `${targetFile}.tar.gz`), permissions: [] });
	const bytes = await storage.getFileDownload({ bucketId: bucket, fileId: targetFile });
	if (sha(Buffer.from(bytes)) !== sha(local)) throw new Error('Cloud file hash mismatch');
	console.log(`Uploaded and re-downloaded ${targetFile}: SHA256 ${sha(local)}`);
}
if (mode === 'deploy') {
	if (!(await Bun.file(`${work}/stage-verification.json`).exists())) throw new Error('Release archive not verified');
	const variables = await sites.listVariables({ siteId });
	for (const [key, value] of [['APPWRITE_SNAPSHOT_FILE_ID', targetFile], ['APPWRITE_ARCHIVE_TABLE_ID', targetTable]]) { const v = variables.variables.find((x) => x.key === key); if (!v) throw new Error('Missing variable ' + key); await sites.updateVariable({ siteId, variableId: v.$id, key, value, secret: false }); }
	const deployment = await sites.createDeployment({ siteId, code: InputFile.fromPath('.tmp/appwrite-source.tar.gz', 'appwrite-source.tar.gz'), installCommand: 'bun install --frozen-lockfile --linker hoisted', buildCommand: 'bun run build:appwrite', outputDirectory: './build', activate: false });
	await save('new-deployment.json', deployment);
	console.log(JSON.stringify({ deploymentId: deployment.$id, status: deployment.status }));
}
if (mode === 'await-ready') {
	const d = await Bun.file(`${work}/new-deployment.json`).json(); let last = '';
	for (let i = 0; i < 60; i++) { const c: any = await sites.getDeployment({ siteId, deploymentId: d.$id }); if (c.status !== last) { console.log('Deployment ' + c.status); last = c.status; } if (c.status === 'ready') { console.log(`Ready ${d.$id}, build ${c.buildDuration}s`); process.exit(0); } if (['failed', 'canceled'].includes(c.status)) { console.log(c.buildLogs); throw new Error('Build failed'); } await Bun.sleep(10000); }
	throw new Error('Deployment wait exceeded 10 minutes');
}
if (mode === 'activate') {
	const d = await Bun.file(`${work}/new-deployment.json`).json();
	const c: any = await sites.getDeployment({ siteId, deploymentId: d.$id }); if (c.status !== 'ready') throw new Error('Deployment not ready');
	await sites.updateSiteDeployment({ siteId, deploymentId: d.$id });
	const live = await sites.get({ siteId }); if (live.deploymentId !== d.$id) throw new Error('Activation mismatch');
	console.log('Activated ' + d.$id);
}
if (mode === 'recheck') {
	for (const t of [baseTable, 'incident_submissions', 'record_correction_reports']) { const now = await allRows(t); const before = await Bun.file(`${work}/${t}.json`).json(); console.log(`${t}: ${canonical(now) === canonical(before) ? 'unchanged' : 'CHANGED'} (${now.length})`); }
	const site = await sites.get({ siteId }); console.log(JSON.stringify({ live: site.deploymentId, vars: (site as any).vars?.filter((v: any) => ['APPWRITE_SNAPSHOT_FILE_ID', 'APPWRITE_ARCHIVE_TABLE_ID'].includes(v.key)).map((v: any) => [v.key, v.value]) }));
}
