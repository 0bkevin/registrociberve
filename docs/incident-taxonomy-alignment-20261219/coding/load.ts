/**
 * The coded incidents: batches 1–8 (first pass, against runtime r2), batch 9
 * (incidents added by runtime r4) and revisions-r4.json. A revision replaces
 * the dimensions it lists; the batches themselves stay as the coders left them.
 *
 * As a script it writes the merged coding, in dossier order, for validate.ts.
 * bun docs/incident-taxonomy-alignment-20261219/coding/load.ts DOSSIERS.json MERGED.json
 */
import assert from 'node:assert/strict';

export type Evidence = { where: 'source' | 'description' | 'impact'; source_id?: string; quote: string };
export type Coded = {
	id: string;
	assets: { asset_type: string; primary: boolean; evidence?: Evidence }[];
	techniques?: { attack_id: string; tactic: string; evidence: Evidence; note?: string }[];
	campaigns?: { name: string; evidence: Evidence }[];
	secondary_rsit?: { pair: string; evidence: Evidence }[];
	note?: string;
};
type Revision = Partial<Omit<Coded, 'id'>> & { id: string; reason: string };

const here = new URL('.', import.meta.url).pathname;
const BATCHES = 9;

export async function loadCoded() {
	const batches = await Promise.all(
		Array.from({ length: BATCHES }, async (_, b) => (await Bun.file(`${here}output/batch-${b + 1}.json`).json()) as Coded[])
	);
	const byId = new Map<string, Coded>();
	for (const item of batches.flat()) {
		assert.ok(!byId.has(item.id), `duplicated incident ${item.id}`);
		byId.set(item.id, item);
	}
	const revised = new Set<string>();
	for (const { reason, ...revision } of (await Bun.file(`${here}revisions-r4.json`).json()) as Revision[]) {
		const original = byId.get(revision.id);
		assert.ok(original, `revision of an unknown incident ${revision.id}`);
		assert.ok(!revised.has(revision.id), `incident revised twice ${revision.id}`);
		assert.ok(reason, `${revision.id}: a revision needs a reason`);
		revised.add(revision.id);
		byId.set(revision.id, { ...original, ...revision });
	}
	return [...byId.values()];
}

if (import.meta.main) {
	const [dossierPath, outPath] = process.argv.slice(2);
	if (!dossierPath || !outPath) throw new Error('usage: load.ts <dossiers.json> <merged.json>');
	const order = ((await Bun.file(dossierPath).json()) as { id: string }[]).map((d) => d.id);
	const rank = new Map(order.map((id, index) => [id, index]));
	const coded = await loadCoded();
	coded.sort((a, b) => (rank.get(a.id) ?? Infinity) - (rank.get(b.id) ?? Infinity));
	await Bun.write(outPath, JSON.stringify(coded));
	console.log(`${coded.length} incidents`);
}
