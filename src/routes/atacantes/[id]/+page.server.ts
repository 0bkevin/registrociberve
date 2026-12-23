import { error } from '@sveltejs/kit';

import { createDb, dbSql as sql } from '$lib/server/db';
import { loadEntityLinks } from '$lib/server/entity-links';
import { fieldRef, translateRefs } from '$lib/server/translation';

import type { PageServerLoad } from './$types';

type AttackerRecord = {
	attacker: {
		id: string;
		name: string | null;
		aliases: string[];
		actor_type: string | null;
		actor_form: string | null;
		motivation: string | null;
		summary: string | null;
		malware_type: string | null;
		malware_family: string | null;
		variant: string | null;
		attack_vector: string | null;
		malware_types: string[];
		malware_families: string[];
		variants: string[];
		attack_vectors: string[];
		logo_path: string | null;
	};
	summary: {
		incident_count: number;
		first_incident_date: string | null;
		last_incident_date: string | null;
		confirmed_count: number;
	};
	share_stats: {
		registry_total: number;
		actor_total: number;
		rank: number | null;
	};
	incidents: {
		id: string;
		title: string | null;
		short_description: string | null;
		incident_type: string | null;
		incident_date: string | null;
		victim_name: string | null;
		victim_sector: string | null;
		victim_country: string | null;
		evidence_level: string | null;
		victim_logo_path: string | null;
		victim_count: number;
		source_count: number;
	}[];
};

const stringArray = (value: unknown) => (Array.isArray(value) ? value.filter((item): item is string => typeof item === 'string') : []);

export const load: PageServerLoad = async ({ locals, params, platform }) => {
	const connection = createDb(platform);

	try {
		const [record] = await connection.db.execute<AttackerRecord>(sql`
			SELECT
				jsonb_build_object(
					'id', a.id::text,
					'name', a.name,
					'logo_path', a.logo_path,
					'aliases', COALESCE(a.aliases, '[]'::jsonb),
					'actor_type', a.actor_type,
					'actor_form', a.actor_form,
					'motivation', a.motivation,
					'summary', a.profile_summary,
					'malware_type', a.known_malware_types->>0,
					'malware_family', a.known_malware_families->>0,
					'variant', a.known_variants->>0,
					'attack_vector', a.known_attack_vectors->>0,
					'malware_types', COALESCE(a.known_malware_types, '[]'::jsonb),
					'malware_families', COALESCE(a.known_malware_families, '[]'::jsonb),
					'variants', COALESCE(a.known_variants, '[]'::jsonb),
					'attack_vectors', COALESCE(a.known_attack_vectors, '[]'::jsonb)
				) AS attacker,
				jsonb_build_object(
					'incident_count', count(i.id)::int,
					'first_incident_date', min(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text,
					'last_incident_date', max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text,
					'confirmed_count', count(*) FILTER (WHERE i.evidence_level = 'confirmed')::int
				) AS summary,
				share.stats AS share_stats,
				COALESCE(incidents.items, '[]'::jsonb) AS incidents
			FROM attackers a
			LEFT JOIN registry_incident_attackers ia ON ia.attacker_id = a.id
			LEFT JOIN main_registry_incidents i ON i.id = ia.incident_id
			LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
			LEFT JOIN LATERAL (
				SELECT jsonb_agg(
					jsonb_build_object(
						'id', i_list.id::text,
						'title', i_list.title,
						'short_description', i_list.description,
						'incident_type', i_list.incident_type,
						'evidence_level', i_list.evidence_level,
						'incident_date', COALESCE(t_list.primary_timeline_date, t_list.attacker_claimed_at, t_list.publicly_reported_at)::text,
						'victim_name', iv.name,
						'victim_sector', iv.sector,
						'victim_country', NULL::text,
						'victim_logo_path', iv.logo_path,
						'victim_count', (SELECT count(DISTINCT n.victim_id)::int FROM registry_incident_victims n WHERE n.incident_id = i_list.id),
						'source_count', (SELECT count(*)::int FROM registry_incident_evidence_sources e WHERE e.incident_id = i_list.id)
					)
					ORDER BY COALESCE(t_list.primary_timeline_date, t_list.attacker_claimed_at, t_list.publicly_reported_at) DESC NULLS LAST, i_list.title ASC
				) AS items
				FROM registry_incident_attackers ia_list
				JOIN main_registry_incidents i_list ON i_list.id = ia_list.incident_id
				LEFT JOIN registry_incident_date_summaries t_list ON t_list.incident_id = i_list.id
				LEFT JOIN LATERAL (
					SELECT iv_item.name, iv_item.sector, v_item.logo_path
					FROM registry_incident_victims iv_item
					LEFT JOIN victims v_item ON v_item.id = iv_item.victim_id
					WHERE iv_item.incident_id = i_list.id
					ORDER BY
						CASE iv_item.incident_victim_role WHEN 'direct_victim' THEN 0 ELSE 1 END,
						iv_item.name ASC NULLS LAST,
						iv_item.victim_id ASC
					LIMIT 1
				) iv ON true
				WHERE ia_list.attacker_id = a.id
			) incidents ON true
			LEFT JOIN LATERAL (
				WITH actor_counts AS (
					SELECT
						rank_actor.id,
						count(DISTINCT rank_link.incident_id)::int AS incident_count
					FROM attackers rank_actor
					JOIN registry_incident_attackers rank_link ON rank_link.attacker_id = rank_actor.id
					GROUP BY rank_actor.id
				),
				ranked AS (
					SELECT
						id,
						dense_rank() OVER (ORDER BY incident_count DESC) AS rank
					FROM actor_counts
				)
				SELECT jsonb_build_object(
					'registry_total', (SELECT count(*)::int FROM main_registry_incidents),
					'actor_total', (SELECT count(DISTINCT attacker_id)::int FROM registry_incident_attackers),
					'rank', (SELECT rank::int FROM ranked WHERE ranked.id = a.id)
				) AS stats
			) share ON true
			WHERE a.id = ${params.id}
			GROUP BY a.id, incidents.items, share.stats
			LIMIT 1
		`);

		if (!record) {
			error(404, 'Attacker not found.');
		}

		const translatedRecord = {
			...record,
			attacker: {
				...record.attacker,
				aliases: stringArray(record.attacker.aliases),
				malware_types: stringArray(record.attacker.malware_types),
				malware_families: stringArray(record.attacker.malware_families),
				variants: stringArray(record.attacker.variants),
				attack_vectors: stringArray(record.attacker.attack_vectors)
			}
		};

		await translateRefs(
			locals.lang,
			[
				fieldRef(translatedRecord.attacker, 'summary', {
					context: 'Threat actor profile summary',
					recordType: 'attacker',
					recordId: translatedRecord.attacker.id,
					fieldName: 'profile_summary'
				}),
				...translatedRecord.incidents.flatMap((incident) => [
					fieldRef(incident, 'title', {
						context: 'Linked incident title',
						recordType: 'incident',
						recordId: incident.id,
						fieldName: 'title'
					}),
					fieldRef(incident, 'short_description', {
						context: 'Linked incident short description',
						recordType: 'incident',
						recordId: incident.id,
						fieldName: 'description'
					})
				])
			],
			platform
		);

		const linksOf = await loadEntityLinks(connection.db, 'attacker', 'victim', params.id);

		return { record: translatedRecord, targets: linksOf(params.id).counterparts };
	} catch (cause) {
		if (cause && typeof cause === 'object' && 'status' in cause) {
			throw cause;
		}

		console.error(cause);
		error(500, 'Unable to load attacker from the database.');
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
};
