/**
 * Public registry rows for the machine-readable exports (/api/stix and
 * /api/dataset). Every query reads `main_registry_incidents` or a `registry_*`
 * view, so pending or excluded incidents, submissions, correction reports and
 * review-only fields never reach an export. Text is exported in its source
 * language (Spanish); exports are not translated.
 */
import { createDb, dbSql as sql, type DbSql } from '$lib/server/db';
import { usesEmbeddedDatabase } from '$lib/server/db/runtime';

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
	campaigns: ExportCampaign[];
	incidentCampaigns: ExportIncidentCampaign[];
};

/** Latest `updated_at` across the exported rows: the data version of an export. */
export function dataModifiedAt(rows: RegistryExportRows) {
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

const stringArray = (value: unknown) =>
	Array.isArray(value) ? value.filter((item): item is string => typeof item === 'string') : [];

/** RFC 3339 UTC timestamp with millisecond precision, as STIX expects. */
const ts = (column: DbSql) =>
	sql`to_char(${column} AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"')`;

async function queryRows(platform?: App.Platform | null): Promise<RegistryExportRows> {
	const connection = createDb(platform);
	const { db } = connection;

	try {
		const [
			incidents,
			classifications,
			sources,
			victims,
			incidentVictims,
			attackers,
			incidentAttackers,
			assets,
			techniques,
			campaigns,
			incidentCampaigns
		] = await Promise.all([
			db.execute<ExportIncident>(sql`
				SELECT
					i.id::text AS id,
					i.title,
					i.description,
					i.incident_type::text AS incident_type,
					i.evidence_level::text AS evidence_level,
					i.evidence_level_reason,
					i.attribution_note,
					d.primary_timeline_date::text AS incident_date,
					d.attacker_claimed_at::text AS actor_claim_date,
					d.publicly_reported_at::text AS public_report_date,
					${ts(sql`i.created_at`)} AS created_at,
					${ts(sql`i.updated_at`)} AS updated_at
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_date_summaries d ON d.incident_id = i.id
				ORDER BY
					COALESCE(d.primary_timeline_date, d.attacker_claimed_at, d.publicly_reported_at) ASC NULLS LAST,
					i.id ASC
			`),
			db.execute<ExportClassification>(sql`
				SELECT
					incident_id::text AS incident_id,
					taxonomy,
					taxonomy_version,
					category::text AS category,
					subcategory,
					is_primary
				FROM registry_incident_classifications
				ORDER BY incident_id, is_primary DESC, created_at, id
			`),
			db.execute<ExportSource>(sql`
				SELECT
					id::text AS id,
					incident_id::text AS incident_id,
					url,
					title,
					publisher_name,
					published_at::text AS published_at,
					source_category::text AS source_category,
					evidence_purpose::text AS evidence_purpose,
					evidence_origin::text AS evidence_origin
				FROM registry_incident_evidence_sources
				ORDER BY incident_id, display_order, id
			`),
			db.execute<ExportVictim>(sql`
				SELECT
					v.id::text AS id,
					v.name,
					v.entity_sector::text AS sector,
					v.victim_kind::text AS victim_kind,
					${ts(sql`v.created_at`)} AS created_at,
					${ts(sql`v.updated_at`)} AS updated_at
				FROM victims v
				WHERE EXISTS (SELECT 1 FROM registry_incident_victims iv WHERE iv.victim_id = v.id)
				ORDER BY v.id
			`),
			db.execute<ExportIncidentVictim>(sql`
				SELECT
					incident_id::text AS incident_id,
					victim_id::text AS victim_id,
					name,
					sector::text AS sector,
					incident_victim_role::text AS incident_victim_role,
					${ts(sql`created_at`)} AS created_at,
					${ts(sql`updated_at`)} AS updated_at
				FROM registry_incident_victims
				ORDER BY
					incident_id,
					CASE incident_victim_role WHEN 'direct_victim' THEN 0 ELSE 1 END,
					name ASC NULLS LAST,
					victim_id
			`),
			db.execute<ExportAttacker>(sql`
				SELECT
					a.id::text AS id,
					a.name,
					COALESCE(a.aliases, '[]'::jsonb) AS aliases,
					a.actor_type::text AS actor_type,
					a.actor_form::text AS actor_form,
					a.motivation::text AS motivation,
					a.profile_summary,
					${ts(sql`a.created_at`)} AS created_at,
					${ts(sql`a.updated_at`)} AS updated_at
				FROM attackers a
				WHERE EXISTS (SELECT 1 FROM registry_incident_attackers ia WHERE ia.attacker_id = a.id)
				ORDER BY a.id
			`),
			db.execute<ExportIncidentAttacker>(sql`
				SELECT
					incident_id::text AS incident_id,
					attacker_id::text AS attacker_id,
					name,
					incident_role::text AS incident_role,
					attribution_basis::text AS attribution_basis,
					attribution_confidence::text AS attribution_confidence,
					claim_source_id::text AS claim_source_id,
					${ts(sql`created_at`)} AS created_at,
					${ts(sql`updated_at`)} AS updated_at
				FROM registry_incident_attackers
				ORDER BY
					incident_id,
					CASE incident_role WHEN 'perpetrator' THEN 0 ELSE 1 END,
					name ASC NULLS LAST,
					attacker_id
			`),
			db.execute<ExportAsset>(sql`
				SELECT incident_id::text AS incident_id, asset_type::text AS asset_type, is_primary
				FROM registry_incident_assets
				ORDER BY incident_id, is_primary DESC, asset_type
			`),
			db.execute<ExportTechnique>(sql`
				SELECT
					id::text AS id,
					incident_id::text AS incident_id,
					attack_id,
					attack_name,
					tactic,
					attack_version,
					confidence_level::text AS confidence_level,
					source_id::text AS source_id,
					${ts(sql`created_at`)} AS created_at,
					${ts(sql`updated_at`)} AS updated_at
				FROM registry_incident_attack_techniques
				ORDER BY incident_id, attack_id, tactic
			`),
			db.execute<ExportCampaign>(sql`
				SELECT
					c.id::text AS id,
					c.name,
					COALESCE(c.aliases, '[]'::jsonb) AS aliases,
					c.description,
					${ts(sql`c.created_at`)} AS created_at,
					${ts(sql`c.updated_at`)} AS updated_at
				FROM campaigns c
				WHERE EXISTS (SELECT 1 FROM registry_incident_campaigns ic WHERE ic.campaign_id = c.id)
				ORDER BY c.id
			`),
			db.execute<ExportIncidentCampaign>(sql`
				SELECT
					incident_id::text AS incident_id,
					campaign_id::text AS campaign_id,
					source_id::text AS source_id,
					${ts(sql`created_at`)} AS created_at,
					${ts(sql`updated_at`)} AS updated_at
				FROM registry_incident_campaigns
				ORDER BY incident_id, campaign_id
			`)
		]);

		return {
			incidents,
			classifications,
			sources,
			victims,
			incidentVictims,
			attackers: attackers.map((row) => ({ ...row, aliases: stringArray(row.aliases) })),
			incidentAttackers,
			assets,
			techniques,
			campaigns: campaigns.map((row) => ({ ...row, aliases: stringArray(row.aliases) })),
			incidentCampaigns
		};
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}

/** The embedded snapshot is read-only, so its rows are loaded once per process.
 * A live database is re-read after a short interval. */
const LIVE_DATABASE_TTL_MS = 5 * 60 * 1000;

let cached: { rows: Promise<RegistryExportRows>; expiresAt: number } | undefined;

export function loadRegistryExportRows(platform?: App.Platform | null) {
	const now = Date.now();
	if (cached && cached.expiresAt > now) return cached.rows;

	const rows = queryRows(platform);
	cached = {
		rows,
		expiresAt: usesEmbeddedDatabase() ? Number.POSITIVE_INFINITY : now + LIVE_DATABASE_TTL_MS
	};
	// Never keep a failed load: the next request retries.
	rows.catch(() => {
		if (cached?.rows === rows) cached = undefined;
	});
	return rows;
}
