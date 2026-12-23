import { createHash } from 'node:crypto';

import type { ExposureBasis, ExposureUnit } from '$lib/exposure';

/** Canonical public origin, so exported record URLs are stable across hosts. */
export const REGISTRY_SITE_URL = 'https://registrociberve.com';

export type ExportIncident = {
	id: string;
	title: string;
	description: string | null;
	incident_type: string;
	evidence_level: string;
	evidence_level_reason: string | null;
	attribution_note: string | null;
	incident_date: string | null;
	actor_claim_date: string | null;
	public_report_date: string | null;
	date_summary_updated_at?: string | null;
	created_at: string;
	updated_at: string;
};

export type ExportClassification = {
	incident_id: string;
	taxonomy: string;
	taxonomy_version: string | null;
	category: string;
	subcategory: string;
	is_primary: boolean;
	updated_at?: string | null;
};

export type ExportSource = {
	id: string;
	incident_id: string;
	url: string | null;
	title: string | null;
	publisher_name: string | null;
	published_at: string | null;
	source_category: string | null;
	evidence_purpose: string | null;
	evidence_origin: string | null;
	updated_at?: string | null;
};

export type ExportVictim = {
	id: string;
	name: string | null;
	sector: string | null;
	victim_kind: string | null;
	created_at: string;
	updated_at: string;
};

export type ExportIncidentVictim = {
	incident_id: string;
	victim_id: string;
	name: string | null;
	sector: string | null;
	incident_victim_role: string | null;
	created_at: string;
	updated_at: string;
};

export type ExportAttacker = {
	id: string;
	name: string | null;
	aliases: string[];
	actor_type: string | null;
	actor_form: string | null;
	motivation: string | null;
	profile_summary: string | null;
	created_at: string;
	updated_at: string;
};

export type ExportIncidentAttacker = {
	incident_id: string;
	attacker_id: string;
	name: string | null;
	incident_role: string | null;
	attribution_basis: string | null;
	attribution_confidence: string | null;
	claim_source_id: string | null;
	created_at: string;
	updated_at: string;
};

export type ExportAsset = {
	incident_id: string;
	asset_type: string;
	is_primary: boolean;
	source_id?: string | null;
	evidence_location?: string | null;
	updated_at?: string | null;
};

export type ExportTechnique = {
	id: string;
	incident_id: string;
	attack_id: string;
	attack_name: string;
	tactic: string;
	attack_version: string;
	confidence_level: string;
	source_id: string | null;
	created_at: string;
	updated_at: string;
};

export type ExportImpact = {
	incident_id: string;
	theft_claimed: boolean | null;
	exposure_confirmed: boolean | null;
	updated_at: string;
};
export type ExportExposureFigure = {
	incident_id: string;
	basis: ExposureBasis;
	unit: ExposureUnit;
	amount: number;
	in_total: boolean;
	overlap_group: string | null;
	source_id: string | null;
	evidence_location: string;
	evidence_quote: string;
	note: string | null;
	updated_at: string;
};
export type ExportCampaign = {
	id: string;
	name: string;
	aliases: string[];
	description: string;
	created_at: string;
	updated_at: string;
};

export type ExportIncidentCampaign = {
	incident_id: string;
	campaign_id: string;
	source_id: string | null;
	created_at: string;
	updated_at: string;
};

/** Plain rows of the public registry. Arrays are sorted deterministically. */
export type RegistryExportRows = {
	incidents: ExportIncident[];
	classifications: ExportClassification[];
	sources: ExportSource[];
	victims: ExportVictim[];
	incidentVictims: ExportIncidentVictim[];
	attackers: ExportAttacker[];
	incidentAttackers: ExportIncidentAttacker[];
	assets: ExportAsset[];
	techniques: ExportTechnique[];
	impacts: ExportImpact[];
	exposure: ExportExposureFigure[];
	campaigns: ExportCampaign[];
	incidentCampaigns: ExportIncidentCampaign[];
};

/** Latest `updated_at` across every contributing exported table. */
export function computeDataModifiedAt(rows: RegistryExportRows): string | null {
	let latest = '';
	const consider = (value: string | null | undefined) => {
		if (value && value > latest) latest = value;
	};
	for (const row of rows.incidents) {
		consider(row.updated_at);
		consider(row.date_summary_updated_at);
	}
	for (const list of [
		rows.classifications,
		rows.sources,
		rows.victims,
		rows.incidentVictims,
		rows.attackers,
		rows.incidentAttackers,
		rows.assets,
		rows.techniques,
		rows.impacts,
		rows.exposure,
		rows.campaigns,
		rows.incidentCampaigns
	]) {
		for (const row of list) consider(row.updated_at);
	}
	return latest || null;
}

/** RFC 9110 §8.8.2.2: HTTP Last-Modified must never be later than response origination time. */
export function httpLastModifiedHeader(isoTimestamp: string | null, now = new Date()): string | null {
	if (!isoTimestamp) return null;
	const parsed = new Date(isoTimestamp);
	if (Number.isNaN(parsed.getTime())) return null;
	const clampedMs = Math.min(parsed.getTime(), now.getTime());
	return new Date(clampedMs).toUTCString();
}

export function strongEtag(body: string): string {
	const digest = createHash('sha256').update(body, 'utf8').digest('hex').slice(0, 32);
	return `"${digest}"`;
}

export function etagMatches(ifNoneMatch: string | null, etag: string): boolean {
	if (!ifNoneMatch) return false;
	return ifNoneMatch
		.split(',')
		.map((part) => part.trim())
		.some((candidate) => candidate === '*' || candidate === etag || candidate === `W/${etag}`);
}
