/**
 * Merge the second coding and the adjudication into the final figures, and
 * check every quote against the records of a registry snapshot.
 *
 * bun docs/exposure-figures-20261223/build.ts SNAPSHOT.tar.gz
 */
import { PGlite } from '@electric-sql/pglite';
import { problems, type Coding, type Dossier, type Figure } from './coding/validate';

type Adjudication = {
	figures: { incident_id: string; reason: string; figures: Figure[] }[];
	theft: { incident_id: string; claimed: boolean | null; confirmed: boolean | null; reason: string }[];
	overlap_groups: { id: string; label: { es: string; en: string }; reason: string; incident_ids: string[] }[];
};
export type Final = {
	figures: (Figure & { incident_id: string; overlap_group: string | null })[];
	theft: { incident_id: string; from: { claimed: boolean | null; confirmed: boolean | null }; to: { claimed: boolean | null; confirmed: boolean | null } }[];
};

const dir = 'docs/exposure-figures-20261223';
const [snapshot] = process.argv.slice(2);
if (!snapshot) throw new Error(`Usage: bun ${dir}/build.ts SNAPSHOT.tar.gz`);
const coded = (await Bun.file(`${dir}/coding/coded-second.json`).json()) as Coding[];
const first = (await Bun.file(`${dir}/coding/coded-first.json`).json()) as { id: string; amount: number }[];
const decided = (await Bun.file(`${dir}/adjudication.json`).json()) as Adjudication;

const db = await PGlite.create({ loadDataDir: new Blob([await Bun.file(snapshot).arrayBuffer()]) });
const rows = async <T>(sql: string) => (await db.query<T>(sql)).rows;
const incidents = await rows<Omit<Dossier, 'sources'> & { level: string; claimed: boolean | null; confirmed: boolean | null }>(`
	SELECT i.id, i.evidence_level AS level, i.description, m.impact_description AS impact, m.exfiltration_claimed AS claimed, m.exfiltration_confirmed AS confirmed
	FROM main_registry_incidents i LEFT JOIN incident_impacts m ON m.incident_id = i.id`);
const sources = await rows<{ incident_id: string; source_id: string; title: string | null; claims: unknown[] | null; relevance: string | null }>(`
	SELECT incident_id, id AS source_id, title, supported_claims AS claims, relevance_explanation AS relevance FROM registry_incident_evidence_sources`);
await db.close();

const overrides = new Map(decided.figures.map((d) => [d.incident_id, d.figures]));
const theft = new Map(decided.theft.map((d) => [d.incident_id, d]));
const groups = new Map<string, string>();
for (const group of decided.overlap_groups)
	for (const id of group.incident_ids) {
		if (groups.has(id)) throw new Error(`${id} is in two overlap groups`);
		groups.set(id, group.id);
	}

const final = coded.map((c) => ({ ...c, figures: overrides.get(c.id) ?? c.figures }));
const known = new Set(coded.map((c) => c.id));
const dossiers = incidents.filter((i) => known.has(i.id)).map((i) => ({
	...i,
	sources: sources.filter((s) => s.incident_id === i.id).map((s) => ({ ...s, claims: s.claims ?? [] }))
}));
const errors = problems(dossiers, final);
for (const id of [...overrides.keys(), ...theft.keys(), ...groups.keys()]) if (!known.has(id)) errors.push(`${id}: adjudicated but not coded`);
for (const id of groups.keys()) if (!final.find((c) => c.id === id)?.figures.length) errors.push(`${id}: in an overlap group without a figure`);
if (errors.length) {
	console.error(errors.join('\n'));
	process.exit(1);
}

const byId = new Map(incidents.map((i) => [i.id, i]));
const result: Final = {
	figures: final.flatMap((c) => c.figures.map((f) => ({ incident_id: c.id, ...f, overlap_group: groups.get(c.id) ?? null }))),
	theft: final.flatMap((c) => {
		const { claimed, confirmed } = byId.get(c.id)!;
		const ruling = theft.get(c.id);
		// Where the coding finds no claim, the stored value stays unless the adjudication says otherwise.
		const to = ruling
			? { claimed: ruling.claimed, confirmed: ruling.confirmed }
			: { claimed: c.theft_claimed || claimed, confirmed: c.theft_confirmed || confirmed };
		return to.claimed === claimed && to.confirmed === confirmed ? [] : [{ incident_id: c.id, from: { claimed, confirmed }, to }];
	})
};
const by = (a: { incident_id: string }, b: { incident_id: string }) => (a.incident_id < b.incident_id ? -1 : a.incident_id > b.incident_id ? 1 : 0);
result.figures.sort((a, b) => by(a, b) || a.basis.localeCompare(b.basis) || a.unit.localeCompare(b.unit));
result.theft.sort(by);
await Bun.write(`${dir}/figures.json`, JSON.stringify(result, null, '\t') + '\n');

/** The figure that stands for an incident: its largest one that is not a number of files. */
const standing = (basis: string) => {
	const amounts = new Map<string, number>();
	for (const f of result.figures) if (f.basis === basis && f.unit !== 'files' && f.in_total && byId.get(f.incident_id)?.level !== 'disputed') amounts.set(f.incident_id, Math.max(amounts.get(f.incident_id) ?? 0, f.amount));
	const values = [...amounts.values()].sort((a, b) => a - b);
	const largest = new Map<string, number>();
	for (const [id, amount] of amounts) largest.set(groups.get(id) ?? id, Math.max(largest.get(groups.get(id) ?? id) ?? 0, amount));
	const total = values.reduce((n, v) => n + v, 0);
	return {
		incidents: values.length,
		total,
		without_repeats: [...largest.values()].reduce((n, v) => n + v, 0),
		median: values.length % 2 ? values[(values.length - 1) / 2] : (values[values.length / 2 - 1] + values[values.length / 2]) / 2,
		top_ten_share: values.slice(-10).reduce((n, v) => n + v, 0) / total
	};
};
const second = new Map(coded.map((c) => [c.id, Math.max(0, ...c.figures.filter((f) => f.unit !== 'files').map((f) => f.amount))]));
const before = new Map(first.map((f) => [f.id, f.amount]));
const either = [...second].filter(([id, amount]) => amount || before.has(id));
const claims = incidents.map((i) => result.theft.find((t) => t.incident_id === i.id)?.to ?? { claimed: i.claimed, confirmed: i.confirmed });
console.log(JSON.stringify({
	coded: coded.length,
	figures: result.figures.length,
	agreement: { compared: either.length, equal: either.filter(([id, amount]) => before.get(id) === amount).length },
	claimed: standing('claimed'),
	counted: standing('counted'),
	confirmed: standing('confirmed'),
	identity_group: result.figures.filter((f) => f.overlap_group === 'identity' && f.unit !== 'files' && f.basis === 'claimed').length,
	theft: {
		changed: result.theft.length,
		claimed: { before: incidents.filter((i) => i.claimed).length, after: claims.filter((c) => c.claimed).length },
		confirmed: { before: incidents.filter((i) => i.confirmed).length, after: claims.filter((c) => c.confirmed).length }
	}
}, null, '\t'));
process.exit(0);
