/**
 * Apply migration 0016, the exposure figures and the theft flags to a runtime
 * snapshot, locally. Never writes to Appwrite.
 *
 * bun docs/exposure-figures-20261223/prepare-snapshot.ts INPUT.tar.gz OUTPUT.tar.gz
 *
 * INPUT must be the runtime that production served on 2026-12-23. The script
 * proves that the only existing rows that change are the listed theft flags,
 * that the only new rows are the figures, and that a reload is identical.
 */
import { PGlite } from '@electric-sql/pglite';
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { gunzipSync, gzipSync } from 'node:zlib';
import type { Final } from './build';

const INPUT_SHA256 = 'eca6e34a2fee090f5aae84b551fd0fc5b55236d4c70862dc9f8fc4411f63e714';
const MAX_ARCHIVE_BYTES = 9_500_000;
const MIGRATION = '0016_exposure_figures';
const FIGURES = 'public.incident_exposure_figures';
const MIGRATIONS = 'drizzle.__drizzle_migrations';
const IMPACTS = 'public.incident_impacts';
const dir = 'docs/exposure-figures-20261223';

const [input, output] = process.argv.slice(2);
if (!input || !output || input === output) throw new Error(`Usage: bun ${dir}/prepare-snapshot.ts INPUT OUTPUT`);
const digest = (value: Uint8Array | string) => createHash('sha256').update(value).digest('hex');
const bytes = Buffer.from(await Bun.file(input).arrayBuffer());
assert.equal(digest(bytes), INPUT_SHA256, 'Unexpected input: production may serve a newer runtime');

const migration = await Bun.file(`drizzle/${MIGRATION}.sql`).text();
const journal = (await Bun.file('drizzle/meta/_journal.json').json()) as { entries: { tag: string; when: number }[] };
const entry = journal.entries.find((e) => e.tag === MIGRATION);
assert.ok(entry, 'Migration journal entry missing');
const { figures, theft } = (await Bun.file(`${dir}/figures.json`).json()) as Final;
const manifest = (await Bun.file('docs/incident-registry-counts.json').json()) as { tables: Record<string, number>; registryStatuses: Record<string, number> };

/** Every row of every table as text, by primary key. */
async function rowsByKey(db: PGlite) {
	const tables = (await db.query<{ s: string; t: string }>(`
		SELECT table_schema s, table_name t FROM information_schema.tables
		WHERE table_type = 'BASE TABLE' AND table_schema NOT IN ('pg_catalog', 'information_schema')`)).rows;
	const result = new Map<string, Map<string, Record<string, string | null>>>();
	for (const { s, t } of tables) {
		const cols = (await db.query<{ c: string }>('SELECT column_name c FROM information_schema.columns WHERE table_schema = $1 AND table_name = $2 ORDER BY ordinal_position', [s, t])).rows.map((r) => r.c);
		const pk = (await db.query<{ c: string }>(`
			SELECT a.attname c FROM pg_index i JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY(i.indkey)
			WHERE i.indrelid = $1::regclass AND i.indisprimary ORDER BY a.attname`, [`"${s}"."${t}"`])).rows.map((r) => r.c);
		const rows = (await db.query<Record<string, string | null>>(`SELECT ${cols.map((c) => `"${c}"::text AS "${c}"`).join(', ')} FROM "${s}"."${t}"`)).rows;
		result.set(`${s}.${t}`, new Map(rows.map((row) => [JSON.stringify((pk.length ? pk : cols).map((c) => row[c])), row])));
	}
	return result;
}

async function counts(db: PGlite) {
	const n = async (sql: string, params: unknown[] = []) => (await db.query<{ n: number }>(sql, params)).rows[0].n;
	const tables: Record<string, number> = {};
	for (const name of [...new Set([...Object.keys(manifest.tables), 'incident_exposure_figures'])].sort()) tables[name] = await n(`SELECT count(*)::int n FROM "${name}"`);
	const registryStatuses: Record<string, number> = {};
	for (const status of Object.keys(manifest.registryStatuses)) registryStatuses[status] = await n('SELECT count(*)::int n FROM incidents WHERE registry_status = $1', [status]);
	return {
		tables,
		registryStatuses,
		publicScope: {
			incidents: await n('SELECT count(*)::int n FROM main_registry_incidents'),
			sources: await n('SELECT count(*)::int n FROM registry_incident_evidence_sources'),
			events: await n('SELECT count(*)::int n FROM registry_incident_chronology_events'),
			victims: await n('SELECT count(DISTINCT victim_id)::int n FROM registry_incident_victims'),
			attackers: await n('SELECT count(DISTINCT attacker_id)::int n FROM registry_incident_attackers')
		}
	};
}

const db = await PGlite.create({ loadDataDir: new Blob([bytes]) });
await db.exec('SET search_path TO public, drizzle');
const before = await rowsByKey(db);
assert.ok(!before.has(FIGURES), 'Migration 0016 is already applied');

await db.exec(migration);
await db.query('INSERT INTO drizzle.__drizzle_migrations (id, hash, created_at) SELECT COALESCE(max(id), 0) + 1, $1, $2 FROM drizzle.__drizzle_migrations', [digest(migration), entry.when]);
await db.transaction(async (tx) => {
	for (const f of figures)
		await tx.query(
			`INSERT INTO incident_exposure_figures (incident_id, basis, unit, amount, in_total, overlap_group, source_id, evidence_location, evidence_quote, note)
			VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)`,
			[f.incident_id, f.basis, f.unit, f.amount, f.in_total, f.overlap_group, f.source_id, f.evidence_location, f.quote, f.note]
		);
	for (const { incident_id, from, to } of theft) {
		const { affectedRows } = await tx.query(
			`INSERT INTO incident_impacts (incident_id, exfiltration_claimed, exfiltration_confirmed) VALUES ($1, $2, $3)
			ON CONFLICT (incident_id) DO UPDATE SET exfiltration_claimed = $2, exfiltration_confirmed = $3, updated_at = now()
			WHERE incident_impacts.exfiltration_claimed IS NOT DISTINCT FROM $4 AND incident_impacts.exfiltration_confirmed IS NOT DISTINCT FROM $5`,
			[incident_id, to.claimed, to.confirmed, from.claimed, from.confirmed]
		);
		assert.equal(affectedRows, 1, `${incident_id}: the stored theft flags are not the expected ones`);
	}
});

const after = await rowsByKey(db);
const flags = new Set(theft.map((t) => JSON.stringify([t.incident_id])));
const changed: Record<string, number> = {};
const added: Record<string, number> = {};
for (const [table, rows] of after) {
	const old = before.get(table);
	assert.ok(old || table === FIGURES, `${table}: unexpected new table`);
	for (const [key, row] of rows) {
		const was = old?.get(key);
		if (!was) {
			assert.ok(table === FIGURES || table === MIGRATIONS || (table === IMPACTS && flags.has(key)), `${table}: unexpected new row ${key}`);
			added[table] = (added[table] ?? 0) + 1;
			continue;
		}
		const columns = Object.keys(row).filter((c) => row[c] !== was[c]);
		if (!columns.length) continue;
		assert.ok(table === IMPACTS && flags.has(key), `${table}: unexpected change ${key}`);
		assert.ok(columns.every((c) => ['exfiltration_claimed', 'exfiltration_confirmed', 'updated_at'].includes(c)), `${key}: ${columns}`);
		changed[table] = (changed[table] ?? 0) + 1;
	}
}
for (const [table, rows] of before) for (const key of rows.keys()) assert.ok(after.get(table)?.has(key), `${table}: row deleted ${key}`);
assert.equal(added[FIGURES], figures.length);
assert.equal(added[MIGRATIONS], 1);
assert.equal((changed[IMPACTS] ?? 0) + (added[IMPACTS] ?? 0), theft.length);

// Appwrite takes this file only as a single, unchunked upload: rewrite the tables,
// drop the old write-ahead log instead of recycling it, and compress harder.
await db.exec('VACUUM FULL');
await db.exec('SET wal_recycle = off');
for (let i = 0; i < 2; i++) await db.exec('SELECT pg_switch_wal(); CHECKPOINT;');
const archive = gzipSync(gunzipSync(Buffer.from(await (await db.dumpDataDir('gzip')).arrayBuffer())), { level: 9 });
assert.ok(archive.length <= MAX_ARCHIVE_BYTES, `The archive has ${archive.length} bytes`);

const totals = await counts(db);
const restored = await PGlite.create({ loadDataDir: new Blob([archive]) });
await restored.exec('SET search_path TO public, drizzle');
const reloaded = await rowsByKey(restored);
for (const [table, rows] of after) assert.deepEqual(reloaded.get(table), rows, `${table}: reload differs`);
assert.deepEqual(await counts(restored), totals, 'Counts differ after a reload');

if (process.env.WRITE_MANIFEST === '1') await Bun.write('docs/incident-registry-counts.json', JSON.stringify(totals, null, '\t') + '\n');
else assert.deepEqual(totals, manifest, 'The count manifest does not match (WRITE_MANIFEST=1 to record it)');
await Bun.write(output, archive);
console.log(JSON.stringify({ output, sha256: digest(archive), bytes: archive.length, added, changed, counts: totals }, null, '\t'));
process.exit(0);
