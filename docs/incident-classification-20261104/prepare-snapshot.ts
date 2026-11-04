/**
 * Prepare and verify the classified runtime snapshot locally. Never writes to Appwrite.
 * bun run docs/incident-classification-20261104/prepare-snapshot.ts INPUT.tar.gz OUTPUT.tar.gz
 *
 * INPUT must be the production runtime runtime-followup-20261102 (the file the live
 * Site's APPWRITE_SNAPSHOT_FILE_ID pointed to on 2026-11-04). The script applies
 * migration 0014 and the reviewed classification SQL, then proves that only the
 * intended columns and rows changed, and that a reload of the dump is identical.
 */
import { PGlite } from '@electric-sql/pglite';
import { createHash } from 'node:crypto';
import assert from 'node:assert/strict';

const [input, output] = process.argv.slice(2);
if (!input || !output || input === output) {
	throw new Error('Usage: bun run docs/incident-classification-20261104/prepare-snapshot.ts INPUT OUTPUT');
}
const dir = 'docs/incident-classification-20261104';
const digest = (value: Uint8Array | string) => createHash('sha256').update(value).digest('hex');
const bytes = Buffer.from(await Bun.file(input).arrayBuffer());
assert.equal(digest(bytes), '18a93484b5fcba5c844c186dd3238f4ed58fa7c90b57e59ae5e560a7f9f01c76', 'Unexpected input snapshot (expected production runtime-followup-20261102)');

const migrationTag = '0014_incident_classification_model';
const migration = await Bun.file(`drizzle/${migrationTag}.sql`).text();
const journal = await Bun.file('drizzle/meta/_journal.json').json();
const journalEntry = journal.entries.find((e: { tag: string }) => e.tag === migrationTag);
assert.ok(journalEntry, 'Migration journal entry missing');
const applySql = await Bun.file(`${dir}/apply-classification.sql`).text();
const manifest = await Bun.file('docs/incident-registry-counts.json').json();

// Columns each table may change, and whether rows may be deleted or added.
const allowed: Record<string, { columns?: string[]; deletes?: boolean; inserts?: boolean }> = {
	'public.incidents': {},
	'public.incident_evidence_sources': {},
	'public.incident_classifications': { columns: ['category', 'subcategory', 'taxonomy', 'taxonomy_version', 'is_primary'], deletes: true, inserts: true },
	'public.incident_attackers': { columns: ['incident_role', 'attribution_basis', 'attribution_confidence'], deletes: true, inserts: true },
	'public.attackers': { columns: ['actor_form', 'motivation', 'actor_type'], deletes: true },
	'public.victims': { columns: ['entity_sector'] },
	'public.incident_victims': { columns: ['sector'] },
	'public.record_translations': { deletes: true, inserts: true },
	'drizzle.__drizzle_migrations': { inserts: true }
};

type Snapshot = Map<string, Map<string, string>>;
async function rowsByKey(db: PGlite, columnsFrom?: Map<string, string[]>) {
	const tables = (await db.query<{ s: string; t: string }>(`
		SELECT table_schema s, table_name t FROM information_schema.tables
		WHERE table_type = 'BASE TABLE' AND table_schema NOT IN ('pg_catalog', 'information_schema')
		ORDER BY 1, 2`)).rows;
	const result: Snapshot = new Map();
	const columns = new Map<string, string[]>();
	for (const { s, t } of tables) {
		const name = `${s}.${t}`;
		const cols = columnsFrom?.get(name) ?? (await db.query<{ c: string }>(
			`SELECT column_name c FROM information_schema.columns WHERE table_schema = $1 AND table_name = $2 ORDER BY ordinal_position`, [s, t]
		)).rows.map((r) => r.c);
		columns.set(name, cols);
		const pk = (await db.query<{ c: string }>(`
			SELECT a.attname c FROM pg_index i
			JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY(i.indkey)
			WHERE i.indrelid = $1::regclass AND i.indisprimary ORDER BY a.attname`, [`"${s}"."${t}"`])).rows.map((r) => r.c);
		const keyCols = pk.length ? pk : cols;
		const select = cols.map((c) => `"${c}"::text AS "${c}"`).join(', ');
		const rows = (await db.query<Record<string, string | null>>(`SELECT ${select} FROM "${s}"."${t}"`)).rows;
		const byKey = new Map<string, string>();
		for (const row of rows) byKey.set(JSON.stringify(keyCols.map((c) => row[c])), JSON.stringify(row));
		result.set(name, byKey);
	}
	return { rows: result, columns };
}

function compare(before: Snapshot, after: Snapshot) {
	const summary: Record<string, { deleted: number; inserted: number; changed: Record<string, number> }> = {};
	for (const [table, rows] of before) {
		const next = after.get(table);
		assert.ok(next, `${table} disappeared`);
		const rule = allowed[table];
		const changed: Record<string, number> = {};
		let deleted = 0;
		for (const [key, raw] of rows) {
			const now = next.get(key);
			if (now === undefined) {
				assert.ok(rule?.deletes, `${table}: unexpected deletion ${key}`);
				deleted++;
				continue;
			}
			if (now === raw) continue;
			const a = JSON.parse(raw), b = JSON.parse(now);
			for (const col of Object.keys(a)) {
				if (a[col] === b[col]) continue;
				assert.ok(rule?.columns?.includes(col), `${table}.${col}: unexpected change for ${key}`);
				changed[col] = (changed[col] ?? 0) + 1;
			}
		}
		const inserted = [...next.keys()].filter((k) => !rows.has(k)).length;
		assert.ok(inserted === 0 || rule?.inserts, `${table}: unexpected insertions`);
		if (deleted || inserted || Object.keys(changed).length) summary[table] = { deleted, inserted, changed };
	}
	return summary;
}

async function counts(db: PGlite) {
	const n = async (q: string, params: unknown[] = []) => (await db.query<{ n: number }>(q, params)).rows[0].n;
	const tables: Record<string, number> = {};
	for (const name of Object.keys(manifest.tables)) {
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
		incidentType: await q('select incident_type::text k, count(*)::int n from main_registry_incidents group by 1 order by 2 desc'),
		evidenceLevel: await q('select evidence_level::text k, count(*)::int n from main_registry_incidents group by 1 order by 2 desc'),
		evidenceOrigin: await q('select evidence_origin::text k, count(*)::int n from registry_incident_evidence_sources group by 1 order by 2 desc'),
		victimSector: await q('select sector::text k, count(distinct victim_id)::int n from registry_incident_victims group by 1 order by 2 desc'),
		distinctSubcategories: (await db.query<{ n: number }>('select count(distinct subcategory)::int n from registry_incident_primary_classifications')).rows[0].n,
		unattributedIncidents: (await db.query<{ n: number }>('select count(*)::int n from main_registry_incidents i where not exists (select 1 from incident_attackers a where a.incident_id = i.id)')).rows[0].n
	};
}

const db = await PGlite.create({ loadDataDir: new Blob([bytes]) });
try {
	await db.exec('SET search_path TO public, drizzle');
	// 0011–0013 were applied by earlier releases without migration records.
	const nullable = async (table: string, column: string) => (await db.query<{ n: string }>(
		`select is_nullable n from information_schema.columns where table_schema='public' and table_name=$1 and column_name=$2`, [table, column]
	)).rows[0]?.n;
	assert.equal(await nullable('incident_impacts', 'service_disrupted'), 'YES', 'Migration 0011 missing');
	assert.equal(await nullable('victims', 'public_service'), 'YES', 'Migration 0013 missing');
	assert.equal(await nullable('incidents', 'incident_type'), undefined, 'Migration 0014 already applied');

	const before = await rowsByKey(db);
	await db.exec(migration);
	await db.query('INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ($1, $2)', [digest(migration), journalEntry.when]);
	await db.exec(applySql);

	const after = await rowsByKey(db, before.columns);
	const changes = compare(before.rows, after.rows);
	// The only classification row removed is Palpitar's misplaced secondary (see build-apply-sql.ts).
	assert.equal(changes['public.incident_classifications']?.deleted ?? 0, 1, 'Unexpected classification deletions');
	const afterCounts = await counts(db);
	const report = await distributions(db);

	const archive = Buffer.from(await (await db.dumpDataDir('gzip')).arrayBuffer());
	const restored = await PGlite.create({ loadDataDir: new Blob([archive]) });
	try {
		await restored.exec('SET search_path TO public, drizzle');
		const reloaded = await rowsByKey(restored);
		const current = await rowsByKey(db);
		for (const [table, rows] of current.rows) {
			assert.deepEqual([...(reloaded.rows.get(table) ?? new Map())].sort(), [...rows].sort(), `${table}: reload differs`);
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
	console.log(JSON.stringify({ input, output, sha256: digest(archive), counts: afterCounts, distributions: report, changes }, null, '\t'));
} finally {
	await db.close();
}
process.exit(0);
