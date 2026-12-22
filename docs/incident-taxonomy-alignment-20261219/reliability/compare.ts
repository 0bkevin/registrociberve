/**
 * Compare two independent codings of the reliability sample, variable by
 * variable, with Krippendorff's alpha (nominal or MASI), percent agreement and
 * a seeded 95% unstratified percentile bootstrap confidence interval over units.
 *
 * bun run docs/incident-taxonomy-alignment-20261219/reliability/compare.ts \
 *   --sample docs/incident-taxonomy-alignment-20261219/reliability/sample.json \
 *   --a 'docs/incident-taxonomy-alignment-20261219/coding/output/batch-*.json' --a-label "coder 1" \
 *   --b docs/incident-taxonomy-alignment-20261219/reliability/coder-b-pilot.json --b-label "coder B" \
 *   [--stage raw|adjudicated] \
 *   [--out docs/incident-taxonomy-alignment-20261219/reliability/report]
 *
 * --a and --b take a file or a glob and may be repeated; every file is a JSON
 * array in the coding/output shape (strictly validated so incomplete records
 * cannot silently register as explicit negative codings). Only sample ids are
 * compared. Writes OUT.json and OUT.md (default reliability/report.{json,md}).
 */
import { parseArgs } from 'node:util';
import { dirname, join } from 'node:path';
import adjudication from '../adjudication.json';
import { alpha, masi, nominal, setKey, type Data, type Distance } from './krippendorff.ts';
import { mulberry32 } from './random.ts';

export type Coding = {
	id: string;
	assets: { asset_type: string; primary?: boolean }[];
	techniques: { attack_id: string; tactic: string }[];
	campaigns: { name: string }[];
	secondary_rsit: { pair: string }[];
};
type Sample = { seed: number; units: { id: string; stratum: string }[] };
export type Stage = 'raw' | 'adjudicated';

export const BOOTSTRAP_SEED = 20261219;
export const BOOTSTRAP_RESAMPLES = 1000;

/** Fallback normalizer for unmapped campaign names (accents, case, punctuation). */
export const normalizeCampaignFallback = (name: string) =>
	name.normalize('NFKD').replace(/\p{M}/gu, '').toLowerCase().replace(/[^a-z0-9]/g, '');

// Build an exact case-sensitive lookup from adjudication.json first so distinct
// campaigns whose names differ only by case/actor context (`#OpVenezuela` for
// Anonymous/Cyber Hunters vs `#OPVenezuela` for GlorySec) never collide, while
// genuine aliases of the same campaign (such as the two Binary Guardians raw
// names) map to the same canonical campaign id.
const exactCampaignToId = new Map<string, string>();
for (const c of adjudication.campaigns) {
	exactCampaignToId.set(c.id, c.id);
	exactCampaignToId.set(c.name, c.id);
	for (const alias of c.aliases) exactCampaignToId.set(alias, c.id);
	for (const coded of c.codedNames) exactCampaignToId.set(coded, c.id);
}
const droppedCampaignNames = new Set(adjudication.droppedCampaignNames.map((d) => d.name));
const droppedTechniques = new Set(adjudication.droppedTechniques.map((d) => `${d.incident}:${d.attackId}`));
const remappedSecondary = new Map(
	adjudication.remappedSecondaryRsit.map((r) => [`${r.incident}:${r.fromPair}`, r.toPair])
);

export function campaignKey(name: string): string {
	const trimmed = name.trim();
	const exact = exactCampaignToId.get(trimmed);
	if (exact) return exact;
	return `raw:${normalizeCampaignFallback(trimmed)}`;
}

/** Validate a coder record strictly so missing arrays are never treated as empty codings. */
export function validateCodingRecord(raw: unknown, sourceLabel: string): Coding {
	if (!raw || typeof raw !== 'object') {
		throw new Error(`${sourceLabel}: coding entry must be an object`);
	}
	const rec = raw as Record<string, unknown>;
	if (typeof rec.id !== 'string' || !rec.id.trim()) {
		throw new Error(`${sourceLabel}: coding entry is missing string "id"`);
	}
	for (const field of ['assets', 'techniques', 'campaigns', 'secondary_rsit'] as const) {
		if (!Array.isArray(rec[field])) {
			throw new Error(`${sourceLabel} (${rec.id}): missing required array "${field}"`);
		}
	}
	const assets = rec.assets as unknown[];
	if (assets.length === 0) {
		throw new Error(`${sourceLabel} (${rec.id}): "assets" must contain at least one asset entry`);
	}
	for (const a of assets) {
		if (!a || typeof a !== 'object' || typeof (a as Record<string, unknown>).asset_type !== 'string') {
			throw new Error(`${sourceLabel} (${rec.id}): invalid entry in "assets"`);
		}
	}
	for (const t of rec.techniques as unknown[]) {
		if (
			!t ||
			typeof t !== 'object' ||
			typeof (t as Record<string, unknown>).attack_id !== 'string' ||
			typeof (t as Record<string, unknown>).tactic !== 'string'
		) {
			throw new Error(`${sourceLabel} (${rec.id}): invalid entry in "techniques"`);
		}
	}
	for (const c of rec.campaigns as unknown[]) {
		if (!c || typeof c !== 'object' || typeof (c as Record<string, unknown>).name !== 'string') {
			throw new Error(`${sourceLabel} (${rec.id}): invalid entry in "campaigns"`);
		}
	}
	for (const s of rec.secondary_rsit as unknown[]) {
		if (!s || typeof s !== 'object' || typeof (s as Record<string, unknown>).pair !== 'string') {
			throw new Error(`${sourceLabel} (${rec.id}): invalid entry in "secondary_rsit"`);
		}
	}
	return rec as unknown as Coding;
}

export function applyAdjudication(coding: Coding): Coding {
	return {
		...coding,
		techniques: coding.techniques.filter((t) => !droppedTechniques.has(`${coding.id}:${t.attack_id}`)),
		campaigns: coding.campaigns.filter((c) => !droppedCampaignNames.has(c.name.trim())),
		secondary_rsit: coding.secondary_rsit.map((s) => ({
			pair: remappedSecondary.get(`${coding.id}:${s.pair}`) ?? s.pair
		}))
	};
}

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
	nomVar('primary_asset', 'Primary asset', (c) => c.assets.find((a) => a.primary)?.asset_type ?? 'none'),
	setVar('asset_set', 'Asset set', (c) => c.assets.map((a) => a.asset_type)),
	nomVar('has_technique', 'Has any ATT&CK technique', (c) => String(c.techniques.length > 0)),
	setVar('technique_set', 'Technique set (technique level)', (c) => c.techniques.map((t) => t.attack_id)),
	setVar('technique_parent_set', 'Technique set (parent level)', (c) => c.techniques.map((t) => t.attack_id.split('.')[0])),
	setVar('tactic_set', 'Tactic set', (c) => c.techniques.map((t) => t.tactic)),
	setVar('campaign_set', 'Campaign set', (c) => c.campaigns.map((x) => campaignKey(x.name))),
	setVar('secondary_rsit_set', 'Secondary RSIT set', (c) => c.secondary_rsit.map((s) => s.pair))
] as Variable<unknown>[];

const display = (v: unknown) => (v instanceof Set ? [...v].sort() : v);

/** Apply Krippendorff thresholds to the UNROUNDED alpha value (never round before comparing). */
export const verdict = (x: number | null) =>
	x === null || !Number.isFinite(x) ? 'undefined' : x >= 0.8 ? 'reliable' : x >= 0.667 ? 'tentative' : 'unreliable';

export function compareVariable<T>(v: Variable<T>, ids: string[], a: Map<string, Coding>, b: Map<string, Coding>) {
	const valuesA = ids.map((id) => (a.has(id) ? v.extract(a.get(id)!) : null));
	const valuesB = ids.map((id) => (b.has(id) ? v.extract(b.get(id)!) : null));
	const both = ids.map((_, i) => valuesA[i] !== null && valuesB[i] !== null);
	const paired = both.filter(Boolean).length;
	const agree = ids.filter((_, i) => both[i] && v.identity(valuesA[i]!) === v.identity(valuesB[i]!)).length;
	const compute = (rows: number[]) => alpha<T>([rows.map((i) => valuesA[i]), rows.map((i) => valuesB[i])] as Data<T>, v.distance, v.identity);
	const all = ids.map((_, i) => i);
	const point = compute(all);

	// Unstratified percentile bootstrap: resample incident units uniformly with
	// replacement; undefined replicates (no variation) are dropped.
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
	const rawAlpha = Number.isFinite(point.alpha) ? point.alpha : null;
	return {
		variable: v.key,
		label: v.label,
		level: v.level,
		alpha: finite(point.alpha),
		reading: verdict(rawAlpha),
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

export function markdownTable(results: ReturnType<typeof compareVariable>[]) {
	const f = (x: number | null) => (x === null ? 'n/a' : x.toFixed(3));
	const lines = [
		'| Variable | Level | α | 95% CI (unstratified) | n units | % agreement | Reading |',
		'|---|---|---:|---|---:|---:|---|'
	];
	for (const r of results)
		lines.push(`| ${r.label} | ${r.level} | ${f(r.alpha)} | [${f(r.ci95[0])}, ${f(r.ci95[1])}] | ${r.n_units} | ${r.percent_agreement ?? 'n/a'}% | ${r.reading} |`);
	return lines.join('\n');
}

export async function readCodings(patterns: string[], stage: Stage = 'raw') {
	const map = new Map<string, Coding>();
	const files: string[] = [];
	for (const pattern of patterns) {
		const matches = [...new Bun.Glob(pattern).scanSync({ cwd: '.' })].sort();
		for (const file of matches.length ? matches : [pattern]) {
			files.push(file);
			const parsed = (await Bun.file(file).json()) as unknown;
			if (!Array.isArray(parsed)) throw new Error(`${file}: expected a JSON array of coding records`);
			for (const rawItem of parsed) {
				const item = validateCodingRecord(rawItem, file);
				if (map.has(item.id)) throw new Error(`${item.id} appears twice in ${patterns.join(', ')}`);
				map.set(item.id, stage === 'adjudicated' ? applyAdjudication(item) : item);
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
			stage: { type: 'string', default: 'raw' },
			out: { type: 'string', default: join(here, 'report') }
		}
	});
	if (!values.a?.length || !values.b?.length) {
		throw new Error('Usage: compare.ts --a <file|glob> --b <file|glob> [--stage raw|adjudicated] [--sample sample.json] [--out report]');
	}
	if (values.stage !== 'raw' && values.stage !== 'adjudicated') {
		throw new Error(`Invalid --stage "${values.stage}"; expected "raw" or "adjudicated"`);
	}
	const stage: Stage = values.stage;
	const sample = (await Bun.file(values.sample).json()) as Sample;
	const ids = sample.units.map((u) => u.id);
	const A = await readCodings(values.a, stage);
	const B = await readCodings(values.b, stage);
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
			stage,
			coefficient: "Krippendorff's alpha, coincidence-matrix method (Krippendorff 2011)",
			set_distance: 'MASI (Passonneau 2006); two empty sets agree',
			campaign_names:
				'exact case-sensitive lookup against adjudication.json canonical campaign aliases first (keeping #OpVenezuela and #OPVenezuela distinct while unifying aliases of the same campaign); unmapped names fall back to normalized lowercase alphanumeric',
			bootstrap: {
				resamples: BOOTSTRAP_RESAMPLES,
				seed: BOOTSTRAP_SEED,
				prng: 'mulberry32',
				unit: 'incident',
				stratified: false,
				interval: 'unstratified percentile 2.5/97.5 over sampled incident units'
			},
			thresholds: { reliable: 0.8, tentative: 0.667, evaluated_on: 'unrounded alpha' }
		},
		results
	};
	await Bun.write(`${values.out}.json`, JSON.stringify(report, null, '\t') + '\n');
	const table = markdownTable(results);
	await Bun.write(
		`${values.out}.md`,
		`# Reliability report: ${values['a-label']} vs ${values['b-label']}\n\nSample: ${ids.length} incidents (seed ${sample.seed}, stage: \`${stage}\`). Confidence intervals are unstratified percentile bootstraps over sampled units (${BOOTSTRAP_RESAMPLES} resamples, seed ${BOOTSTRAP_SEED}). Generated by \`reliability/compare.ts\`.\n\n${table}\n`
	);
	console.log(table);
	for (const r of results) console.log(`${r.variable}: ${r.disagreements.length} disagreement(s)`);
}
