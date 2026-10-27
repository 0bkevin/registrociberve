/** Prepare and verify the reviewed snapshot locally. Never writes to Appwrite. */
import { PGlite } from '@electric-sql/pglite';
import { createHash } from 'node:crypto';
import assert from 'node:assert/strict';

const [input, output] = process.argv.slice(2);
if (!input || !output || input === output) throw new Error('Usage: bun run docs/source-cleanup-20261027/prepare-snapshot.ts INPUT OUTPUT');
const bytes = Buffer.from(await Bun.file(input).arrayBuffer());
const digest = (value: Uint8Array | string) => createHash('sha256').update(value).digest('hex');
assert.equal(digest(bytes), '46620781007aa14d83aa2b160c957fe402f611ed7b3f81cc46593ea8d551ef27', 'Unexpected input snapshot');
const ids: string[] = await Bun.file('docs/source-cleanup-20261027/final-removal-ids.json').json();
assert.equal(ids.length, 135); assert.equal(new Set(ids).size, 135);
const manifest = await Bun.file('docs/incident-registry-counts.json').json();
const db = await PGlite.create({ loadDataDir: new Blob([bytes]) });
const count = async (sql: string, params: unknown[] = []) => (await db.query<{ n: number }>(sql, params)).rows[0].n;
async function counts(database: PGlite) {
 const n = async (sql: string, params: unknown[] = []) => (await database.query<{ n: number }>(sql, params)).rows[0].n;
 const tables: Record<string, number> = {};
 for (const name of Object.keys(manifest.tables)) { assert.match(name, /^[a-z_]+$/); tables[name] = await n(`select count(*)::int n from "${name}"`); }
 const registryStatuses: Record<string, number> = {};
 for (const status of Object.keys(manifest.registryStatuses)) registryStatuses[status] = await n('select count(*)::int n from incidents where registry_status=$1', [status]);
 const publicScope: Record<string, number> = {};
 for (const [key, view] of Object.entries({ incidents: 'main_registry_incidents', sources: 'registry_incident_evidence_sources', events: 'registry_incident_chronology_events' })) publicScope[key] = await n(`select count(*)::int n from ${view}`);
 publicScope.victims = await n('select count(distinct victim_id)::int n from registry_incident_victims');
 publicScope.attackers = await n('select count(distinct attacker_id)::int n from registry_incident_attackers');
 return { tables, registryStatuses, publicScope };
}
const quote = (s: string) => `"${s.replaceAll('"', '""')}"`;
async function hashes(database: PGlite, excludeDeleted: boolean) {
 const tables = (await database.query<{ table_schema: string; table_name: string }>(`select table_schema, table_name from information_schema.tables where table_type='BASE TABLE' and table_schema not in ('pg_catalog','information_schema') order by 1,2`)).rows;
 const result: Record<string, { count: number; sha256: string }> = {};
 for (const { table_schema: schema, table_name: table } of tables) {
  let where = '';
  if (excludeDeleted && schema === 'public' && table === 'incident_evidence_sources') where = 'where not (id=any($1::text[]))';
  if (excludeDeleted && schema === 'public' && table === 'record_translations') where = "where not (record_type='incident_evidence_source' and record_id=any($1::text[]))";
  const rows = (await database.query<{ row: string }>(`select row_to_json(t)::text as row from ${quote(schema)}.${quote(table)} t ${where}`, where ? [ids] : [])).rows.map(r => r.row).sort();
  result[`${schema}.${table}`] = { count: rows.length, sha256: digest(JSON.stringify(rows)) };
 }
 return result;
}
try {
 assert.equal(await count('select count(*)::int n from incident_evidence_sources where id=any($1::text[])', [ids]), 135, 'Missing reviewed IDs');
 const sql = await Bun.file('docs/source-cleanup-20261027/remove-sources.sql').text();
 const sqlIds = [...sql.matchAll(/^\s*\('([^']+)'\)[,;]/gm)].map(m => m[1]);
 assert.deepEqual(sqlIds.sort(), [...ids].sort(), 'SQL and reviewed list differ');
 const before = await counts(db);
 const beforeAll = await hashes(db, false);
 const expectedAfter = await hashes(db, true);
 const dependentRows = (await db.query('select * from record_translations where record_type=\'incident_evidence_source\' and record_id=any($1::text[])', [ids])).rows;
 await db.exec(sql);
 const after = await counts(db);
 assert.deepEqual(after, manifest, 'Count manifest does not match prepared snapshot');
 const archive = Buffer.from(await (await db.dumpDataDir('gzip')).arrayBuffer());
 const restored = await PGlite.create({ loadDataDir: new Blob([archive]) });
 try {
  const afterAll = await hashes(restored, false);
  assert.deepEqual(afterAll, expectedAfter, 'Row content differs beyond reviewed deletions');
  assert.deepEqual(await counts(restored), after, 'Dump reload counts differ');
  const changes = Object.fromEntries(Object.keys(beforeAll).filter(k => JSON.stringify(beforeAll[k]) !== JSON.stringify(afterAll[k])).map(k => [k, { before: beforeAll[k], after: afterAll[k] }]));
  await Bun.write(output, archive);
  console.log(JSON.stringify({ input, output, sha256: digest(archive), dependentRows, before, after, tableHashesBefore: beforeAll, tableHashesAfter: afterAll, changes }, null, '\t'));
 } finally { await restored.close(); }
} finally { await db.close(); }
process.exit(0);
