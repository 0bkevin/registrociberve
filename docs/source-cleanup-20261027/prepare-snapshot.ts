/** Prepare the approved local snapshot. Never writes to Appwrite. */
import { PGlite } from '@electric-sql/pglite';
import { createHash } from 'node:crypto';
import assert from 'node:assert/strict';

const input = process.argv[2];
const output = process.argv[3];
if (!input || !output || input === output) throw new Error('Usage: bun run docs/source-cleanup-20261027/prepare-snapshot.ts INPUT OUTPUT');
const bytes = Buffer.from(await Bun.file(input).arrayBuffer());
assert.equal(createHash('sha256').update(bytes).digest('hex'), '42f5b61d58987c225c370873878e762b079c5fade3743ce2c098a9bb91e7d43b', 'Unexpected input snapshot');
const audit = await Bun.file('docs/source-cleanup-20261027/victim-site-sources.json').json();
const decisions = await Bun.file('docs/source-cleanup-20261027/reviewer-decisions.json').json();
const ids: string[] = [...audit.candidates.filter((c: { decision: string }) => c.decision === 'REMOVE').map((c: { source_id: string }) => c.source_id), ...decisions.additional_removals.map((c: { id: string }) => c.id)];
assert.equal(ids.length, 123); assert.equal(new Set(ids).size, 123); assert.equal(decisions.total_distinct_removals, 123);
const db = await PGlite.create({ loadDataDir: new Blob([bytes]) });
const count = async (sql: string, params: unknown[] = []) => (await db.query<{ n: number }>(sql, params)).rows[0].n;
const manifest = await Bun.file('docs/incident-registry-counts.json').json();
async function counts() {
 const tables: Record<string, number> = {};
 for (const name of Object.keys(manifest.tables)) { assert.match(name, /^[a-z_]+$/); tables[name] = await count(`select count(*)::int n from "${name}"`); }
 const registryStatuses: Record<string, number> = {};
 for (const status of Object.keys(manifest.registryStatuses)) registryStatuses[status] = await count('select count(*)::int n from incidents where registry_status=$1', [status]);
 const publicScope: Record<string, number> = {};
 for (const [key, view] of Object.entries({ incidents: 'main_registry_incidents', sources: 'registry_incident_evidence_sources', events: 'registry_incident_chronology_events' })) publicScope[key] = await count(`select count(*)::int n from ${view}`);
 publicScope.victims = await count('select count(distinct victim_id)::int n from registry_incident_victims');
 publicScope.attackers = await count('select count(distinct attacker_id)::int n from registry_incident_attackers');
 return { tables, registryStatuses, publicScope };
}
try {
 const before = await counts();
 assert.equal(before.tables.incidents, 463); assert.equal(before.tables.incident_evidence_sources, 2082);
 await db.exec('BEGIN');
 try {
  assert.equal(await count('select count(*)::int n from incident_evidence_sources where id=any($1::text[])', [ids]), 123);
  for (const [table, column] of [['incident_attackers','claim_source_id'], ['incident_classifications','source_id'], ['incident_vectors','source_id']]) assert.equal(await count(`select count(*)::int n from ${table} where ${column}=any($1::text[])`, [ids]), 0, `${table}.${column} references an approved source`);
  assert.equal(await count(`select count(*)::int n from incident_verifications v join incident_evidence_sources s on s.incident_id=v.incident_id and s.url=v.strongest_source_url where s.id=any($1::text[])`, [ids]), 0, 'A strongest source points to a removed URL');
  const bad = await count(`select count(*)::int n from (select s.incident_id from incident_evidence_sources s where s.incident_id in (select incident_id from incident_evidence_sources where id=any($1::text[])) group by s.incident_id having count(*) filter (where not(s.id=any($1::text[])))=0 or count(*) filter (where not(s.id=any($1::text[])) and s.evidence_purpose='primary')=0) bad`, [ids]);
  assert.equal(bad, 0, 'An affected incident would lack a source or primary source');
  const translations = await db.query("delete from record_translations where record_type='incident_evidence_source' and record_id=any($1::text[]) returning id", [ids]);
  const deleted = await db.query('delete from incident_evidence_sources where id=any($1::text[]) returning id', [ids]);
  assert.equal(deleted.rows.length, 123);
  const after = await counts(); assert.equal(after.tables.incidents, 463); assert.equal(after.tables.incident_evidence_sources, 1959);
  assert.deepEqual(after, manifest, 'Updated count manifest does not match prepared snapshot');
  await db.exec('COMMIT');
  const archive = Buffer.from(await (await db.dumpDataDir('gzip')).arrayBuffer());
  await Bun.write(output, archive);
  console.log(JSON.stringify({ input, output, sha256: createHash('sha256').update(archive).digest('hex'), translationsDeleted: translations.rows.length, before, after }, null, '\t'));
 } catch (error) { await db.exec('ROLLBACK'); throw error; }
} finally { await db.close(); }
process.exit(0);
