import { createDb, dbSql as sql } from '$lib/server/db';
import { hasDatabaseConnection } from '$lib/server/db/runtime';
import { fieldRef, translateRefs } from '$lib/server/translation';
import type { Lang } from '$lib/ui';

/**
 * Unified registry search across the three entities the palette exposes:
 * incidents (events), actors (attackers), and objectives (victims). Each group
 * is queried and capped independently so the palette can present them side by
 * side with their own ranking. Incidents rank by recency; actors and objectives
 * by how many incidents they're linked to (the loudest first).
 */

export type SearchIncident = {
	id: string;
	title: string | null;
	victim_name: string | null;
	date: string | null;
	incident_type: string | null;
	evidence_level: string | null;
};

export type SearchActor = {
	id: string;
	name: string | null;
	actor_type: string | null;
	logo_path: string | null;
	incident_count: number;
};

export type SearchObjective = {
	id: string;
	name: string | null;
	sector: string | null;
	logo_path: string | null;
	incident_count: number;
};

export type SearchResults = {
	incidents: SearchIncident[];
	actors: SearchActor[];
	objectives: SearchObjective[];
};

const GROUP_LIMIT = 6;
const MAX_QUERY_LENGTH = 120;

const empty = (): SearchResults => ({ incidents: [], actors: [], objectives: [] });

export async function searchAll(
	query: string | null | undefined,
	lang: Lang = 'es',
	platform?: App.Platform | null
): Promise<SearchResults> {
	const q = query?.trim() ?? '';
	if (!q || q.length > MAX_QUERY_LENGTH || !hasDatabaseConnection(platform)) return empty();

	const pat = `%${q}%`;
	const connection = createDb(platform);

	try {
		const [incidents, actors, objectives] = await Promise.all([
			connection.db.execute<SearchIncident>(sql`
				SELECT
					i.id::text AS id,
					i.title,
					i.incident_type::text AS incident_type,
					i.evidence_level::text AS evidence_level,
					COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)::text AS date,
					(
						SELECT iv.name
						FROM registry_incident_victims iv
						WHERE iv.incident_id = i.id AND iv.name IS NOT NULL
						ORDER BY iv.name ASC
						LIMIT 1
					) AS victim_name
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
				LEFT JOIN registry_incident_primary_classifications c ON c.incident_id = i.id
				WHERE
					(COALESCE(i.title, '') || ' ' || COALESCE(i.description, '')) ILIKE ${pat}
					OR concat_ws(' ', i.incident_type, c.category, c.subcategory) ILIKE ${pat}
					OR EXISTS (
						SELECT 1 FROM registry_incident_classifications cls
						WHERE cls.incident_id = i.id
							AND concat_ws(' ', cls.category, cls.subcategory) ILIKE ${pat}
					)
					OR EXISTS (
						SELECT 1 FROM registry_incident_assets asset
						WHERE asset.incident_id = i.id
							AND asset.asset_type::text ILIKE ${pat}
					)
					OR EXISTS (
						SELECT 1 FROM registry_incident_attack_techniques tech
						WHERE tech.incident_id = i.id
							AND concat_ws(' ', tech.attack_id, tech.attack_name, tech.tactic) ILIKE ${pat}
					)
					OR EXISTS (
						SELECT 1 FROM registry_incident_campaigns camp_link
						JOIN campaigns camp ON camp.id = camp_link.campaign_id
						WHERE camp_link.incident_id = i.id
							AND concat_ws(' ', camp.name, camp.aliases::text) ILIKE ${pat}
					)
					OR EXISTS (
						SELECT 1 FROM registry_incident_victims iv
						WHERE iv.incident_id = i.id
						AND (
							(COALESCE(iv.name, '') || ' ' || COALESCE(iv.industry, '')) ILIKE ${pat}
							OR (
								COALESCE(iv.sector::text, '') || ' ' ||
								COALESCE(iv.organization_type::text, '') || ' ' ||
								COALESCE(iv.victim_kind::text, '') || ' ' ||
								COALESCE(iv.criticality::text, '')
							) ILIKE ${pat}
						)
					)
					OR EXISTS (
						SELECT 1 FROM registry_incident_attackers ia
						LEFT JOIN attackers at ON at.id = ia.attacker_id
						WHERE ia.incident_id = i.id
							AND (
								(
									COALESCE(ia.name, '') || ' ' ||
									COALESCE(ia.observed_summary, '')
								) ILIKE ${pat}
								OR (
									COALESCE(ia.incident_role::text, '') || ' ' ||
									COALESCE(ia.attribution_basis::text, '') || ' ' ||
									COALESCE(at.actor_type::text, '') || ' ' ||
									COALESCE(at.actor_form::text, '') || ' ' ||
									COALESCE(at.motivation::text, '')
								) ILIKE ${pat}
							)
					)
				ORDER BY COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) DESC NULLS LAST, i.title ASC
				LIMIT ${GROUP_LIMIT}
			`),
			connection.db.execute<SearchActor>(sql`
				SELECT
					a.id::text AS id,
					a.name,
					a.actor_type::text AS actor_type,
					a.logo_path,
					count(ia.incident_id)::int AS incident_count
				FROM attackers a
				JOIN registry_incident_attackers ia ON ia.attacker_id = a.id
				WHERE (
					COALESCE(a.name, '') || ' ' ||
					COALESCE(a.profile_summary, '')
				) ILIKE ${pat}
					OR (
					COALESCE(a.aliases::text, '') || ' ' ||
					COALESCE(a.actor_type::text, '') || ' ' ||
					COALESCE(a.actor_form::text, '') || ' ' ||
					COALESCE(a.motivation::text, '')
				) ILIKE ${pat}
				GROUP BY a.id
				ORDER BY count(ia.incident_id) DESC, a.name ASC
				LIMIT ${GROUP_LIMIT}
			`),
			connection.db.execute<SearchObjective>(sql`
				SELECT
					v.id::text AS id,
					v.name,
					v.entity_sector::text AS sector,
					v.logo_path,
					count(iv.incident_id)::int AS incident_count
				FROM victims v
				JOIN registry_incident_victims iv ON iv.victim_id = v.id
				WHERE (
					COALESCE(v.name, '') || ' ' ||
					COALESCE(v.domain, '') || ' ' ||
					COALESCE(v.industry, '')
				) ILIKE ${pat}
					OR (
					COALESCE(v.entity_sector::text, '') || ' ' ||
					COALESCE(v.organization_type::text, '') || ' ' ||
					COALESCE(v.victim_kind::text, '') || ' ' ||
					COALESCE(v.criticality::text, '')
				) ILIKE ${pat}
				GROUP BY v.id
				ORDER BY count(iv.incident_id) DESC, v.name ASC
				LIMIT ${GROUP_LIMIT}
			`)
		]);

		await translateRefs(
			lang,
			incidents.map((incident) =>
				fieldRef(incident, 'title', {
					context: 'Search result incident title',
					recordType: 'incident',
					recordId: incident.id,
					fieldName: 'title'
				})
			),
			platform
		);

		return { incidents, actors, objectives };
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}
