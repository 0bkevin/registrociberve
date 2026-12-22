/**
 * Export the canonical rows of the prepared snapshot for the private Appwrite
 * archive table, and record what the release must contain. Writes nothing to Appwrite.
 * bun docs/incident-taxonomy-alignment-20261219/release/stage.ts SNAPSHOT.tar.gz
 */
import { PGlite } from '@electric-sql/pglite';
import { createHash } from 'node:crypto';
import assert from 'node:assert/strict';

const [input] = process.argv.slice(2);
if (!input) throw new Error('usage: stage.ts SNAPSHOT.tar.gz');
const here = new URL('.', import.meta.url).pathname;
const sha = (value: Uint8Array | string) => createHash('sha256').update(value).digest('hex');
const manifest = (await Bun.file('docs/incident-registry-counts.json').json()) as { tables: Record<string, number>; publicScope: Record<string, number> };
const report = (await Bun.file('docs/incident-taxonomy-alignment-20261219/prepare-report.json').json()) as { sha256: string };
const bytes = new Uint8Array(await Bun.file(input).arrayBuffer());
assert.equal(sha(bytes), report.sha256, 'This is not the snapshot described in prepare-report.json');

const db = await PGlite.create({ loadDataDir: new Blob([bytes]) });
const rows: { source_table: string; source_key: string; payload: Record<string, unknown> }[] = [];
for (const [table, count] of Object.entries(manifest.tables)) {
	assert.match(table, /^[a-z_]+$/);
	const keys = (await db.query<{ c: string }>(
		`SELECT a.attname c FROM pg_index i CROSS JOIN LATERAL unnest(i.indkey) WITH ORDINALITY k(n, pos)
		JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = k.n
		WHERE i.indrelid = $1::regclass AND i.indisprimary ORDER BY k.pos`, [`public.${table}`])).rows.map((r) => r.c);
	assert.ok(keys.length > 0, `${table} has no primary key`);
	const found = (await db.query<{ payload: string }>(`SELECT row_to_json(t)::text payload FROM public.${table} t`)).rows;
	assert.equal(found.length, count, `${table}: unexpected row count`);
	for (const row of found) {
		const payload = JSON.parse(row.payload) as Record<string, unknown>;
		rows.push({ source_table: table, source_key: keys.map((k) => `${k}=${String(payload[k])}`).join('|'), payload });
	}
}
await db.close();
rows.sort((a, b) => (`${a.source_table}:${a.source_key}` < `${b.source_table}:${b.source_key}` ? -1 : 1));
const canonical = JSON.stringify({ rows });
await Bun.write('.tmp/release/canonical-rows.json', canonical);
const staged = {
	table: 'registry_taxonomy_20261222',
	runtime: 'runtime-taxonomy-20261222',
	replaces: { table: 'registry_source_audit_20261222', runtime: 'runtime-source-audit-20261222', deployment: '6b2abdd7c6fc5dacc67e' },
	rows: rows.length,
	canonicalSha256: sha(canonical),
	runtimeSha256: report.sha256,
	runtimeBytes: bytes.length,
	publicScope: manifest.publicScope
};
await Bun.write(`${here}staged.json`, JSON.stringify(staged, null, '\t') + '\n');
console.log(JSON.stringify(staged));
process.exit(0);
