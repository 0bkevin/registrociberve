/**
 * Machine-readable dataset exports (/api/dataset) built from plain public
 * registry rows so they can be tested without a database.
 *
 * - JSON: nested records with external-standard crosswalks (ENISA RSIT, MITRE
 *   ATT&CK v20.1, STIX 2.1, VERIS 1.4, NIS2, Admiralty credibility).
 * - CSV: flat one-row-per-incident table (RFC 4180) for statistical software.
 *
 * Text is exported in its source language (Spanish); exports are not translated.
 */
import type { RegistryExportRows } from '$lib/server/registry-export';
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

export const DATASET_SCHEMA_VERSION = '2026-12-19';
const DEFAULT_SITE_URL = 'https://registrociberve.com';

function latestModifiedAt(rows: RegistryExportRows) {
	let latest = '';
	for (const list of [
		rows.incidents,
		rows.victims,
		rows.incidentVictims,
		rows.attackers,
		rows.incidentAttackers,
		rows.techniques,
		rows.campaigns,
		rows.incidentCampaigns
	]) {
		for (const row of list) if (row.updated_at > latest) latest = row.updated_at;
	}
	return latest || null;
}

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

export function buildDatasetJson(rows: RegistryExportRows, siteUrl = DEFAULT_SITE_URL) {
	const classificationsByIncident = groupBy(rows.classifications, (r) => r.incident_id);
	const sourcesByIncident = groupBy(rows.sources, (r) => r.incident_id);
	const assetsByIncident = groupBy(rows.assets, (r) => r.incident_id);
	const techniquesByIncident = groupBy(rows.techniques, (r) => r.incident_id);
	const victimsByIncident = groupBy(rows.incidentVictims, (r) => r.incident_id);
	const attackersByIncident = groupBy(rows.incidentAttackers, (r) => r.incident_id);
	const campaignsByIncident = groupBy(rows.incidentCampaigns, (r) => r.incident_id);
	const incidentsByCampaign = groupBy(rows.incidentCampaigns, (r) => r.campaign_id);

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
				veris_asset_variety: VERIS_ASSET_VARIETY[asset.asset_type] ?? 'Unknown'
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
		data_modified_at: latestModifiedAt(rows),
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

export function buildDatasetCsv(rows: RegistryExportRows, siteUrl = DEFAULT_SITE_URL): string {
	const dataset = buildDatasetJson(rows, siteUrl);
	const lines = [CSV_COLUMNS.join(',')];

	for (const inc of dataset.incidents) {
		const primaryAsset = inc.assets.find((a) => a.is_primary) ?? inc.assets[0] ?? null;
		const rsitPrimary = inc.rsit.primary
			? `${inc.rsit.primary.category}/${inc.rsit.primary.subcategory}`
			: '';
		const rsitSecondary = inc.rsit.secondary
			.map((r) => `${r.category}/${r.subcategory}`)
			.join('; ');
		const victimStix = unique(inc.victims.flatMap((v) => v.stix_sectors));
		const victimNis2 = unique(
			inc.victims
				.map((v) => (v.nis2_sector ? `Annex ${v.nis2_sector.annex}: ${v.nis2_sector.sector}` : null))
				.filter((v): v is string => v !== null)
		);

		const values: Record<(typeof CSV_COLUMNS)[number], string | number | null> = {
			id: inc.id,
			url: inc.url,
			title: inc.title,
			incident_date: inc.dates.incident_date,
			actor_claim_date: inc.dates.actor_claim_date,
			public_report_date: inc.dates.public_report_date,
			incident_type: inc.incident_type,
			rsit_primary: rsitPrimary,
			rsit_secondary: rsitSecondary,
			evidence_level: inc.evidence_level,
			evidence_level_letter: inc.evidence_level_letter,
			admiralty_credibility: inc.admiralty_credibility?.code ?? null,
			primary_asset: primaryAsset?.asset_type ?? 'unknown',
			primary_asset_veris: primaryAsset?.veris_asset_variety ?? 'Unknown',
			all_assets: inc.assets.map((a) => a.asset_type).join('; '),
			attack_tactics: unique(inc.attack_techniques.map((t) => t.tactic)).join('; '),
			attack_techniques: unique(inc.attack_techniques.map((t) => t.attack_id)).join('; '),
			victims: inc.victims.map((v) => v.name ?? v.id).join('; '),
			victim_sectors: unique(
				inc.victims.map((v) => v.sector).filter((v): v is string => !!v)
			).join('; '),
			victim_stix_sectors: victimStix.join('; '),
			victim_nis2_sectors: victimNis2.join('; '),
			attackers: inc.attackers.map((a) => a.name ?? a.id).join('; '),
			attacker_roles: unique(
				inc.attackers.map((a) => a.role).filter((v): v is string => !!v)
			).join('; '),
			attribution_confidences: unique(
				inc.attackers.map((a) => a.attribution_confidence).filter((v): v is string => !!v)
			).join('; '),
			campaigns: inc.campaigns.map((c) => c.name).join('; '),
			source_count: inc.sources.length,
			created_at: inc.created_at,
			updated_at: inc.updated_at
		};

		lines.push(CSV_COLUMNS.map((col) => csvCell(values[col])).join(','));
	}

	return lines.join('\r\n') + '\r\n';
}
