import { error } from '@sveltejs/kit';

import { getAttackerLogoPath } from '$lib/entity-logos.generated';
import { createSql } from '$lib/server/db/runtime';
import { fieldRef, translateRefs } from '$lib/server/translation';

import type { PageServerLoad } from './$types';

type AttackerRow = {
	id: string;
	name: string | null;
	aliases: string[];
	actor_type: string | null;
	summary: string | null;
	malware_type: string | null;
	malware_family: string | null;
	variant: string | null;
	attack_vector: string | null;
	incident_count: number;
	first_incident_date: string | null;
	last_incident_date: string | null;
	latest_incident_slug: string | null;
	latest_incident_source_key: string | null;
	latest_incident_title: string | null;
	logo_path: string | null;
};

export const load: PageServerLoad = async ({ locals, platform }) => {
	const sql = createSql(platform);

	try {
		const attackers = await sql<AttackerRow[]>`
			SELECT
				a.id::text,
				a.name,
				CASE
					WHEN jsonb_typeof(a.aliases) = 'array' THEN a.aliases
					WHEN jsonb_typeof(a.aliases) = 'string' THEN (a.aliases #>> '{}')::jsonb
					ELSE '[]'::jsonb
				END AS aliases,
				a.actor_type,
				a.profile_summary AS summary,
				CASE
					WHEN jsonb_typeof(a.known_malware_types) = 'array' THEN a.known_malware_types->>0
					WHEN jsonb_typeof(a.known_malware_types) = 'string' THEN ((a.known_malware_types #>> '{}')::jsonb)->>0
				END AS malware_type,
				CASE
					WHEN jsonb_typeof(a.known_malware_families) = 'array' THEN a.known_malware_families->>0
					WHEN jsonb_typeof(a.known_malware_families) = 'string' THEN ((a.known_malware_families #>> '{}')::jsonb)->>0
				END AS malware_family,
				CASE
					WHEN jsonb_typeof(a.known_variants) = 'array' THEN a.known_variants->>0
					WHEN jsonb_typeof(a.known_variants) = 'string' THEN ((a.known_variants #>> '{}')::jsonb)->>0
				END AS variant,
				CASE
					WHEN jsonb_typeof(a.known_attack_vectors) = 'array' THEN a.known_attack_vectors->>0
					WHEN jsonb_typeof(a.known_attack_vectors) = 'string' THEN ((a.known_attack_vectors #>> '{}')::jsonb)->>0
				END AS attack_vector,
				count(ia.incident_id)::int AS incident_count,
				min(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS first_incident_date,
				max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS last_incident_date,
				latest.source_key AS latest_incident_slug,
				latest.source_key AS latest_incident_source_key,
				latest.title AS latest_incident_title
			FROM attackers a
			LEFT JOIN incident_attackers ia ON ia.attacker_id = a.id
			LEFT JOIN incident_date_summaries t ON t.incident_id = ia.incident_id
			LEFT JOIN LATERAL (
				SELECT i.id::text AS id, i.id::text AS source_key, i.title
				FROM incident_attackers ia_latest
				JOIN incidents i ON i.id = ia_latest.incident_id
				LEFT JOIN incident_date_summaries t_latest ON t_latest.incident_id = i.id
				WHERE ia_latest.attacker_id = a.id
				ORDER BY COALESCE(t_latest.primary_timeline_date, t_latest.attacker_claimed_at, t_latest.publicly_reported_at) DESC NULLS LAST, i.title ASC
				LIMIT 1
			) latest ON true
			GROUP BY a.id, latest.source_key, latest.title
			ORDER BY count(ia.incident_id) DESC, a.name ASC
		`;

		const [summary] = await sql<{
			total: number;
			actor_types: number;
			linked_incidents: number;
			with_aliases: number;
		}[]>`
			SELECT
				count(*)::int AS total,
				count(DISTINCT actor_type)::int AS actor_types,
				(SELECT count(*)::int FROM incident_attackers WHERE attacker_id IS NOT NULL) AS linked_incidents,
				count(*) FILTER (
					WHERE jsonb_array_length(
						CASE
							WHEN jsonb_typeof(aliases) = 'array' THEN aliases
							WHEN jsonb_typeof(aliases) = 'string' THEN (aliases #>> '{}')::jsonb
							ELSE '[]'::jsonb
						END
					) > 0
				)::int AS with_aliases
			FROM attackers
		`;

		const attackersWithLogos = attackers.map((attacker) => ({
			...attacker,
			logo_path: getAttackerLogoPath(attacker.id)
		}));

		await translateRefs(
			locals.lang,
			attackersWithLogos.flatMap((attacker) => [
				fieldRef(attacker, 'summary', {
					context: 'Threat actor profile summary',
					recordType: 'attacker',
					recordId: attacker.id,
					fieldName: 'profile_summary'
				}),
				fieldRef(attacker, 'latest_incident_title', {
					context: 'Latest incident title',
					recordType: 'incident',
					recordId: attacker.latest_incident_source_key,
					fieldName: 'title'
				})
			]),
			platform
		);

		return { attackers: attackersWithLogos, summary };
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load attackers from the database.');
	} finally {
		await sql.end({ timeout: 1 });
	}
};
