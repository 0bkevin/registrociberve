import { DATABASE_URL } from '$env/static/private';
import { error } from '@sveltejs/kit';
import postgres from 'postgres';

import { fieldRef, translateRefs } from '$lib/server/translation';

import type { PageServerLoad } from './$types';

type VictimRow = {
	id: string;
	name: string | null;
	website_url: string | null;
	domain: string | null;
	sector: string | null;
	industry: string | null;
	organization_type: string | null;
	country: string | null;
	country_code: string | null;
	state: string | null;
	city: string | null;
	employee_count_min: number | null;
	employee_count_max: number | null;
	incident_count: number;
	first_incident_date: string | null;
	last_incident_date: string | null;
	latest_incident_slug: string | null;
	latest_incident_source_key: string | null;
	latest_incident_title: string | null;
};

export const load: PageServerLoad = async ({ locals }) => {
	if (!DATABASE_URL) {
		error(500, 'DATABASE_URL is not configured.');
	}

	const sql = postgres(DATABASE_URL, { max: 1 });

	try {
		const victims = await sql<VictimRow[]>`
			SELECT
				v.id::text AS id,
				v.name,
				v.website_url,
				v.domain,
				v.entity_sector AS sector,
				v.industry,
				v.organization_type,
				NULL::text AS country,
				NULL::text AS country_code,
				NULL::text AS state,
				NULL::text AS city,
				NULL::int AS employee_count_min,
				NULL::int AS employee_count_max,
				count(iv.incident_id)::int AS incident_count,
				min(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS first_incident_date,
				max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS last_incident_date,
				latest.source_key AS latest_incident_slug,
				latest.source_key AS latest_incident_source_key,
				latest.title AS latest_incident_title
			FROM victims v
			LEFT JOIN incident_victims iv ON iv.victim_id = v.id
			LEFT JOIN incident_date_summaries t ON t.incident_id = iv.incident_id
			LEFT JOIN LATERAL (
				SELECT i.id::text AS id, i.id::text AS source_key, i.title
				FROM incident_victims iv_latest
				JOIN incidents i ON i.id = iv_latest.incident_id
				LEFT JOIN incident_date_summaries t_latest ON t_latest.incident_id = i.id
				WHERE iv_latest.victim_id = v.id
				ORDER BY COALESCE(t_latest.primary_timeline_date, t_latest.attacker_claimed_at, t_latest.publicly_reported_at) DESC NULLS LAST, i.title ASC
				LIMIT 1
			) latest ON true
			GROUP BY v.id, latest.source_key, latest.title
			ORDER BY count(iv.incident_id) DESC, v.name ASC
		`;

		const [summary] = await sql<{
			total: number;
			sectors: number;
			countries: number;
			linked_incidents: number;
		}[]>`
			SELECT
				count(*)::int AS total,
				count(DISTINCT entity_sector)::int AS sectors,
				0::int AS countries,
				(SELECT count(*)::int FROM incident_victims WHERE victim_id IS NOT NULL) AS linked_incidents
			FROM victims
		`;

		await translateRefs(
			locals.lang,
			victims.flatMap((victim) => [
				fieldRef(victim, 'industry', {
					context: 'Affected organization industry',
					recordType: 'victim',
					recordId: victim.id,
					fieldName: 'industry'
				}),
				fieldRef(victim, 'latest_incident_title', {
					context: 'Latest incident title',
					recordType: 'incident',
					recordId: victim.latest_incident_source_key,
					fieldName: 'title'
				})
			])
		);

		return { victims, summary };
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load victims from the database.');
	} finally {
		await sql.end({ timeout: 1 });
	}
};
