import { DATABASE_URL } from '$env/static/private';
import { error } from '@sveltejs/kit';
import postgres from 'postgres';

import type { PageServerLoad } from './$types';

type CampaignRow = {
	attacker_id: string;
	attacker_name: string | null;
	actor_type: string | null;
	attack_vector: string | null;
	malware_family: string | null;
	incident_count: number;
	victim_count: number;
	sector_count: number;
	first_incident_date: string | null;
	last_incident_date: string | null;
	top_sectors: string[];
	top_attack_types: string[];
	latest_incident_slug: string | null;
	latest_incident_source_key: string | null;
	latest_incident_title: string | null;
};

export const load: PageServerLoad = async () => {
	if (!DATABASE_URL) {
		error(500, 'DATABASE_URL is not configured.');
	}

	const sql = postgres(DATABASE_URL, { max: 1 });

	try {
		const campaigns = await sql<CampaignRow[]>`
			SELECT
				a.id::text AS attacker_id,
				a.name AS attacker_name,
				a.actor_type,
				a.known_attack_vectors->>0 AS attack_vector,
				a.known_malware_families->>0 AS malware_family,
				count(DISTINCT i.id)::int AS incident_count,
				count(DISTINCT COALESCE(v.victim_id::text, v.name))::int AS victim_count,
				count(DISTINCT v.sector)::int AS sector_count,
				min(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS first_incident_date,
				max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS last_incident_date,
				COALESCE(sectors.items::text[], ARRAY[]::text[]) AS top_sectors,
				COALESCE(types.items::text[], ARRAY[]::text[]) AS top_attack_types,
				latest.source_key AS latest_incident_slug,
				latest.source_key AS latest_incident_source_key,
				latest.title AS latest_incident_title
			FROM attackers a
			JOIN incident_attackers ia ON ia.attacker_id = a.id
			JOIN incidents i ON i.id = ia.incident_id
			LEFT JOIN incident_victims v ON v.incident_id = i.id
			LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
			LEFT JOIN LATERAL (
				SELECT array_agg(sector_label ORDER BY sector_count DESC, sector_label ASC) AS items
				FROM (
					SELECT COALESCE(vs.sector, 'unknown') AS sector_label, count(DISTINCT isec.id) AS sector_count
					FROM incident_attackers ias
					JOIN incidents isec ON isec.id = ias.incident_id
					LEFT JOIN incident_victims vs ON vs.incident_id = isec.id
					WHERE ias.attacker_id = a.id
					GROUP BY sector_label
					LIMIT 4
				) ranked_sectors
			) sectors ON true
			LEFT JOIN LATERAL (
				SELECT array_agg(type_label ORDER BY type_count DESC, type_label ASC) AS items
				FROM (
					SELECT COALESCE(itype.incident_type, 'unknown') AS type_label, count(DISTINCT itype.id) AS type_count
					FROM incident_attackers iat
					JOIN incidents itype ON itype.id = iat.incident_id
					WHERE iat.attacker_id = a.id
					GROUP BY type_label
					LIMIT 4
				) ranked_types
			) types ON true
			LEFT JOIN LATERAL (
				SELECT il.id::text AS slug, il.id::text AS source_key, il.title
				FROM incident_attackers ial
				JOIN incidents il ON il.id = ial.incident_id
				LEFT JOIN incident_date_summaries tl ON tl.incident_id = il.id
				WHERE ial.attacker_id = a.id
				ORDER BY COALESCE(tl.primary_timeline_date, tl.attacker_claimed_at, tl.publicly_reported_at) DESC NULLS LAST, il.title ASC
				LIMIT 1
			) latest ON true
			GROUP BY a.id, sectors.items, types.items, latest.source_key, latest.title
			HAVING count(DISTINCT i.id) > 1
			ORDER BY count(DISTINCT i.id) DESC, max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)) DESC NULLS LAST, a.name ASC
		`;

		const [summary] = await sql<{
			total: number;
			multi_incident: number;
			sectors: number;
			linked_incidents: number;
		}[]>`
			SELECT
				(SELECT count(*)::int FROM attackers) AS total,
				count(*)::int AS multi_incident,
				COALESCE(sum(sector_count), 0)::int AS sectors,
				COALESCE(sum(incident_count), 0)::int AS linked_incidents
			FROM (
				SELECT ia.attacker_id, count(DISTINCT ia.incident_id)::int AS incident_count, count(DISTINCT v.sector)::int AS sector_count
				FROM incident_attackers ia
				LEFT JOIN incident_victims v ON v.incident_id = ia.incident_id
				WHERE ia.attacker_id IS NOT NULL
				GROUP BY ia.attacker_id
				HAVING count(DISTINCT ia.incident_id) > 1
			) grouped
		`;

		return { campaigns, summary };
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load campaigns from the database.');
	} finally {
		await sql.end({ timeout: 1 });
	}
};
