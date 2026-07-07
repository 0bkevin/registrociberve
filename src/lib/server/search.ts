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
};

export type SearchActor = {
	id: string;
	name: string | null;
	actor_type: string | null;
	incident_count: number;
};

export type SearchObjective = {
	id: string;
	name: string | null;
	sector: string | null;
	incident_count: number;
};

export type SearchResults = {
	incidents: SearchIncident[];
	actors: SearchActor[];
	objectives: SearchObjective[];
};

const GROUP_LIMIT = 6;

const empty = (): SearchResults => ({ incidents: [], actors: [], objectives: [] });

export async function searchAll(
	query: string | null | undefined,
	lang: Lang = 'es',
	platform?: App.Platform | null
): Promise<SearchResults> {
	const q = query?.trim() ?? '';
	if (!q || !hasDatabaseConnection(platform)) return empty();

	const pat = `%${q}%`;
	const connection = createDb(platform);

	try {
		const [incidents, actors, objectives] = await Promise.all([
			connection.db.execute<SearchIncident>(sql`
				SELECT
					i.id::text AS id,
					i.title,
					c.subcategory AS incident_type,
					COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)::text AS date,
					(
						SELECT iv.name
						FROM incident_victims iv
						WHERE iv.incident_id = i.id AND iv.name IS NOT NULL
						ORDER BY iv.name ASC
						LIMIT 1
					) AS victim_name
				FROM incidents i
				LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
				LEFT JOIN incident_primary_classifications c ON c.incident_id = i.id
				WHERE
					i.title ILIKE ${pat}
					OR i.description ILIKE ${pat}
					OR concat_ws(' ', c.category, c.subcategory) ILIKE ${pat}
					OR EXISTS (
						SELECT 1 FROM incident_primary_vectors vec
						WHERE vec.incident_id = i.id
							AND concat_ws(' ', vec.vector, vec.vector_detail) ILIKE ${pat}
					)
					OR EXISTS (
						SELECT 1 FROM incident_victims iv
						WHERE iv.incident_id = i.id
						AND concat_ws(' ', iv.name, iv.sector, iv.industry, iv.organization_type, iv.victim_kind, iv.criticality) ILIKE ${pat}
					)
					OR EXISTS (
						SELECT 1 FROM incident_attackers ia
						LEFT JOIN attackers at ON at.id = ia.attacker_id
						WHERE ia.incident_id = i.id
							AND concat_ws(' ', ia.name, ia.incident_role, ia.attribution_basis, ia.observed_summary, at.actor_type, at.actor_form, at.motivation) ILIKE ${pat}
					)
				ORDER BY COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) DESC NULLS LAST, i.title ASC
				LIMIT ${GROUP_LIMIT}
			`),
			connection.db.execute<SearchActor>(sql`
				SELECT
					a.id::text AS id,
					a.name,
					a.actor_type::text AS actor_type,
					count(ia.incident_id)::int AS incident_count
				FROM attackers a
				LEFT JOIN incident_attackers ia ON ia.attacker_id = a.id
				WHERE concat_ws(' ', a.name, a.aliases::text, a.actor_type, a.actor_form, a.motivation, a.profile_summary) ILIKE ${pat}
				GROUP BY a.id
				ORDER BY count(ia.incident_id) DESC, a.name ASC
				LIMIT ${GROUP_LIMIT}
			`),
			connection.db.execute<SearchObjective>(sql`
				SELECT
					v.id::text AS id,
					v.name,
					v.entity_sector::text AS sector,
					count(iv.incident_id)::int AS incident_count
				FROM victims v
				LEFT JOIN incident_victims iv ON iv.victim_id = v.id
				WHERE concat_ws(' ', v.name, v.domain, v.entity_sector, v.industry, v.organization_type, v.victim_kind, v.criticality) ILIKE ${pat}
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
