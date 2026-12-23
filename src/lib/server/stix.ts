/**
 * STIX 2.1 bundle of the public registry, built from plain rows so it can be
 * tested without a database.
 *
 * Mapping (documented for the methodology page):
 * - Each public incident is an `incident` SDO. Registry classifications travel
 *   as `x_rcve_*` custom properties (RSIT, evidence level, Admiralty
 *   credibility, assets, dates); evidence sources are `external_references`.
 * - Victims are `identity` SDOs (sectors via industry-sector-ov), attackers are
 *   `threat-actor` SDOs, coded ATT&CK techniques are `attack-pattern` SDOs and
 *   campaigns are `campaign` SDOs.
 * - STIX 2.1 defines no relationship verbs for `incident`, so every recorded
 *   incident link is `related-to`, qualified by `x_rcve_relationship` (victim,
 *   attribution, technique, campaign).
 * - Campaign relationships use the spec verbs (`targets` identity, `uses`
 *   attack-pattern, `attributed-to` threat-actor). They are derived from the
 *   incidents a source ties to the campaign, carry `x_rcve_derived: true` and
 *   list those incidents in `x_rcve_derived_from_refs`. Only perpetrators feed
 *   `attributed-to`, never facilitators.
 * - `confidence` is set only where the registry records one (attribution and
 *   technique coding), using the STIX 2.1 Appendix A Low/Med/High scale
 *   (15/50/85). Derived relationships take the lowest contributing value.
 * - Ids are UUIDv5 of the internal id under a fixed namespace, so they are
 *   stable across exports. Never change STIX_ID_NAMESPACE.
 */
import { createHash } from 'node:crypto';

import { ATTACK_NOTICE, ATTACK_TERMS_URL, DATA_LICENSE } from '$lib/data-license';
import type { ExportSource, RegistryExportRows } from '$lib/server/export-types';
import {
	ADMIRALTY_CREDIBILITY,
	ATTACK_VERSION,
	NIS2_SECTOR,
	STIX_ATTACK_MOTIVATION,
	STIX_INDUSTRY_SECTORS,
	STIX_THREAT_ACTOR_TYPE,
	VERIS_ASSET_VARIETY,
	attackTechniqueUrl
} from '$lib/taxonomy/crosswalks';

export const STIX_MEDIA_TYPE = 'application/stix+json;version=2.1';

/** Namespace of every UUIDv5 in the export. Changing it changes every id. */
export const STIX_ID_NAMESPACE = 'd3da0776-a3fb-402e-b4b9-f1291e37d8f9';

export const REGISTRY_NAME = 'RegistroCiberVE';
const REGISTRY_DESCRIPTION =
	'Registro público de incidentes de ciberseguridad relacionados con Venezuela.';
/** First commit of the registry; fixed so the identity object never changes. */
const REGISTRY_CREATED = '2026-06-24T06:08:27.000Z';

/** Predefined STIX 2.1 TLP:WHITE marking (spec section 7.2.1.4): public data. */
export const TLP_WHITE = {
	type: 'marking-definition',
	spec_version: '2.1',
	id: 'marking-definition--613f2e26-407d-48c7-9eca-b8e91df99dc9',
	created: '2017-01-20T00:00:00.000Z',
	definition_type: 'tlp',
	name: 'TLP:WHITE',
	definition: { tlp: 'white' }
} as const;

/** STIX 2.1 Appendix A, "Low/Med/High" to confidence. */
export const STIX_CONFIDENCE: Record<string, number> = { low: 15, medium: 50, high: 85 };

export const EVIDENCE_LEVEL_LETTER: Record<string, string> = {
	confirmed: 'A',
	corroborated: 'B',
	claimed: 'C',
	disputed: 'D'
};

/** STIX identity-class-ov for the registry's victim kinds. */
const IDENTITY_CLASS: Record<string, string> = {
	organization: 'organization',
	person: 'individual',
	system: 'system',
	service: 'system',
	platform: 'system',
	dataset: 'unknown',
	unknown: 'unknown'
};

export type StixObject = { type: string; id: string; [property: string]: unknown };
export type StixBundle = { type: 'bundle'; id: string; objects: StixObject[] };

export function uuidv5(name: string, namespace = STIX_ID_NAMESPACE) {
	const bytes = createHash('sha1')
		.update(Buffer.from(namespace.replaceAll('-', ''), 'hex'))
		.update(name, 'utf8')
		.digest()
		.subarray(0, 16);
	bytes[6] = (bytes[6] & 0x0f) | 0x50;
	bytes[8] = (bytes[8] & 0x3f) | 0x80;
	const hex = bytes.toString('hex');
	return `${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20)}`;
}

export const stixId = (type: string, key: string) => `${type}--${uuidv5(`${type}:${key}`)}`;
export const REGISTRY_IDENTITY_ID = stixId('identity', 'registry');

/** Statement marking with the data licence, applied to every registry object. */
export const LICENSE_MARKING = {
	type: 'marking-definition',
	spec_version: '2.1',
	id: stixId('marking-definition', 'license-cc-by-4.0'),
	created_by_ref: REGISTRY_IDENTITY_ID,
	created: '2026-12-22T00:00:00.000Z',
	definition_type: 'statement',
	definition: {
		statement: `${REGISTRY_NAME} data is licensed under ${DATA_LICENSE.name} (${DATA_LICENSE.id}), ${DATA_LICENSE.url}. The licence does not cover quoted or linked third-party material. MITRE ATT&CK content: ${ATTACK_NOTICE} Terms: ${ATTACK_TERMS_URL}`
	}
};

/** Drop undefined, null, empty strings and empty lists: STIX forbids empty lists. */
function compact(object: Record<string, unknown>) {
	return Object.fromEntries(
		Object.entries(object).filter(
			([, value]) =>
				value !== undefined &&
				value !== null &&
				value !== '' &&
				!(Array.isArray(value) && value.length === 0)
		)
	);
}

const unique = <T>(values: T[]) => [...new Set(values)];
const minOf = (values: string[]) => values.reduce((a, b) => (b < a ? b : a));
const maxOf = (values: string[]) => values.reduce((a, b) => (b > a ? b : a));

function groupBy<T>(items: T[], key: (item: T) => string) {
	const groups = new Map<string, T[]>();
	for (const item of items) {
		const k = key(item);
		const group = groups.get(k);
		if (group) group.push(item);
		else groups.set(k, [item]);
	}
	return groups;
}

function hostname(url: string | null) {
	if (!url) return null;
	try {
		return new URL(url).hostname.replace(/^www\./, '');
	} catch {
		return null;
	}
}

/** Lowest known confidence; undefined when any input is unknown. */
function lowestConfidence(levels: (string | null)[]) {
	const scores = levels.map((level) => (level ? STIX_CONFIDENCE[level] : undefined));
	if (scores.length === 0 || scores.some((score) => score === undefined)) return undefined;
	return Math.min(...scores.filter((score): score is number => score !== undefined));
}

function sourceReference(source: ExportSource) {
	return compact({
		source_name: source.publisher_name?.trim() || hostname(source.url) || 'source',
		url: source.url,
		description: source.title
	});
}

function common(created: string, modified: string) {
	return {
		spec_version: '2.1',
		created_by_ref: REGISTRY_IDENTITY_ID,
		created,
		modified: modified > created ? modified : created,
		object_marking_refs: [TLP_WHITE.id, LICENSE_MARKING.id]
	};
}

/** Restrict the rows to one incident and the objects it references. */
export function rowsForIncident(
	rows: RegistryExportRows,
	incidentId: string
): RegistryExportRows | null {
	const incident = rows.incidents.find((row) => row.id === incidentId);
	if (!incident) return null;

	const ofIncident = <T extends { incident_id: string }>(items: T[]) =>
		items.filter((item) => item.incident_id === incidentId);
	const incidentVictims = ofIncident(rows.incidentVictims);
	const incidentAttackers = ofIncident(rows.incidentAttackers);
	const incidentCampaigns = ofIncident(rows.incidentCampaigns);
	const victimIds = new Set(incidentVictims.map((row) => row.victim_id));
	const attackerIds = new Set(incidentAttackers.map((row) => row.attacker_id));
	const campaignIds = new Set(incidentCampaigns.map((row) => row.campaign_id));

	return {
		incidents: [incident],
		classifications: ofIncident(rows.classifications),
		sources: ofIncident(rows.sources),
		victims: rows.victims.filter((row) => victimIds.has(row.id)),
		incidentVictims,
		attackers: rows.attackers.filter((row) => attackerIds.has(row.id)),
		incidentAttackers,
		assets: ofIncident(rows.assets),
		techniques: ofIncident(rows.techniques),
		impacts: ofIncident(rows.impacts),
		exposure: ofIncident(rows.exposure),
		campaigns: rows.campaigns.filter((row) => campaignIds.has(row.id)),
		incidentCampaigns
	};
}

export type StixBuildOptions = {
	/** Public origin for record URLs, without a trailing slash. */
	siteUrl: string;
	/** Build the bundle for one incident and the objects it references. */
	incidentId?: string;
};

/** Returns null when `incidentId` is not a public incident. */
export function buildStixBundle(
	allRows: RegistryExportRows,
	{ siteUrl, incidentId }: StixBuildOptions
): StixBundle | null {
	const scoped = incidentId ? rowsForIncident(allRows, incidentId) : allRows;
	if (!scoped) return null;
	const rows = scoped;

	const incidentRef = (id: string) => stixId('incident', id);
	const victimRef = (id: string) => stixId('identity', `victim:${id}`);
	const attackerRef = (id: string) => stixId('threat-actor', id);
	const techniqueRef = (attackId: string) => stixId('attack-pattern', attackId);
	const campaignRef = (id: string) => stixId('campaign', id);
	const relationshipId = (type: string, source: string, target: string) =>
		stixId('relationship', `${type}:${source}:${target}`);

	const sourcesById = new Map(rows.sources.map((source) => [source.id, source]));
	const sourcesByIncident = groupBy(rows.sources, (row) => row.incident_id);
	const classificationsByIncident = groupBy(rows.classifications, (row) => row.incident_id);
	const assetsByIncident = groupBy(rows.assets, (row) => row.incident_id);
	const techniquesByIncident = groupBy(rows.techniques, (row) => row.incident_id);
	const sourceRefsFor = (ids: (string | null)[]) =>
		unique(ids)
			.map((id) => (id ? sourcesById.get(id) : undefined))
			.filter((source): source is ExportSource => !!source?.url)
			.map(sourceReference);

	const objects: StixObject[] = [{ ...TLP_WHITE }, { ...LICENSE_MARKING }];
	const push = (object: StixObject) =>
		objects.push({ ...compact(object), type: object.type, id: object.id });

	push({
			type: 'identity',
			id: REGISTRY_IDENTITY_ID,
			spec_version: '2.1',
			created: REGISTRY_CREATED,
			modified: REGISTRY_CREATED,
			name: REGISTRY_NAME,
			description: REGISTRY_DESCRIPTION,
			identity_class: 'organization',
			contact_information: siteUrl,
			object_marking_refs: [TLP_WHITE.id, LICENSE_MARKING.id]
	});

	for (const incident of rows.incidents) {
		const classifications = classificationsByIncident.get(incident.id) ?? [];
		const primary = classifications.find((row) => row.is_primary);
		const sources = sourcesByIncident.get(incident.id) ?? [];
		const assets = assetsByIncident.get(incident.id) ?? [];
		const incidentTechniques = techniquesByIncident.get(incident.id) ?? [];
		const tactics = unique(incidentTechniques.map((row) => row.tactic));
		const admiralty = ADMIRALTY_CREDIBILITY[incident.evidence_level];
		const contributingModified = [
			incident.updated_at,
			incident.date_summary_updated_at,
			...classifications.map((row) => row.updated_at),
			...sources.map((row) => row.updated_at),
			...assets.map((row) => row.updated_at),
			...incidentTechniques.map((row) => row.updated_at)
		].filter((value): value is string => typeof value === 'string' && value.length > 0);
		const incidentModified = maxOf(contributingModified);

		push({
			type: 'incident',
			id: incidentRef(incident.id),
			...common(incident.created_at, incidentModified),
			name: incident.title,
			description: incident.description,
			lang: 'es',
			external_references: [
				{
					source_name: REGISTRY_NAME,
					url: `${siteUrl}/incidentes/${incident.id}`,
					external_id: incident.id
				},
				...sources.filter((source) => source.url).map(sourceReference)
			],
			kill_chain_phases: tactics.map((tactic) => ({
				kill_chain_name: 'mitre-attack',
				phase_name: tactic
			})),
			x_rcve_incident_type: incident.incident_type,
			x_rcve_rsit: compact({
				taxonomy: 'ENISA_RSIT',
				taxonomy_version: primary?.taxonomy_version ?? classifications[0]?.taxonomy_version,
				primary: primary ? { category: primary.category, subcategory: primary.subcategory } : null,
				secondary: classifications
					.filter((row) => !row.is_primary)
					.map((row) => ({ category: row.category, subcategory: row.subcategory }))
			}),
			x_rcve_evidence_level: incident.evidence_level,
			x_rcve_evidence_level_letter: EVIDENCE_LEVEL_LETTER[incident.evidence_level],
			x_rcve_evidence_level_reason: incident.evidence_level_reason,
			x_rcve_admiralty_credibility: admiralty?.code,
			x_rcve_admiralty_credibility_label: admiralty?.label,
			x_rcve_attribution_note: incident.attribution_note,
			x_rcve_incident_date: incident.incident_date,
			x_rcve_actor_claim_date: incident.actor_claim_date,
			x_rcve_public_report_date: incident.public_report_date,
			x_rcve_assets: assets.map((asset) => ({
				asset_type: asset.asset_type,
				is_primary: asset.is_primary,
				veris_asset_variety: VERIS_ASSET_VARIETY[asset.asset_type] ?? 'Unknown'
			})),
			x_rcve_sources: sources.map((source) =>
				compact({
					url: source.url,
					publisher: source.publisher_name,
					published_at: source.published_at,
					evidence_origin: source.evidence_origin,
					evidence_purpose: source.evidence_purpose,
					source_category: source.source_category
				})
			)
		});
	}

	for (const victim of rows.victims) {
		const nis2 = victim.sector ? NIS2_SECTOR[victim.sector] : null;
		push({
			type: 'identity',
			id: victimRef(victim.id),
			...common(victim.created_at, victim.updated_at),
			name: victim.name ?? victim.id,
			identity_class: IDENTITY_CLASS[victim.victim_kind ?? 'unknown'] ?? 'unknown',
			sectors: victim.sector ? STIX_INDUSTRY_SECTORS[victim.sector] : undefined,
			external_references: [
				{ source_name: REGISTRY_NAME, url: `${siteUrl}/victimas/${victim.id}`, external_id: victim.id }
			],
			x_rcve_sector: victim.sector,
			x_rcve_victim_kind: victim.victim_kind,
			x_rcve_nis2_sector: nis2 ? { annex: nis2.annex, sector: nis2.sector } : null
		});
	}

	for (const attacker of rows.attackers) {
		push({
			type: 'threat-actor',
			id: attackerRef(attacker.id),
			...common(attacker.created_at, attacker.updated_at),
			name: attacker.name ?? attacker.id,
			description: attacker.profile_summary,
			lang: 'es',
			aliases: attacker.aliases,
			threat_actor_types: attacker.actor_type ? STIX_THREAT_ACTOR_TYPE[attacker.actor_type] : undefined,
			primary_motivation: attacker.motivation ? STIX_ATTACK_MOTIVATION[attacker.motivation] : undefined,
			external_references: [
				{
					source_name: REGISTRY_NAME,
					url: `${siteUrl}/atacantes/${attacker.id}`,
					external_id: attacker.id
				}
			],
			x_rcve_actor_type: attacker.actor_type,
			x_rcve_actor_form: attacker.actor_form,
			x_rcve_motivation: attacker.motivation
		});
	}

	// Attack-pattern timestamps come from every coded row, so a single-incident
	// bundle carries the same object version as the full export.
	const allTechniquesById = groupBy(allRows.techniques, (row) => row.attack_id);
	for (const attackId of unique(rows.techniques.map((row) => row.attack_id))) {
		const coded = allTechniquesById.get(attackId) ?? [];
		push({
			type: 'attack-pattern',
			id: techniqueRef(attackId),
			...common(minOf(coded.map((row) => row.created_at)), maxOf(coded.map((row) => row.updated_at))),
			name: coded[0].attack_name,
			external_references: [
				{ source_name: 'mitre-attack', external_id: attackId, url: attackTechniqueUrl(attackId) }
			],
			kill_chain_phases: unique(coded.map((row) => row.tactic)).map((tactic) => ({
				kill_chain_name: 'mitre-attack',
				phase_name: tactic
			})),
			x_rcve_attack_version: coded[0].attack_version || ATTACK_VERSION
		});
	}

	for (const campaign of rows.campaigns) {
		push({
			type: 'campaign',
			id: campaignRef(campaign.id),
			...common(campaign.created_at, campaign.updated_at),
			name: campaign.name,
			description: campaign.description,
			lang: 'es',
			aliases: campaign.aliases,
			external_references: [
				{
					source_name: REGISTRY_NAME,
					url: `${siteUrl}/campanas/${campaign.id}`,
					external_id: campaign.id
				}
			]
		});
	}

	// Recorded incident links.
	for (const link of rows.incidentVictims) {
		push({
			type: 'relationship',
			id: relationshipId('related-to', incidentRef(link.incident_id), victimRef(link.victim_id)),
			...common(link.created_at, link.updated_at),
			relationship_type: 'related-to',
			source_ref: incidentRef(link.incident_id),
			target_ref: victimRef(link.victim_id),
			x_rcve_relationship: 'victim',
			x_rcve_victim_role: link.incident_victim_role
		});
	}

	for (const link of rows.incidentAttackers) {
		push({
			type: 'relationship',
			id: relationshipId('related-to', incidentRef(link.incident_id), attackerRef(link.attacker_id)),
			...common(link.created_at, link.updated_at),
			relationship_type: 'related-to',
			source_ref: incidentRef(link.incident_id),
			target_ref: attackerRef(link.attacker_id),
			confidence: link.attribution_confidence ? STIX_CONFIDENCE[link.attribution_confidence] : undefined,
			external_references: sourceRefsFor([link.claim_source_id]),
			x_rcve_relationship: 'attribution',
			x_rcve_incident_role: link.incident_role,
			x_rcve_attribution_basis: link.attribution_basis,
			x_rcve_attribution_confidence: link.attribution_confidence
		});
	}

	for (const [key, coded] of groupBy(rows.techniques, (row) => `${row.incident_id}\u0000${row.attack_id}`)) {
		const [incident, attackId] = key.split('\u0000');
		push({
			type: 'relationship',
			id: relationshipId('related-to', incidentRef(incident), techniqueRef(attackId)),
			...common(minOf(coded.map((row) => row.created_at)), maxOf(coded.map((row) => row.updated_at))),
			relationship_type: 'related-to',
			source_ref: incidentRef(incident),
			target_ref: techniqueRef(attackId),
			confidence: lowestConfidence(coded.map((row) => row.confidence_level)),
			external_references: sourceRefsFor(coded.map((row) => row.source_id)),
			x_rcve_relationship: 'technique',
			x_rcve_tactics: unique(coded.map((row) => row.tactic))
		});
	}

	for (const link of rows.incidentCampaigns) {
		push({
			type: 'relationship',
			id: relationshipId('related-to', incidentRef(link.incident_id), campaignRef(link.campaign_id)),
			...common(link.created_at, link.updated_at),
			relationship_type: 'related-to',
			source_ref: incidentRef(link.incident_id),
			target_ref: campaignRef(link.campaign_id),
			external_references: sourceRefsFor([link.source_id]),
			x_rcve_relationship: 'campaign'
		});
	}

	// Campaign relationships derived from the incidents linked to each campaign.
	// Skipped for single-incident bundles, where they would be partial.
	if (!incidentId) {
		const victimsByIncident = groupBy(rows.incidentVictims, (row) => row.incident_id);
		const attackersByIncident = groupBy(rows.incidentAttackers, (row) => row.incident_id);

		type Contribution = { incidentId: string; created: string; modified: string; confidence?: string | null };
		const derive = (
			type: string,
			campaignId: string,
			target: string,
			contributions: Contribution[],
			withConfidence: boolean
		) =>
			push({
				type: 'relationship',
				id: relationshipId(type, campaignRef(campaignId), target),
				...common(
					minOf(contributions.map((c) => c.created)),
					maxOf(contributions.map((c) => c.modified))
				),
				relationship_type: type,
				source_ref: campaignRef(campaignId),
				target_ref: target,
				confidence: withConfidence
					? lowestConfidence(contributions.map((c) => c.confidence ?? null))
					: undefined,
				x_rcve_derived: true,
				x_rcve_derived_from_refs: unique(contributions.map((c) => incidentRef(c.incidentId)))
			});

		for (const [campaignId, links] of groupBy(rows.incidentCampaigns, (row) => row.campaign_id)) {
			const targets = new Map<string, Contribution[]>();
			const uses = new Map<string, Contribution[]>();
			const attributed = new Map<string, Contribution[]>();
			const add = (map: Map<string, Contribution[]>, target: string, contribution: Contribution) => {
				const list = map.get(target);
				if (list) list.push(contribution);
				else map.set(target, [contribution]);
			};

			for (const link of links) {
				const base = (row: { created_at: string; updated_at: string }) => ({
					incidentId: link.incident_id,
					created: maxOf([link.created_at, row.created_at]),
					modified: maxOf([link.updated_at, row.updated_at])
				});
				for (const victim of victimsByIncident.get(link.incident_id) ?? []) {
					if (victim.incident_victim_role !== 'direct_victim') continue;
					add(targets, victimRef(victim.victim_id), base(victim));
				}
				for (const technique of techniquesByIncident.get(link.incident_id) ?? []) {
					add(uses, techniqueRef(technique.attack_id), {
						...base(technique),
						confidence: technique.confidence_level
					});
				}
				for (const attacker of attackersByIncident.get(link.incident_id) ?? []) {
					if (attacker.incident_role !== 'perpetrator') continue;
					add(attributed, attackerRef(attacker.attacker_id), {
						...base(attacker),
						confidence: attacker.attribution_confidence
					});
				}
			}

			for (const [target, contributions] of targets) derive('targets', campaignId, target, contributions, false);
			for (const [target, contributions] of uses) derive('uses', campaignId, target, contributions, true);
			for (const [target, contributions] of attributed)
				derive('attributed-to', campaignId, target, contributions, true);
		}
	}

	const contentHash = createHash('sha256').update(JSON.stringify(objects), 'utf8').digest('hex');

	return {
		type: 'bundle',
		id: `bundle--${uuidv5(`bundle:${incidentId ?? 'registry'}:${contentHash}`)}`,
		objects
	};
}
