/**
 * Generate apply-taxonomy.sql from the validated coding outputs and the
 * adjudication. Deterministic: same inputs, same SQL. Do not edit the SQL.
 * bun run docs/incident-taxonomy-alignment-20261219/build-apply-sql.ts
 */
import { createHash } from 'node:crypto';
import assert from 'node:assert/strict';

const dir = 'docs/incident-taxonomy-alignment-20261219';

type Evidence = { where: 'source' | 'description' | 'impact'; source_id?: string; quote: string };
type Coded = {
	id: string;
	assets: { asset_type: string; primary: boolean; evidence?: Evidence }[];
	techniques?: { attack_id: string; tactic: string; evidence: Evidence }[];
	campaigns?: { name: string; evidence: Evidence }[];
	secondary_rsit?: { pair: string; evidence: Evidence }[];
};
type Adjudication = {
	campaigns: { id: string; name: string; aliases: string[]; codedNames: string[]; description: string; descriptionEn: string }[];
	droppedCampaignNames: { name: string }[];
	droppedTechniques: { incident: string; attackId: string }[];
	remappedSecondaryRsit?: { incident: string; fromPair: string; toPair: string }[];
	confidenceOverrides: { incident: string; attackId: string; confidence: 'low' | 'medium' | 'high' }[];
};

const attack = (await Bun.file(`${dir}/coding/attack-20.1-techniques.json`).json()) as {
	version: string;
	techniques: Record<string, { name: string; tactics: string[] }>;
};
const adjudication = (await Bun.file(`${dir}/adjudication.json`).json()) as Adjudication;
const coded: Coded[] = [];
for (let b = 1; b <= 8; b++) coded.push(...((await Bun.file(`${dir}/coding/output/batch-${b}.json`).json()) as Coded[]));

const q = (value: string | null | undefined) => (value == null ? 'NULL' : `'${value.replace(/'/g, "''")}'`);
const hashId = (prefix: string, ...parts: string[]) =>
	`${prefix}-${createHash('sha256').update(parts.join('\u0000')).digest('hex').slice(0, 20)}`;
const sourceOf = (e?: Evidence) => (e?.where === 'source' ? (e.source_id ?? null) : null);

const ids = new Set<string>();
for (const item of coded) {
	assert.ok(!ids.has(item.id), `duplicated incident ${item.id}`);
	ids.add(item.id);
}

// Campaign name → canonical campaign. Every coded name must map or be dropped.
const campaignByName = new Map<string, string>();
for (const c of adjudication.campaigns) for (const n of c.codedNames) {
	assert.ok(!campaignByName.has(n), `coded name ${n} mapped twice`);
	campaignByName.set(n, c.id);
}
const droppedNames = new Set(adjudication.droppedCampaignNames.map((d) => d.name));
const droppedTechniques = new Set(adjudication.droppedTechniques.map((d) => `${d.incident}\u0000${d.attackId}`));
const remappedSecondary = new Map(
	(adjudication.remappedSecondaryRsit ?? []).map((r) => [`${r.incident}\u0000${r.fromPair}`, r.toPair])
);
const overrides = new Map(adjudication.confidenceOverrides.map((o) => [`${o.incident}\u0000${o.attackId}`, o.confidence]));
const usedDrops = new Set<string>();
const usedRemaps = new Set<string>();
const usedOverrides = new Set<string>();
const rationaleOf = (e: Evidence) => {
	const prefix =
		e.where === 'source'
			? '[source]'
			: e.where === 'description'
				? '[registry description]'
				: '[registry impact]';
	return `${prefix} ${e.quote}`;
};

const assetRows: string[] = [];
const techniqueRows: string[] = [];
const campaignLinkRows: string[] = [];
const secondaryRows: string[] = [];
for (const item of coded) {
	for (const a of item.assets) {
		const location = a.asset_type === 'unknown' ? null : (a.evidence?.where ?? null);
		assetRows.push(
			`(${q(item.id)}, ${q(a.asset_type)}::asset_type, ${a.primary}, ${q(sourceOf(a.evidence))}, ${q(location)}, ${q(a.evidence?.quote ?? null)})`
		);
	}
	for (const t of item.techniques ?? []) {
		const key = `${item.id}\u0000${t.attack_id}`;
		if (droppedTechniques.has(key)) {
			usedDrops.add(key);
			continue;
		}
		const ref = attack.techniques[t.attack_id];
		assert.ok(ref?.tactics.includes(t.tactic), `${item.id}: ${t.attack_id}/${t.tactic} not in ATT&CK ${attack.version}`);
		const override = overrides.get(key) ?? null;
		if (override) usedOverrides.add(key);
		techniqueRows.push(
			`(${q(hashId('attack', item.id, t.attack_id, t.tactic))}, ${q(item.id)}, ${q(t.attack_id)}, ${q(ref.name)}, ${q(t.tactic)}, ${q(t.evidence.source_id)}, ${q(t.evidence.quote)}, ${q(override)})`
		);
	}
	const linked = new Set<string>();
	for (const c of item.campaigns ?? []) {
		if (droppedNames.has(c.name)) continue;
		const campaignId = campaignByName.get(c.name);
		assert.ok(campaignId, `${item.id}: campaign name "${c.name}" has no ruling`);
		if (linked.has(campaignId)) continue; // two coded names that merge into one campaign
		linked.add(campaignId);
		campaignLinkRows.push(`(${q(item.id)}, ${q(campaignId)}, ${q(c.evidence.source_id)}, ${q(c.evidence.quote)})`);
	}
	for (const s of item.secondary_rsit ?? []) {
		const remapKey = `${item.id}\u0000${s.pair}`;
		const finalPair = remappedSecondary.get(remapKey) ?? s.pair;
		if (remappedSecondary.has(remapKey)) usedRemaps.add(remapKey);
		const [category, subcategory] = finalPair.split('/');
		secondaryRows.push(
			`(${q(hashId('rsit-secondary', item.id, finalPair))}, ${q(item.id)}, ${q(category)}, ${q(subcategory)}, ${q(sourceOf(s.evidence))}, ${q(rationaleOf(s.evidence))})`
		);
	}
}
assert.equal(usedDrops.size, adjudication.droppedTechniques.length, 'A dropped technique was not found');
assert.equal(usedRemaps.size, (adjudication.remappedSecondaryRsit ?? []).length, 'A remapped secondary RSIT pair was not found');
assert.equal(usedOverrides.size, adjudication.confidenceOverrides.length, 'A confidence override was not found');

const campaignRows = adjudication.campaigns.map(
	(c) => `(${q(c.id)}, ${q(c.name)}, ${q(JSON.stringify(c.aliases))}::jsonb, ${q(c.description)})`
);
const translationRows = adjudication.campaigns.map(
	(c) =>
		`(${q(`campaign-description-${c.id}`)}, 'campaign', ${q(c.id)}, 'description', 'es', 'en', ${q(createHash('sha256').update(c.description).digest('hex'))}, ${q(c.description)}, ${q(c.descriptionEn)}, 'editorial')`
);

const expected = {
	incidents: ids.size,
	assets: assetRows.length,
	techniques: techniqueRows.length,
	campaigns: campaignRows.length,
	campaignLinks: campaignLinkRows.length,
	secondary: secondaryRows.length
};

const sql = `-- Generated by build-apply-sql.ts from coding/output/*.json and adjudication.json.
-- Do not edit by hand. Applies on top of migration 0015.
-- ${JSON.stringify(expected)}
BEGIN;

CREATE TEMP TABLE tx_coded (incident_id text PRIMARY KEY) ON COMMIT DROP;
INSERT INTO tx_coded VALUES
${[...ids].map((id) => `(${q(id)})`).join(',\n')};

DO $$
BEGIN
	IF (SELECT count(*) FROM tx_coded c JOIN main_registry_incidents i ON i.id = c.incident_id) <> ${ids.size} THEN
		RAISE EXCEPTION 'Every coded incident must be a published registry incident';
	END IF;
	IF EXISTS (SELECT 1 FROM incident_assets) OR EXISTS (SELECT 1 FROM incident_attack_techniques)
		OR EXISTS (SELECT 1 FROM campaigns) OR EXISTS (SELECT 1 FROM incident_campaigns) THEN
		RAISE EXCEPTION 'Taxonomy alignment already applied';
	END IF;
END $$;

-- 1. Affected assets (VERIS-aligned).
INSERT INTO incident_assets (incident_id, asset_type, is_primary, source_id, evidence_location, evidence_quote) VALUES
${assetRows.join(',\n')};

-- 2. ATT&CK ${attack.version} techniques. Confidence derives from the cited source's
-- origin (victim/authority or independent: medium; actor, relay or context: low)
-- unless the adjudication overrides it.
CREATE TEMP TABLE tx_technique (id text, incident_id text, attack_id text, attack_name text, tactic text, source_id text, quote text, override text) ON COMMIT DROP;
INSERT INTO tx_technique VALUES
${techniqueRows.join(',\n')};
INSERT INTO incident_attack_techniques (id, incident_id, attack_id, attack_name, tactic, attack_version, source_id, evidence_quote, confidence_level)
SELECT t.id, t.incident_id, t.attack_id, t.attack_name, t.tactic, '${attack.version}', t.source_id, t.quote,
	COALESCE(t.override, CASE WHEN s.evidence_origin IN ('victim_or_authority', 'independent') THEN 'medium' ELSE 'low' END)::confidence_level
FROM tx_technique t
JOIN incident_evidence_sources s ON s.id = t.source_id AND s.incident_id = t.incident_id;

-- 3. Campaigns (STIX 2.1 Campaign) and source-backed links.
INSERT INTO campaigns (id, name, aliases, description) VALUES
${campaignRows.join(',\n')};
INSERT INTO incident_campaigns (incident_id, campaign_id, source_id, evidence_quote) VALUES
${campaignLinkRows.join(',\n')};
INSERT INTO record_translations (id, record_type, record_id, field_name, source_locale, target_locale, source_hash, source_text, translated_text, provider) VALUES
${translationRows.join(',\n')};

-- 4. Secondary effects as non-primary official RSIT rows.
CREATE TEMP TABLE tx_secondary (id text, incident_id text, category text, subcategory text, source_id text, rationale text) ON COMMIT DROP;
INSERT INTO tx_secondary VALUES
${secondaryRows.join(',\n')};
INSERT INTO incident_classifications (id, incident_id, taxonomy, taxonomy_version, category, subcategory, is_primary, confidence_level, rationale, source_id)
SELECT x.id, x.incident_id, 'ENISA_RSIT', '1003', x.category::incident_classification_category, x.subcategory, false,
	CASE WHEN s.evidence_origin IN ('victim_or_authority', 'independent') THEN 'medium' WHEN s.id IS NULL THEN 'unknown' ELSE 'low' END::confidence_level,
	x.rationale,
	x.source_id
FROM tx_secondary x
LEFT JOIN incident_evidence_sources s ON s.id = x.source_id AND s.incident_id = x.incident_id;

DO $$
BEGIN
	IF (SELECT count(*) FROM incident_assets) <> ${expected.assets}
		OR (SELECT count(DISTINCT incident_id) FROM incident_assets WHERE is_primary) <> ${expected.incidents}
		OR (SELECT count(*) FROM incident_attack_techniques) <> ${expected.techniques}
		OR (SELECT count(*) FROM campaigns) <> ${expected.campaigns}
		OR (SELECT count(*) FROM incident_campaigns) <> ${expected.campaignLinks}
		OR (SELECT count(*) FROM incident_classifications WHERE id IN (SELECT id FROM tx_secondary)) <> ${expected.secondary} THEN
		RAISE EXCEPTION 'Taxonomy alignment row counts do not match the generated decisions';
	END IF;
	-- Every cited source must belong to its incident.
	IF EXISTS (SELECT 1 FROM incident_assets a JOIN incident_evidence_sources s ON s.id = a.source_id WHERE s.incident_id <> a.incident_id)
		OR EXISTS (SELECT 1 FROM incident_campaigns c LEFT JOIN incident_evidence_sources s ON s.id = c.source_id WHERE s.incident_id IS DISTINCT FROM c.incident_id)
		OR EXISTS (SELECT 1 FROM incident_classifications c JOIN incident_evidence_sources s ON s.id = c.source_id WHERE c.id IN (SELECT id FROM tx_secondary) AND s.incident_id <> c.incident_id) THEN
		RAISE EXCEPTION 'A cited source does not belong to its incident';
	END IF;
END $$;

COMMIT;
`;

await Bun.write(`${dir}/apply-taxonomy.sql`, sql);
console.log(JSON.stringify(expected));
