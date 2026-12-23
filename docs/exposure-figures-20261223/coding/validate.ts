/**
 * Check a coding file against its dossiers: every incident coded once, every
 * quote copied verbatim from the cited field, every figure well formed.
 *
 * bun docs/exposure-figures-20261223/coding/validate.ts DOSSIERS.json CODED.json
 */
export type Figure = {
	basis: 'confirmed' | 'counted' | 'claimed';
	amount: number;
	unit: 'records' | 'people' | 'accounts' | 'files';
	evidence_location: 'source' | 'description' | 'impact';
	source_id: string | null;
	quote: string;
	in_total: boolean;
	note: string | null;
};
export type Coding = {
	id: string;
	theft_claimed: boolean;
	theft_confirmed: boolean;
	theft_quote: string | null;
	figures: Figure[];
};
export type Dossier = {
	id: string;
	description: string | null;
	impact: string | null;
	sources: { source_id: string; title: string | null; claims: unknown[]; relevance: string | null }[];
};

const BASES = ['confirmed', 'counted', 'claimed'];
const UNITS = ['records', 'people', 'accounts', 'files'];

export function problems(dossiers: Dossier[], coded: Coding[]) {
	const errors: string[] = [];
	const byId = new Map(coded.map((c) => [c.id, c]));
	if (byId.size !== coded.length) errors.push('An incident is coded twice');
	const known = new Set(dossiers.map((d) => d.id));
	for (const c of coded) if (!known.has(c.id)) errors.push(`${c.id}: not in the dossiers`);
	for (const d of dossiers) {
		const c = byId.get(d.id);
		if (!c) {
			errors.push(`${d.id}: not coded`);
			continue;
		}
		const fields = [d.description, d.impact, ...d.sources.flatMap((s) => [s.title, s.relevance, ...s.claims.map(String)])];
		if (typeof c.theft_claimed !== 'boolean' || typeof c.theft_confirmed !== 'boolean') errors.push(`${d.id}: theft flags must be booleans`);
		if (c.theft_confirmed && !c.theft_claimed) errors.push(`${d.id}: a confirmed theft is also claimed`);
		if (c.theft_confirmed && !fields.some((f) => c.theft_quote && f?.includes(c.theft_quote))) errors.push(`${d.id}: theft_quote is not verbatim`);
		const seen = new Set<string>();
		for (const f of c.figures) {
			const label = `${d.id} ${f.basis} ${f.unit}`;
			if (!BASES.includes(f.basis) || !UNITS.includes(f.unit)) errors.push(`${label}: unknown basis or unit`);
			if (seen.has(`${f.basis}:${f.unit}`)) errors.push(`${label}: repeated basis and unit`);
			seen.add(`${f.basis}:${f.unit}`);
			if (!Number.isSafeInteger(f.amount) || f.amount <= 0) errors.push(`${label}: the amount must be a positive integer`);
			if (typeof f.in_total !== 'boolean') errors.push(`${label}: in_total must be a boolean`);
			if (!f.in_total && !f.note) errors.push(`${label}: explain why it stays out of the total`);
			if (!/\d|\bmil\b|mill|thousand/i.test(f.quote ?? '')) errors.push(`${label}: the quote has no figure`);
			const source = d.sources.find((s) => s.source_id === f.source_id);
			const texts =
				f.evidence_location === 'description' ? [d.description]
				: f.evidence_location === 'impact' ? [d.impact]
				: source ? [source.title, source.relevance, ...source.claims.map(String)]
				: [];
			if ((f.evidence_location === 'source') !== Boolean(source)) errors.push(`${label}: source_id does not match evidence_location`);
			if (!texts.some((t) => t?.includes(f.quote))) errors.push(`${label}: the quote is not verbatim in its field`);
		}
	}
	return errors;
}

if (import.meta.main) {
	const [dossierFile, codedFile] = process.argv.slice(2);
	if (!dossierFile || !codedFile) throw new Error('Usage: validate.ts DOSSIERS.json CODED.json');
	const dossiers = (await Bun.file(dossierFile).json()) as Dossier[];
	const coded = (await Bun.file(codedFile).json()) as Coding[];
	const errors = problems(dossiers, coded);
	for (const e of errors) console.log(e);
	if (errors.length) process.exit(1);
	console.log(`OK ${coded.length} incidents, ${coded.flatMap((c) => c.figures).length} figures`);
}
