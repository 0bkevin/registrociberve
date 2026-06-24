import { DATABASE_URL } from '$env/static/private';
import { error } from '@sveltejs/kit';
import postgres from 'postgres';

import type { PageServerLoad } from './$types';

type AttackerRecord = {
	attacker: {
		id: string;
		name: string | null;
		aliases: string[];
		actor_type: string | null;
		summary: string | null;
		malware_type: string | null;
		malware_family: string | null;
		variant: string | null;
		attack_vector: string | null;
	};
	summary: {
		incident_count: number;
		first_incident_date: string | null;
		last_incident_date: string | null;
		high_impact_count: number;
	};
	incidents: {
		id: string;
		source_key: string;
		title: string | null;
		slug: string | null;
		short_description: string | null;
		incident_type: string | null;
		impact_level: string | null;
		verification_status: string | null;
		incident_date: string | null;
		victim_name: string | null;
		victim_sector: string | null;
		victim_country: string | null;
	}[];
};

const stringArray = (value: unknown) => (Array.isArray(value) ? value.filter((item): item is string => typeof item === 'string') : []);

export const load: PageServerLoad = async ({ params }) => {
	if (!DATABASE_URL) {
		error(500, 'DATABASE_URL is not configured.');
	}

	const sql = postgres(DATABASE_URL, { max: 1 });

	try {
		const [record] = await sql<AttackerRecord[]>`
			SELECT
				jsonb_build_object(
					'id', a.id::text,
					'name', a.name,
					'aliases', COALESCE(a.aliases, '[]'::jsonb),
					'actor_type', a.actor_type,
					'summary', a.profile_summary,
					'malware_type', a.known_malware_types->>0,
					'malware_family', a.known_malware_families->>0,
					'variant', a.known_variants->>0,
					'attack_vector', a.known_attack_vectors->>0
				) AS attacker,
				jsonb_build_object(
					'incident_count', count(i.id)::int,
					'first_incident_date', min(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text,
					'last_incident_date', max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text,
					'high_impact_count', count(*) FILTER (WHERE i.impact_level IN ('high', 'critical'))::int
				) AS summary,
				COALESCE(incidents.items, '[]'::jsonb) AS incidents
			FROM attackers a
			LEFT JOIN incident_attackers ia ON ia.attacker_id = a.id
			LEFT JOIN incidents i ON i.id = ia.incident_id
			LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
			LEFT JOIN LATERAL (
				SELECT jsonb_agg(
					jsonb_build_object(
						'id', i_list.id::text,
						'source_key', i_list.id::text,
						'title', i_list.title,
						'slug', i_list.id::text,
						'short_description', i_list.description,
						'incident_type', i_list.incident_type,
						'impact_level', i_list.impact_level,
						'verification_status', i_list.verification_status,
						'incident_date', COALESCE(t_list.primary_timeline_date, t_list.attacker_claimed_at, t_list.publicly_reported_at)::text,
						'victim_name', iv.name,
						'victim_sector', iv.sector,
						'victim_country', NULL::text
					)
					ORDER BY COALESCE(t_list.primary_timeline_date, t_list.attacker_claimed_at, t_list.publicly_reported_at) DESC NULLS LAST, i_list.title ASC
				) AS items
				FROM incident_attackers ia_list
				JOIN incidents i_list ON i_list.id = ia_list.incident_id
				LEFT JOIN incident_date_summaries t_list ON t_list.incident_id = i_list.id
				LEFT JOIN incident_victims iv ON iv.incident_id = i_list.id
				WHERE ia_list.attacker_id = a.id
			) incidents ON true
			WHERE a.id = ${params.id}
			GROUP BY a.id, incidents.items
			LIMIT 1
		`;

		if (!record) {
			error(404, 'Attacker not found.');
		}

		return {
			record: {
				...record,
				attacker: {
					...record.attacker,
					aliases: stringArray(record.attacker.aliases)
				}
			}
		};
	} catch (cause) {
		if (cause && typeof cause === 'object' && 'status' in cause) {
			throw cause;
		}

		console.error(cause);
		error(500, 'Unable to load attacker from the database.');
	} finally {
		await sql.end({ timeout: 1 });
	}
};
