import { error } from '@sveltejs/kit';

import { createDb, dbSql as sql } from '$lib/server/db';
import { loadEntityLinks } from '$lib/server/entity-links';
import { fieldRef, translateRefs } from '$lib/server/translation';

import type { PageServerLoad } from './$types';

type VictimRecord = {
	victim: {
		id: string;
		name: string | null;
		website_url: string | null;
		domain: string | null;
		sector: string | null;
		industry: string | null;
		organization_type: string | null;
		victim_kind: string | null;
		criticality: string | null;
		public_service: boolean | null;
		country: string | null;
		country_code: string | null;
		state: string | null;
		city: string | null;
		employee_count_min: number | null;
		employee_count_max: number | null;
		social_links: { platform: string; url: string; handle?: string }[];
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
		victim_total: number;
		rank: number | null;
	};
	incidents: {
		id: string;
		title: string | null;
		short_description: string | null;
		incident_type: string | null;
		incident_date: string | null;
		attacker_name: string | null;
		attacker_type: string | null;
		evidence_level: string | null;
		attacker_logo_path: string | null;
		attacker_count: number;
		source_count: number;
	}[];
};

export const load: PageServerLoad = async ({ locals, params, platform }) => {
	const connection = createDb(platform);

	try {
		const [record] = await connection.db.execute<VictimRecord>(sql`
			SELECT
				jsonb_build_object(
					'id', v.id::text,
					'name', v.name,
					'website_url', v.website_url,
					'domain', v.domain,
					'sector', v.entity_sector,
					'industry', v.industry,
					'organization_type', v.organization_type,
					'victim_kind', v.victim_kind,
					'criticality', v.criticality,
					'public_service', v.public_service,
					'country', NULL::text,
					'country_code', NULL::text,
					'state', NULL::text,
					'city', NULL::text,
					'employee_count_min', NULL::int,
					'employee_count_max', NULL::int,
					'social_links', COALESCE(v.social_links, '[]'::jsonb),
					'logo_path', v.logo_path
				) AS victim,
				jsonb_build_object(
					'incident_count', count(i.id)::int,
					'first_incident_date', min(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text,
					'last_incident_date', max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text,
					'confirmed_count', count(*) FILTER (WHERE i.evidence_level = 'confirmed')::int
				) AS summary,
				share.stats AS share_stats,
				COALESCE(incidents.items, '[]'::jsonb) AS incidents
			FROM victims v
			LEFT JOIN registry_incident_victims iv ON iv.victim_id = v.id
			LEFT JOIN main_registry_incidents i ON i.id = iv.incident_id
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
						'attacker_name', ia.name,
						'attacker_type', ia.incident_role,
						'attacker_logo_path', ia.logo_path,
						'attacker_count', (SELECT count(DISTINCT n.attacker_id)::int FROM registry_incident_attackers n WHERE n.incident_id = i_list.id),
						'source_count', (SELECT count(*)::int FROM registry_incident_evidence_sources e WHERE e.incident_id = i_list.id)
					)
					ORDER BY COALESCE(t_list.primary_timeline_date, t_list.attacker_claimed_at, t_list.publicly_reported_at) DESC NULLS LAST, i_list.title ASC
				) AS items
				FROM registry_incident_victims iv_list
				JOIN main_registry_incidents i_list ON i_list.id = iv_list.incident_id
				LEFT JOIN registry_incident_date_summaries t_list ON t_list.incident_id = i_list.id
				LEFT JOIN LATERAL (
					SELECT ia_item.name, ia_item.incident_role, a_item.logo_path
					FROM registry_incident_attackers ia_item
					LEFT JOIN attackers a_item ON a_item.id = ia_item.attacker_id
					WHERE ia_item.incident_id = i_list.id
					ORDER BY
						CASE ia_item.incident_role WHEN 'perpetrator' THEN 0 ELSE 1 END,
						ia_item.name ASC NULLS LAST,
						ia_item.attacker_id ASC
					LIMIT 1
				) ia ON true
				WHERE iv_list.victim_id = v.id
			) incidents ON true
			LEFT JOIN LATERAL (
				WITH victim_counts AS (
					SELECT
						rank_victim.id,
						count(DISTINCT rank_link.incident_id)::int AS incident_count
					FROM victims rank_victim
					JOIN registry_incident_victims rank_link ON rank_link.victim_id = rank_victim.id
					GROUP BY rank_victim.id
				),
				ranked AS (
					SELECT
						id,
						dense_rank() OVER (ORDER BY incident_count DESC) AS rank
					FROM victim_counts
				)
				SELECT jsonb_build_object(
					'registry_total', (SELECT count(*)::int FROM main_registry_incidents),
					'victim_total', (SELECT count(DISTINCT victim_id)::int FROM registry_incident_victims),
					'rank', (SELECT rank::int FROM ranked WHERE ranked.id = v.id)
				) AS stats
			) share ON true
			WHERE v.id = ${params.id}
			GROUP BY v.id, incidents.items, share.stats
			LIMIT 1
		`);

		if (!record) {
			error(404, 'Victim not found.');
		}

		const socialLinks = Array.isArray(record.victim.social_links)
			? record.victim.social_links.filter(
					(link): link is { platform: string; url: string; handle?: string } =>
						!!link && typeof link.platform === 'string' && typeof link.url === 'string'
				)
			: [];

		const translatedRecord = {
			...record,
			victim: {
				...record.victim,
				social_links: socialLinks
			}
		};

		await translateRefs(
			locals.lang,
			[
				fieldRef(translatedRecord.victim, 'industry', {
					context: 'Affected organization industry',
					recordType: 'victim',
					recordId: translatedRecord.victim.id,
					fieldName: 'industry'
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

		const linksOf = await loadEntityLinks(connection.db, 'victim', 'attacker', params.id);

		return { record: translatedRecord, actors: linksOf(params.id).counterparts };
	} catch (cause) {
		if (cause && typeof cause === 'object' && 'status' in cause) {
			throw cause;
		}

		console.error(cause);
		error(500, 'Unable to load victim from the database.');
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
};
