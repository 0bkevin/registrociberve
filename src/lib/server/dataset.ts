/**
 * Machine-readable dataset exports (/api/dataset) built from plain public
 * registry rows so they can be tested without a database.
 *
 * - JSON: nested records with external-standard crosswalks (ENISA RSIT, MITRE
 *   ATT&CK v20.1, STIX 2.1, VERIS 1.4, NIS2, Admiralty credibility).
 * - CSV: flat one-row-per-incident table (RFC 4180) with JSON-encoded array
 *   columns so multi-value fields containing semicolons and positional entity
 *   attributes round-trip without ambiguity.
 *
 * Text is exported in its source language (Spanish); exports are not translated.
 */
import { ATTACK_NOTICE, ATTACK_TERMS_URL, DATA_LICENSE } from '$lib/data-license';
import {
	computeDataModifiedAt,
	REGISTRY_SITE_URL,
	type RegistryExportRows
} from '$lib/server/export-types';
import { EVIDENCE_LEVEL_LETTER, REGISTRY_NAME } from '$lib/server/stix';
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

export const DATASET_SCHEMA_VERSION = '2026-12-23';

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

const unique = <T>(values: T[]) => [...new Set(values)];

export function buildDatasetJson(rows: RegistryExportRows, siteUrl = REGISTRY_SITE_URL) {
	const classificationsByIncident = groupBy(rows.classifications, (r) => r.incident_id);
	const sourcesByIncident = groupBy(rows.sources, (r) => r.incident_id);
	const assetsByIncident = groupBy(rows.assets, (r) => r.incident_id);
	const techniquesByIncident = groupBy(rows.techniques, (r) => r.incident_id);
	const victimsByIncident = groupBy(rows.incidentVictims, (r) => r.incident_id);
	const attackersByIncident = groupBy(rows.incidentAttackers, (r) => r.incident_id);
	const campaignsByIncident = groupBy(rows.incidentCampaigns, (r) => r.incident_id);
	const incidentsByCampaign = groupBy(rows.incidentCampaigns, (r) => r.campaign_id);

	const impactByIncident = new Map(rows.impacts.map((r) => [r.incident_id, r]));
	const exposureByIncident = groupBy(rows.exposure, (r) => r.incident_id);

	const attackerById = new Map(rows.attackers.map((a) => [a.id, a]));
	const campaignById = new Map(rows.campaigns.map((c) => [c.id, c]));

	const incidents = rows.incidents.map((incident) => {
		const classifications = classificationsByIncident.get(incident.id) ?? [];
		const primaryRsit = classifications.find((r) => r.is_primary) ?? null;
		const secondaryRsit = classifications.filter((r) => !r.is_primary);
		const assets = assetsByIncident.get(incident.id) ?? [];
		const techniques = techniquesByIncident.get(incident.id) ?? [];
		const victims = victimsByIncident.get(incident.id) ?? [];
		const attackers = attackersByIncident.get(incident.id) ?? [];
		const campaignLinks = campaignsByIncident.get(incident.id) ?? [];
		const sources = sourcesByIncident.get(incident.id) ?? [];
		const admiralty = ADMIRALTY_CREDIBILITY[incident.evidence_level] ?? null;

		return {
			id: incident.id,
			url: `${siteUrl}/incidentes/${incident.id}`,
			title: incident.title,
			description: incident.description,
			incident_type: incident.incident_type,
			rsit: {
				taxonomy: 'ENISA_RSIT',
				taxonomy_version: primaryRsit?.taxonomy_version ?? classifications[0]?.taxonomy_version ?? null,
				primary: primaryRsit
					? { category: primaryRsit.category, subcategory: primaryRsit.subcategory }
					: null,
				secondary: secondaryRsit.map((r) => ({ category: r.category, subcategory: r.subcategory }))
			},
			evidence_level: incident.evidence_level,
			evidence_level_letter: EVIDENCE_LEVEL_LETTER[incident.evidence_level] ?? null,
			admiralty_credibility: admiralty,
			evidence_level_reason: incident.evidence_level_reason,
			attribution_note: incident.attribution_note,
			dates: {
				incident_date: incident.incident_date,
				actor_claim_date: incident.actor_claim_date,
				public_report_date: incident.public_report_date
			},
			assets: assets.map((asset) => ({
				asset_type: asset.asset_type,
				is_primary: asset.is_primary,
				veris_asset_variety: VERIS_ASSET_VARIETY[asset.asset_type] ?? 'Unknown',
				evidence_location: asset.evidence_location ?? null,
				source_id: asset.source_id ?? null
			})),
			attack_techniques: techniques.map((tech) => ({
				attack_id: tech.attack_id,
				attack_name: tech.attack_name,
				tactic: tech.tactic,
				attack_version: tech.attack_version || ATTACK_VERSION,
				confidence_level: tech.confidence_level,
				source_id: tech.source_id,
				url: attackTechniqueUrl(tech.attack_id)
			})),
			exposure: {
				theft_claimed: impactByIncident.get(incident.id)?.theft_claimed ?? null,
				confirmed: impactByIncident.get(incident.id)?.exposure_confirmed ?? null,
				figures: (exposureByIncident.get(incident.id) ?? []).map((f) => ({
					basis: f.basis,
					unit: f.unit,
					amount: f.amount,
					in_total: f.in_total,
					overlap_group: f.overlap_group,
					evidence_location: f.evidence_location,
					evidence_quote: f.evidence_quote,
					source_id: f.source_id,
					note: f.note
				}))
			},
			victims: victims.map((v) => ({
				id: v.victim_id,
				url: `${siteUrl}/victimas/${v.victim_id}`,
				name: v.name,
				sector: v.sector,
				role: v.incident_victim_role,
				stix_sectors: v.sector ? (STIX_INDUSTRY_SECTORS[v.sector] ?? []) : [],
				nis2_sector: v.sector ? (NIS2_SECTOR[v.sector] ?? null) : null
			})),
			attackers: attackers.map((a) => {
				const profile = attackerById.get(a.attacker_id);
				return {
					id: a.attacker_id,
					url: `${siteUrl}/atacantes/${a.attacker_id}`,
					name: a.name,
					actor_type: profile?.actor_type ?? null,
					actor_form: profile?.actor_form ?? null,
					motivation: profile?.motivation ?? null,
					role: a.incident_role,
					attribution_basis: a.attribution_basis,
					attribution_confidence: a.attribution_confidence,
					claim_source_id: a.claim_source_id,
					stix_actor_types: profile?.actor_type
						? (STIX_THREAT_ACTOR_TYPE[profile.actor_type] ?? [])
						: [],
					stix_motivation: profile?.motivation
						? (STIX_ATTACK_MOTIVATION[profile.motivation] ?? null)
						: null
				};
			}),
			campaigns: campaignLinks
				.map((link) => {
					const campaign = campaignById.get(link.campaign_id);
					if (!campaign) return null;
					return {
						id: campaign.id,
						url: `${siteUrl}/campanas/${campaign.id}`,
						name: campaign.name,
						source_id: link.source_id
					};
				})
				.filter((item): item is NonNullable<typeof item> => item !== null),
			sources: sources.map((s) => ({
				id: s.id,
				url: s.url,
				title: s.title,
				publisher_name: s.publisher_name,
				published_at: s.published_at,
				source_category: s.source_category,
				evidence_purpose: s.evidence_purpose,
				evidence_origin: s.evidence_origin
			})),
			created_at: incident.created_at,
			updated_at: incident.updated_at
		};
	});

	const campaigns = rows.campaigns.map((campaign) => ({
		id: campaign.id,
		url: `${siteUrl}/campanas/${campaign.id}`,
		name: campaign.name,
		aliases: campaign.aliases,
		description: campaign.description,
		incident_ids: (incidentsByCampaign.get(campaign.id) ?? []).map((link) => link.incident_id),
		created_at: campaign.created_at,
		updated_at: campaign.updated_at
	}));

	return {
		schema_version: DATASET_SCHEMA_VERSION,
		registry: {
			name: REGISTRY_NAME,
			url: siteUrl,
			language: 'es',
			methodology_url: `${siteUrl}/acerca`,
			stix_url: `${siteUrl}/api/stix`
		},
		license: {
			...DATA_LICENSE,
			attribution: `${REGISTRY_NAME}, ${siteUrl}`,
			excludes: 'Quoted or linked third-party material, logos and MITRE ATT&CK content',
			attack_notice: ATTACK_NOTICE,
			attack_terms_url: ATTACK_TERMS_URL
		},
		data_modified_at: computeDataModifiedAt(rows),
		standards: {
			rsit: 'ENISA RSIT 1.3 (MISP 1003)',
			attack: `MITRE ATT&CK Enterprise ${ATTACK_VERSION}`,
			stix: 'OASIS STIX 2.1',
			veris: 'VERIS 1.4.0',
			nis2: 'Directive (EU) 2022/2555',
			admiralty: 'Admiralty information credibility (1-6); A-D evidence letters are registry-specific'
		},
		counts: {
			incidents: rows.incidents.length,
			victims: rows.victims.length,
			attackers: rows.attackers.length,
			campaigns: rows.campaigns.length,
			sources: rows.sources.length,
			assets: rows.assets.length,
			attack_techniques: rows.techniques.length
		},
		incidents,
		campaigns
	};
}

export const CSV_COLUMNS = [
	'id',
	'url',
	'title',
	'incident_date',
	'actor_claim_date',
	'public_report_date',
	'incident_type',
	'rsit_primary',
	'rsit_secondary',
	'evidence_level',
	'evidence_level_letter',
	'admiralty_credibility',
	'primary_asset',
	'primary_asset_veris',
	'all_assets',
	'attack_tactics',
	'attack_techniques',
	'theft_claimed',
	'exposure_confirmed',
	'exposure_figures',
	'victims',
	'victim_sectors',
	'victim_stix_sectors',
	'victim_nis2_sectors',
	'attackers',
	'attacker_roles',
	'attribution_confidences',
	'campaigns',
	'source_count',
	'created_at',
	'updated_at'
] as const;

export function csvCell(value: string | number | null | undefined): string {
	if (value == null) return '';
	const str = String(value);
	if (/[",\r\n]/.test(str)) return `"${str.replaceAll('"', '""')}"`;
	return str;
}

const flagCell = (value: boolean | null | undefined) => (value == null ? null : String(value));
const jsonListCell = (values: readonly (string | null)[]) => JSON.stringify(values);

export function buildDatasetCsv(rows: RegistryExportRows, siteUrl = REGISTRY_SITE_URL): string {
	const classificationsByIncident = groupBy(rows.classifications, (r) => r.incident_id);
	const sourcesByIncident = groupBy(rows.sources, (r) => r.incident_id);
	const assetsByIncident = groupBy(rows.assets, (r) => r.incident_id);
	const techniquesByIncident = groupBy(rows.techniques, (r) => r.incident_id);
	const victimsByIncident = groupBy(rows.incidentVictims, (r) => r.incident_id);
	const attackersByIncident = groupBy(rows.incidentAttackers, (r) => r.incident_id);
	const campaignsByIncident = groupBy(rows.incidentCampaigns, (r) => r.incident_id);
	const campaignById = new Map(rows.campaigns.map((c) => [c.id, c]));
	const impactByIncident = new Map(rows.impacts.map((r) => [r.incident_id, r]));
	const exposureByIncident = groupBy(rows.exposure, (r) => r.incident_id);

	const lines = [CSV_COLUMNS.join(',')];

	for (const inc of rows.incidents) {
		const classifications = classificationsByIncident.get(inc.id) ?? [];
		const primaryRsit = classifications.find((r) => r.is_primary) ?? null;
		const secondaryRsit = classifications.filter((r) => !r.is_primary);
		const assets = assetsByIncident.get(inc.id) ?? [];
		const primaryAsset = assets.find((a) => a.is_primary) ?? assets[0] ?? null;
		const techniques = techniquesByIncident.get(inc.id) ?? [];
		const victims = victimsByIncident.get(inc.id) ?? [];
		const attackers = attackersByIncident.get(inc.id) ?? [];
		const campaignNames = (campaignsByIncident.get(inc.id) ?? [])
			.map((link) => campaignById.get(link.campaign_id)?.name ?? null)
			.filter((name): name is string => name !== null);
		const sources = sourcesByIncident.get(inc.id) ?? [];
		const admiralty = ADMIRALTY_CREDIBILITY[inc.evidence_level] ?? null;

		const victimStix = unique(
			victims.flatMap((v) => (v.sector ? (STIX_INDUSTRY_SECTORS[v.sector] ?? []) : []))
		);
		const victimNis2 = unique(
			victims
				.map((v) => {
					const mapped = v.sector ? NIS2_SECTOR[v.sector] : null;
					return mapped ? `Annex ${mapped.annex}: ${mapped.sector}` : null;
				})
				.filter((v): v is string => v !== null)
		);

		const values: Record<(typeof CSV_COLUMNS)[number], string | number | null> = {
			id: inc.id,
			url: `${siteUrl}/incidentes/${inc.id}`,
			title: inc.title,
			incident_date: inc.incident_date,
			actor_claim_date: inc.actor_claim_date,
			public_report_date: inc.public_report_date,
			incident_type: inc.incident_type,
			rsit_primary: primaryRsit ? `${primaryRsit.category}/${primaryRsit.subcategory}` : '',
			rsit_secondary: jsonListCell(secondaryRsit.map((r) => `${r.category}/${r.subcategory}`)),
			evidence_level: inc.evidence_level,
			evidence_level_letter: EVIDENCE_LEVEL_LETTER[inc.evidence_level] ?? null,
			admiralty_credibility: admiralty?.code ?? null,
			primary_asset: primaryAsset?.asset_type ?? 'unknown',
			primary_asset_veris: primaryAsset
				? (VERIS_ASSET_VARIETY[primaryAsset.asset_type] ?? 'Unknown')
				: 'Unknown',
			all_assets: jsonListCell(assets.map((a) => a.asset_type)),
			attack_tactics: jsonListCell(unique(techniques.map((t) => t.tactic))),
			attack_techniques: jsonListCell(unique(techniques.map((t) => t.attack_id))),
			theft_claimed: flagCell(impactByIncident.get(inc.id)?.theft_claimed),
			exposure_confirmed: flagCell(impactByIncident.get(inc.id)?.exposure_confirmed),
			exposure_figures: JSON.stringify(
				(exposureByIncident.get(inc.id) ?? []).map(({ basis, unit, amount, in_total, overlap_group }) => ({ basis, unit, amount, in_total, overlap_group }))
			),
			victims: jsonListCell(victims.map((v) => v.name ?? v.victim_id)),
			victim_sectors: jsonListCell(victims.map((v) => v.sector)),
			victim_stix_sectors: jsonListCell(victimStix),
			victim_nis2_sectors: jsonListCell(victimNis2),
			attackers: jsonListCell(attackers.map((a) => a.name ?? a.attacker_id)),
			attacker_roles: jsonListCell(attackers.map((a) => a.incident_role)),
			attribution_confidences: jsonListCell(attackers.map((a) => a.attribution_confidence)),
			campaigns: jsonListCell(campaignNames),
			source_count: sources.length,
			created_at: inc.created_at,
			updated_at: inc.updated_at
		};

		lines.push(CSV_COLUMNS.map((col) => csvCell(values[col])).join(','));
	}

	return lines.join('\r\n') + '\r\n';
}
