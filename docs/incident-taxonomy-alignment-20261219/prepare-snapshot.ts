/**
 * Prepare and verify the taxonomy-aligned runtime snapshot locally. Never writes to Appwrite.
 * bun run docs/incident-taxonomy-alignment-20261219/prepare-snapshot.ts INPUT.tar.gz OUTPUT.tar.gz
 *
 * INPUT must be the production runtime runtime-source-audit-20261222 (the file the live
 * Site's APPWRITE_SNAPSHOT_FILE_ID pointed to on 2026-12-22). The script applies
 * base-corrections/corrections.json, migration 0015 and apply-taxonomy.sql, then
 * proves that the only existing rows that changed are the ones listed in the
 * corrections, that the only new rows are the listed additions and the coding,
 * and that a reload is identical.
 */
import { PGlite } from '@electric-sql/pglite';
import { createHash } from 'node:crypto';
import { gunzipSync, gzipSync } from 'node:zlib';
import assert from 'node:assert/strict';
import { applyCorrections } from './base-corrections/apply';

const INPUT_SHA256 = '4ba8ea97fdc375394a6bace6435bafe65e478e04cd847ec4162919a8f761b51c';
const MAX_ARCHIVE_BYTES = 9_500_000;
const [input, output] = process.argv.slice(2);
if (!input || !output || input === output) {
	throw new Error('Usage: bun run docs/incident-taxonomy-alignment-20261219/prepare-snapshot.ts INPUT OUTPUT');
}
const dir = 'docs/incident-taxonomy-alignment-20261219';
const digest = (value: Uint8Array | string) => createHash('sha256').update(value).digest('hex');
const bytes = Buffer.from(await Bun.file(input).arrayBuffer());
assert.equal(digest(bytes), INPUT_SHA256, 'Unexpected input snapshot (expected production runtime-source-audit-20261222)');

const migrationTag = '0015_taxonomy_alignment';
const migration = await Bun.file(`drizzle/${migrationTag}.sql`).text();
const journal = await Bun.file('drizzle/meta/_journal.json').json();
const journalEntry = journal.entries.find((e: { tag: string }) => e.tag === migrationTag);
assert.ok(journalEntry, 'Migration journal entry missing');
const applySql = await Bun.file(`${dir}/apply-taxonomy.sql`).text();
const expected = JSON.parse(applySql.split('\n')[2].replace(/^-- /, '')) as Record<string, number>;
const manifest = await Bun.file('docs/incident-registry-counts.json').json();

// Existing tables may only gain rows, and only the rows listed in the base
// corrections may change. No row may disappear.
const insertOnly = new Set(['public.incident_classifications', 'public.record_translations', 'drizzle.__drizzle_migrations']);
const newTables = ['incident_assets', 'incident_attack_techniques', 'campaigns', 'incident_campaigns'];

type Snapshot = Map<string, Map<string, string>>;
async function rowsByKey(db: PGlite) {
	const tables = (await db.query<{ s: string; t: string }>(`
		SELECT table_schema s, table_name t FROM information_schema.tables
		WHERE table_type = 'BASE TABLE' AND table_schema NOT IN ('pg_catalog', 'information_schema')
		ORDER BY 1, 2`)).rows;
	const result: Snapshot = new Map();
	for (const { s, t } of tables) {
		const cols = (await db.query<{ c: string }>(
			`SELECT column_name c FROM information_schema.columns WHERE table_schema = $1 AND table_name = $2 ORDER BY ordinal_position`, [s, t]
		)).rows.map((r) => r.c);
		const pk = (await db.query<{ c: string }>(`
			SELECT a.attname c FROM pg_index i
			JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY(i.indkey)
			WHERE i.indrelid = $1::regclass AND i.indisprimary ORDER BY a.attname`, [`"${s}"."${t}"`])).rows.map((r) => r.c);
		const keyCols = pk.length ? pk : cols;
		const select = cols.map((c) => `"${c}"::text AS "${c}"`).join(', ');
		const rows = (await db.query<Record<string, string | null>>(`SELECT ${select} FROM "${s}"."${t}"`)).rows;
		const byKey = new Map<string, string>();
		for (const row of rows) byKey.set(JSON.stringify(keyCols.map((c) => row[c])), JSON.stringify(row));
		result.set(`${s}.${t}`, byKey);
	}
	return result;
}

function compare(before: Snapshot, after: Snapshot, touched: Map<string, Set<string>>, additions: Map<string, number>) {
	const inserted: Record<string, number> = {};
	const corrected: Record<string, number> = {};
	for (const [table, rows] of before) {
		const next = after.get(table);
		assert.ok(next, `${table} disappeared`);
		const allowed = touched.get(table.replace(/^public\./, '')) ?? new Set<string>();
		for (const [key, raw] of rows) {
			const now = next.get(key);
			assert.ok(now, `${table}: existing row deleted ${key}`);
			if (now === raw) continue;
			const [id] = JSON.parse(key) as (string | null)[];
			assert.ok(id && allowed.has(id), `${table}: existing row changed outside the corrections ${key}`);
			corrected[table] = (corrected[table] ?? 0) + 1;
		}
		const added = next.size - rows.size;
		const listed = additions.get(table.replace(/^public\./, '')) ?? 0;
		assert.ok(added === listed || (added > listed && insertOnly.has(table)), `${table}: unexpected insertions`);
		if (added) inserted[table] = added;
	}
	for (const table of after.keys()) {
		if (before.has(table)) continue;
		assert.ok(newTables.includes(table.replace(/^public\./, '')), `${table}: unexpected new table`);
		inserted[table] = after.get(table)!.size;
	}
	return { inserted, corrected };
}

async function counts(db: PGlite) {
	const n = async (q: string, params: unknown[] = []) => (await db.query<{ n: number }>(q, params)).rows[0].n;
	const tables: Record<string, number> = {};
	const names = [...new Set([...Object.keys(manifest.tables), ...newTables])].sort();
	for (const name of names) {
		assert.match(name, /^[a-z_]+$/);
		tables[name] = await n(`select count(*)::int n from "${name}"`);
	}
	const registryStatuses: Record<string, number> = {};
	for (const status of Object.keys(manifest.registryStatuses)) {
		registryStatuses[status] = await n('select count(*)::int n from incidents where registry_status=$1', [status]);
	}
	const publicScope: Record<string, number> = {
		incidents: await n('select count(*)::int n from main_registry_incidents'),
		sources: await n('select count(*)::int n from registry_incident_evidence_sources'),
		events: await n('select count(*)::int n from registry_incident_chronology_events'),
		victims: await n('select count(distinct victim_id)::int n from registry_incident_victims'),
		attackers: await n('select count(distinct attacker_id)::int n from registry_incident_attackers')
	};
	return { tables, registryStatuses, publicScope };
}

async function distributions(db: PGlite) {
	const q = async (sql: string) => Object.fromEntries((await db.query<{ k: string; n: number }>(sql)).rows.map((r) => [r.k, r.n]));
	return {
		primaryAsset: await q('select asset_type::text k, count(*)::int n from registry_incident_assets where is_primary group by 1 order by 2 desc, 1'),
		allAssets: await q('select asset_type::text k, count(*)::int n from registry_incident_assets group by 1 order by 2 desc, 1'),
		techniques: await q("select attack_id || ' ' || attack_name k, count(*)::int n from registry_incident_attack_techniques group by 1 order by 2 desc, 1"),
		tactics: await q('select tactic k, count(distinct incident_id)::int n from registry_incident_attack_techniques group by 1 order by 2 desc, 1'),
		techniqueConfidence: await q('select confidence_level::text k, count(*)::int n from registry_incident_attack_techniques group by 1 order by 1'),
		incidentsWithTechnique: (await db.query<{ n: number }>('select count(distinct incident_id)::int n from registry_incident_attack_techniques')).rows[0].n,
		campaigns: await q('select c.name k, count(*)::int n from registry_incident_campaigns l join campaigns c on c.id = l.campaign_id group by 1 order by 2 desc, 1'),
		secondaryEffectRows: (await db.query<{ n: number }>("select count(*)::int n from registry_incident_classifications where not is_primary")).rows[0].n,
		incidentsWithSecondaryEffect: (await db.query<{ n: number }>("select count(distinct incident_id)::int n from registry_incident_classifications where not is_primary")).rows[0].n
	};
}

const db = await PGlite.create({ loadDataDir: new Blob([bytes]) });
try {
	await db.exec('SET search_path TO public, drizzle');
	const applied = (await db.query<{ r: string | null }>("select to_regclass('public.incident_assets')::text r")).rows[0].r;
	assert.equal(applied, null, 'Migration 0015 already applied');
	const before = await rowsByKey(db);
	const { touched, added } = await applyCorrections(db);
	const newTranslations = [...(touched.get('record_translations') ?? [])].filter(
		(id) => !before.get('public.record_translations')?.has(JSON.stringify([id]))
	).length + (added.get('record_translations') ?? 0);
	await db.exec(migration);
	// The id sequence lags the restored rows, so take the next id explicitly.
	await db.query(
		'INSERT INTO drizzle.__drizzle_migrations (id, hash, created_at) SELECT COALESCE(max(id), 0) + 1, $1, $2 FROM drizzle.__drizzle_migrations',
		[digest(migration), journalEntry.when]
	);
	await db.exec(applySql);

	const after = await rowsByKey(db);
	const { inserted, corrected } = compare(before, after, touched, added);
	assert.equal(inserted['public.incident_classifications'], expected.secondary + (added.get('incident_classifications') ?? 0), 'Unexpected classification insertions');
	assert.equal(inserted['public.record_translations'], expected.campaigns + newTranslations, 'Unexpected translation insertions');
	assert.equal(inserted['drizzle.__drizzle_migrations'], 1, 'Expected exactly one migration record');
	const afterCounts = await counts(db);
	const report = await distributions(db);

	// Appwrite takes this file only as a single, unchunked upload: rewrite the tables,
	// drop the old write-ahead log instead of recycling it, and compress harder.
	await db.exec('VACUUM FULL');
	await db.exec('SET wal_recycle = off');
	for (let i = 0; i < 2; i++) {
		await db.exec('SELECT pg_switch_wal()');
		await db.exec('CHECKPOINT');
	}
	const archive = gzipSync(gunzipSync(Buffer.from(await (await db.dumpDataDir('gzip')).arrayBuffer())), { level: 9 });
	assert.ok(archive.length <= MAX_ARCHIVE_BYTES, `The archive has ${archive.length} bytes`);
	const restored = await PGlite.create({ loadDataDir: new Blob([archive]) });
	try {
		await restored.exec('SET search_path TO public, drizzle');
		const reloaded = await rowsByKey(restored);
		for (const [table, rows] of after) {
			assert.deepEqual([...(reloaded.get(table) ?? new Map())].sort(), [...rows].sort(), `${table}: reload differs`);
		}
		assert.deepEqual(await counts(restored), afterCounts, 'Dump reload counts differ');
	} finally {
		await restored.close();
	}
	if (process.env.WRITE_MANIFEST === '1') {
		await Bun.write('docs/incident-registry-counts.json', JSON.stringify(afterCounts, null, '\t') + '\n');
	} else {
		assert.deepEqual(afterCounts, manifest, 'Count manifest does not match prepared snapshot (WRITE_MANIFEST=1 to record)');
	}
	await Bun.write(output, archive);
	console.log(JSON.stringify({ input, output, sha256: digest(archive), corrected, inserted, counts: afterCounts, distributions: report }, null, '\t'));
} finally {
	await db.close();
}
process.exit(0);
