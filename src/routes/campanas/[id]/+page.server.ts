import { error } from '@sveltejs/kit';

import { createDb, dbSql as sql } from '$lib/server/db';
import { loadEntityLinks } from '$lib/server/entity-links';
import { fieldRef, translateRefs } from '$lib/server/translation';

import type { PageServerLoad } from './$types';

type CampaignRecord = {
	campaign: {
		id: string;
		name: string;
		aliases: unknown;
		description: string;
	};
	summary: {
		incident_count: number;
		first_incident_date: string | null;
		last_incident_date: string | null;
		confirmed_count: number;
	};
	incidents: {
		id: string;
		title: string | null;
		short_description: string | null;
		incident_type: string | null;
		evidence_level: string | null;
		incident_date: string | null;
		victim_name: string | null;
		victim_sector: string | null;
		victim_logo_path: string | null;
		victim_count: number;
		attacker_name: string | null;
		attacker_logo_path: string | null;
		attacker_count: number;
		source_count: number;
	}[];
};

export const load: PageServerLoad = async ({ locals, params, platform }) => {
	const connection = createDb(platform);

	try {
		const [record] = await connection.db.execute<CampaignRecord>(sql`
			SELECT
				jsonb_build_object(
					'id', c.id,
					'name', c.name,
					'aliases', c.aliases,
					'description', c.description
				) AS campaign,
				jsonb_build_object(
					'incident_count', count(i.id)::int,
					'first_incident_date', min(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text,
					'last_incident_date', max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text,
					'confirmed_count', count(*) FILTER (WHERE i.evidence_level = 'confirmed')::int
				) AS summary,
				COALESCE(
					jsonb_agg(
						jsonb_build_object(
							'id', i.id::text,
							'title', i.title,
							'short_description', i.description,
							'incident_type', i.incident_type,
							'evidence_level', i.evidence_level,
							'incident_date', COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)::text,
							'victim_name', iv.name,
							'victim_sector', iv.sector,
							'victim_logo_path', iv.logo_path,
							'victim_count', (SELECT count(DISTINCT n.victim_id)::int FROM registry_incident_victims n WHERE n.incident_id = i.id),
							'attacker_name', ia.name,
							'attacker_logo_path', ia.logo_path,
							'attacker_count', (SELECT count(DISTINCT n.attacker_id)::int FROM registry_incident_attackers n WHERE n.incident_id = i.id),
							'source_count', (SELECT count(*)::int FROM registry_incident_evidence_sources e WHERE e.incident_id = i.id)
						)
						ORDER BY COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) DESC NULLS LAST, i.title ASC
					),
					'[]'::jsonb
				) AS incidents
			FROM campaigns c
			JOIN registry_incident_campaigns ic ON ic.campaign_id = c.id
			JOIN main_registry_incidents i ON i.id = ic.incident_id
			LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
			LEFT JOIN LATERAL (
				SELECT iv_item.name, iv_item.sector, v_item.logo_path
				FROM registry_incident_victims iv_item
				LEFT JOIN victims v_item ON v_item.id = iv_item.victim_id
				WHERE iv_item.incident_id = i.id
				ORDER BY
					CASE iv_item.incident_victim_role WHEN 'direct_victim' THEN 0 ELSE 1 END,
					iv_item.name ASC NULLS LAST,
					iv_item.victim_id ASC
				LIMIT 1
			) iv ON true
			LEFT JOIN LATERAL (
				SELECT ia_item.name, a_item.logo_path
				FROM registry_incident_attackers ia_item
				LEFT JOIN attackers a_item ON a_item.id = ia_item.attacker_id
				WHERE ia_item.incident_id = i.id
				ORDER BY
					CASE ia_item.incident_role WHEN 'perpetrator' THEN 0 ELSE 1 END,
					ia_item.name ASC NULLS LAST,
					ia_item.attacker_id ASC
				LIMIT 1
			) ia ON true
			WHERE c.id = ${params.id}
			GROUP BY c.id
		`);

		// A campaign without public incidents is outside the registry's scope.
		if (!record) {
			error(404, 'Campaign not found.');
		}

		const translatedRecord = {
			...record,
			campaign: {
				...record.campaign,
				aliases: Array.isArray(record.campaign.aliases)
					? record.campaign.aliases.filter((alias): alias is string => typeof alias === 'string')
					: []
			}
		};

		const originalIncidentText = new Map(
			translatedRecord.incidents.map((incident) => [
				incident.id,
				{ title: incident.title, short_description: incident.short_description }
			])
		);

		await translateRefs(
			locals.lang,
			[
				fieldRef(translatedRecord.campaign, 'description', {
					context: 'Campaign description',
					recordType: 'campaign',
					recordId: translatedRecord.campaign.id,
					fieldName: 'description'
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

		const incidents = translatedRecord.incidents.map((incident) => {
			const original = originalIncidentText.get(incident.id);
			const title_untranslated =
				locals.lang === 'en' && !!incident.title && incident.title === original?.title;
			const description_untranslated =
				locals.lang === 'en' &&
				!!incident.short_description &&
				incident.short_description === original?.short_description;
			return { ...incident, title_untranslated, description_untranslated };
		});

		const actorsOf = await loadEntityLinks(connection.db, 'campaign', 'attacker', params.id);
		const targetsOf = await loadEntityLinks(connection.db, 'campaign', 'victim', params.id);

		return {
			record: { ...translatedRecord, incidents },
			actors: actorsOf(params.id).counterparts,
			targets: targetsOf(params.id).counterparts
		};
	} catch (cause) {
		if (cause && typeof cause === 'object' && 'status' in cause) {
			throw cause;
		}

		console.error(cause);
		error(500, 'Unable to load campaign from the database.');
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
};
