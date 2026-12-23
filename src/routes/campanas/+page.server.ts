import { error } from '@sveltejs/kit';

import { createDb, dbSql as sql } from '$lib/server/db';
import { loadEntityLinks } from '$lib/server/entity-links';
import { fieldRef, translateRefs } from '$lib/server/translation';

import type { PageServerLoad } from './$types';

type CampaignRow = {
	id: string;
	name: string;
	aliases: unknown;
	description: string;
	incident_count: number;
	first_incident_date: string | null;
	last_incident_date: string | null;
};

export const load: PageServerLoad = async ({ locals, platform }) => {
	const connection = createDb(platform);

	try {
		// Only campaigns with at least one public incident; counts and dates come
		// from the public registry scope.
		const rows = await connection.db.execute<CampaignRow>(sql`
			SELECT
				c.id,
				c.name,
				c.aliases,
				c.description,
				count(DISTINCT ic.incident_id)::int AS incident_count,
				min(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS first_incident_date,
				max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS last_incident_date
			FROM campaigns c
			JOIN registry_incident_campaigns ic ON ic.campaign_id = c.id
			LEFT JOIN registry_incident_date_summaries t ON t.incident_id = ic.incident_id
			GROUP BY c.id
			ORDER BY max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)) DESC NULLS LAST, c.name ASC
		`);

		// Distinct, since one incident can belong to two campaigns.
		const [summary] = await connection.db.execute<{ linked_incidents: number }>(sql`
			SELECT count(DISTINCT incident_id)::int AS linked_incidents FROM registry_incident_campaigns
		`);

		const campaigns = rows.map((row) => ({
			...row,
			aliases: Array.isArray(row.aliases)
				? row.aliases.filter((alias): alias is string => typeof alias === 'string')
				: []
		}));

		await translateRefs(
			locals.lang,
			campaigns.map((campaign) =>
				fieldRef(campaign, 'description', {
					context: 'Campaign description',
					recordType: 'campaign',
					recordId: campaign.id,
					fieldName: 'description'
				})
			),
			platform
		);

		const linksOf = await loadEntityLinks(connection.db, 'campaign', 'attacker');

		return { campaigns: campaigns.map((campaign) => ({ ...campaign, ...linksOf(campaign.id) })), linkedIncidents: summary?.linked_incidents ?? 0 };
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load campaigns from the database.');
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
};
