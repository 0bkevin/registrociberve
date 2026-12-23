import { error } from '@sveltejs/kit';

import { createDb, dbSql as sql } from '$lib/server/db';
import type {
	CountRow,
	LandingData,
	MonthPoint,
	RecentIncident,
	RegistryActor,
	RegistryEvidence,
	RegistryIncident,
	RegistryPublisher,
	RegistryTarget,
	RepeatVictimStats,
	SummaryRow
} from '$lib/landing/types';
import { fieldRef, hashSource, translateRefs } from '$lib/server/translation';
import type { Lang } from '$lib/ui';

type MonthRow = { year: number | null; month: number | null; count: number };

/**
 * Loads the complete homepage payload in a single parallel batch over the
 * scoped public registry views (`main_registry_incidents` and friends).
 */
export async function loadLandingData(lang: Lang = 'es', platform?: App.Platform | null): Promise<LandingData> {
	const connection = createDb(platform);

	try {
		const [
			[summary],
			monthlyRows,
			byType,
			bySector,
			byActor,
			byOrgType,
			recent,
			incidents,
			actors,
			targets,
			[repeatStats],
			exposedDataTypes,
			evidence,
			publishers
		] = await Promise.all([
			connection.db.execute<SummaryRow>(sql`
				SELECT
					count(*)::int AS incidents,
					(SELECT count(DISTINCT victim_id)::int FROM registry_incident_victims) AS organizations,
					(SELECT count(DISTINCT attacker_id)::int FROM registry_incident_attackers) AS actors,
					(SELECT count(*)::int FROM registry_incident_evidence_sources) AS sources
				FROM main_registry_incidents
			`),
			connection.db.execute<MonthRow>(sql`
				SELECT
					EXTRACT(YEAR FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int AS year,
					EXTRACT(MONTH FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int AS month,
					count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
				WHERE COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) IS NOT NULL
				GROUP BY year, month
				ORDER BY year ASC, month ASC
			`),
			connection.db.execute<CountRow>(sql`
				SELECT i.incident_type::text AS label, count(*)::int AS count
				FROM main_registry_incidents i
				GROUP BY label
				ORDER BY count DESC, label ASC
			`),
			connection.db.execute<CountRow>(sql`
				SELECT COALESCE(v.sector::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_victims v ON v.incident_id = i.id
				GROUP BY label
				ORDER BY count DESC, label ASC
			`),
			connection.db.execute<CountRow>(sql`
				SELECT COALESCE(ae.name, a.name) AS label, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				JOIN registry_incident_attackers a ON a.incident_id = i.id
				LEFT JOIN attackers ae ON ae.id = a.attacker_id
				WHERE COALESCE(ae.name, a.name) IS NOT NULL AND COALESCE(ae.name, a.name) <> '' AND lower(COALESCE(ae.name, a.name)) NOT IN ('unknown', 'unknown threat actor')
				GROUP BY 1
				ORDER BY count DESC, label ASC
				LIMIT 8
			`),
			connection.db.execute<CountRow>(sql`
				SELECT COALESCE(v.organization_type::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_victims v ON v.incident_id = i.id
				GROUP BY label
				ORDER BY count DESC, label ASC
			`),
			connection.db.execute<RecentIncident>(sql`
				SELECT
					i.id::text AS id,
					i.title,
					i.incident_type::text AS incident_type,
					i.evidence_level::text AS evidence_level,
					v.victim_id,
					v.name AS victim_name,
					v.logo_path AS victim_logo_path,
					a.attacker_id,
					a.name AS attacker_name,
					a.logo_path AS attacker_logo_path,
					COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)::text AS incident_date,
					COALESCE(evidence.evidence_count, 0)::int AS evidence_count
				FROM main_registry_incidents i
				LEFT JOIN LATERAL (
					SELECT iv.victim_id::text, iv.name, vv.logo_path
					FROM registry_incident_victims iv
					LEFT JOIN victims vv ON vv.id = iv.victim_id
					WHERE iv.incident_id = i.id ORDER BY iv.name ASC NULLS LAST LIMIT 1
				) v ON true
				LEFT JOIN LATERAL (
					SELECT ia.attacker_id::text, ia.name, aa.logo_path
					FROM registry_incident_attackers ia
					LEFT JOIN attackers aa ON aa.id = ia.attacker_id
					WHERE ia.incident_id = i.id ORDER BY ia.name ASC NULLS LAST LIMIT 1
				) a ON true
				LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
				LEFT JOIN LATERAL (
					SELECT count(id)::int AS evidence_count
					FROM registry_incident_evidence_sources WHERE incident_id = i.id
				) evidence ON true
				ORDER BY
					COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) DESC NULLS LAST,
					i.title ASC
				LIMIT 12
			`),
			connection.db.execute<RegistryIncident>(sql`
				SELECT
					i.id::text AS id,
					i.title,
					COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)::text AS date,
					i.incident_type::text AS type,
					i.evidence_level::text AS evidence_level,
					v.sector,
					v.victim_id,
					v.name AS victim,
					a.attacker_id AS actor_id,
					a.name AS actor,
					COALESCE(e.n, 0)::int AS sources,
					c.category::text AS category,
					asset.asset_type::text AS asset_type,
					sa.critical_service_impact::text AS critical_service_impact,
					sa.affected_scope::text AS affected_scope,
					v.org_type,
					COALESCE(v_agg.org_types, '[]'::json) AS org_types,
					COALESCE(v_agg.criticality, v.criticality) AS criticality,
					COALESCE(v_agg.public_service, v.public_service) AS public_service,
					aa.actor_type::text AS actor_type,
					aa.motivation::text AS motivation,
					a.attribution_confidence,
					a.attribution_basis,
					t.probable_start_date::text AS started,
					t.attacker_claimed_at::text AS claimed,
					t.publicly_reported_at::text AS reported,
					vf.has_official_statement AS official,
					im.confidentiality_impacted AS confidentiality,
					im.integrity_impacted AS integrity,
					im.availability_impacted AS availability,
					im.data_impacted,
					im.people_impacted,
					im.systems_impacted,
					im.exfiltration_claimed AS exfil_claimed,
					im.exfiltration_confirmed AS exfil_confirmed,
					im.service_disrupted,
					im.exposed_record_count AS records,
					im.affected_person_count AS people
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
				LEFT JOIN registry_incident_primary_classifications c ON c.incident_id = i.id
				LEFT JOIN LATERAL (
					SELECT iv.victim_id::text, iv.name, iv.sector::text,
						iv.organization_type::text AS org_type, iv.criticality::text AS criticality, iv.public_service
					FROM registry_incident_victims iv
					WHERE iv.incident_id = i.id ORDER BY iv.name ASC NULLS LAST LIMIT 1
				) v ON true
				LEFT JOIN LATERAL (
					SELECT
						bool_or(iv.public_service IS TRUE) AS public_service,
						CASE
							WHEN bool_or(iv.criticality = 'critical') THEN 'critical'
							WHEN bool_or(iv.criticality = 'essential') THEN 'essential'
							WHEN bool_or(iv.criticality = 'important') THEN 'important'
							WHEN bool_or(iv.criticality = 'ordinary') THEN 'ordinary'
							ELSE min(iv.criticality::text)
						END AS criticality,
						COALESCE(json_agg(DISTINCT iv.organization_type::text) FILTER (WHERE iv.organization_type IS NOT NULL), '[]') AS org_types
					FROM registry_incident_victims iv
					WHERE iv.incident_id = i.id
				) v_agg ON true
				LEFT JOIN LATERAL (
					SELECT ia.attacker_id::text, COALESCE(ae.name, ia.name) AS name,
						ia.attribution_confidence::text AS attribution_confidence, ia.attribution_basis::text AS attribution_basis
					FROM registry_incident_attackers ia
					LEFT JOIN attackers ae ON ae.id = ia.attacker_id
					WHERE ia.incident_id = i.id
					ORDER BY (ae.actor_type IS NULL OR ae.actor_type = 'unknown') ASC, COALESCE(ae.name, ia.name) ASC NULLS LAST
					LIMIT 1
				) a ON true
				LEFT JOIN LATERAL (
					SELECT count(*)::int AS n FROM registry_incident_evidence_sources es WHERE es.incident_id = i.id
				) e ON true
				LEFT JOIN attackers aa ON aa.id = a.attacker_id
				LEFT JOIN registry_incident_assets asset ON asset.incident_id = i.id AND asset.is_primary
				LEFT JOIN registry_incident_severity_assessments sa ON sa.incident_id = i.id
				LEFT JOIN registry_incident_verifications vf ON vf.incident_id = i.id
				LEFT JOIN registry_incident_impacts im ON im.incident_id = i.id
				ORDER BY date ASC NULLS FIRST, i.title ASC
			`),
			connection.db.execute<RegistryActor>(sql`
				SELECT
					a.id::text AS id,
					a.name,
					a.logo_path,
					a.actor_type::text AS actor_type,
					count(DISTINCT ia.incident_id)::int AS count,
					min(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS first,
					max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS last,
					jsonb_agg(DISTINCT ia.incident_id::text) AS incident_ids
				FROM attackers a
				JOIN registry_incident_attackers ia ON ia.attacker_id = a.id
				LEFT JOIN registry_incident_date_summaries t ON t.incident_id = ia.incident_id
				WHERE a.name IS NOT NULL AND a.name <> '' AND lower(a.name) NOT IN ('unknown', 'unknown threat actor')
				GROUP BY a.id
				ORDER BY count DESC, a.name ASC
			`),
			connection.db.execute<RegistryTarget>(sql`
				SELECT
					vv.id::text AS id,
					vv.name,
					vv.logo_path,
					min(iv.sector::text) AS sector,
					bool_or(iv.public_service IS TRUE) AS public_service,
					min(iv.criticality::text) AS criticality,
					count(DISTINCT iv.incident_id)::int AS count,
					jsonb_agg(DISTINCT iv.incident_id::text) AS incident_ids
				FROM victims vv
				JOIN registry_incident_victims iv ON iv.victim_id = vv.id
				GROUP BY vv.id
				ORDER BY count DESC, vv.name ASC
				LIMIT 10
			`),
			connection.db.execute<RepeatVictimStats>(sql`
				WITH counts AS (
					SELECT victim_id, count(DISTINCT incident_id)::int AS n
					FROM registry_incident_victims
					GROUP BY victim_id
				)
				SELECT
					count(*)::int AS unique_victims,
					count(*) FILTER (WHERE n >= 2)::int AS repeat_victims,
					count(*) FILTER (WHERE n >= 3)::int AS victims_3_plus,
					(
						SELECT count(DISTINCT iv.incident_id)::int
						FROM registry_incident_victims iv
						JOIN counts c ON c.victim_id = iv.victim_id AND c.n >= 2
					) AS incidents_on_repeat_victims
				FROM counts
			`),
			connection.db.execute<CountRow>(sql`
				SELECT elem AS label, count(DISTINCT incident_id)::int AS count
				FROM registry_incident_impacts, jsonb_array_elements_text(exposed_data_types) AS elem
				GROUP BY 1
				ORDER BY count DESC, label ASC
				LIMIT 8
			`),
			connection.db.execute<RegistryEvidence>(sql`
				SELECT source_category::text AS category, confidence_level::text AS confidence, count(*)::int AS count
				FROM registry_incident_evidence_sources
				GROUP BY 1, 2
				ORDER BY count DESC
			`),
			connection.db.execute<RegistryPublisher>(sql`
				SELECT publisher_name AS name, count(*)::int AS count
				FROM registry_incident_evidence_sources
				WHERE publisher_name IS NOT NULL AND publisher_name <> ''
				GROUP BY 1
				ORDER BY count DESC, name ASC
				LIMIT 12
			`)
		]);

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
		for (const m of filled) if (m.count > peakMonth.count) peakMonth = { ...m };

		await translateRefs(
			lang,
			[
				...recent.map((incident) =>
					fieldRef(incident, 'title', {
						context: 'Recent incident title',
						recordType: 'incident',
						recordId: incident.id,
						fieldName: 'title'
					})
				),
				...exposedDataTypes.map((row) =>
					fieldRef(row, 'label', {
						context: 'Exposed data type statistics label',
						recordType: 'term',
						recordId: 'exposed_data_types',
						fieldName: hashSource(row.label)
					})
				)
			],
			platform
		);

		return {
			summary,
			byMonth,
			peakMonth,
			byType,
			bySector,
			byActor,
			byOrgType,
			recent,
			incidents,
			actors,
			targets,
			repeatStats: repeatStats ?? {
				unique_victims: 0,
				repeat_victims: 0,
				victims_3_plus: 0,
				incidents_on_repeat_victims: 0
			},
			exposedDataTypes,
			evidence,
			publishers
		};
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load data from the database.');
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}
