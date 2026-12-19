/**
 * Compare two independent codings of the reliability sample, variable by
 * variable, with Krippendorff's alpha (nominal or MASI), percent agreement and
 * a seeded 95% bootstrap confidence interval over units.
 *
 * bun run docs/incident-taxonomy-alignment-20261219/reliability/compare.ts \
 *   --sample docs/incident-taxonomy-alignment-20261219/reliability/sample.json \
 *   --a 'docs/incident-taxonomy-alignment-20261219/coding/output/batch-*.json' --a-label "coder 1" \
 *   --b docs/incident-taxonomy-alignment-20261219/reliability/coder-b-pilot.json --b-label "coder B" \
 *   [--out docs/incident-taxonomy-alignment-20261219/reliability/report]
 *
 * --a and --b take a file or a glob and may be repeated; every file is a JSON
 * array in the coding/output shape. Only sample ids are compared. Writes
 * OUT.json and OUT.md (default reliability/report.{json,md}).
 */
import { parseArgs } from 'node:util';
import { dirname, join } from 'node:path';
import { alpha, masi, nominal, setKey, type Data, type Distance } from './krippendorff.ts';
import { mulberry32 } from './random.ts';

type Coding = {
	id: string;
	assets?: { asset_type: string; primary?: boolean }[];
	techniques?: { attack_id: string; tactic: string }[];
	campaigns?: { name: string }[];
	secondary_rsit?: { pair: string }[];
};
type Sample = { seed: number; units: { id: string; stratum: string }[] };

export const BOOTSTRAP_SEED = 20261219;
export const BOOTSTRAP_RESAMPLES = 1000;

/** Campaign names are compared case-, accent-, '#'- and punctuation-insensitively ("#OpVenezuela" = "Op Venezuela"). */
export const campaignKey = (name: string) =>
	name.normalize('NFKD').replace(/\p{M}/gu, '').toLowerCase().replace(/[^a-z0-9]/g, '');

type Variable<T> = {
	key: string;
	label: string;
	level: 'nominal' | 'MASI';
	extract: (c: Coding) => T;
	distance: Distance<T>;
	identity: (v: T) => string;
};
const setVar = (key: string, label: string, extract: (c: Coding) => string[]): Variable<ReadonlySet<string>> => ({
	key, label, level: 'MASI', extract: (c) => new Set(extract(c)), distance: masi, identity: setKey
});
const nomVar = (key: string, label: string, extract: (c: Coding) => string): Variable<string> => ({
	key, label, level: 'nominal', extract, distance: nominal, identity: String
});

export const VARIABLES = [
	nomVar('primary_asset', 'Primary asset', (c) => c.assets?.find((a) => a.primary)?.asset_type ?? 'none'),
	setVar('asset_set', 'Asset set', (c) => (c.assets ?? []).map((a) => a.asset_type)),
	nomVar('has_technique', 'Has any ATT&CK technique', (c) => String((c.techniques ?? []).length > 0)),
	setVar('technique_set', 'Technique set (technique level)', (c) => (c.techniques ?? []).map((t) => t.attack_id)),
	setVar('technique_parent_set', 'Technique set (parent level)', (c) => (c.techniques ?? []).map((t) => t.attack_id.split('.')[0])),
	setVar('tactic_set', 'Tactic set', (c) => (c.techniques ?? []).map((t) => t.tactic)),
	setVar('campaign_set', 'Campaign set', (c) => (c.campaigns ?? []).map((x) => campaignKey(x.name))),
	setVar('secondary_rsit_set', 'Secondary RSIT set', (c) => (c.secondary_rsit ?? []).map((s) => s.pair))
] as Variable<unknown>[];

const display = (v: unknown) => (v instanceof Set ? [...v].sort() : v);

export function compareVariable<T>(v: Variable<T>, ids: string[], a: Map<string, Coding>, b: Map<string, Coding>) {
	const valuesA = ids.map((id) => (a.has(id) ? v.extract(a.get(id)!) : null));
	const valuesB = ids.map((id) => (b.has(id) ? v.extract(b.get(id)!) : null));
	const both = ids.map((_, i) => valuesA[i] !== null && valuesB[i] !== null);
	const paired = both.filter(Boolean).length;
	const agree = ids.filter((_, i) => both[i] && v.identity(valuesA[i]!) === v.identity(valuesB[i]!)).length;
	const compute = (rows: number[]) => alpha<T>([rows.map((i) => valuesA[i]), rows.map((i) => valuesB[i])] as Data<T>, v.distance, v.identity);
	const all = ids.map((_, i) => i);
	const point = compute(all);

	// Percentile bootstrap: resample units with replacement; undefined replicates (no variation) are dropped.
	const random = mulberry32(BOOTSTRAP_SEED);
	const replicates: number[] = [];
	for (let r = 0; r < BOOTSTRAP_RESAMPLES; r++) {
		const rows = all.map(() => all[Math.floor(random() * all.length)]);
		const value = compute(rows).alpha;
		if (!Number.isNaN(value)) replicates.push(value);
	}
	replicates.sort((x, y) => x - y);
	const quantile = (q: number) => (replicates.length ? replicates[Math.min(replicates.length - 1, Math.max(0, Math.ceil(q * replicates.length) - 1))] : NaN);

	const finite = (x: number) => (Number.isFinite(x) ? Number(x.toFixed(4)) : null);
	return {
		variable: v.key,
		label: v.label,
		level: v.level,
		alpha: finite(point.alpha),
		ci95: [finite(quantile(0.025)), finite(quantile(0.975))],
		bootstrap_defined: replicates.length,
		n_units: paired,
		percent_agreement: paired ? Number(((100 * agree) / paired).toFixed(1)) : null,
		observed_disagreement: finite(point.observedDisagreement),
		expected_disagreement: finite(point.expectedDisagreement),
		disagreements: ids
			.map((id, i) => ({ id, a: valuesA[i], b: valuesB[i], both: both[i] }))
			.filter((d) => d.both && v.identity(d.a!) !== v.identity(d.b!))
			.map((d) => ({ id: d.id, a: display(d.a), b: display(d.b) }))
	};
}

export const verdict = (x: number | null) => (x === null ? 'undefined' : x >= 0.8 ? 'reliable' : x >= 0.667 ? 'tentative' : 'unreliable');

export function markdownTable(results: ReturnType<typeof compareVariable>[]) {
	const f = (x: number | null) => (x === null ? 'n/a' : x.toFixed(3));
	const lines = [
		'| Variable | Level | α | 95% CI | n units | % agreement | Reading |',
		'|---|---|---:|---|---:|---:|---|'
	];
	for (const r of results)
		lines.push(`| ${r.label} | ${r.level} | ${f(r.alpha)} | [${f(r.ci95[0])}, ${f(r.ci95[1])}] | ${r.n_units} | ${r.percent_agreement ?? 'n/a'}% | ${verdict(r.alpha)} |`);
	return lines.join('\n');
}

async function readCodings(patterns: string[]) {
	const map = new Map<string, Coding>();
	const files: string[] = [];
	for (const pattern of patterns) {
		const matches = [...new Bun.Glob(pattern).scanSync({ cwd: '.' })].sort();
		for (const file of matches.length ? matches : [pattern]) {
			files.push(file);
			for (const item of (await Bun.file(file).json()) as Coding[]) {
				if (map.has(item.id)) throw new Error(`${item.id} appears twice in ${patterns.join(', ')}`);
				map.set(item.id, item);
			}
		}
	}
	return { map, files };
}

if (import.meta.main) {
	const here = dirname(new URL(import.meta.url).pathname);
	const { values } = parseArgs({
		options: {
			sample: { type: 'string', default: join(here, 'sample.json') },
			a: { type: 'string', multiple: true },
			b: { type: 'string', multiple: true },
			'a-label': { type: 'string', default: 'coder A' },
			'b-label': { type: 'string', default: 'coder B' },
			out: { type: 'string', default: join(here, 'report') }
		}
	});
	if (!values.a?.length || !values.b?.length) throw new Error('Usage: compare.ts --a <file|glob> --b <file|glob> [--sample sample.json] [--out report]');
	const sample = (await Bun.file(values.sample).json()) as Sample;
	const ids = sample.units.map((u) => u.id);
	const A = await readCodings(values.a);
	const B = await readCodings(values.b);
	const missing = (m: Map<string, Coding>) => ids.filter((id) => !m.has(id));

	const results = VARIABLES.map((v) => compareVariable(v, ids, A.map, B.map));
	const report = {
		generated_by: 'docs/incident-taxonomy-alignment-20261219/reliability/compare.ts',
		sample: { file: values.sample, n: ids.length, seed: sample.seed },
		coders: {
			a: { label: values['a-label'], files: A.files, missing: missing(A.map) },
			b: { label: values['b-label'], files: B.files, missing: missing(B.map) }
		},
		method: {
			coefficient: "Krippendorff's alpha, coincidence-matrix method (Krippendorff 2011)",
			set_distance: 'MASI (Passonneau 2006); two empty sets agree',
			campaign_names: 'compared after removing accents, case, # and punctuation',
			bootstrap: { resamples: BOOTSTRAP_RESAMPLES, seed: BOOTSTRAP_SEED, prng: 'mulberry32', unit: 'incident', interval: 'percentile 2.5/97.5' },
			thresholds: { reliable: 0.8, tentative: 0.667 }
		},
		results
	};
	await Bun.write(`${values.out}.json`, JSON.stringify(report, null, '\t') + '\n');
	const table = markdownTable(results);
	await Bun.write(`${values.out}.md`, `# Reliability report: ${values['a-label']} vs ${values['b-label']}\n\nSample: ${ids.length} incidents (seed ${sample.seed}). Generated by \`reliability/compare.ts\`.\n\n${table}\n`);
	console.log(table);
	for (const r of results) console.log(`${r.variable}: ${r.disagreements.length} disagreement(s)`);
}
