/**
 * Statistics aggregates, shared by the /statistics page load and the
 * /statistics/data JSON endpoint (which feeds the expanded-chart modal).
 *
 * Incident-scoped aggregates accept URL-backed filters. The optional date range
 * is applied to the incident's canonical date: COALESCE(primary_timeline_date,
 * attacker_claimed_at, publicly_reported_at). Other facets scope the incident
 * set by type, victim, attacker, evidence, verification, or impact conditions.
 * The KPI ledger follows the active scope; only the "recent windows" strip stays
 * relative to the present, while still honoring non-date facets.
 */
import { DATABASE_URL } from '$env/static/private';
import { error } from '@sveltejs/kit';
import postgres from 'postgres';

import { fieldRef, hashSource, translateRefs } from '$lib/server/translation';
import type { Lang } from '$lib/ui';

export type StatsRange = { from: string; to: string };
export type StatsRequirement =
	| 'official_response'
	| 'official_source'
	| 'archived_source'
	| 'high_confidence_source'
	| 'two_plus_sources'
	| 'service_disrupted'
	| 'exfiltration_claimed'
	| 'exfiltration_confirmed'
	| 'exposed_records';

export type StatsFilters = {
	range: StatsRange | null;
	type: string[];
	sector: string[];
	org: string[];
	actor: string[];
	actorType: string[];
	verification: string[];
	severity: string[];
	source: string[];
	sourceCount: string[];
	lag: string[];
	response: string[];
	responseDelay: string[];
	publisher: string[];
	evidence: string[];
	exposed: string[];
	dataType: string[];
	must: StatsRequirement[];
};

export type StatsFilterOptions = {
	types: string[];
	sectors: string[];
	orgTypes: string[];
	actors: string[];
	actorTypes: string[];
	verificationStatuses: string[];
	severityLevels: string[];
	sourceCategories: string[];
};

const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
const REQUIREMENTS = new Set<StatsRequirement>([
	'official_response',
	'official_source',
	'archived_source',
	'high_confidence_source',
	'two_plus_sources',
	'service_disrupted',
	'exfiltration_claimed',
	'exfiltration_confirmed',
	'exposed_records'
]);
const SOURCE_COUNT_BUCKETS = new Set(['0', '1', '2_3', '4_5', '6_plus']);
const LAG_BUCKETS = new Set(['before_claim', 'same_day', '1_7_days', '8_30_days', '31_plus_days']);
const RESPONSE_STATUSES = new Set(['responded', 'no_response', 'unknown']);
const EVIDENCE_FILTERS = new Set([
	'with_official_source',
	'strong_evidence_bundle',
	'two_plus_high_confidence',
	'actor_claim_no_official'
]);
const EXPOSED_BUCKETS = new Set(['under_100k', '100k_1m', '1m_10m', '10m_plus']);

/** Parse ?from=YYYY-MM-DD&to=YYYY-MM-DD; open ends are widened, reversed ends swapped. */
export function parseRange(params: URLSearchParams): StatsRange | null {
	const rawFrom = params.get('from') ?? '';
	const rawTo = params.get('to') ?? '';
	const from = DATE_RE.test(rawFrom) ? rawFrom : null;
	const to = DATE_RE.test(rawTo) ? rawTo : null;
	if (!from && !to) return null;
	const lo = from ?? '1970-01-01';
	const hi = to ?? '2100-12-31';
	return lo <= hi ? { from: lo, to: hi } : { from: hi, to: lo };
}

const toList = (value: string | null, max = 80) =>
	(value ?? '')
		.split(',')
		.map((v) => v.trim())
		.filter((v) => v !== '' && v !== 'all')
		.slice(0, max);

export function parseStatisticsFilters(params: URLSearchParams): StatsFilters {
	const must = toList(params.get('must'), 20).filter((value): value is StatsRequirement =>
		REQUIREMENTS.has(value as StatsRequirement)
	);
	const sourceCount = toList(params.get('source_count'), 10).filter((value) => SOURCE_COUNT_BUCKETS.has(value));
	const lag = toList(params.get('lag'), 10).filter((value) => LAG_BUCKETS.has(value));
	const response = toList(params.get('response'), 10).filter((value) => RESPONSE_STATUSES.has(value));
	const responseDelay = toList(params.get('response_delay'), 10).filter((value) => LAG_BUCKETS.has(value));
	const evidence = toList(params.get('evidence'), 10).filter((value) => EVIDENCE_FILTERS.has(value));
	const exposed = toList(params.get('exposed'), 10).filter((value) => EXPOSED_BUCKETS.has(value));

	return {
		range: parseRange(params),
		type: toList(params.get('type')),
		sector: toList(params.get('sector')),
		org: toList(params.get('org')),
		actor: toList(params.get('actor')),
		actorType: toList(params.get('actor_type')),
		verification: toList(params.get('verification')),
		severity: toList(params.get('severity')),
		source: toList(params.get('source')),
		sourceCount,
		lag,
		response,
		responseDelay,
		publisher: toList(params.get('publisher')),
		evidence,
		exposed,
		dataType: toList(params.get('data_type')),
		must
	};
}

type CountRow = { label: string; count: number };
type MonthRow = { year: number | null; month: number | null; count: number };
type MonthPoint = { year: number; month: number; count: number };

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

type ActorSectorRow = { actor: string; sector: string; count: number };
type SectorTypeRow = { sector: string; incident_type: string; count: number };
type TypeMonthRow = { year: number | null; month: number | null; type: string; count: number };
type SankeyTripleRow = { actor_type: string; sector: string; incident_type: string; count: number };
type OrgTypeRow = { org_type: string; incident_type: string; count: number };
type DelayByTypeRow = { type: string; days: number };
type OfficialResponseRow = { responded: number; no_response: number; unknown: number };
type ResponseDelayRow = { days: number };

type KpiMetric = 'incidents' | 'organizations' | 'actors' | 'exposed';
type KpiCountMetric = 'incidents' | 'organizations' | 'actors';
type KpiMonthlyRow = {
	year: number | null;
	month: number | null;
	incidents: number;
	organizations: number;
	actors: number;
};
type KpiDeltaRow = Record<KpiCountMetric, number>;
type ExposedMonthlyRow = { year: number | null; month: number | null; exposed: number };
type ExposedDeltaRow = { exposed: number };
type KpiTrend = { series: number[]; labels: { year: number; month: number }[]; delta: number };
type Sql = ReturnType<typeof postgres>;

export type StatisticsData = Awaited<ReturnType<typeof loadStatistics>>;

const MONTHS_WINDOW = 24;
const KPI_SPARK_MONTHS = 12;

// Build a fixed 12-month spine (ending this month) and project each metric onto
// it, filling gaps with 0, so every KPI sparkline has the same length and axis.
// The exposed-records metric is summed in its own query (no fan-out), so it is
// projected onto the same spine separately from the distinct-count metrics.
function buildKpiTrends(
	rows: KpiMonthlyRow[],
	delta: KpiDeltaRow | undefined,
	exposedRows: ExposedMonthlyRow[],
	exposedDelta: ExposedDeltaRow | undefined,
	endDate?: string
): Record<KpiMetric, KpiTrend> {
	const end = endDate ? new Date(`${endDate}T00:00:00Z`) : new Date();
	const endIdx = end.getUTCFullYear() * 12 + end.getUTCMonth();
	const startIdx = endIdx - (KPI_SPARK_MONTHS - 1);
	const idxOf = (y: number, m: number) => y * 12 + (m - 1);
	const projectOnSpine = (lookup: Map<number, number>) => {
		const series: number[] = [];
		const labels: { year: number; month: number }[] = [];
		for (let idx = startIdx; idx <= endIdx; idx++) {
			series.push(lookup.get(idx) ?? 0);
			labels.push({ year: Math.floor(idx / 12), month: (idx % 12) + 1 });
		}
		return { series, labels };
	};

	const countMetrics: KpiCountMetric[] = ['incidents', 'organizations', 'actors'];
	const trends = {} as Record<KpiMetric, KpiTrend>;
	for (const metric of countMetrics) {
		const lookup = new Map<number, number>();
		for (const row of rows) {
			if (row.year == null || row.month == null) continue;
			lookup.set(idxOf(row.year, row.month), Number(row[metric] ?? 0));
		}
		trends[metric] = { ...projectOnSpine(lookup), delta: Number(delta?.[metric] ?? 0) };
	}

	const exposedLookup = new Map<number, number>();
	for (const row of exposedRows) {
		if (row.year == null || row.month == null) continue;
		exposedLookup.set(idxOf(row.year, row.month), Number(row.exposed ?? 0));
	}
	trends.exposed = { ...projectOnSpine(exposedLookup), delta: Number(exposedDelta?.exposed ?? 0) };

	return trends;
}

function fillMonthlySeries(rows: MonthRow[], window: number): MonthPoint[] {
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

	return Number.isFinite(window) ? filled.slice(-window) : filled;
}

const hasStatsFilters = (filters: StatsFilters) =>
	Boolean(
		filters.range ||
			filters.type.length ||
			filters.sector.length ||
			filters.org.length ||
			filters.actor.length ||
			filters.actorType.length ||
			filters.verification.length ||
			filters.severity.length ||
			filters.source.length ||
			filters.sourceCount.length ||
			filters.lag.length ||
			filters.response.length ||
			filters.responseDelay.length ||
			filters.publisher.length ||
			filters.evidence.length ||
			filters.exposed.length ||
			filters.dataType.length ||
			filters.must.length
	);

async function loadStatsFilterOptions(sql: Sql): Promise<StatsFilterOptions> {
	const [
		types,
		sectors,
		orgTypes,
		actors,
		actorTypes,
		verificationStatuses,
		severityLevels,
		sourceCategories
	] = await Promise.all([
		sql<{ value: string }[]>`
			SELECT DISTINCT incident_type::text AS value
			FROM incidents
			WHERE incident_type IS NOT NULL
			ORDER BY value ASC
		`,
		sql<{ value: string }[]>`
			SELECT DISTINCT sector::text AS value
			FROM incident_victims
			WHERE sector IS NOT NULL
			ORDER BY value ASC
		`,
		sql<{ value: string }[]>`
			SELECT DISTINCT organization_type::text AS value
			FROM incident_victims
			WHERE organization_type IS NOT NULL
			ORDER BY value ASC
		`,
		sql<{ value: string }[]>`
			SELECT name AS value
			FROM incident_attackers
			WHERE name IS NOT NULL
				AND name <> ''
				AND lower(name) NOT IN ('unknown', 'unknown threat actor')
			GROUP BY name
			ORDER BY count(DISTINCT incident_id) DESC, name ASC
			LIMIT 80
		`,
		sql<{ value: string }[]>`
			SELECT DISTINCT COALESCE(a.actor_type::text, 'unknown') AS value
			FROM incident_attackers ia
			LEFT JOIN attackers a ON a.id = ia.attacker_id
			ORDER BY value ASC
		`,
		sql<{ value: string }[]>`
			SELECT DISTINCT verification_status::text AS value
			FROM incidents
			WHERE verification_status IS NOT NULL
			ORDER BY value ASC
		`,
		sql<{ value: string }[]>`
			SELECT DISTINCT COALESCE(i.impact_level::text, imp.victim_risk_rating::text, 'unknown') AS value
			FROM incidents i
			LEFT JOIN incident_impacts imp ON imp.incident_id = i.id
			ORDER BY value ASC
		`,
		sql<{ value: string }[]>`
			SELECT DISTINCT COALESCE(source_category::text, 'unknown') AS value
			FROM incident_evidence_sources
			ORDER BY value ASC
		`
	]);

	return {
		types: types.map((row) => row.value),
		sectors: sectors.map((row) => row.value),
		orgTypes: orgTypes.map((row) => row.value),
		actors: actors.map((row) => row.value),
		actorTypes: actorTypes.map((row) => row.value),
		verificationStatuses: verificationStatuses.map((row) => row.value),
		severityLevels: severityLevels.map((row) => row.value),
		sourceCategories: sourceCategories.map((row) => row.value)
	};
}

export async function loadStatistics(filters: StatsFilters, lang: Lang = 'es') {
	if (!DATABASE_URL) {
		error(500, 'DATABASE_URL is not configured.');
	}

	const sql = postgres(DATABASE_URL, { max: 1 });
	const range = filters.range;
	const scoped = hasStatsFilters(filters);

	// Scope a query to incidents whose canonical date falls inside the range.
	// `idExpr` is a code-controlled column path (never user input), so unsafe()
	// only splices the identifier; the range bounds stay parameterized.
	const dateScope = (idExpr: string) =>
		range
			? sql`AND EXISTS (
					SELECT 1 FROM incident_date_summaries rng
					WHERE rng.incident_id = ${sql.unsafe(idExpr)}
						AND COALESCE(rng.primary_timeline_date, rng.attacker_claimed_at, rng.publicly_reported_at)
							BETWEEN ${range.from}::date AND ${range.to}::date
				)`
			: sql``;
	const facetScope = (idExpr: string) => {
		const id = sql.unsafe(idExpr);
		return sql`
			${
				filters.type.length
					? sql`AND EXISTS (
						SELECT 1 FROM incidents ft
						WHERE ft.id = ${id} AND ft.incident_type::text = ANY(${filters.type})
					)`
					: sql``
			}
			${
				filters.verification.length
					? sql`AND EXISTS (
						SELECT 1 FROM incidents fv
						WHERE fv.id = ${id} AND fv.verification_status::text = ANY(${filters.verification})
					)`
					: sql``
			}
			${
				filters.severity.length
					? sql`AND EXISTS (
						SELECT 1
						FROM incidents fs
						LEFT JOIN incident_impacts fsi ON fsi.incident_id = fs.id
						WHERE fs.id = ${id}
							AND COALESCE(fs.impact_level::text, fsi.victim_risk_rating::text, 'unknown') = ANY(${filters.severity})
					)`
					: sql``
			}
			${
				filters.sector.length
					? sql`AND EXISTS (
						SELECT 1 FROM incident_victims fsec
						WHERE fsec.incident_id = ${id}
							AND COALESCE(fsec.sector::text, 'unknown') = ANY(${filters.sector})
					)`
					: sql``
			}
			${
				filters.org.length
					? sql`AND EXISTS (
						SELECT 1 FROM incident_victims forg
						WHERE forg.incident_id = ${id}
							AND COALESCE(forg.organization_type::text, 'unknown') = ANY(${filters.org})
					)`
					: sql``
			}
			${
				filters.actor.length
					? sql`AND EXISTS (
						SELECT 1 FROM incident_attackers factor
						WHERE factor.incident_id = ${id} AND factor.name = ANY(${filters.actor})
					)`
					: sql``
			}
			${
				filters.actorType.length
					? sql`AND EXISTS (
						SELECT 1
						FROM incident_attackers fat
						LEFT JOIN attackers fat_actor ON fat_actor.id = fat.attacker_id
						WHERE fat.incident_id = ${id}
							AND COALESCE(fat_actor.actor_type::text, 'unknown') = ANY(${filters.actorType})
					)`
					: sql``
			}
			${
				filters.source.length
					? sql`AND EXISTS (
						SELECT 1 FROM incident_evidence_sources fsrc
						WHERE fsrc.incident_id = ${id}
							AND COALESCE(fsrc.source_category::text, 'unknown') = ANY(${filters.source})
					)`
					: sql``
			}
			${
				filters.sourceCount.length
					? sql`AND (
						SELECT CASE
							WHEN count(*) = 0 THEN '0'
							WHEN count(*) = 1 THEN '1'
							WHEN count(*) BETWEEN 2 AND 3 THEN '2_3'
							WHEN count(*) BETWEEN 4 AND 5 THEN '4_5'
							ELSE '6_plus'
						END
						FROM incident_evidence_sources fcnt
						WHERE fcnt.incident_id = ${id}
					) = ANY(${filters.sourceCount})`
					: sql``
			}
			${
				filters.lag.length
					? sql`AND EXISTS (
						SELECT 1
						FROM incident_date_summaries flag
						WHERE flag.incident_id = ${id}
							AND flag.attacker_claimed_at IS NOT NULL
							AND flag.publicly_reported_at IS NOT NULL
							AND CASE
								WHEN flag.publicly_reported_at - flag.attacker_claimed_at < 0 THEN 'before_claim'
								WHEN flag.publicly_reported_at - flag.attacker_claimed_at = 0 THEN 'same_day'
								WHEN flag.publicly_reported_at - flag.attacker_claimed_at BETWEEN 1 AND 7 THEN '1_7_days'
								WHEN flag.publicly_reported_at - flag.attacker_claimed_at BETWEEN 8 AND 30 THEN '8_30_days'
								ELSE '31_plus_days'
							END = ANY(${filters.lag})
					)`
					: sql``
			}
			${
				filters.response.length
					? sql`AND EXISTS (
						SELECT 1
						FROM incident_verifications fresp
						WHERE fresp.incident_id = ${id}
							AND CASE
								WHEN fresp.has_official_statement IS TRUE THEN 'responded'
								WHEN fresp.has_official_statement IS FALSE THEN 'no_response'
								ELSE 'unknown'
							END = ANY(${filters.response})
					)`
					: sql``
			}
			${
				filters.responseDelay.length
					? sql`AND EXISTS (
						SELECT 1
						FROM incident_date_summaries frd
						JOIN (
							SELECT incident_id, min(published_at) AS responded_at
							FROM incident_evidence_sources
							WHERE source_category = 'official_statement' AND published_at IS NOT NULL
							GROUP BY incident_id
						) fro ON fro.incident_id = frd.incident_id
						WHERE frd.incident_id = ${id}
							AND COALESCE(frd.publicly_reported_at, frd.primary_timeline_date) IS NOT NULL
							AND fro.responded_at - COALESCE(frd.publicly_reported_at, frd.primary_timeline_date) >= 0
							AND CASE
								WHEN fro.responded_at - COALESCE(frd.publicly_reported_at, frd.primary_timeline_date) = 0 THEN 'same_day'
								WHEN fro.responded_at - COALESCE(frd.publicly_reported_at, frd.primary_timeline_date) BETWEEN 1 AND 7 THEN '1_7_days'
								WHEN fro.responded_at - COALESCE(frd.publicly_reported_at, frd.primary_timeline_date) BETWEEN 8 AND 30 THEN '8_30_days'
								ELSE '31_plus_days'
							END = ANY(${filters.responseDelay})
					)`
					: sql``
			}
			${
				filters.publisher.length
					? sql`AND EXISTS (
						SELECT 1
						FROM incident_evidence_sources fpub
						WHERE fpub.incident_id = ${id}
							AND lower(regexp_replace(COALESCE(NULLIF(fpub.publisher_name, ''), 'unknown'), '^www\\.', '')) = ANY(${filters.publisher})
					)`
					: sql``
			}
			${
				filters.evidence.length
					? sql`AND EXISTS (
						SELECT 1
						FROM (
							SELECT
								count(*)::int AS source_count,
								count(*) FILTER (WHERE fev.confidence_level = 'high')::int AS high_sources,
								count(*) FILTER (WHERE fev.source_category = 'official_statement')::int AS official_sources,
								count(*) FILTER (WHERE fev.source_category = 'threat_actor_claim')::int AS actor_claim_sources
							FROM incident_evidence_sources fev
							WHERE fev.incident_id = ${id}
						) ev
						WHERE ('with_official_source' = ANY(${filters.evidence}) AND ev.official_sources >= 1)
							OR ('strong_evidence_bundle' = ANY(${filters.evidence}) AND ev.source_count >= 4 AND ev.high_sources >= 2)
							OR ('two_plus_high_confidence' = ANY(${filters.evidence}) AND ev.high_sources >= 2)
							OR ('actor_claim_no_official' = ANY(${filters.evidence}) AND ev.actor_claim_sources >= 1 AND ev.official_sources = 0)
					)`
					: sql``
			}
			${
				filters.exposed.length
					? sql`AND EXISTS (
						SELECT 1
						FROM incident_impacts fexp
						WHERE fexp.incident_id = ${id}
							AND fexp.exposed_record_count IS NOT NULL
							AND CASE
								WHEN fexp.exposed_record_count < 100000 THEN 'under_100k'
								WHEN fexp.exposed_record_count < 1000000 THEN '100k_1m'
								WHEN fexp.exposed_record_count < 10000000 THEN '1m_10m'
								ELSE '10m_plus'
							END = ANY(${filters.exposed})
					)`
					: sql``
			}
			${
				filters.dataType.length
					? sql`AND EXISTS (
						SELECT 1
						FROM incident_impacts fdt,
							jsonb_array_elements_text(CASE WHEN jsonb_typeof(fdt.exposed_data_types) = 'array' THEN fdt.exposed_data_types ELSE '[]'::jsonb END) AS value
						WHERE fdt.incident_id = ${id}
							AND value = ANY(${filters.dataType})
					)`
					: sql``
			}
			${
				filters.must.includes('official_response')
					? sql`AND EXISTS (
						SELECT 1 FROM incident_verifications fr
						WHERE fr.incident_id = ${id} AND fr.has_official_statement IS TRUE
					)`
					: sql``
			}
			${
				filters.must.includes('official_source')
					? sql`AND EXISTS (
						SELECT 1 FROM incident_evidence_sources fos
						WHERE fos.incident_id = ${id} AND fos.source_category = 'official_statement'
					)`
					: sql``
			}
			${
				filters.must.includes('archived_source')
					? sql`AND EXISTS (
						SELECT 1 FROM incident_evidence_sources far
						WHERE far.incident_id = ${id} AND far.archived_url IS NOT NULL AND far.archived_url <> ''
					)`
					: sql``
			}
			${
				filters.must.includes('high_confidence_source')
					? sql`AND EXISTS (
						SELECT 1 FROM incident_evidence_sources fhc
						WHERE fhc.incident_id = ${id} AND fhc.confidence_level = 'high'
					)`
					: sql``
			}
			${
				filters.must.includes('two_plus_sources')
					? sql`AND (
						SELECT count(*)
						FROM incident_evidence_sources ftps
						WHERE ftps.incident_id = ${id}
					) >= 2`
					: sql``
			}
			${
				filters.must.includes('service_disrupted')
					? sql`AND EXISTS (
						SELECT 1 FROM incident_impacts fim
						WHERE fim.incident_id = ${id} AND fim.service_disrupted IS TRUE
					)`
					: sql``
			}
			${
				filters.must.includes('exfiltration_claimed')
					? sql`AND EXISTS (
						SELECT 1 FROM incident_impacts fim
						WHERE fim.incident_id = ${id} AND fim.exfiltration_claimed IS TRUE
					)`
					: sql``
			}
			${
				filters.must.includes('exfiltration_confirmed')
					? sql`AND EXISTS (
						SELECT 1 FROM incident_impacts fim
						WHERE fim.incident_id = ${id} AND fim.exfiltration_confirmed IS TRUE
					)`
					: sql``
			}
			${
				filters.must.includes('exposed_records')
					? sql`AND EXISTS (
						SELECT 1 FROM incident_impacts fim
						WHERE fim.incident_id = ${id} AND fim.exposed_record_count IS NOT NULL
					)`
					: sql``
			}
		`;
	};
	const scope = (idExpr: string) => sql`${dateScope(idExpr)} ${facetScope(idExpr)}`;

	// KPI windows anchor to the range's end (or today without a range): the
	// sparkline spans the 12 months up to that end, the delta its last 30 days.
	// Both clamp to the range start so nothing outside the filter leaks in.
	// One-sided ranges widen the open end to 2100, so the anchor itself clamps
	// to today — otherwise the spine would sit in an empty future.
	const todayIso = new Date().toISOString().slice(0, 10);
	const anchorTo = range ? (range.to < todayIso ? range.to : todayIso) : null;
	const kpiMonthlyWindow = () =>
		range && anchorTo
			? sql`COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)
					BETWEEN greatest(${range.from}::date, (date_trunc('month', ${anchorTo}::date) - interval '11 months')::date)
					AND ${anchorTo}::date`
			: sql`COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)
					>= date_trunc('month', current_date) - interval '11 months'`;
	const kpiDeltaWindow = () =>
		range && anchorTo
			? sql`COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)
					BETWEEN greatest(${range.from}::date, (${anchorTo}::date - interval '30 days')::date)
					AND ${anchorTo}::date`
			: sql`COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)
					>= current_date - interval '30 days'`;

	try {
		const [
			[summary],
			monthlyRows,
			recentWindows,
			bySector,
			byAttackType,
			bySeverity,
			byAttacker,
			topPublishers,
			byEvidenceBucket,
			[evidencePerIncident],
			[timelineLag],
			byTimelineLagBucket,
			[sourceCoverage],
			[evidenceStrength],
			[impactSummary],
			exposedRecordBuckets,
			exposedDataTypes,
			sectorTypeMatrix,
			actorSectorMatrix,
			typesByMonth,
			sankeyTriples,
			orgTypeMatrix,
			reportingDelays,
			[officialResponse],
			responseDelays,
			kpiMonthly,
			[kpiDelta],
			exposedMonthly,
			[exposedDelta],
			filterOptions
		] = await Promise.all([
			// Unfiltered, the totals read the entity tables (the registry's full
			// ledger); under a range they count entities involved in the scoped
			// incidents, so the KPI cards follow the filter.
			scoped
				? sql<SummaryRow[]>`
					SELECT
						(SELECT count(*)::int FROM incidents i WHERE true ${scope('i.id')}) AS total_incidents,
						(SELECT count(DISTINCT v.name)::int FROM incident_victims v WHERE true ${scope('v.incident_id')}) AS total_victims,
						(SELECT count(DISTINCT a.name)::int FROM incident_attackers a
							WHERE a.name IS NOT NULL AND a.name <> '' ${scope('a.incident_id')}) AS total_attackers,
						(SELECT count(*)::int FROM incident_evidence_sources s WHERE true ${scope('s.incident_id')}) AS total_sources,
						(SELECT count(*)::int FROM incident_chronology_events e WHERE true ${scope('e.incident_id')}) AS total_events,
						count(*) FILTER (WHERE verification_status = 'verified')::int AS verified_incidents,
						count(*) FILTER (WHERE verification_status = 'partially_verified')::int AS partially_verified_incidents,
						count(*) FILTER (WHERE verification_status = 'unverified')::int AS unverified_incidents,
						count(*) FILTER (WHERE verification_status = 'disputed')::int AS disputed_incidents
					FROM incidents
					WHERE true ${scope('incidents.id')}
				`
				: sql<SummaryRow[]>`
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
					${scope('i.id')}
				GROUP BY year, month
				ORDER BY year ASC, month ASC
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
				LEFT JOIN incidents i ON true ${facetScope('i.id')}
				LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
				GROUP BY w.label, w.days
				ORDER BY w.days ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(v.sector::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM incidents i
				LEFT JOIN incident_victims v ON v.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(i.incident_type::text, 'unknown') AS label, count(*)::int AS count
				FROM incidents i
				WHERE true ${scope('i.id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT COALESCE(i.impact_level::text, imp.victim_risk_rating::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM incidents i
				LEFT JOIN incident_impacts imp ON imp.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			sql<CountRow[]>`
				SELECT a.name AS label, count(DISTINCT a.incident_id)::int AS count
				FROM incident_attackers a
				WHERE a.name IS NOT NULL
					AND a.name <> ''
					AND lower(a.name) NOT IN ('unknown', 'unknown threat actor')
					${scope('a.incident_id')}
				GROUP BY a.name
				ORDER BY count DESC, a.name ASC
				LIMIT 12
			`,
			sql<CountRow[]>`
				WITH normalized AS (
					SELECT
						lower(regexp_replace(COALESCE(NULLIF(publisher_name, ''), 'unknown'), '^www\\.', '')) AS key,
						COALESCE(NULLIF(publisher_name, ''), 'unknown') AS display
					FROM incident_evidence_sources
					WHERE true ${scope('incident_evidence_sources.incident_id')}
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
					WHERE true ${scope('i.id')}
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
					WHERE true ${scope('i.id')}
					GROUP BY i.id
				)
				SELECT
					COALESCE(min(evidence_count), 0)::int AS min,
					COALESCE(max(evidence_count), 0)::int AS max,
					COALESCE(round(avg(evidence_count)::numeric, 2), 0)::text AS avg,
					count(*) FILTER (WHERE evidence_count = 0)::int AS zero,
					count(*) FILTER (WHERE evidence_count = 1)::int AS one,
					count(*) FILTER (WHERE evidence_count BETWEEN 2 AND 3)::int AS two_to_three,
					count(*) FILTER (WHERE evidence_count >= 4)::int AS four_plus
				FROM counts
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
					${scope('incident_date_summaries.incident_id')}
			`,
			sql<CountRow[]>`
				WITH lags AS (
					SELECT publicly_reported_at - attacker_claimed_at AS days
					FROM incident_date_summaries
					WHERE attacker_claimed_at IS NOT NULL AND publicly_reported_at IS NOT NULL
						${scope('incident_date_summaries.incident_id')}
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
				WHERE true ${scope('incident_evidence_sources.incident_id')}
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
					WHERE true ${scope('i.id')}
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
				WHERE true ${scope('incident_impacts.incident_id')}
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
						${scope('incident_impacts.incident_id')}
				)
				SELECT label, count(*)::int AS count
				FROM buckets
				GROUP BY label, sort_key
				ORDER BY sort_key ASC
			`,
			sql<CountRow[]>`
				SELECT value AS label, count(*)::int AS count
				FROM incident_impacts, jsonb_array_elements_text(CASE WHEN jsonb_typeof(exposed_data_types) = 'array' THEN exposed_data_types ELSE '[]'::jsonb END) AS value
				WHERE true ${scope('incident_impacts.incident_id')}
				GROUP BY value
				ORDER BY count DESC, value ASC
				LIMIT 15
			`,
			sql<SectorTypeRow[]>`
				SELECT COALESCE(v.sector::text, 'unknown') AS sector, COALESCE(i.incident_type::text, 'unknown') AS incident_type, count(DISTINCT i.id)::int AS count
				FROM incidents i
				LEFT JOIN incident_victims v ON v.incident_id = i.id
				WHERE true ${scope('i.id')}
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
					${scope('i.id')}
				GROUP BY actor, sector
				ORDER BY count DESC, actor ASC, sector ASC
				LIMIT 40
			`,
			sql<TypeMonthRow[]>`
				SELECT
					EXTRACT(YEAR FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int AS year,
					EXTRACT(MONTH FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int AS month,
					COALESCE(i.incident_type::text, 'unknown') AS type,
					count(DISTINCT i.id)::int AS count
				FROM incidents i
				LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
				WHERE COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) IS NOT NULL
					${scope('i.id')}
				GROUP BY year, month, type
				ORDER BY year ASC, month ASC
			`,
			sql<SankeyTripleRow[]>`
				SELECT
					COALESCE(at.actor_type::text, 'unknown') AS actor_type,
					COALESCE(v.sector::text, 'unknown') AS sector,
					COALESCE(i.incident_type::text, 'unknown') AS incident_type,
					count(DISTINCT i.id)::int AS count
				FROM incidents i
				JOIN incident_attackers ia ON ia.incident_id = i.id
				LEFT JOIN attackers at ON at.id = ia.attacker_id
				JOIN incident_victims v ON v.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY actor_type, sector, incident_type
				ORDER BY count DESC
			`,
			sql<OrgTypeRow[]>`
				SELECT COALESCE(v.organization_type::text, 'unknown') AS org_type, COALESCE(i.incident_type::text, 'unknown') AS incident_type, count(DISTINCT i.id)::int AS count
				FROM incidents i
				LEFT JOIN incident_victims v ON v.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY org_type, incident_type
				ORDER BY count DESC, org_type ASC, incident_type ASC
			`,
			sql<DelayByTypeRow[]>`
				SELECT
					COALESCE(i.incident_type::text, 'unknown') AS type,
					(d.publicly_reported_at - d.primary_timeline_date)::int AS days
				FROM incidents i
				JOIN incident_date_summaries d ON d.incident_id = i.id
				WHERE d.primary_timeline_date IS NOT NULL
					AND d.publicly_reported_at IS NOT NULL
					AND d.publicly_reported_at - d.primary_timeline_date >= 0
					${scope('i.id')}
			`,
			sql<OfficialResponseRow[]>`
				SELECT
					count(*) FILTER (WHERE has_official_statement IS TRUE)::int AS responded,
					count(*) FILTER (WHERE has_official_statement IS FALSE)::int AS no_response,
					count(*) FILTER (WHERE has_official_statement IS NULL)::int AS unknown
				FROM incident_verifications
				WHERE true ${scope('incident_verifications.incident_id')}
			`,
			sql<ResponseDelayRow[]>`
				WITH official AS (
					SELECT incident_id, min(published_at) AS responded_at
					FROM incident_evidence_sources
					WHERE source_category = 'official_statement' AND published_at IS NOT NULL
					GROUP BY incident_id
				)
				SELECT (o.responded_at - COALESCE(d.publicly_reported_at, d.primary_timeline_date))::int AS days
				FROM official o
				JOIN incident_date_summaries d ON d.incident_id = o.incident_id
				WHERE COALESCE(d.publicly_reported_at, d.primary_timeline_date) IS NOT NULL
					AND o.responded_at - COALESCE(d.publicly_reported_at, d.primary_timeline_date) >= 0
					${scope('o.incident_id')}
			`,
			sql<KpiMonthlyRow[]>`
				WITH base AS (
					SELECT
						i.id AS incident_id,
						date_trunc('month', COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)) AS bucket
					FROM incidents i
					LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
					WHERE ${kpiMonthlyWindow()} ${facetScope('i.id')}
				)
				SELECT
					EXTRACT(YEAR FROM b.bucket)::int AS year,
					EXTRACT(MONTH FROM b.bucket)::int AS month,
					count(DISTINCT b.incident_id)::int AS incidents,
					count(DISTINCT v.name)::int AS organizations,
					count(DISTINCT a.name)::int AS actors
				FROM base b
				LEFT JOIN incident_victims v ON v.incident_id = b.incident_id
				LEFT JOIN incident_attackers a ON a.incident_id = b.incident_id AND a.name IS NOT NULL AND a.name <> ''
				GROUP BY b.bucket
				ORDER BY b.bucket ASC
			`,
			sql<KpiDeltaRow[]>`
				WITH base AS (
					SELECT i.id AS incident_id
					FROM incidents i
					LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
					WHERE ${kpiDeltaWindow()} ${facetScope('i.id')}
				)
				SELECT
					count(DISTINCT b.incident_id)::int AS incidents,
					count(DISTINCT v.name)::int AS organizations,
					count(DISTINCT a.name)::int AS actors
				FROM base b
				LEFT JOIN incident_victims v ON v.incident_id = b.incident_id
				LEFT JOIN incident_attackers a ON a.incident_id = b.incident_id AND a.name IS NOT NULL AND a.name <> ''
			`,
			sql<ExposedMonthlyRow[]>`
				WITH base AS (
					SELECT
						date_trunc('month', COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)) AS bucket,
						imp.exposed_record_count
					FROM incidents i
					LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
					LEFT JOIN incident_impacts imp ON imp.incident_id = i.id
					WHERE ${kpiMonthlyWindow()} ${facetScope('i.id')}
				)
				SELECT
					EXTRACT(YEAR FROM b.bucket)::int AS year,
					EXTRACT(MONTH FROM b.bucket)::int AS month,
					COALESCE(sum(b.exposed_record_count), 0)::float8 AS exposed
				FROM base b
				GROUP BY b.bucket
				ORDER BY b.bucket ASC
			`,
			sql<ExposedDeltaRow[]>`
				SELECT COALESCE(sum(imp.exposed_record_count), 0)::float8 AS exposed
				FROM incidents i
				LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
				LEFT JOIN incident_impacts imp ON imp.incident_id = i.id
				WHERE ${kpiDeltaWindow()} ${facetScope('i.id')}
			`,
			loadStatsFilterOptions(sql)
		]);

		await translateRefs(
			lang,
			exposedDataTypes.map((row) =>
				fieldRef(row, 'label', {
					context: 'Exposed data type statistics label',
					recordType: 'term',
					recordId: 'exposed_data_types',
					fieldName: hashSource(row.label)
				})
			)
		);

		return {
			summary,
			// A custom range shows its full span; the default view keeps the
			// last-24-months window so the stream stays readable.
			byMonth: fillMonthlySeries(monthlyRows, range ? Infinity : MONTHS_WINDOW),
			recentWindows,
			bySector,
			byAttackType,
			bySeverity,
			byAttacker,
			topPublishers,
			byEvidenceBucket,
			evidencePerIncident,
			timelineLag,
			byTimelineLagBucket,
			sourceCoverage,
			evidenceStrength,
			impactSummary,
			exposedRecordBuckets,
			exposedDataTypes,
			sectorTypeMatrix,
			actorSectorMatrix,
			typesByMonth,
			sankeyTriples,
			orgTypeMatrix,
			reportingDelays,
			officialResponse,
			responseDelays: responseDelays.map((r) => r.days),
			kpiTrends: buildKpiTrends(kpiMonthly, kpiDelta, exposedMonthly, exposedDelta, anchorTo ?? undefined),
			filterOptions
		};
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load statistics from the database.');
	} finally {
		await sql.end({ timeout: 1 });
	}
}
