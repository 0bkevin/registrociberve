/**
 * Statistics aggregates, shared by the /estadisticas page load and the
 * /estadisticas/datos JSON endpoint (which feeds the expanded-chart modal).
 *
 * Incident-scoped aggregates accept URL-backed filters. The optional date range
 * is applied to the incident's canonical date: COALESCE(primary_timeline_date,
 * attacker_claimed_at, publicly_reported_at). Other facets scope the incident
 * set by type, affected asset, ATT&CK tactic or technique, victim, attacker,
 * evidence, or impact conditions.
 * The KPI ledger follows the active scope; only the "recent windows" strip stays
 * relative to the present, while still honoring non-date facets.
 */
import { error } from '@sveltejs/kit';

import { createDb, dbSql as sql } from '$lib/server/db';
import type {
	RegistryActor,
	RegistryEvidence,
	RegistryIncident,
	RegistryPublisher,
	VisualDataset
} from '$lib/landing/types';
import { fieldRef, hashSource, translateRefs } from '$lib/server/translation';
import { ATTACK_TACTICS } from '$lib/taxonomy/crosswalks';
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
	level: string[];
	asset: string[];
	tactic: string[];
	technique: string[];
	sector: string[];
	org: string[];
	victim: string[];
	criticality: string[];
	publicService: string[];
	actor: string[];
	actorType: string[];
	motivation: string[];
	attributionConfidence: string[];
	scope: string[];
	source: string[];
	sourceCount: string[];
	lag: string[];
	response: string[];
	responseDelay: string[];
	publisher: string[];
	evidence: string[];
	exposed: string[];
	dataType: string[];
	impactDim: string[];
	must: StatsRequirement[];
};

export type StatsFilterOptions = {
	types: string[];
	evidenceLevels: string[];
	assetTypes: string[];
	tactics: string[];
	techniques: { value: string; label: string }[];
	sectors: string[];
	orgTypes: string[];
	victims: string[];
	criticalities: string[];
	actors: string[];
	actorTypes: string[];
	motivations: string[];
	attributionConfidences: string[];
	affectedScopes: string[];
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
const PUBLIC_SERVICE_BUCKETS = new Set(['yes', 'no']);
const EVIDENCE_FILTERS = new Set([
	'with_official_source',
	'strong_evidence_bundle',
	'two_plus_high_confidence',
	'actor_claim_no_official'
]);
const EVIDENCE_LEVELS = new Set(['confirmed', 'corroborated', 'claimed', 'disputed']);
const ASSET_TYPES = new Set([
	'website',
	'database',
	'internal_system',
	'email',
	'social_account',
	'user_device',
	'network_infrastructure',
	'ot_ics',
	'cloud_hosting',
	'documents',
	'people',
	'unknown'
]);
const EXPOSED_BUCKETS = new Set(['under_100k', '100k_1m', '1m_10m', '10m_plus']);
const IMPACT_DIMENSIONS = new Set([
	'confidentiality',
	'integrity',
	'availability',
	'data',
	'people',
	'systems',
	'money',
	'service_availability'
]);
const ATTACK_TACTIC_NAMES = new Set<string>(ATTACK_TACTICS.map((tactic) => tactic.shortname));
const ATTACK_ID_RE = /^T\d{4}(\.\d{3})?$/;

/** Parse ?from=YYYY-MM-DD&to=YYYY-MM-DD; open ends are widened, reversed ends swapped. */
function parseRange(params: URLSearchParams): StatsRange | null {
	const rawFrom = params.get('from') ?? '';
	const rawTo = params.get('to') ?? '';
	const from = DATE_RE.test(rawFrom) ? rawFrom : null;
	const to = DATE_RE.test(rawTo) ? rawTo : null;
	if (!from && !to) return null;
	const lo = from ?? '1970-01-01';
	const hi = to ?? '2100-12-31';
	return lo <= hi ? { from: lo, to: hi } : { from: hi, to: lo };
}

const toList = (value: string | null, max = 80) => [
	...new Set(
		(value ?? '')
			.split(',')
			.map((v) => v.trim())
			.filter((v) => v !== '' && v !== 'all')
	)
].slice(0, max);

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
	const publicService = toList(params.get('public_service'), 4).filter((value) =>
		PUBLIC_SERVICE_BUCKETS.has(value)
	);
	const impactDim = toList(params.get('impact_dim'), 10).filter((value) => IMPACT_DIMENSIONS.has(value));

	return {
		range: parseRange(params),
		type: toList(params.get('type')),
		level: toList(params.get('level'), 4).filter((value) => EVIDENCE_LEVELS.has(value)),
		asset: [
			...new Set(
				toList(params.get('asset'), 12)
					.map((value) => value.toLowerCase())
					.filter((value) => ASSET_TYPES.has(value))
			)
		],
		tactic: [
			...new Set(
				toList(params.get('tactic'), 15)
					.map((value) => value.toLowerCase())
					.filter((value) => ATTACK_TACTIC_NAMES.has(value))
			)
		],
		technique: [
			...new Set(
				toList(params.get('technique'), 40)
					.map((value) => value.toUpperCase())
					.filter((value) => ATTACK_ID_RE.test(value))
			)
		],
		sector: toList(params.get('sector')),
		org: toList(params.get('org')),
		victim: toList(params.get('victim')),
		criticality: toList(params.get('criticality')),
		publicService,
		actor: toList(params.get('actor')),
		actorType: toList(params.get('actor_type')),
		motivation: toList(params.get('motivation')),
		attributionConfidence: toList(params.get('attribution_confidence')),
		scope: toList(params.get('scope')),
		source: toList(params.get('source')),
		sourceCount,
		lag,
		response,
		responseDelay,
		publisher: toList(params.get('publisher')),
		evidence,
		exposed,
		dataType: toList(params.get('data_type')),
		impactDim,
		must
	};
}

type CountRow = { label: string; count: number };
type TechniqueRow = { attack_id: string; attack_name: string; count: number };
type AttackCoverageRow = { with_technique: number };
type MonthRow = { year: number | null; month: number | null; count: number };
type MonthPoint = { year: number; month: number; count: number };

type SummaryRow = {
	total_incidents: number;
	total_victims: number;
	total_attackers: number;
	total_sources: number;
	total_events: number;
};

type TrendWindowRow = {
	label: string;
	incidents: number;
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

type PublicServiceExposureRow = {
	public_service_incidents: number;
	other_incidents: number;
	total_incidents: number;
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

type DbConnection = ReturnType<typeof createDb>;
type QueryTag = <TRows extends Record<string, unknown>[]>(
	strings: TemplateStringsArray,
	...params: unknown[]
) => Promise<TRows>;

const createQuery =
	(db: DbConnection['db']): QueryTag =>
	<TRows extends Record<string, unknown>[]>(strings: TemplateStringsArray, ...params: unknown[]) =>
		db.execute<TRows[number]>(sql(strings, ...params)) as unknown as Promise<TRows>;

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

/** Trim per-type monthly rows to the trailing `window` distinct months, matching fillMonthlySeries. */
function windowTypesByMonth<T extends { year: number | null; month: number | null }>(
	rows: T[],
	window: number
): T[] {
	const keys = [
		...new Set(
			rows
				.filter((r) => r.year != null && r.month != null)
				.map((r) => (r.year as number) * 12 + ((r.month as number) - 1))
		)
	].sort((a, b) => a - b);
	if (keys.length <= window) return rows;
	const cutoff = keys[keys.length - window];
	return rows.filter(
		(r) => r.year != null && r.month != null && r.year * 12 + (r.month - 1) >= cutoff
	);
}

const hasStatsFilters = (filters: StatsFilters) =>
	Boolean(
		filters.range ||
			filters.type.length ||
			filters.level.length ||
			filters.asset.length ||
			filters.tactic.length ||
			filters.technique.length ||
			filters.sector.length ||
			filters.org.length ||
			filters.victim.length ||
			filters.criticality.length ||
			filters.publicService.length ||
			filters.actor.length ||
			filters.actorType.length ||
			filters.motivation.length ||
			filters.attributionConfidence.length ||
			filters.scope.length ||
			filters.source.length ||
			filters.sourceCount.length ||
			filters.lag.length ||
			filters.response.length ||
			filters.responseDelay.length ||
			filters.publisher.length ||
			filters.evidence.length ||
			filters.exposed.length ||
			filters.dataType.length ||
			filters.impactDim.length ||
			filters.must.length
	);

async function loadStatsFilterOptions(query: QueryTag): Promise<StatsFilterOptions> {
	const [
		types,
		evidenceLevels,
		assetTypes,
		tactics,
		techniques,
		sectors,
		orgTypes,
		victims,
		criticalities,
		actors,
		actorTypes,
		motivations,
		attributionConfidences,
		affectedScopes,
		sourceCategories
	] = await Promise.all([
		query<{ value: string }[]>`
			SELECT incident_type::text AS value
			FROM main_registry_incidents
			GROUP BY incident_type
			ORDER BY incident_type
		`,
		query<{ value: string }[]>`
			SELECT evidence_level::text AS value
			FROM main_registry_incidents
			GROUP BY evidence_level
			ORDER BY evidence_level
		`,
		query<{ value: string }[]>`
			SELECT asset_type::text AS value
			FROM registry_incident_assets
			WHERE is_primary
			GROUP BY asset_type
			ORDER BY count(*) DESC, value ASC
		`,
		query<{ value: string }[]>`
			SELECT DISTINCT tactic AS value
			FROM registry_incident_attack_techniques
			ORDER BY value ASC
		`,
		query<{ value: string; label: string }[]>`
			SELECT attack_id AS value, min(attack_name) AS label
			FROM registry_incident_attack_techniques
			GROUP BY attack_id
			ORDER BY count(DISTINCT incident_id) DESC, attack_id ASC
		`,
		query<{ value: string }[]>`
			SELECT DISTINCT sector::text AS value
			FROM registry_incident_victims
			WHERE sector IS NOT NULL
			ORDER BY value ASC
		`,
		query<{ value: string }[]>`
			SELECT DISTINCT organization_type::text AS value
			FROM registry_incident_victims
			WHERE organization_type IS NOT NULL
			ORDER BY value ASC
		`,
		query<{ value: string }[]>`
			SELECT name AS value
			FROM registry_incident_victims
			WHERE name IS NOT NULL AND name <> ''
			GROUP BY name
			ORDER BY count(DISTINCT incident_id) DESC, name ASC
			LIMIT 80
		`,
		query<{ value: string }[]>`
			SELECT DISTINCT COALESCE(criticality::text, 'unknown') AS value
			FROM registry_incident_victims
			ORDER BY value ASC
		`,
		query<{ value: string }[]>`
			SELECT name AS value
			FROM registry_incident_attackers
			WHERE name IS NOT NULL
				AND name <> ''
				AND lower(name) NOT IN ('unknown', 'unknown threat actor')
			GROUP BY name
			ORDER BY count(DISTINCT incident_id) DESC, name ASC
			LIMIT 80
		`,
		query<{ value: string }[]>`
			SELECT DISTINCT COALESCE(a.actor_type::text, 'unknown') AS value
			FROM registry_incident_attackers ia
			LEFT JOIN attackers a ON a.id = ia.attacker_id
			ORDER BY value ASC
		`,
		query<{ value: string }[]>`
			SELECT DISTINCT COALESCE(a.motivation::text, 'unknown') AS value
			FROM registry_incident_attackers ia
			LEFT JOIN attackers a ON a.id = ia.attacker_id
			ORDER BY value ASC
		`,
		query<{ value: string }[]>`
			SELECT DISTINCT COALESCE(attribution_confidence::text, 'unknown') AS value
			FROM registry_incident_attackers
			ORDER BY value ASC
		`,
		query<{ value: string }[]>`
			SELECT value
			FROM (
				SELECT
					COALESCE(affected_scope::text, 'unknown') AS value,
					CASE COALESCE(affected_scope::text, 'unknown')
						WHEN 'single_user' THEN 1
						WHEN 'multiple_users' THEN 2
						WHEN 'single_system' THEN 3
						WHEN 'multiple_systems' THEN 4
						WHEN 'organization' THEN 5
						WHEN 'sector' THEN 6
						WHEN 'cross_sector' THEN 7
						WHEN 'national' THEN 8
						ELSE 9
					END AS sort_key
				FROM registry_incident_severity_assessments
				GROUP BY value, sort_key
			) affected_scope_options
			ORDER BY sort_key ASC, value ASC
		`,
		query<{ value: string }[]>`
			SELECT DISTINCT COALESCE(source_category::text, 'unknown') AS value
			FROM registry_incident_evidence_sources
			ORDER BY value ASC
		`
	]);

	return {
		types: types.map((row) => row.value),
		evidenceLevels: evidenceLevels.map((row) => row.value),
		assetTypes: assetTypes.map((row) => row.value),
		// Matrix order (ATT&CK v20.1), not alphabetical.
		tactics: ATTACK_TACTICS.map((tactic) => tactic.shortname).filter((name) =>
			tactics.some((row) => row.value === name)
		),
		techniques,
		sectors: sectors.map((row) => row.value),
		orgTypes: orgTypes.map((row) => row.value),
		victims: victims.map((row) => row.value),
		criticalities: criticalities.map((row) => row.value),
		actors: actors.map((row) => row.value),
		actorTypes: actorTypes.map((row) => row.value),
		motivations: motivations.map((row) => row.value),
		attributionConfidences: attributionConfidences.map((row) => row.value),
		affectedScopes: affectedScopes.map((row) => row.value),
		sourceCategories: sourceCategories.map((row) => row.value)
	};
}

export async function loadStatistics(
	filters: StatsFilters,
	lang: Lang = 'es',
	platform?: App.Platform | null,
	options: { includeVisualDataset?: boolean } = {}
) {
	const connection = createDb(platform);
	const query = createQuery(connection.db);
	const range = filters.range;
	const scoped = hasStatsFilters(filters);
	const pgTextArrayLiteral = (values: string[]) =>
		`{${values.map((value) => `"${value.replace(/\\/g, '\\\\').replace(/"/g, '\\"')}"`).join(',')}}`;
	const textArray = (values: string[]) => sql`${pgTextArrayLiteral(values)}::text[]`;

	// Scope a query to incidents whose canonical date falls inside the range.
	// `idExpr` is a code-controlled column path (never user input), so raw()
	// only splices the identifier; the range bounds stay parameterized.
	const dateScope = (idExpr: string) =>
		range
			? sql`AND EXISTS (
					SELECT 1 FROM registry_incident_date_summaries rng
					WHERE rng.incident_id = ${sql.raw(idExpr)}
						AND COALESCE(rng.primary_timeline_date, rng.attacker_claimed_at, rng.publicly_reported_at)
							BETWEEN ${range.from}::date AND ${range.to}::date
				)`
			: sql``;
	const facetScope = (idExpr: string) => {
		const id = sql.raw(idExpr);
		return sql`
			${
				filters.type.length
					? sql`AND EXISTS (
						SELECT 1 FROM main_registry_incidents ft
						WHERE ft.id = ${id} AND ft.incident_type::text = ANY(${textArray(filters.type)})
					)`
					: sql``
			}
			${
				filters.level.length
					? sql`AND EXISTS (
						SELECT 1 FROM main_registry_incidents flevel
						WHERE flevel.id = ${id} AND flevel.evidence_level::text = ANY(${textArray(filters.level)})
					)`
					: sql``
			}
			${
				filters.asset.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_assets fasset
						WHERE fasset.incident_id = ${id}
							AND fasset.is_primary
							AND fasset.asset_type::text = ANY(${textArray(filters.asset)})
					)`
					: sql``
			}
			${
				filters.tactic.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_attack_techniques ftac
						WHERE ftac.incident_id = ${id} AND ftac.tactic = ANY(${textArray(filters.tactic)})
					)`
					: sql``
			}
			${
				filters.technique.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_attack_techniques ftech
						WHERE ftech.incident_id = ${id} AND ftech.attack_id = ANY(${textArray(filters.technique)})
					)`
					: sql``
			}
			${
				filters.sector.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_victims fsec
						WHERE fsec.incident_id = ${id}
							AND COALESCE(fsec.sector::text, 'unknown') = ANY(${textArray(filters.sector)})
					)`
					: sql``
			}
			${
				filters.org.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_victims forg
						WHERE forg.incident_id = ${id}
							AND COALESCE(forg.organization_type::text, 'unknown') = ANY(${textArray(filters.org)})
					)`
					: sql``
			}
			${
				filters.victim.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_victims fvictim
						WHERE fvictim.incident_id = ${id}
							AND fvictim.name = ANY(${textArray(filters.victim)})
					)`
					: sql``
			}
			${
				filters.criticality.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_victims fcrit
						WHERE fcrit.incident_id = ${id}
							AND COALESCE(fcrit.criticality::text, 'unknown') = ANY(${textArray(filters.criticality)})
					)`
					: sql``
			}
			${
				filters.publicService.length
					? sql`AND (
						SELECT CASE
							WHEN COALESCE(bool_or(fps.public_service IS TRUE), false) THEN 'yes'
							ELSE 'no'
						END
						FROM registry_incident_victims fps
						WHERE fps.incident_id = ${id}
					) = ANY(${textArray(filters.publicService)})`
					: sql``
			}
			${
				filters.actor.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_attackers factor
						WHERE factor.incident_id = ${id} AND factor.name = ANY(${textArray(filters.actor)})
					)`
					: sql``
			}
			${
				filters.actorType.length
					? sql`AND EXISTS (
						SELECT 1
						FROM registry_incident_attackers fat
						LEFT JOIN attackers fat_actor ON fat_actor.id = fat.attacker_id
						WHERE fat.incident_id = ${id}
							AND COALESCE(fat_actor.actor_type::text, 'unknown') = ANY(${textArray(filters.actorType)})
					)`
					: sql``
			}
			${
				filters.motivation.length
					? sql`AND EXISTS (
						SELECT 1
						FROM registry_incident_attackers fmot
						LEFT JOIN attackers fmot_actor ON fmot_actor.id = fmot.attacker_id
						WHERE fmot.incident_id = ${id}
							AND COALESCE(fmot_actor.motivation::text, 'unknown') = ANY(${textArray(filters.motivation)})
					)`
					: sql``
			}
			${
				filters.attributionConfidence.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_attackers faconf
						WHERE faconf.incident_id = ${id}
							AND COALESCE(faconf.attribution_confidence::text, 'unknown') = ANY(${textArray(filters.attributionConfidence)})
					)`
					: sql``
			}
			${
				filters.scope.length
					? sql`AND EXISTS (
						SELECT 1
						FROM registry_incident_severity_assessments fscope
						WHERE fscope.incident_id = ${id}
							AND COALESCE(fscope.affected_scope::text, 'unknown') = ANY(${textArray(filters.scope)})
					)`
					: sql``
			}
			${
				filters.source.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_evidence_sources fsrc
						WHERE fsrc.incident_id = ${id}
							AND COALESCE(fsrc.source_category::text, 'unknown') = ANY(${textArray(filters.source)})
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
						FROM registry_incident_evidence_sources fcnt
						WHERE fcnt.incident_id = ${id}
					) = ANY(${textArray(filters.sourceCount)})`
					: sql``
			}
			${
				filters.lag.length
					? sql`AND EXISTS (
						SELECT 1
						FROM registry_incident_date_summaries flag
						WHERE flag.incident_id = ${id}
							AND flag.attacker_claimed_at IS NOT NULL
							AND flag.publicly_reported_at IS NOT NULL
							AND CASE
								WHEN flag.publicly_reported_at - flag.attacker_claimed_at < 0 THEN 'before_claim'
								WHEN flag.publicly_reported_at - flag.attacker_claimed_at = 0 THEN 'same_day'
								WHEN flag.publicly_reported_at - flag.attacker_claimed_at BETWEEN 1 AND 7 THEN '1_7_days'
								WHEN flag.publicly_reported_at - flag.attacker_claimed_at BETWEEN 8 AND 30 THEN '8_30_days'
								ELSE '31_plus_days'
							END = ANY(${textArray(filters.lag)})
					)`
					: sql``
			}
			${
				filters.response.length
					? sql`AND COALESCE((
						SELECT CASE
							WHEN fresp.has_official_statement IS TRUE THEN 'responded'
							WHEN fresp.has_official_statement IS FALSE THEN 'no_response'
							ELSE 'unknown'
						END
						FROM registry_incident_verifications fresp
						WHERE fresp.incident_id = ${id}
					), 'unknown') = ANY(${textArray(filters.response)})`
					: sql``
			}
			${
				filters.responseDelay.length
					? sql`AND EXISTS (
						SELECT 1
						FROM registry_incident_date_summaries frd
						JOIN (
							SELECT incident_id, min(published_at) AS responded_at
							FROM registry_incident_evidence_sources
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
							END = ANY(${textArray(filters.responseDelay)})
					)`
					: sql``
			}
			${
				filters.publisher.length
					? sql`AND EXISTS (
						SELECT 1
						FROM registry_incident_evidence_sources fpub
						WHERE fpub.incident_id = ${id}
							AND lower(regexp_replace(COALESCE(NULLIF(fpub.publisher_name, ''), 'unknown'), '^www\\.', '')) = ANY(${textArray(filters.publisher)})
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
							FROM registry_incident_evidence_sources fev
							WHERE fev.incident_id = ${id}
						) ev
						WHERE ('with_official_source' = ANY(${textArray(filters.evidence)}) AND ev.official_sources >= 1)
							OR ('strong_evidence_bundle' = ANY(${textArray(filters.evidence)}) AND ev.source_count >= 4 AND ev.high_sources >= 2)
							OR ('two_plus_high_confidence' = ANY(${textArray(filters.evidence)}) AND ev.high_sources >= 2)
							OR ('actor_claim_no_official' = ANY(${textArray(filters.evidence)}) AND ev.actor_claim_sources >= 1 AND ev.official_sources = 0)
					)`
					: sql``
			}
			${
				filters.exposed.length
					? sql`AND EXISTS (
						SELECT 1
						FROM registry_incident_impacts fexp
						WHERE fexp.incident_id = ${id}
							AND fexp.exposed_record_count IS NOT NULL
							AND CASE
								WHEN fexp.exposed_record_count < 100000 THEN 'under_100k'
								WHEN fexp.exposed_record_count < 1000000 THEN '100k_1m'
								WHEN fexp.exposed_record_count < 10000000 THEN '1m_10m'
								ELSE '10m_plus'
							END = ANY(${textArray(filters.exposed)})
					)`
					: sql``
			}
			${
				filters.dataType.length
					? sql`AND EXISTS (
						SELECT 1
						FROM registry_incident_impacts fdt,
							jsonb_array_elements_text(CASE WHEN jsonb_typeof(fdt.exposed_data_types) = 'array' THEN fdt.exposed_data_types ELSE '[]'::jsonb END) AS value
						WHERE fdt.incident_id = ${id}
							AND value = ANY(${textArray(filters.dataType)})
					)`
					: sql``
			}
			${
				filters.impactDim.length
					? sql`AND EXISTS (
						SELECT 1
						FROM registry_incident_impacts fidim
						WHERE fidim.incident_id = ${id}
							AND (
								('confidentiality' = ANY(${textArray(filters.impactDim)}) AND fidim.confidentiality_impacted IS TRUE)
								OR ('integrity' = ANY(${textArray(filters.impactDim)}) AND fidim.integrity_impacted IS TRUE)
								OR ('availability' = ANY(${textArray(filters.impactDim)}) AND fidim.availability_impacted IS TRUE)
								OR ('data' = ANY(${textArray(filters.impactDim)}) AND fidim.data_impacted IS TRUE)
								OR ('people' = ANY(${textArray(filters.impactDim)}) AND fidim.people_impacted IS TRUE)
								OR ('systems' = ANY(${textArray(filters.impactDim)}) AND fidim.systems_impacted IS TRUE)
								OR ('money' = ANY(${textArray(filters.impactDim)}) AND fidim.money_impacted IS TRUE)
								OR ('service_availability' = ANY(${textArray(filters.impactDim)}) AND fidim.service_availability_impacted IS TRUE)
							)
					)`
					: sql``
			}
			${
				filters.must.includes('official_response')
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_verifications fr
						WHERE fr.incident_id = ${id} AND fr.has_official_statement IS TRUE
					)`
					: sql``
			}
			${
				filters.must.includes('official_source')
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_evidence_sources fos
						WHERE fos.incident_id = ${id} AND fos.source_category = 'official_statement'
					)`
					: sql``
			}
			${
				filters.must.includes('archived_source')
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_evidence_sources far
						WHERE far.incident_id = ${id} AND far.archived_url IS NOT NULL AND far.archived_url <> ''
					)`
					: sql``
			}
			${
				filters.must.includes('high_confidence_source')
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_evidence_sources fhc
						WHERE fhc.incident_id = ${id} AND fhc.confidence_level = 'high'
					)`
					: sql``
			}
			${
				filters.must.includes('two_plus_sources')
					? sql`AND (
						SELECT count(*)
						FROM registry_incident_evidence_sources ftps
						WHERE ftps.incident_id = ${id}
					) >= 2`
					: sql``
			}
			${
				filters.must.includes('service_disrupted')
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_impacts fim
						WHERE fim.incident_id = ${id} AND fim.service_disrupted IS TRUE
					)`
					: sql``
			}
			${
				filters.must.includes('exfiltration_claimed')
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_impacts fim
						WHERE fim.incident_id = ${id} AND fim.exfiltration_claimed IS TRUE
					)`
					: sql``
			}
			${
				filters.must.includes('exfiltration_confirmed')
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_impacts fim
						WHERE fim.incident_id = ${id} AND fim.exfiltration_confirmed IS TRUE
					)`
					: sql``
			}
			${
				filters.must.includes('exposed_records')
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_impacts fim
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
			byEvidenceLevel,
			byPrimaryAsset,
			byAttackTactic,
			topAttackTechniques,
			[attackCoverage],
			byAffectedScope,
			byVictimCriticality,
			[publicServiceExposure],
			byVictim,
			byAttacker,
			byActorMotivation,
			byAttributionConfidence,
			byAttributionBasis,
			bySourceCategory,
			topPublishers,
			byEvidenceBucket,
			[evidencePerIncident],
			[timelineLag],
			byTimelineLagBucket,
			[sourceCoverage],
			[evidenceStrength],
			[impactSummary],
			impactDimensions,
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
			filterOptions,
			visualIncidents,
			visualActors,
			visualEvidence,
			visualPublishers
		] = await Promise.all([
			// Both modes count only included incidents and their linked entities.
			// Range/facet filters narrow that same editorial scope further.
			scoped
				? query<SummaryRow[]>`
					SELECT
						(SELECT count(*)::int FROM main_registry_incidents i WHERE true ${scope('i.id')}) AS total_incidents,
						(SELECT count(DISTINCT v.victim_id)::int FROM registry_incident_victims v WHERE true ${scope('v.incident_id')}) AS total_victims,
						(SELECT count(DISTINCT a.attacker_id)::int FROM registry_incident_attackers a
							WHERE a.name IS NOT NULL
								AND a.name <> ''
								AND lower(a.name) NOT IN ('unknown', 'unknown threat actor')
								${scope('a.incident_id')}) AS total_attackers,
						(SELECT count(*)::int FROM registry_incident_evidence_sources s WHERE true ${scope('s.incident_id')}) AS total_sources,
						(SELECT count(*)::int FROM registry_incident_chronology_events e WHERE true ${scope('e.incident_id')}) AS total_events
				`
				: query<SummaryRow[]>`
					SELECT
						(SELECT count(*)::int FROM main_registry_incidents) AS total_incidents,
						(SELECT count(DISTINCT victim_id)::int FROM registry_incident_victims) AS total_victims,
						(SELECT count(DISTINCT attacker_id)::int FROM registry_incident_attackers) AS total_attackers,
						(SELECT count(*)::int FROM registry_incident_evidence_sources) AS total_sources,
						(SELECT count(*)::int FROM registry_incident_chronology_events) AS total_events
				`,
			query<MonthRow[]>`
				SELECT
					EXTRACT(YEAR FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int AS year,
					EXTRACT(MONTH FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int AS month,
					count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
				WHERE COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) IS NOT NULL
					${scope('i.id')}
				GROUP BY year, month
				ORDER BY year ASC, month ASC
			`,
			query<TrendWindowRow[]>`
				WITH windows(label, days) AS (
					VALUES ('30_days'::text, 30), ('90_days'::text, 90), ('365_days'::text, 365)
				)
				SELECT
					w.label,
					count(DISTINCT i.id) FILTER (WHERE COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) >= current_date - (w.days || ' days')::interval)::int AS incidents
				FROM windows w
				LEFT JOIN main_registry_incidents i ON true ${facetScope('i.id')}
				LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
				GROUP BY w.label, w.days
				ORDER BY w.days ASC
			`,
			query<CountRow[]>`
				SELECT COALESCE(v.sector::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_victims v ON v.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			query<CountRow[]>`
				SELECT i.incident_type::text AS label, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				WHERE true ${scope('i.id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			query<CountRow[]>`
				SELECT i.evidence_level::text AS label, count(*)::int AS count
				FROM main_registry_incidents i
				WHERE true ${scope('i.id')}
				GROUP BY i.evidence_level
				ORDER BY i.evidence_level
			`,
			query<CountRow[]>`
				SELECT COALESCE(a.asset_type::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_assets a ON a.incident_id = i.id AND a.is_primary
				WHERE true ${scope('i.id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			// ATT&CK is coded only when a source describes the method, so these
			// count distinct incidents among those with a technique; the coverage
			// row gives that denominator. One incident can span several tactics.
			query<CountRow[]>`
				SELECT t.tactic AS label, count(DISTINCT t.incident_id)::int AS count
				FROM registry_incident_attack_techniques t
				WHERE true ${scope('t.incident_id')}
				GROUP BY t.tactic
				ORDER BY count DESC, label ASC
			`,
			query<TechniqueRow[]>`
				SELECT t.attack_id, min(t.attack_name) AS attack_name, count(DISTINCT t.incident_id)::int AS count
				FROM registry_incident_attack_techniques t
				WHERE true ${scope('t.incident_id')}
				GROUP BY t.attack_id
				ORDER BY count DESC, t.attack_id ASC
				LIMIT 15
			`,
			query<AttackCoverageRow[]>`
				SELECT count(DISTINCT t.incident_id)::int AS with_technique
				FROM registry_incident_attack_techniques t
				WHERE true ${scope('t.incident_id')}
			`,
			query<CountRow[]>`
				SELECT
					COALESCE(severity.affected_scope::text, 'unknown') AS label,
					count(DISTINCT i.id)::int AS count,
					CASE COALESCE(severity.affected_scope::text, 'unknown')
						WHEN 'single_user' THEN 1
						WHEN 'multiple_users' THEN 2
						WHEN 'single_system' THEN 3
						WHEN 'multiple_systems' THEN 4
						WHEN 'organization' THEN 5
						WHEN 'sector' THEN 6
						WHEN 'cross_sector' THEN 7
						WHEN 'national' THEN 8
						ELSE 9
					END AS sort_key
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_severity_assessments severity ON severity.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY label, sort_key
				ORDER BY sort_key ASC
			`,
			query<CountRow[]>`
				SELECT COALESCE(v.criticality::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_victims v ON v.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			query<PublicServiceExposureRow[]>`
				WITH per_incident AS (
					SELECT i.id, COALESCE(bool_or(v.public_service IS TRUE), false) AS has_public_service
					FROM main_registry_incidents i
					LEFT JOIN registry_incident_victims v ON v.incident_id = i.id
					WHERE true ${scope('i.id')}
					GROUP BY i.id
				)
				SELECT
					count(*) FILTER (WHERE has_public_service)::int AS public_service_incidents,
					count(*) FILTER (WHERE NOT has_public_service)::int AS other_incidents,
					count(*)::int AS total_incidents
				FROM per_incident
			`,
			query<CountRow[]>`
				SELECT v.name AS label, count(DISTINCT v.incident_id)::int AS count
				FROM registry_incident_victims v
				WHERE v.name IS NOT NULL
					AND v.name <> ''
					${scope('v.incident_id')}
				GROUP BY v.name
				ORDER BY count DESC, v.name ASC
				LIMIT 12
			`,
			query<CountRow[]>`
				SELECT a.name AS label, count(DISTINCT a.incident_id)::int AS count
				FROM registry_incident_attackers a
				WHERE a.name IS NOT NULL
					AND a.name <> ''
					AND lower(a.name) NOT IN ('unknown', 'unknown threat actor')
					${scope('a.incident_id')}
				GROUP BY a.name
				ORDER BY count DESC, a.name ASC
				LIMIT 12
			`,
			query<CountRow[]>`
				SELECT COALESCE(at.motivation::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				JOIN registry_incident_attackers ia ON ia.incident_id = i.id
				LEFT JOIN attackers at ON at.id = ia.attacker_id
				WHERE true ${scope('i.id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			query<CountRow[]>`
				SELECT COALESCE(ia.attribution_confidence::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				JOIN registry_incident_attackers ia ON ia.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			query<CountRow[]>`
				SELECT COALESCE(ia.attribution_basis::text, 'unknown') AS label, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				JOIN registry_incident_attackers ia ON ia.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			query<CountRow[]>`
				SELECT COALESCE(source_category::text, 'unknown') AS label, count(*)::int AS count
				FROM registry_incident_evidence_sources
				WHERE true ${scope('registry_incident_evidence_sources.incident_id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			query<CountRow[]>`
				WITH normalized AS (
					SELECT
						lower(regexp_replace(COALESCE(NULLIF(publisher_name, ''), 'unknown'), '^www\\.', '')) AS key,
						COALESCE(NULLIF(publisher_name, ''), 'unknown') AS display
					FROM registry_incident_evidence_sources
					WHERE true ${scope('registry_incident_evidence_sources.incident_id')}
				)
				SELECT min(display) AS label, count(*)::int AS count
				FROM normalized
				GROUP BY key
				ORDER BY count DESC, label ASC
				LIMIT 15
			`,
			query<CountRow[]>`
				WITH counts AS (
					SELECT i.id, count(es.id)::int AS source_count
					FROM main_registry_incidents i
					LEFT JOIN registry_incident_evidence_sources es ON es.incident_id = i.id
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
			query<EvidencePerIncidentRow[]>`
				WITH counts AS (
					SELECT i.id, count(es.id)::int AS evidence_count
					FROM main_registry_incidents i
					LEFT JOIN registry_incident_evidence_sources es ON es.incident_id = i.id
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
			query<TimelineLagRow[]>`
				SELECT
					count(*) FILTER (WHERE attacker_claimed_at IS NOT NULL AND publicly_reported_at IS NOT NULL)::int AS comparable,
					round(avg(publicly_reported_at - attacker_claimed_at)::numeric, 1)::text AS avg_days,
					percentile_cont(0.5) WITHIN GROUP (ORDER BY publicly_reported_at - attacker_claimed_at)::int AS median_days,
					min(publicly_reported_at - attacker_claimed_at)::int AS min_days,
					max(publicly_reported_at - attacker_claimed_at)::int AS max_days
				FROM registry_incident_date_summaries
				WHERE attacker_claimed_at IS NOT NULL AND publicly_reported_at IS NOT NULL
					${scope('registry_incident_date_summaries.incident_id')}
			`,
			query<CountRow[]>`
				WITH lags AS (
					SELECT publicly_reported_at - attacker_claimed_at AS days
					FROM registry_incident_date_summaries
					WHERE attacker_claimed_at IS NOT NULL AND publicly_reported_at IS NOT NULL
						${scope('registry_incident_date_summaries.incident_id')}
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
			query<SourceCoverageRow[]>`
				SELECT
					count(*)::int AS total_sources,
					count(*) FILTER (WHERE archived_url IS NOT NULL AND archived_url <> '')::int AS archived,
					count(*) FILTER (WHERE url IS NOT NULL AND url <> '')::int AS has_url,
					count(*) FILTER (WHERE published_at IS NOT NULL)::int AS has_published_at,
					count(*) FILTER (WHERE accessed_at IS NOT NULL)::int AS has_accessed_at,
					count(*) FILTER (WHERE supported_claims <> '[]'::jsonb)::int AS has_supported_claims,
					count(*) FILTER (WHERE uncertainty_explanation IS NOT NULL AND uncertainty_explanation <> '')::int AS has_uncertainty_explanation,
					count(*) FILTER (WHERE relevance_explanation IS NOT NULL AND relevance_explanation <> '')::int AS has_relevance_explanation
				FROM registry_incident_evidence_sources
				WHERE true ${scope('registry_incident_evidence_sources.incident_id')}
			`,
			query<EvidenceStrengthRow[]>`
				WITH per_incident AS (
					SELECT i.id,
						count(e.id)::int AS source_count,
						count(e.id) FILTER (WHERE e.confidence_level = 'high')::int AS high_sources,
						count(e.id) FILTER (WHERE e.source_category = 'official_statement')::int AS official_sources,
						count(e.id) FILTER (WHERE e.source_category = 'threat_actor_claim')::int AS actor_claim_sources
					FROM main_registry_incidents i
					LEFT JOIN registry_incident_evidence_sources e ON e.incident_id = i.id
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
			query<ImpactSummaryRow[]>`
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
				FROM registry_incident_impacts
				WHERE true ${scope('registry_incident_impacts.incident_id')}
			`,
			query<CountRow[]>`
				WITH scoped_impacts AS (
					SELECT *
					FROM registry_incident_impacts
					WHERE true ${scope('registry_incident_impacts.incident_id')}
				)
				SELECT label, count
				FROM (
					SELECT 'confidentiality' AS label, count(*) FILTER (WHERE confidentiality_impacted IS TRUE)::int AS count, 1 AS sort_key FROM scoped_impacts
					UNION ALL
					SELECT 'integrity' AS label, count(*) FILTER (WHERE integrity_impacted IS TRUE)::int AS count, 2 AS sort_key FROM scoped_impacts
					UNION ALL
					SELECT 'availability' AS label, count(*) FILTER (WHERE availability_impacted IS TRUE)::int AS count, 3 AS sort_key FROM scoped_impacts
					UNION ALL
					SELECT 'data' AS label, count(*) FILTER (WHERE data_impacted IS TRUE)::int AS count, 4 AS sort_key FROM scoped_impacts
					UNION ALL
					SELECT 'people' AS label, count(*) FILTER (WHERE people_impacted IS TRUE)::int AS count, 5 AS sort_key FROM scoped_impacts
					UNION ALL
					SELECT 'systems' AS label, count(*) FILTER (WHERE systems_impacted IS TRUE)::int AS count, 6 AS sort_key FROM scoped_impacts
					UNION ALL
					SELECT 'money' AS label, count(*) FILTER (WHERE money_impacted IS TRUE)::int AS count, 7 AS sort_key FROM scoped_impacts
					UNION ALL
					SELECT 'service_availability' AS label, count(*) FILTER (WHERE service_availability_impacted IS TRUE)::int AS count, 8 AS sort_key FROM scoped_impacts
				) dims
				ORDER BY sort_key ASC
			`,
			query<CountRow[]>`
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
					FROM registry_incident_impacts
					WHERE exposed_record_count IS NOT NULL
						${scope('registry_incident_impacts.incident_id')}
				)
				SELECT label, count(*)::int AS count
				FROM buckets
				GROUP BY label, sort_key
				ORDER BY sort_key ASC
			`,
			query<CountRow[]>`
				SELECT value AS label, count(*)::int AS count
				FROM registry_incident_impacts, jsonb_array_elements_text(CASE WHEN jsonb_typeof(exposed_data_types) = 'array' THEN exposed_data_types ELSE '[]'::jsonb END) AS value
				WHERE true ${scope('registry_incident_impacts.incident_id')}
				GROUP BY value
				ORDER BY count DESC, value ASC
				LIMIT 15
			`,
			query<SectorTypeRow[]>`
				SELECT COALESCE(v.sector::text, 'unknown') AS sector, i.incident_type::text AS incident_type, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_victims v ON v.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY sector, incident_type
				ORDER BY count DESC, sector ASC, incident_type ASC
			`,
			query<ActorSectorRow[]>`
				SELECT COALESCE(a.name, 'unknown') AS actor, COALESCE(v.sector::text, 'unknown') AS sector, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				JOIN registry_incident_attackers a ON a.incident_id = i.id
				JOIN registry_incident_victims v ON v.incident_id = i.id
				WHERE a.name IS NOT NULL
					AND a.name <> ''
					AND lower(a.name) NOT IN ('unknown', 'unknown threat actor')
					${scope('i.id')}
				GROUP BY actor, sector
				ORDER BY count DESC, actor ASC, sector ASC
				LIMIT 40
			`,
			query<TypeMonthRow[]>`
				SELECT
					EXTRACT(YEAR FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int AS year,
					EXTRACT(MONTH FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int AS month,
					i.incident_type::text AS type,
					count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
				WHERE COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) IS NOT NULL
					${scope('i.id')}
				GROUP BY year, month, type
				ORDER BY year ASC, month ASC
			`,
			query<SankeyTripleRow[]>`
				SELECT
					COALESCE(at.actor_type::text, 'unknown') AS actor_type,
					COALESCE(v.sector::text, 'unknown') AS sector,
					i.incident_type::text AS incident_type,
					count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				JOIN registry_incident_attackers ia ON ia.incident_id = i.id
				LEFT JOIN attackers at ON at.id = ia.attacker_id
				JOIN registry_incident_victims v ON v.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY actor_type, sector, incident_type
				ORDER BY count DESC
			`,
			query<OrgTypeRow[]>`
				SELECT COALESCE(v.organization_type::text, 'unknown') AS org_type, i.incident_type::text AS incident_type, count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_victims v ON v.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY org_type, incident_type
				ORDER BY count DESC, org_type ASC, incident_type ASC
			`,
			query<DelayByTypeRow[]>`
				SELECT
					i.incident_type::text AS type,
					(d.publicly_reported_at - d.primary_timeline_date)::int AS days
				FROM main_registry_incidents i
				JOIN registry_incident_date_summaries d ON d.incident_id = i.id
				WHERE d.primary_timeline_date IS NOT NULL
					AND d.publicly_reported_at IS NOT NULL
					AND d.publicly_reported_at - d.primary_timeline_date >= 0
					${scope('i.id')}
			`,
			query<OfficialResponseRow[]>`
				SELECT
					count(*) FILTER (WHERE ver.has_official_statement IS TRUE)::int AS responded,
					count(*) FILTER (WHERE ver.has_official_statement IS FALSE)::int AS no_response,
					count(*) FILTER (WHERE ver.incident_id IS NULL OR ver.has_official_statement IS NULL)::int AS unknown
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_verifications ver ON ver.incident_id = i.id
				WHERE true ${scope('i.id')}
			`,
			query<ResponseDelayRow[]>`
				WITH official AS (
					SELECT incident_id, min(published_at) AS responded_at
					FROM registry_incident_evidence_sources
					WHERE source_category = 'official_statement' AND published_at IS NOT NULL
					GROUP BY incident_id
				)
				SELECT (o.responded_at - COALESCE(d.publicly_reported_at, d.primary_timeline_date))::int AS days
				FROM official o
				JOIN registry_incident_date_summaries d ON d.incident_id = o.incident_id
				WHERE COALESCE(d.publicly_reported_at, d.primary_timeline_date) IS NOT NULL
					AND o.responded_at - COALESCE(d.publicly_reported_at, d.primary_timeline_date) >= 0
					${scope('o.incident_id')}
			`,
			query<KpiMonthlyRow[]>`
				WITH base AS (
					SELECT
						i.id AS incident_id,
						date_trunc('month', COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)) AS bucket
					FROM main_registry_incidents i
					LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
					WHERE ${kpiMonthlyWindow()} ${facetScope('i.id')}
				)
				SELECT
					EXTRACT(YEAR FROM b.bucket)::int AS year,
					EXTRACT(MONTH FROM b.bucket)::int AS month,
					count(DISTINCT b.incident_id)::int AS incidents,
					count(DISTINCT v.victim_id)::int AS organizations,
					count(DISTINCT a.attacker_id)::int AS actors
				FROM base b
				LEFT JOIN registry_incident_victims v ON v.incident_id = b.incident_id
				LEFT JOIN registry_incident_attackers a ON a.incident_id = b.incident_id
					AND a.name IS NOT NULL
					AND a.name <> ''
					AND lower(a.name) NOT IN ('unknown', 'unknown threat actor')
				GROUP BY b.bucket
				ORDER BY b.bucket ASC
			`,
			query<KpiDeltaRow[]>`
				WITH base AS (
					SELECT i.id AS incident_id
					FROM main_registry_incidents i
					LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
					WHERE ${kpiDeltaWindow()} ${facetScope('i.id')}
				)
				SELECT
					count(DISTINCT b.incident_id)::int AS incidents,
					count(DISTINCT v.victim_id)::int AS organizations,
					count(DISTINCT a.attacker_id)::int AS actors
				FROM base b
				LEFT JOIN registry_incident_victims v ON v.incident_id = b.incident_id
				LEFT JOIN registry_incident_attackers a ON a.incident_id = b.incident_id
					AND a.name IS NOT NULL
					AND a.name <> ''
					AND lower(a.name) NOT IN ('unknown', 'unknown threat actor')
			`,
			query<ExposedMonthlyRow[]>`
				WITH base AS (
					SELECT
						date_trunc('month', COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)) AS bucket,
						imp.exposed_record_count
					FROM main_registry_incidents i
					LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
					LEFT JOIN registry_incident_impacts imp ON imp.incident_id = i.id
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
			query<ExposedDeltaRow[]>`
				SELECT COALESCE(sum(imp.exposed_record_count), 0)::float8 AS exposed
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
				LEFT JOIN registry_incident_impacts imp ON imp.incident_id = i.id
				WHERE ${kpiDeltaWindow()} ${facetScope('i.id')}
			`,
			loadStatsFilterOptions(query),
			options.includeVisualDataset
				? query<RegistryIncident[]>`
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
						v.criticality,
						v.public_service,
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
						SELECT ia.attacker_id::text, ia.name,
							ia.attribution_confidence::text AS attribution_confidence, ia.attribution_basis::text AS attribution_basis
						FROM registry_incident_attackers ia
						WHERE ia.incident_id = i.id ORDER BY ia.name ASC NULLS LAST LIMIT 1
					) a ON true
					LEFT JOIN LATERAL (
						SELECT count(*)::int AS n FROM registry_incident_evidence_sources es WHERE es.incident_id = i.id
					) e ON true
					LEFT JOIN attackers aa ON aa.id = a.attacker_id
					LEFT JOIN registry_incident_assets asset ON asset.incident_id = i.id AND asset.is_primary
					LEFT JOIN registry_incident_severity_assessments sa ON sa.incident_id = i.id
					LEFT JOIN registry_incident_verifications vf ON vf.incident_id = i.id
					LEFT JOIN registry_incident_impacts im ON im.incident_id = i.id
					WHERE TRUE ${scope('i.id')}
					ORDER BY date ASC NULLS FIRST, i.title ASC
				`
				: Promise.resolve<RegistryIncident[]>([]),
			options.includeVisualDataset
				? query<RegistryActor[]>`
					SELECT
						a.id::text AS id,
						a.name,
						a.logo_path,
						a.actor_type::text AS actor_type,
						count(DISTINCT ia.incident_id)::int AS count,
						min(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS first,
						max(COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::text AS last
					FROM attackers a
					JOIN registry_incident_attackers ia ON ia.attacker_id = a.id
					LEFT JOIN registry_incident_date_summaries t ON t.incident_id = ia.incident_id
					WHERE a.name IS NOT NULL AND a.name <> '' AND a.name <> 'unknown' ${scope('ia.incident_id')}
					GROUP BY a.id
					ORDER BY count DESC, a.name ASC
					LIMIT 12
				`
				: Promise.resolve<RegistryActor[]>([]),
			options.includeVisualDataset
				? query<RegistryEvidence[]>`
					SELECT es.source_category::text AS category, es.confidence_level::text AS confidence, count(*)::int AS count
					FROM registry_incident_evidence_sources es
					WHERE TRUE ${scope('es.incident_id')}
					GROUP BY 1, 2
					ORDER BY count DESC
				`
				: Promise.resolve<RegistryEvidence[]>([]),
			options.includeVisualDataset
				? query<RegistryPublisher[]>`
					SELECT es.publisher_name AS name, count(*)::int AS count
					FROM registry_incident_evidence_sources es
					WHERE es.publisher_name IS NOT NULL AND es.publisher_name <> '' ${scope('es.incident_id')}
					GROUP BY 1
					ORDER BY count DESC, name ASC
					LIMIT 12
				`
				: Promise.resolve<RegistryPublisher[]>([])
		]);

		// Keep each source value alongside its translated label for chart filters.
		const localizedDataTypes = exposedDataTypes.map((row) => ({ ...row, value: row.label }));
		await translateRefs(
			lang,
			localizedDataTypes.map((row) =>
				fieldRef(row, 'label', {
					context: 'Exposed data type statistics label',
					recordType: 'term',
					recordId: 'exposed_data_types',
					fieldName: hashSource(row.label)
				})
			),
			platform
		);

		return {
			summary,
			// A custom range shows its full span; the default view keeps the
			// last-24-months window so the stream stays readable.
			byMonth: fillMonthlySeries(monthlyRows, range ? Infinity : MONTHS_WINDOW),
			recentWindows,
			bySector,
			byAttackType,
			byEvidenceLevel,
			byPrimaryAsset,
			byAttackTactic,
			topAttackTechniques,
			attackCoverage,
			byAffectedScope,
			byVictimCriticality,
			publicServiceExposure,
			byVictim,
			byAttacker,
			byActorMotivation,
			byAttributionConfidence,
			byAttributionBasis,
			bySourceCategory,
			topPublishers,
			byEvidenceBucket,
			evidencePerIncident,
			timelineLag,
			byTimelineLagBucket,
			sourceCoverage,
			evidenceStrength,
			impactSummary,
			impactDimensions,
			exposedRecordBuckets,
			exposedDataTypes: localizedDataTypes,
			sectorTypeMatrix,
			actorSectorMatrix,
			// The stream follows the same default window as the activity chart; a
			// custom range keeps its full span (the query is already scoped).
			typesByMonth: range ? typesByMonth : windowTypesByMonth(typesByMonth, MONTHS_WINDOW),
			sankeyTriples,
			orgTypeMatrix,
			reportingDelays,
			officialResponse,
			responseDelays: responseDelays.map((r) => r.days),
			kpiTrends: buildKpiTrends(kpiMonthly, kpiDelta, exposedMonthly, exposedDelta, anchorTo ?? undefined),
			filterOptions,
			visualDataset: {
				incidents: visualIncidents,
				actors: visualActors,
				evidence: visualEvidence,
				publishers: visualPublishers
			} satisfies VisualDataset
		};
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load statistics from the database.');
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}
