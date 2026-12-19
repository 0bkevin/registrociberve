/**
 * Validate a coding output against its dossier batch.
 * bun run .tmp/coding/validate.ts <batch.json> <output.json>
 */
import { dirname, join } from 'node:path';

type Source = { id: string; title: string | null; claims: string[] | null; relevance: string | null; origin: string | null };
type Dossier = {
	id: string;
	description: string | null;
	rsit: { cat: string; sub: string }[] | null;
	impact: { summary: string | null; systems: string[] | null } | null;
	sources: Source[] | null;
};
type Evidence = { where?: unknown; source_id?: unknown; quote?: unknown };

const [batchPath, outPath] = process.argv.slice(2);
if (!batchPath || !outPath) throw new Error('usage: validate.ts <batch.json> <output.json>');

const here = dirname(new URL(import.meta.url).pathname);
const attack = (await Bun.file(join(here, 'attack-20.1-techniques.json')).json()) as {
	techniques: Record<string, { name: string; tactics: string[] }>;
};
const dossiers = (await Bun.file(batchPath).json()) as Dossier[];
let output: unknown;
try {
	output = await Bun.file(outPath).json();
} catch (error) {
	console.log(`ERROR output is not valid JSON: ${(error as Error).message}`);
	process.exit(1);
}

export const ASSET_TYPES = [
	'website', 'database', 'internal_system', 'email', 'social_account', 'user_device',
	'network_infrastructure', 'ot_ics', 'cloud_hosting', 'documents', 'people', 'unknown'
];
export const RSIT_PAIRS = new Set([
	'abusive_content/spam', 'abusive_content/harmful_speech', 'abusive_content/violence',
	'malicious_code/infected_system', 'malicious_code/c2_server', 'malicious_code/malware_distribution',
	'malicious_code/malware_configuration', 'information_gathering/scanner', 'information_gathering/sniffing',
	'information_gathering/social_engineering', 'intrusion_attempts/exploit', 'intrusion_attempts/brute_force',
	'intrusion_attempts/ids_alert', 'intrusions/privileged_account_compromise',
	'intrusions/unprivileged_account_compromise', 'intrusions/application_compromise',
	'intrusions/system_compromise', 'intrusions/burglary', 'availability/dos', 'availability/ddos',
	'availability/misconfiguration', 'availability/sabotage', 'availability/outage',
	'information_content_security/unauthorised_information_access',
	'information_content_security/unauthorised_information_modification',
	'information_content_security/data_loss', 'information_content_security/data_leak',
	'fraud/unauthorised_use_of_resources', 'fraud/copyright', 'fraud/masquerade', 'fraud/phishing',
	'vulnerable/weak_crypto', 'vulnerable/ddos_amplifier', 'vulnerable/potentially_unwanted_accessible',
	'vulnerable/information_disclosure', 'vulnerable/vulnerable_system', 'other/other', 'other/undetermined'
]);

const norm = (s: string) => s.replace(/\s+/g, ' ').trim().toLowerCase();
const errors: string[] = [];
const fail = (id: string, msg: string) => errors.push(`${id}: ${msg}`);

function checkEvidence(d: Dossier, ev: Evidence | undefined, label: string, sourceOnly: boolean) {
	if (!ev || typeof ev !== 'object') return fail(d.id, `${label} missing evidence`);
	const quote = typeof ev.quote === 'string' ? ev.quote : '';
	if (quote.trim().length < 5 || quote.length > 200) return fail(d.id, `${label} quote must be 5–200 chars`);
	const q = norm(quote);
	if (ev.where === 'source') {
		const src = (d.sources ?? []).find((s) => s.id === ev.source_id);
		if (!src) return fail(d.id, `${label} source_id ${String(ev.source_id)} is not a source of this incident`);
		const fields = [src.title ?? '', src.relevance ?? '', ...(src.claims ?? [])];
		if (!fields.some((f) => norm(f).includes(q))) fail(d.id, `${label} quote not found verbatim in source ${src.id}: "${quote}"`);
	} else if (sourceOnly) {
		fail(d.id, `${label} evidence must use where: "source"`);
	} else if (ev.where === 'description') {
		if (!norm(d.description ?? '').includes(q)) fail(d.id, `${label} quote not found in description: "${quote}"`);
	} else if (ev.where === 'impact') {
		const fields = [d.impact?.summary ?? '', ...(d.impact?.systems ?? [])];
		if (!fields.some((f) => norm(f).includes(q))) fail(d.id, `${label} quote not found in impact: "${quote}"`);
	} else {
		fail(d.id, `${label} evidence.where must be source, description or impact`);
	}
}

if (!Array.isArray(output)) {
	console.log('ERROR output must be a JSON array');
	process.exit(1);
}
const byId = new Map<string, Record<string, unknown>>();
for (const item of output as Record<string, unknown>[]) {
	const id = String(item?.id);
	if (byId.has(id)) fail(id, 'duplicated');
	byId.set(id, item);
}
for (const id of byId.keys()) if (!dossiers.some((d) => d.id === id)) fail(id, 'not in this batch');

for (const d of dossiers) {
	const item = byId.get(d.id);
	if (!item) {
		fail(d.id, 'missing from output');
		continue;
	}
	const assets = item.assets as { asset_type?: string; primary?: boolean; evidence?: Evidence }[];
	if (!Array.isArray(assets) || assets.length === 0) fail(d.id, 'assets must be a non-empty array');
	else {
		if (assets.filter((a) => a.primary === true).length !== 1) fail(d.id, 'exactly one asset must be primary');
		const seen = new Set<string>();
		for (const a of assets) {
			if (!ASSET_TYPES.includes(a.asset_type ?? '')) fail(d.id, `invalid asset_type ${a.asset_type}`);
			if (seen.has(a.asset_type ?? '')) fail(d.id, `duplicated asset_type ${a.asset_type}`);
			seen.add(a.asset_type ?? '');
			if (a.asset_type === 'unknown' && assets.length > 1) fail(d.id, 'unknown cannot be combined with other assets');
			if (a.asset_type !== 'unknown') checkEvidence(d, a.evidence, `asset ${a.asset_type}`, false);
		}
	}
	const techniques = (item.techniques ?? []) as { attack_id?: string; tactic?: string; evidence?: Evidence }[];
	if (!Array.isArray(techniques)) fail(d.id, 'techniques must be an array');
	else {
		const seen = new Set<string>();
		for (const t of techniques) {
			const ref = attack.techniques[t.attack_id ?? ''];
			if (!ref) {
				fail(d.id, `unknown, revoked or deprecated ATT&CK v20.1 technique ${t.attack_id}`);
				continue;
			}
			if (!ref.tactics.includes(t.tactic ?? '')) fail(d.id, `${t.attack_id} (${ref.name}) is not in tactic ${t.tactic}; allowed: ${ref.tactics.join(', ')}`);
			const key = `${t.attack_id}/${t.tactic}`;
			if (seen.has(key)) fail(d.id, `duplicated technique ${key}`);
			seen.add(key);
			checkEvidence(d, t.evidence, `technique ${t.attack_id}`, true);
		}
	}
	const campaigns = (item.campaigns ?? []) as { name?: string; evidence?: Evidence }[];
	if (!Array.isArray(campaigns)) fail(d.id, 'campaigns must be an array');
	else
		for (const c of campaigns) {
			if (!c.name || c.name.trim().length < 3) fail(d.id, 'campaign name missing');
			checkEvidence(d, c.evidence, `campaign ${c.name}`, true);
		}
	const secondary = (item.secondary_rsit ?? []) as { pair?: string; evidence?: Evidence }[];
	if (!Array.isArray(secondary)) fail(d.id, 'secondary_rsit must be an array');
	else {
		const existing = new Set((d.rsit ?? []).map((r) => `${r.cat}/${r.sub}`));
		for (const s of secondary) {
			if (!RSIT_PAIRS.has(s.pair ?? '')) fail(d.id, `invalid RSIT pair ${s.pair}`);
			if (existing.has(s.pair ?? '')) fail(d.id, `RSIT pair ${s.pair} already recorded`);
			existing.add(s.pair ?? '');
			checkEvidence(d, s.evidence, `secondary ${s.pair}`, false);
		}
	}
}

if (errors.length) {
	console.log(errors.map((e) => `ERROR ${e}`).join('\n'));
	console.log(`${errors.length} error(s)`);
	process.exit(1);
}
console.log(`OK ${dossiers.length} incidents`);
