import { dbSql as sql, type createDb } from '$lib/server/db';

/** One linked incident, reduced to what a directory card draws and filters by. */
export type EntityMark = { type: string; evidence: string; date: string | null };
export type Counterpart = { id: string; name: string; logo: string | null; count: number };
export type EntityLinks = { marks: EntityMark[]; counterparts: Counterpart[]; counterpartTotal: number };

type LinkRow = {
	owner: string;
	incident: string;
	type: string;
	evidence: string;
	date: string | null;
	other: string | null;
	other_name: string | null;
	other_logo: string | null;
};

const TOP = 5;

const PARTIES = {
	attacker: { links: sql.raw('registry_incident_attackers'), id: sql.raw('attacker_id'), entities: sql.raw('attackers') },
	victim: { links: sql.raw('registry_incident_victims'), id: sql.raw('victim_id'), entities: sql.raw('victims') },
	campaign: { links: sql.raw('registry_incident_campaigns'), id: sql.raw('campaign_id'), entities: sql.raw('campaigns') }
};

/**
 * Every incident linked to each entity of one kind, oldest first, and the
 * parties of the other kind in those incidents, most frequent first. With
 * `only`, a single entity and all of its counterparts.
 */
export async function loadEntityLinks(
	db: ReturnType<typeof createDb>['db'],
	owner: keyof typeof PARTIES,
	other: 'attacker' | 'victim',
	only?: string
) {
	const from = PARTIES[owner];
	const to = PARTIES[other];
	const rows = await db.execute<LinkRow>(sql`
		SELECT
			link.${from.id}::text AS owner, i.id::text AS incident, i.incident_type::text AS type, i.evidence_level::text AS evidence,
			COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)::text AS date,
			party.${to.id}::text AS other, COALESCE(entity.name, party.name) AS other_name, entity.logo_path AS other_logo
		FROM ${from.links} link
		JOIN main_registry_incidents i ON i.id = link.incident_id
		LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
		LEFT JOIN ${to.links} party ON party.incident_id = i.id
		LEFT JOIN ${to.entities} entity ON entity.id = party.${to.id}
		${only ? sql`WHERE link.${from.id} = ${only}` : sql``}
		ORDER BY date ASC NULLS LAST, i.id ASC
	`);

	const owners = new Map<string, { marks: Map<string, EntityMark>; others: Map<string, { row: LinkRow; incidents: Set<string> }> }>();
	for (const row of rows) {
		let entry = owners.get(row.owner);
		if (!entry) owners.set(row.owner, (entry = { marks: new Map(), others: new Map() }));
		entry.marks.set(row.incident, { type: row.type, evidence: row.evidence, date: row.date?.slice(0, 10) ?? null });
		if (row.other && row.other_name) {
			const party = entry.others.get(row.other) ?? { row, incidents: new Set<string>() };
			party.incidents.add(row.incident);
			entry.others.set(row.other, party);
		}
	}

	return (id: string): EntityLinks => {
		const entry = owners.get(id);
		if (!entry) return { marks: [], counterparts: [], counterpartTotal: 0 };
		return {
			marks: [...entry.marks.values()],
			counterpartTotal: entry.others.size,
			counterparts: [...entry.others]
				.map(([party, { row, incidents }]) => ({ id: party, name: row.other_name ?? '', logo: row.other_logo, count: incidents.size }))
				.sort((a, b) => b.count - a.count || Number(!!b.logo) - Number(!!a.logo) || a.name.localeCompare(b.name))
				.slice(0, only ? undefined : TOP)
		};
	};
}
