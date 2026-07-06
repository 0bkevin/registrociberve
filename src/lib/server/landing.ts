import { error } from '@sveltejs/kit';

import { getAttackerLogoPath, getVictimLogoPath } from '$lib/entity-logos.generated';
import { createSql } from '$lib/server/db/runtime';
import type {
	CountRow,
	LandingData,
	MonthPoint,
	RecentIncident,
	SummaryRow
} from '$lib/landing/types';
import { fieldRef, translateRefs } from '$lib/server/translation';
import type { Lang } from '$lib/ui';

type MonthRow = { year: number | null; month: number | null; count: number };

/**
 * The landing payload for the home page (`/`). Leads with the
 * record's scale (summary) and its growth over time (monthly series), then
 * breaks the record down across the dimensions that matter — incident type,
 * affected sector, threat actor, organization type — and closes on what was
 * last added (recent). The breakdowns mirror the dedicated /estadisticas queries.
 */
export async function loadLandingData(lang: Lang = 'es', platform?: App.Platform | null): Promise<LandingData> {
	const sql = createSql(platform);

	try {
		const [[summary], monthlyRows, byType, bySector, byActor, byOrgType, recent] =
			await Promise.all([
				sql<SummaryRow[]>`
					SELECT
						count(*)::int AS incidents,
						count(*) FILTER (WHERE verification_status = 'verified')::int AS verified,
						count(*) FILTER (WHERE verification_status = 'partially_verified')::int AS partial,
						count(*) FILTER (WHERE verification_status = 'unverified')::int AS unverified,
						(SELECT count(*)::int FROM victims) AS organizations,
						(SELECT count(*)::int FROM attackers) AS actors,
						(SELECT count(*)::int FROM incident_evidence_sources) AS sources
					FROM incidents
				`,
				sql<MonthRow[]>`
					SELECT
						EXTRACT(YEAR FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int AS year,
						EXTRACT(MONTH FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int AS month,
						count(DISTINCT i.id)::int AS count
					FROM incidents i
					LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
					WHERE COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) IS NOT NULL
					GROUP BY year, month
					ORDER BY year ASC, month ASC
				`,
				sql<CountRow[]>`
					SELECT COALESCE(i.incident_type::text, 'unknown') AS label, count(*)::int AS count
					FROM incidents i
					GROUP BY label
					ORDER BY count DESC, label ASC
				`,
				sql<CountRow[]>`
					SELECT COALESCE(v.sector::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
					FROM incidents i
					LEFT JOIN incident_victims v ON v.incident_id = i.id
					GROUP BY label
					ORDER BY count DESC, label ASC
				`,
				sql<CountRow[]>`
					SELECT a.name AS label, count(DISTINCT i.id)::int AS count
					FROM incidents i
					JOIN incident_attackers a ON a.incident_id = i.id
					WHERE a.name IS NOT NULL AND a.name <> '' AND a.name <> 'unknown'
					GROUP BY a.name
					ORDER BY count DESC, a.name ASC
					LIMIT 8
				`,
				sql<CountRow[]>`
					SELECT COALESCE(v.organization_type::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
					FROM incidents i
					LEFT JOIN incident_victims v ON v.incident_id = i.id
					GROUP BY label
					ORDER BY count DESC, label ASC
				`,
				sql<RecentIncident[]>`
					SELECT
						i.id::text AS id,
						i.id::text AS slug,
						i.title,
						i.incident_type,
						i.verification_status,
						v.victim_id,
						v.name AS victim_name,
						a.attacker_id,
						a.name AS attacker_name,
						COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)::text AS incident_date,
						COALESCE(evidence.evidence_count, 0)::int AS evidence_count
					FROM incidents i
					LEFT JOIN LATERAL (
						SELECT victim_id::text, name FROM incident_victims
						WHERE incident_id = i.id ORDER BY name ASC NULLS LAST LIMIT 1
					) v ON true
					LEFT JOIN LATERAL (
						SELECT attacker_id::text, name FROM incident_attackers
						WHERE incident_id = i.id ORDER BY name ASC NULLS LAST LIMIT 1
					) a ON true
					LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
					LEFT JOIN LATERAL (
						SELECT count(id)::int AS evidence_count
						FROM incident_evidence_sources WHERE incident_id = i.id
					) evidence ON true
					ORDER BY
						COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) DESC NULLS LAST,
						i.title ASC
					LIMIT 12
				`
			]);

		// Gap-fill the monthly series, then keep the trailing active window. The
		// record reaches back two decades but is overwhelmingly recent, so the
		// landing instrument shows the last MONTHS_WINDOW months: a continuous,
		// legible cadence rather than a flat 20-year line with one needle.
		const MONTHS_WINDOW = 24;
		const months = monthlyRows.filter(
			(row): row is { year: number; month: number; count: number } =>
				row.year != null && row.month != null
		);
		const filled: MonthPoint[] = [];
		if (months.length > 0) {
			const startIdx = months[0].year * 12 + (months[0].month - 1);
			const endIdx = months[months.length - 1].year * 12 + (months[months.length - 1].month - 1);
			const counts = new Map(months.map((row) => [row.year * 12 + (row.month - 1), row.count]));
			for (let idx = startIdx; idx <= endIdx; idx++) {
				filled.push({ year: Math.floor(idx / 12), month: (idx % 12) + 1, count: counts.get(idx) ?? 0 });
			}
		}
		const byMonth = filled.slice(-MONTHS_WINDOW);
		let peakMonth: MonthPoint = { year: 0, month: 0, count: 0 };
		for (const m of byMonth) if (m.count > peakMonth.count) peakMonth = { ...m };
		const recentWithLogos = recent.map((incident) => ({
			...incident,
			victim_logo_path: getVictimLogoPath(incident.victim_id),
			attacker_logo_path: getAttackerLogoPath(incident.attacker_id)
		}));

		const data = {
			summary,
			byMonth,
			peakMonth,
			byType,
			bySector,
			byActor,
			byOrgType,
			recent: recentWithLogos
		};

		await translateRefs(
			lang,
			recentWithLogos.map((incident) =>
				fieldRef(incident, 'title', {
					context: 'Recent incident title',
					recordType: 'incident',
					recordId: incident.id,
					fieldName: 'title'
				})
			),
			platform
		);

		return data;
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load data from the database.');
	} finally {
		await sql.end({ timeout: 1 });
	}
}
