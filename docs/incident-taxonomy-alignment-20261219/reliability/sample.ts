/**
 * Draw the reproducible reliability sample: a stratified random sample of the
 * public registry incidents, stratified by primary ENISA RSIT category with
 * proportional allocation (largest remainder) and a floor of MIN_PER_STRATUM.
 *
 * bun run docs/incident-taxonomy-alignment-20261219/reliability/sample.ts RUNTIME.tar.gz [OUT.json]
 *
 * RUNTIME is the taxonomy-aligned production snapshot (runtime-taxonomy-20261219).
 * Only the primary RSIT category is read, so the sample does not depend on the
 * coding under test. Same snapshot + same seed => same sample.
 */
import { PGlite } from '@electric-sql/pglite';
import { createHash } from 'node:crypto';
import { mulberry32, shuffle } from './random.ts';

export const SEED = 20261219;
const FRACTION = 0.2;
const MIN_PER_STRATUM = 2;
const SNAPSHOT_SHA256 = 'b7275dd3fa9a0ca37254e687df7f0481e9e5665296321616f890f44ddb6de5de';

/** Proportional allocation by largest remainder, with a per-stratum floor capped at the stratum size. */
export function allocate(sizes: Map<string, number>, total: number, min: number) {
	const population = [...sizes.values()].reduce((a, b) => a + b, 0);
	const quota = new Map([...sizes].map(([k, size]) => [k, (total * size) / population]));
	const alloc = new Map([...sizes].map(([k, size]) => [k, Math.min(size, Math.max(min, Math.floor(quota.get(k)!)))]));
	let left = total - [...alloc.values()].reduce((a, b) => a + b, 0);
	const byRemainder = [...sizes.keys()]
		.filter((k) => alloc.get(k)! < sizes.get(k)!)
		.sort((a, b) => quota.get(b)! - Math.floor(quota.get(b)!) - (quota.get(a)! - Math.floor(quota.get(a)!)) || a.localeCompare(b));
	for (const k of byRemainder) {
		if (left <= 0) break;
		if (alloc.get(k)! >= quota.get(k)!) continue; // already lifted by the floor
		alloc.set(k, alloc.get(k)! + 1);
		left--;
	}
	return alloc;
}

if (import.meta.main) {
	const [input, out = 'docs/incident-taxonomy-alignment-20261219/reliability/sample.json'] = process.argv.slice(2);
	if (!input) throw new Error('Usage: sample.ts RUNTIME.tar.gz [OUT.json]');
	const bytes = new Uint8Array(await Bun.file(input).arrayBuffer());
	const sha256 = createHash('sha256').update(bytes).digest('hex');
	if (sha256 !== SNAPSHOT_SHA256) throw new Error(`Unexpected snapshot ${sha256}; expected runtime-taxonomy-20261219`);

	const db = await PGlite.create(undefined, { loadDataDir: new Blob([bytes]) });
	const { rows } = await db.query<{ id: string; category: string }>(`
		SELECT m.id, c.category
		FROM main_registry_incidents m
		JOIN incident_classifications c ON c.incident_id = m.id AND c.is_primary
		ORDER BY m.id`);
	await db.close();
	if (new Set(rows.map((r) => r.id)).size !== rows.length) throw new Error('An incident has more than one primary RSIT category');

	const strata = new Map<string, string[]>();
	for (const r of rows) strata.set(r.category, [...(strata.get(r.category) ?? []), r.id]);
	const sorted = new Map([...strata].sort(([a], [b]) => a.localeCompare(b)));
	const target = Math.round(rows.length * FRACTION);
	const alloc = allocate(new Map([...sorted].map(([k, ids]) => [k, ids.length])), target, MIN_PER_STRATUM);

	// One PRNG stream, strata visited in alphabetical order, ids sorted before shuffling.
	const random = mulberry32(SEED);
	const units: { id: string; stratum: string }[] = [];
	const summary: Record<string, { population: number; sampled: number }> = {};
	for (const [stratum, ids] of sorted) {
		const k = alloc.get(stratum)!;
		for (const id of shuffle([...ids].sort(), random).slice(0, k)) units.push({ id, stratum });
		summary[stratum] = { population: ids.length, sampled: k };
	}

	const result = {
		design: 'stratified random sample, strata = primary ENISA RSIT category, proportional allocation (largest remainder), min 2 per stratum',
		prng: 'mulberry32',
		seed: SEED,
		fraction: FRACTION,
		snapshot: { file: 'runtime-taxonomy-20261219.tar.gz', sha256 },
		population: rows.length,
		n: units.length,
		strata: summary,
		units
	};
	await Bun.write(out, JSON.stringify(result, null, '\t') + '\n');
	console.log(`${units.length} of ${rows.length} incidents`, summary);
}
