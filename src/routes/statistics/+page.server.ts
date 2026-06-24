import { DATABASE_URL } from '$env/static/private';
import { error } from '@sveltejs/kit';
import postgres from 'postgres';

import type { PageServerLoad } from './$types';

type CountRow = {
	label: string;
	count: number;
};

type MonthRow = {
	year: number | null;
	month: number | null;
	count: number;
};

type MonthPoint = {
	year: number;
	month: number;
	count: number;
};

type SummaryRow = {
	total_incidents: number;
	total_victims: number;
	total_attackers: number;
	total_sources: number;
	total_events: number;
	verified_incidents: number;
	partially_verified_incidents: number;
	unverified_incidents: number;
	disputed_incidents: number;
};

type TrendWindowRow = {
	label: string;
	incidents: number;
	verified: number;
	partial: number;
	unverified: number;
	disputed: number;
};

type EvidencePerIncidentRow = {
	min: number;
	max: number;
	avg: string;
	zero: number;
	one: number;
	two_to_three: number;
	four_plus: number;
};

type TimelineLagRow = {
	comparable: number;
	avg_days: string | null;
	median_days: number | null;
	min_days: number | null;
	max_days: number | null;
};

type VerificationCoverageRow = {
	has_official_statement: number;
	no_official_statement: number;
	unknown_official_statement: number;
	has_strongest_source: number;
	verified_at_set: number;
	has_missing_evidence: number;
	has_conflicting_evidence: number;
	has_analyst_notes: number;
};

type SourceCoverageRow = {
	total_sources: number;
	archived: number;
	has_url: number;
	has_published_at: number;
	has_accessed_at: number;
	has_supported_claims: number;
	has_uncertainty_explanation: number;
	has_relevance_explanation: number;
};

type EvidenceStrengthRow = {
	two_plus_high_confidence: number;
	with_official_source: number;
	actor_claim_no_official: number;
	strong_evidence_bundle: number;
};

type ImpactSummaryRow = {
	exfiltration_claimed: number;
	exfiltration_confirmed: number;
	service_disrupted: number;
	has_downtime: number;
	has_exposed_records: number;
	has_affected_people: number;
	has_cves: number;
	total_exposed_records: string;
	max_exposed_records: number | null;
};

type ActorSectorRow = {
	actor: string;
	sector: string;
	count: number;
};

type ActorTypeIncidentTypeRow = {
	actor_type: string;
	incident_type: string;
	count: number;
};

type SectorTypeRow = {
	sector: string;
	incident_type: string;
	count: number;
};

type TopExposedIncidentRow = {
	id: string;
	title: string;
	victim: string | null;
	exposed_record_count: number;
	date: string | null;
	verification_status: string | null;
};

type RadarIncidentRow = {
	id: string;
	title: string;
	victim: string | null;
	actor: string | null;
	sector: string | null;
	incident_type: string | null;
	verification_status: string | null;
	incident_date: string | null;
	source_count: number;
	high_source_count: number;
	official_source_count: number;
	actor_claim_source_count: number;
	exposed_record_count: number | null;
	service_disrupted: boolean | null;
	exfiltration_claimed: boolean | null;
	exfiltration_confirmed: boolean | null;
	has_official_statement: boolean | null;
	missing_evidence_count: number;
	conflicting_evidence_count: number;
	priority_score: number;
};

const MONTHS_WINDOW = 24;

function fillMonthlySeries(rows: MonthRow[]): MonthPoint[] {
	const months = rows.filter(
		(row): row is { year: number; month: number; count: number } =>
			row.year != null && row.month != null
	);

	if (months.length === 0) return [];

	const startIdx = months[0].year * 12 + (months[0].month - 1);
	const endIdx = months[months.length - 1].year * 12 + (months[months.length - 1].month - 1);
	const counts = new Map(months.map((row) => [row.year * 12 + (row.month - 1), row.count]));
	const filled: MonthPoint[] = [];

	for (let idx = startIdx; idx <= endIdx; idx++) {
		filled.push({
			year: Math.floor(idx / 12),
			month: (idx % 12) + 1,
			count: counts.get(idx) ?? 0
		});
	}

	return filled.slice(-MONTHS_WINDOW);
}

export const load: PageServerLoad = async () => {
	if (!DATABASE_URL) {
		error(500, 'DATABASE_URL is not configured.');
	}

	const sql = postgres(DATABASE_URL, { max: 1 });

	try {
		const [
			[summary],
			monthlyRows,
			byYear,
			recentWindows,
			bySector,
			byAttackType,
			byVictimType,
			bySeverity,
			byIncidentStatus,
			byAttacker,
			byActorType,
			byVerification,
			bySourceCategory,
			bySourcePurpose,
			bySourceConfidence,
			bySourceLanguage,
			topPublishers,
			byEvidenceBucket,
			[evidencePerIncident],
			verificationEvidenceMatrix,
			[timelineLag],
			byTimelineLagBucket,
			byChronologyEventType,
			[verificationCoverage],
			[sourceCoverage],
			[evidenceStrength],
			[impactSummary],
			exposedRecordBuckets,
			exposedDataTypes,
			affectedSystemTypes,
			sectorTypeMatrix,
			actorSectorMatrix,
			actorTypeIncidentTypeMatrix,
			topExposedIncidents,
			missingEvidenceItems,
			conflictingEvidenceItems,
			journalistRadar
		] = await Promise.all([
			sql<SummaryRow[]>`
				SELECT
					(SELECT count(*)::int FROM incidents) AS total_incidents,
					(SELECT count(*)::int FROM victims) AS total_victims,
					(SELECT count(*)::int FROM attackers) AS total_attackers,
					(SELECT count(*)::int FROM incident_evidence_sources) AS total_sources,
					(SELECT count(*)::int FROM incident_chronology_events) AS total_events,
					count(*) FILTER (WHERE verification_status = 'verified')::int AS verified_incidents,
					count(*) FILTER (WHERE verification_status = 'partially_verified')::int AS partially_verified_incidents,
					count(*) FILTER (WHERE verification_status = 'unverified')::int AS unverified_incidents,
					count(*) FILTER (WHERE verification_status = 'disputed')::int AS disputed_incidents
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
				SELECT
					COALESCE(EXTRACT(YEAR FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int::text, 'undated') AS label,
					count(DISTINCT i.id)::int AS count
				FROM incidents i
				LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
				GROUP BY label
				ORDER BY label ASC
			`,
			sql<TrendWindowRow[]>`
				WITH windows(label, days) AS (
					VALUES ('30_days'::text, 30), ('90_days'::text, 90), ('365_days'::text, 365)
				)
				SELECT
					w.label,
					count(DISTINCT i.id) FILTER (WHERE COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) >= current_date - (w.days || ' days')::interval)::int AS incidents,
					count(DISTINCT i.id) FILTER (WHERE i.verification_status = 'verified' AND COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) >= current_date - (w.days || ' days')::interval)::int AS verified,
					count(DISTINCT i.id) FILTER (WHERE i.verification_status = 'partially_verified' AND COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) >= current_date - (w.days || ' days')::interval)::int AS partial,
					count(DISTINCT i.id) FILTER (WHERE i.verification_status = 'unverified' AND COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) >= current_date - (w.days || ' days')::interval)::int AS unverified,
					count(DISTINCT i.id) FILTER (WHERE i.verification_status = 'disputed' AND COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) >= current_date - (w.days || ' days')::interval)::int AS disputed
				FROM windows w
				LEFT JOIN incidents i ON true
				LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
				GROUP BY w.label, w.days
				ORDER BY w.days ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(v.sector::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM incidents i
				LEFT JOIN incident_victims v ON v.incident_id = i.id
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(i.incident_type::text, 'unknown') AS label, count(*)::int AS count
				FROM incidents i
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(v.organization_type::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM incidents i
				LEFT JOIN incident_victims v ON v.incident_id = i.id
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(i.impact_level::text, imp.victim_risk_rating::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM incidents i
				LEFT JOIN incident_impacts imp ON imp.incident_id = i.id
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(i.incident_status::text, 'unknown') AS label, count(*)::int AS count
				FROM incidents i
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT a.name AS label, count(DISTINCT a.incident_id)::int AS count
				FROM incident_attackers a
				WHERE a.name IS NOT NULL
					AND a.name <> ''
					AND lower(a.name) NOT IN ('unknown', 'unknown threat actor')
				GROUP BY a.name
				ORDER BY count DESC, a.name ASC
				LIMIT 12
			`,
			sql<CountRow[]>`
				SELECT COALESCE(at.actor_type::text, ia.incident_role::text, 'unknown') AS label, count(DISTINCT ia.incident_id)::int AS count
				FROM incident_attackers ia
				LEFT JOIN attackers at ON at.id = ia.attacker_id
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(i.verification_status::text, 'unknown') AS label, count(*)::int AS count
				FROM incidents i
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(source_category::text, 'unknown') AS label, count(*)::int AS count
				FROM incident_evidence_sources
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(evidence_purpose::text, 'unknown') AS label, count(*)::int AS count
				FROM incident_evidence_sources
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(confidence_level::text, 'unknown') AS label, count(*)::int AS count
				FROM incident_evidence_sources
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(NULLIF(language, ''), 'unknown') AS label, count(*)::int AS count
				FROM incident_evidence_sources
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				WITH normalized AS (
					SELECT
						lower(regexp_replace(COALESCE(NULLIF(publisher_name, ''), 'unknown'), '^www\\.', '')) AS key,
						COALESCE(NULLIF(publisher_name, ''), 'unknown') AS display
					FROM incident_evidence_sources
				)
				SELECT min(display) AS label, count(*)::int AS count
				FROM normalized
				GROUP BY key
				ORDER BY count DESC, label ASC
				LIMIT 15
			`,
			sql<CountRow[]>`
				WITH counts AS (
					SELECT i.id, count(es.id)::int AS source_count
					FROM incidents i
					LEFT JOIN incident_evidence_sources es ON es.incident_id = i.id
					GROUP BY i.id
				),
				buckets AS (
					SELECT
						CASE
							WHEN source_count = 0 THEN '0'
							WHEN source_count = 1 THEN '1'
							WHEN source_count BETWEEN 2 AND 3 THEN '2_3'
							WHEN source_count BETWEEN 4 AND 5 THEN '4_5'
							ELSE '6_plus'
						END AS label,
						CASE
							WHEN source_count = 0 THEN 0
							WHEN source_count = 1 THEN 1
							WHEN source_count BETWEEN 2 AND 3 THEN 2
							WHEN source_count BETWEEN 4 AND 5 THEN 4
							ELSE 6
						END AS sort_key
					FROM counts
				)
				SELECT label, count(*)::int AS count
				FROM buckets
				GROUP BY label, sort_key
				ORDER BY sort_key ASC
			`,
			sql<EvidencePerIncidentRow[]>`
				WITH counts AS (
					SELECT i.id, count(es.id)::int AS evidence_count
					FROM incidents i
					LEFT JOIN incident_evidence_sources es ON es.incident_id = i.id
					GROUP BY i.id
				)
				SELECT
					min(evidence_count)::int AS min,
					max(evidence_count)::int AS max,
					round(avg(evidence_count)::numeric, 2)::text AS avg,
					count(*) FILTER (WHERE evidence_count = 0)::int AS zero,
					count(*) FILTER (WHERE evidence_count = 1)::int AS one,
					count(*) FILTER (WHERE evidence_count BETWEEN 2 AND 3)::int AS two_to_three,
					count(*) FILTER (WHERE evidence_count >= 4)::int AS four_plus
				FROM counts
			`,
			sql<CountRow[]>`
				WITH counts AS (
					SELECT i.id, i.verification_status::text AS status, count(es.id)::int AS evidence_count
					FROM incidents i
					LEFT JOIN incident_evidence_sources es ON es.incident_id = i.id
					GROUP BY i.id, i.verification_status
				),
				buckets AS (
					SELECT
						status || '|' ||
						CASE
							WHEN evidence_count = 0 THEN '0'
							WHEN evidence_count = 1 THEN '1'
							WHEN evidence_count BETWEEN 2 AND 3 THEN '2_3'
							WHEN evidence_count BETWEEN 4 AND 5 THEN '4_5'
							ELSE '6_plus'
						END AS label
					FROM counts
				)
				SELECT label, count(*)::int AS count
				FROM buckets
				GROUP BY label
				ORDER BY label ASC
			`,
			sql<TimelineLagRow[]>`
				SELECT
					count(*) FILTER (WHERE attacker_claimed_at IS NOT NULL AND publicly_reported_at IS NOT NULL)::int AS comparable,
					round(avg(publicly_reported_at - attacker_claimed_at)::numeric, 1)::text AS avg_days,
					percentile_cont(0.5) WITHIN GROUP (ORDER BY publicly_reported_at - attacker_claimed_at)::int AS median_days,
					min(publicly_reported_at - attacker_claimed_at)::int AS min_days,
					max(publicly_reported_at - attacker_claimed_at)::int AS max_days
				FROM incident_date_summaries
				WHERE attacker_claimed_at IS NOT NULL AND publicly_reported_at IS NOT NULL
			`,
			sql<CountRow[]>`
				WITH lags AS (
					SELECT publicly_reported_at - attacker_claimed_at AS days
					FROM incident_date_summaries
					WHERE attacker_claimed_at IS NOT NULL AND publicly_reported_at IS NOT NULL
				),
				buckets AS (
					SELECT
						CASE
							WHEN days < 0 THEN 'before_claim'
							WHEN days = 0 THEN 'same_day'
							WHEN days BETWEEN 1 AND 7 THEN '1_7_days'
							WHEN days BETWEEN 8 AND 30 THEN '8_30_days'
							ELSE '31_plus_days'
						END AS label,
						CASE
							WHEN days < 0 THEN 0
							WHEN days = 0 THEN 1
							WHEN days BETWEEN 1 AND 7 THEN 2
							WHEN days BETWEEN 8 AND 30 THEN 3
							ELSE 4
						END AS sort_key
					FROM lags
				)
				SELECT label, count(*)::int AS count
				FROM buckets
				GROUP BY label, sort_key
				ORDER BY sort_key ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(event_type::text, 'unknown') AS label, count(*)::int AS count
				FROM incident_chronology_events
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<VerificationCoverageRow[]>`
				SELECT
					count(*) FILTER (WHERE has_official_statement IS TRUE)::int AS has_official_statement,
					count(*) FILTER (WHERE has_official_statement IS FALSE)::int AS no_official_statement,
					count(*) FILTER (WHERE has_official_statement IS NULL)::int AS unknown_official_statement,
					count(*) FILTER (WHERE strongest_source_url IS NOT NULL AND strongest_source_url <> '')::int AS has_strongest_source,
					count(*) FILTER (WHERE verified_at IS NOT NULL)::int AS verified_at_set,
					count(*) FILTER (WHERE missing_evidence_items <> '[]'::jsonb)::int AS has_missing_evidence,
					count(*) FILTER (WHERE conflicting_evidence_items <> '[]'::jsonb)::int AS has_conflicting_evidence,
					count(*) FILTER (WHERE analyst_notes <> '[]'::jsonb)::int AS has_analyst_notes
				FROM incident_verifications
			`,
			sql<SourceCoverageRow[]>`
				SELECT
					count(*)::int AS total_sources,
					count(*) FILTER (WHERE archived_url IS NOT NULL AND archived_url <> '')::int AS archived,
					count(*) FILTER (WHERE url IS NOT NULL AND url <> '')::int AS has_url,
					count(*) FILTER (WHERE published_at IS NOT NULL)::int AS has_published_at,
					count(*) FILTER (WHERE accessed_at IS NOT NULL)::int AS has_accessed_at,
					count(*) FILTER (WHERE supported_claims <> '[]'::jsonb)::int AS has_supported_claims,
					count(*) FILTER (WHERE uncertainty_explanation IS NOT NULL AND uncertainty_explanation <> '')::int AS has_uncertainty_explanation,
					count(*) FILTER (WHERE relevance_explanation IS NOT NULL AND relevance_explanation <> '')::int AS has_relevance_explanation
				FROM incident_evidence_sources
			`,
			sql<EvidenceStrengthRow[]>`
				WITH per_incident AS (
					SELECT i.id,
						count(e.id)::int AS source_count,
						count(e.id) FILTER (WHERE e.confidence_level = 'high')::int AS high_sources,
						count(e.id) FILTER (WHERE e.source_category = 'official_statement')::int AS official_sources,
						count(e.id) FILTER (WHERE e.source_category = 'threat_actor_claim')::int AS actor_claim_sources
					FROM incidents i
					LEFT JOIN incident_evidence_sources e ON e.incident_id = i.id
					GROUP BY i.id
				)
				SELECT
					count(*) FILTER (WHERE high_sources >= 2)::int AS two_plus_high_confidence,
					count(*) FILTER (WHERE official_sources >= 1)::int AS with_official_source,
					count(*) FILTER (WHERE actor_claim_sources >= 1 AND official_sources = 0)::int AS actor_claim_no_official,
					count(*) FILTER (WHERE source_count >= 4 AND high_sources >= 2)::int AS strong_evidence_bundle
				FROM per_incident
			`,
			sql<ImpactSummaryRow[]>`
				SELECT
					count(*) FILTER (WHERE exfiltration_claimed IS TRUE)::int AS exfiltration_claimed,
					count(*) FILTER (WHERE exfiltration_confirmed IS TRUE)::int AS exfiltration_confirmed,
					count(*) FILTER (WHERE service_disrupted IS TRUE)::int AS service_disrupted,
					count(*) FILTER (WHERE estimated_downtime_hours IS NOT NULL)::int AS has_downtime,
					count(*) FILTER (WHERE exposed_record_count IS NOT NULL)::int AS has_exposed_records,
					count(*) FILTER (WHERE affected_person_count IS NOT NULL)::int AS has_affected_people,
					count(*) FILTER (WHERE cve_ids <> '[]'::jsonb)::int AS has_cves,
					coalesce(sum(exposed_record_count), 0)::bigint::text AS total_exposed_records,
					max(exposed_record_count)::int AS max_exposed_records
				FROM incident_impacts
			`,
			sql<CountRow[]>`
				WITH buckets AS (
					SELECT
						CASE
							WHEN exposed_record_count < 100000 THEN 'under_100k'
							WHEN exposed_record_count < 1000000 THEN '100k_1m'
							WHEN exposed_record_count < 10000000 THEN '1m_10m'
							ELSE '10m_plus'
						END AS label,
						CASE
							WHEN exposed_record_count < 100000 THEN 0
							WHEN exposed_record_count < 1000000 THEN 1
							WHEN exposed_record_count < 10000000 THEN 2
							ELSE 3
						END AS sort_key
					FROM incident_impacts
					WHERE exposed_record_count IS NOT NULL
				)
				SELECT label, count(*)::int AS count
				FROM buckets
				GROUP BY label, sort_key
				ORDER BY sort_key ASC
			`,
			sql<CountRow[]>`
				SELECT value AS label, count(*)::int AS count
				FROM incident_impacts, jsonb_array_elements_text(exposed_data_types) AS value
				GROUP BY value
				ORDER BY count DESC, value ASC
				LIMIT 15
			`,
			sql<CountRow[]>`
				SELECT value AS label, count(*)::int AS count
				FROM incident_impacts, jsonb_array_elements_text(affected_system_types) AS value
				GROUP BY value
				ORDER BY count DESC, value ASC
				LIMIT 15
			`,
			sql<SectorTypeRow[]>`
				SELECT COALESCE(v.sector::text, 'unknown') AS sector, COALESCE(i.incident_type::text, 'unknown') AS incident_type, count(DISTINCT i.id)::int AS count
				FROM incidents i
				LEFT JOIN incident_victims v ON v.incident_id = i.id
				GROUP BY sector, incident_type
				ORDER BY count DESC, sector ASC, incident_type ASC
			`,
			sql<ActorSectorRow[]>`
				SELECT COALESCE(a.name, 'unknown') AS actor, COALESCE(v.sector::text, 'unknown') AS sector, count(DISTINCT i.id)::int AS count
				FROM incidents i
				JOIN incident_attackers a ON a.incident_id = i.id
				JOIN incident_victims v ON v.incident_id = i.id
				WHERE a.name IS NOT NULL
					AND a.name <> ''
					AND lower(a.name) NOT IN ('unknown', 'unknown threat actor')
				GROUP BY actor, sector
				ORDER BY count DESC, actor ASC, sector ASC
				LIMIT 40
			`,
			sql<ActorTypeIncidentTypeRow[]>`
				SELECT COALESCE(at.actor_type::text, 'unknown') AS actor_type, i.incident_type::text AS incident_type, count(DISTINCT i.id)::int AS count
				FROM incidents i
				JOIN incident_attackers ia ON ia.incident_id = i.id
				LEFT JOIN attackers at ON at.id = ia.attacker_id
				GROUP BY actor_type, incident_type
				ORDER BY count DESC, actor_type ASC, incident_type ASC
			`,
			sql<TopExposedIncidentRow[]>`
				SELECT
					i.id::text AS id,
					i.title,
					COALESCE(v.name, 'unknown') AS victim,
					imp.exposed_record_count::int AS exposed_record_count,
					t.primary_timeline_date::text AS date,
					i.verification_status::text AS verification_status
				FROM incident_impacts imp
				JOIN incidents i ON i.id = imp.incident_id
				LEFT JOIN LATERAL (
					SELECT name FROM incident_victims
					WHERE incident_id = i.id
					ORDER BY name ASC NULLS LAST
					LIMIT 1
				) v ON true
				LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
				WHERE imp.exposed_record_count IS NOT NULL
				ORDER BY imp.exposed_record_count DESC NULLS LAST
				LIMIT 10
			`,
			sql<CountRow[]>`
				SELECT item AS label, count(*)::int AS count
				FROM incident_verifications, jsonb_array_elements_text(missing_evidence_items) AS item
				WHERE item <> ''
				GROUP BY item
				ORDER BY count DESC, item ASC
				LIMIT 12
			`,
			sql<CountRow[]>`
				SELECT item AS label, count(*)::int AS count
				FROM incident_verifications, jsonb_array_elements_text(conflicting_evidence_items) AS item
				WHERE item <> ''
					AND lower(item) NOT IN ('ninguno.', 'ninguno identificado.')
					AND item <> 'Error en la evaluación agregada: ClientError'
				GROUP BY item
				ORDER BY count DESC, item ASC
				LIMIT 12
			`,
			sql<RadarIncidentRow[]>`
				WITH per_incident AS (
					SELECT
						i.id,
						i.title,
						i.incident_type::text,
						i.verification_status::text,
						COALESCE(v.name, 'unknown') AS victim,
						a.name AS actor,
						v.sector::text AS sector,
						t.primary_timeline_date::text AS incident_date,
						count(e.id)::int AS source_count,
						count(e.id) FILTER (WHERE e.confidence_level = 'high')::int AS high_source_count,
						count(e.id) FILTER (WHERE e.source_category = 'official_statement')::int AS official_source_count,
						count(e.id) FILTER (WHERE e.source_category = 'threat_actor_claim')::int AS actor_claim_source_count,
						imp.exposed_record_count::int,
						imp.service_disrupted,
						imp.exfiltration_claimed,
						imp.exfiltration_confirmed,
						ver.has_official_statement,
						jsonb_array_length(ver.missing_evidence_items)::int AS missing_evidence_count,
						jsonb_array_length(ver.conflicting_evidence_items)::int AS conflicting_evidence_count
					FROM incidents i
					LEFT JOIN LATERAL (
						SELECT name, sector FROM incident_victims
						WHERE incident_id = i.id
						ORDER BY name ASC NULLS LAST
						LIMIT 1
					) v ON true
					LEFT JOIN LATERAL (
						SELECT name FROM incident_attackers
						WHERE incident_id = i.id
							AND name IS NOT NULL
							AND name <> ''
						ORDER BY name ASC NULLS LAST
						LIMIT 1
					) a ON true
					LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
					LEFT JOIN incident_impacts imp ON imp.incident_id = i.id
					LEFT JOIN incident_verifications ver ON ver.incident_id = i.id
					LEFT JOIN incident_evidence_sources e ON e.incident_id = i.id
					GROUP BY i.id, v.name, v.sector, a.name, t.primary_timeline_date, imp.exposed_record_count, imp.service_disrupted, imp.exfiltration_claimed, imp.exfiltration_confirmed, ver.has_official_statement, ver.missing_evidence_items, ver.conflicting_evidence_items
				)
				SELECT
					*,
					(
						CASE WHEN exposed_record_count >= 1000000 THEN 5 ELSE 0 END +
						CASE WHEN exposed_record_count >= 10000000 THEN 3 ELSE 0 END +
						CASE WHEN actor_claim_source_count > 0 AND official_source_count = 0 THEN 3 ELSE 0 END +
						CASE WHEN conflicting_evidence_count > 0 THEN 2 ELSE 0 END +
						CASE WHEN missing_evidence_count > 0 THEN 1 ELSE 0 END +
						CASE WHEN service_disrupted IS TRUE THEN 2 ELSE 0 END +
						CASE WHEN verification_status IN ('unverified', 'disputed') THEN 2 ELSE 0 END
					)::int AS priority_score
				FROM per_incident
				ORDER BY priority_score DESC, exposed_record_count DESC NULLS LAST, incident_date DESC NULLS LAST, title ASC
				LIMIT 12
			`
		]);

		return {
			summary,
			byMonth: fillMonthlySeries(monthlyRows),
			byYear,
			recentWindows,
			bySector,
			byAttackType,
			byVictimType,
			bySeverity,
			byIncidentStatus,
			byAttacker,
			byActorType,
			byVerification,
			bySourceCategory,
			bySourcePurpose,
			bySourceConfidence,
			bySourceLanguage,
			topPublishers,
			byEvidenceBucket,
			evidencePerIncident,
			verificationEvidenceMatrix,
			timelineLag,
			byTimelineLagBucket,
			byChronologyEventType,
			verificationCoverage,
			sourceCoverage,
			evidenceStrength,
			impactSummary,
			exposedRecordBuckets,
			exposedDataTypes,
			affectedSystemTypes,
			sectorTypeMatrix,
			actorSectorMatrix,
			actorTypeIncidentTypeMatrix,
			topExposedIncidents,
			missingEvidenceItems,
			conflictingEvidenceItems,
			journalistRadar
		};
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load statistics from the database.');
	} finally {
		await sql.end({ timeout: 1 });
	}
};
