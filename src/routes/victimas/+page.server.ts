import { error } from '@sveltejs/kit';

import { createDb, dbSql as sql } from '$lib/server/db';
import { oncePerSnapshot } from '$lib/server/db/once';
import { loadEntityLinks } from '$lib/server/entity-links';
import { fieldRef, translateRefs } from '$lib/server/translation';
import type { Lang } from '$lib/ui';

import type { PageServerLoad } from './$types';

type VictimRow = {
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
	incident_count: number;
	first_incident_date: string | null;
	last_incident_date: string | null;
	latest_incident_id: string | null;
	latest_incident_title: string | null;
	logo_path: string | null;
};

async function loadVictims(lang: Lang, platform?: App.Platform | null) {
	const connection = createDb(platform);

	try {
		const victims = await connection.db.execute<VictimRow>(sql`
			SELECT
				v.id::text AS id,
				v.name,
				v.website_url,
				v.domain,
				v.logo_path,
				v.entity_sector AS sector,
				v.industry,
				v.organization_type,
				v.victim_kind,
				v.criticality,
				v.public_service,
				NULL::text AS country,
				NULL::text AS country_code,
				NULL::text AS state,
				NULL::text AS city,
				NULL::int AS employee_count_min,
				NULL::int AS employee_count_max,
				count(iv.incident_id)::int AS incident_count,
				min(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS first_incident_date,
				max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS last_incident_date,
				latest.id AS latest_incident_id,
				latest.title AS latest_incident_title
			FROM victims v
			JOIN registry_incident_victims iv ON iv.victim_id = v.id
			LEFT JOIN registry_incident_date_summaries t ON t.incident_id = iv.incident_id
			LEFT JOIN LATERAL (
				SELECT i.id::text AS id, i.title
				FROM registry_incident_victims iv_latest
				JOIN main_registry_incidents i ON i.id = iv_latest.incident_id
				LEFT JOIN registry_incident_date_summaries t_latest ON t_latest.incident_id = i.id
				WHERE iv_latest.victim_id = v.id
				ORDER BY COALESCE(t_latest.primary_timeline_date, t_latest.attacker_claimed_at, t_latest.publicly_reported_at) DESC NULLS LAST, i.title ASC
				LIMIT 1
			) latest ON true
			GROUP BY v.id, latest.id, latest.title
			ORDER BY count(iv.incident_id) DESC, v.name ASC
		`);

		const [summary] = await connection.db.execute<{
			total: number;
			sectors: number;
			countries: number;
			linked_incidents: number;
		}>(sql`
			SELECT
				count(*)::int AS total,
				count(DISTINCT entity_sector)::int AS sectors,
				0::int AS countries,
				(SELECT count(DISTINCT incident_id)::int FROM registry_incident_victims WHERE victim_id IS NOT NULL) AS linked_incidents
			FROM victims v
			WHERE EXISTS (SELECT 1 FROM registry_incident_victims iv WHERE iv.victim_id = v.id)
		`);

		await translateRefs(
			lang,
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
					recordId: victim.latest_incident_id,
					fieldName: 'title'
				})
			]),
			platform
		);

		const linksOf = await loadEntityLinks(connection.db, 'victim', 'attacker');

		return { victims: victims.map((row) => ({ ...row, ...linksOf(row.id) })), summary };
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load victims from the database.');
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}

const victims = oncePerSnapshot(loadVictims);

export const load: PageServerLoad = async ({ locals, platform }) => victims(locals.lang, platform);
