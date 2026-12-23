/**
 * Statistics aggregates, shared by the /estadisticas page load and the
 * /estadisticas/datos JSON endpoint.
 *
 * Incident-scoped aggregates accept URL-backed filters. The optional date range
 * is applied to the incident's canonical date: COALESCE(primary_timeline_date,
 * attacker_claimed_at, publicly_reported_at). Other facets scope the incident
 * set by type, affected asset, ATT&CK tactic or technique, victim, attacker,
 * evidence, or impact conditions.
 */
import { error } from '@sveltejs/kit';

import { createDb, dbSql as sql } from '$lib/server/db';
import { exposedOfIncident } from '$lib/server/exposure';
import type { Exposed } from '$lib/exposure';
import { ATTACK_TACTICS } from '$lib/taxonomy/crosswalks';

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
type SummaryRow = { total_incidents: number; total_victims: number; total_sources: number };
type IncidentRow = {
	date: string | null;
	type: string;
	level: string;
	/** Whether an official statement of the affected organization is on record. */
	official: boolean | null;
	theft_claimed: boolean;
	/** The victim or an authority said that outsiders got or saw data. */
	theft_confirmed: boolean;
	exposed: Exposed[];
	sectors: string[];
	orgs: string[];
	victims: string[];
	actor_types: string[];
	actors: string[];
	/** Source categories, not single sources. */
	sources: string[];
	campaigns: string[];
};
type SectorTypeRow = { sector: string; type: string; count: number; official: number };
type EntityRow = { label: string; id: string | null; logo: string | null; count: number };
type ActorRow = EntityRow & { actor_type: string | null };
type RepeatsRow = { targets: number; incidents: number; actors: number; actors_once: number };
type CampaignRow = { id: string; name: string };
type ActorTypeRow = { actor_type: string; type: string; count: number };
type AttributionRow = { with_actor: number; self_claimed: number };
type SourcesPerIncidentRow = { avg: number; one: number };

type DbConnection = ReturnType<typeof createDb>;
type QueryTag = <TRows extends Record<string, unknown>[]>(
	strings: TemplateStringsArray,
	...params: unknown[]
) => Promise<TRows>;

const createQuery =
	(db: DbConnection['db']): QueryTag =>
	<TRows extends Record<string, unknown>[]>(strings: TemplateStringsArray, ...params: unknown[]) =>
		db.execute<TRows[number]>(sql(strings, ...params)) as unknown as Promise<TRows>;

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
			SELECT COALESCE(entity.name, v.name) AS value
			FROM registry_incident_victims v
			LEFT JOIN victims entity ON entity.id = v.victim_id
			WHERE COALESCE(entity.name, v.name) IS NOT NULL AND COALESCE(entity.name, v.name) <> ''
			GROUP BY 1
			ORDER BY count(DISTINCT v.incident_id) DESC, value ASC
			LIMIT 80
		`,
		query<{ value: string }[]>`
			SELECT DISTINCT COALESCE(criticality::text, 'unknown') AS value
			FROM registry_incident_victims
			ORDER BY value ASC
		`,
		query<{ value: string }[]>`
			SELECT COALESCE(entity.name, a.name) AS value
			FROM registry_incident_attackers a
			LEFT JOIN attackers entity ON entity.id = a.attacker_id
			WHERE COALESCE(entity.name, a.name) IS NOT NULL
				AND COALESCE(entity.name, a.name) <> ''
				AND lower(COALESCE(entity.name, a.name)) NOT IN ('unknown', 'unknown threat actor')
			GROUP BY 1
			ORDER BY count(DISTINCT a.incident_id) DESC, value ASC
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
	platform?: App.Platform | null
) {
	const connection = createDb(platform);
	const query = createQuery(connection.db);
	const range = filters.range;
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
					? sql`AND (
						EXISTS (
							SELECT 1 FROM registry_incident_victims fsec
							WHERE fsec.incident_id = ${id}
								AND COALESCE(fsec.sector::text, 'unknown') = ANY(${textArray(filters.sector)})
						)
						${
							filters.sector.includes('unknown')
								? sql`OR NOT EXISTS (SELECT 1 FROM registry_incident_victims fsec_none WHERE fsec_none.incident_id = ${id})`
								: sql``
						}
					)`
					: sql``
			}
			${
				filters.org.length
					? sql`AND (
						EXISTS (
							SELECT 1 FROM registry_incident_victims forg
							WHERE forg.incident_id = ${id}
								AND COALESCE(forg.organization_type::text, 'unknown') = ANY(${textArray(filters.org)})
						)
						${
							filters.org.includes('unknown')
								? sql`OR NOT EXISTS (SELECT 1 FROM registry_incident_victims forg_none WHERE forg_none.incident_id = ${id})`
								: sql``
						}
					)`
					: sql``
			}
			${
				filters.victim.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_victims fvictim
						LEFT JOIN victims fv_entity ON fv_entity.id = fvictim.victim_id
						WHERE fvictim.incident_id = ${id}
							AND (
								COALESCE(fv_entity.name, fvictim.name) = ANY(${textArray(filters.victim)})
								OR fvictim.name = ANY(${textArray(filters.victim)})
							)
					)`
					: sql``
			}
			${
				filters.criticality.length
					? sql`AND (
						EXISTS (
							SELECT 1 FROM registry_incident_victims fcrit
							WHERE fcrit.incident_id = ${id}
								AND COALESCE(fcrit.criticality::text, 'unknown') = ANY(${textArray(filters.criticality)})
						)
						${
							filters.criticality.includes('unknown')
								? sql`OR NOT EXISTS (SELECT 1 FROM registry_incident_victims fcrit_none WHERE fcrit_none.incident_id = ${id})`
								: sql``
						}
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
						LEFT JOIN attackers fa_entity ON fa_entity.id = factor.attacker_id
						WHERE factor.incident_id = ${id}
							AND (
								COALESCE(fa_entity.name, factor.name) = ANY(${textArray(filters.actor)})
								OR factor.name = ANY(${textArray(filters.actor)})
							)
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
						FROM registry_incident_exposure_figures fexp
						WHERE fexp.incident_id = ${id} AND fexp.in_total AND fexp.unit <> 'files'
						HAVING CASE
								WHEN max(fexp.amount) IS NULL THEN NULL
								WHEN max(fexp.amount) < 100000 THEN 'under_100k'
								WHEN max(fexp.amount) < 1000000 THEN '100k_1m'
								WHEN max(fexp.amount) < 10000000 THEN '1m_10m'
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
						SELECT 1 FROM registry_incident_exposure_figures fef
						WHERE fef.incident_id = ${id} AND fef.in_total AND fef.unit <> 'files'
					)`
					: sql``
			}
		`;
	};
	const scope = (idExpr: string) => sql`${dateScope(idExpr)} ${facetScope(idExpr)}`;

	try {
		const [
			[summary],
			incidents,
			bySectorType,
			byAttackType,
			byEvidenceLevel,
			byPrimaryAsset,
			topAttackTechniques,
			[attackCoverage],
			byVictim,
			byAttacker,
			[repeats],
			campaigns,
			byActorType,
			[attribution],
			bySourceCategory,
			[sourcesPerIncident],
			filterOptions
		] = await Promise.all([
			// Counts only included incidents and their linked entities; the filters
			// narrow that same editorial scope further.
			query<SummaryRow[]>`
				SELECT
					(SELECT count(*)::int FROM main_registry_incidents i WHERE true ${scope('i.id')}) AS total_incidents,
					(SELECT count(DISTINCT v.victim_id)::int FROM registry_incident_victims v WHERE true ${scope('v.incident_id')}) AS total_victims,
					(SELECT count(*)::int FROM registry_incident_evidence_sources s WHERE true ${scope('s.incident_id')}) AS total_sources
			`,
			// One slim row per incident. What happens over time and every crossing
			// (actor by sector by type, source by year) are counted from it.
			query<IncidentRow[]>`
				SELECT
					COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at)::text AS date,
					i.incident_type::text AS type,
					i.evidence_level::text AS level,
					ver.has_official_statement AS official,
					COALESCE(im.exfiltration_claimed, false) AS theft_claimed,
					COALESCE(im.exfiltration_confirmed, false) AS theft_confirmed,
					${exposedOfIncident} AS exposed,
					(SELECT COALESCE(json_agg(DISTINCT v.sector::text) FILTER (WHERE v.sector IS NOT NULL), '[]') FROM registry_incident_victims v WHERE v.incident_id = i.id) AS sectors,
					(SELECT COALESCE(json_agg(DISTINCT v.organization_type::text) FILTER (WHERE v.organization_type IS NOT NULL), '[]') FROM registry_incident_victims v WHERE v.incident_id = i.id) AS orgs,
					(SELECT COALESCE(json_agg(DISTINCT COALESCE(entity.name, v.name)), '[]')
						FROM registry_incident_victims v LEFT JOIN victims entity ON entity.id = v.victim_id
						WHERE v.incident_id = i.id) AS victims,
					(SELECT COALESCE(json_agg(DISTINCT COALESCE(entity.actor_type::text, 'unknown')), '[]')
						FROM registry_incident_attackers a LEFT JOIN attackers entity ON entity.id = a.attacker_id
						WHERE a.incident_id = i.id) AS actor_types,
					(SELECT COALESCE(json_agg(DISTINCT COALESCE(entity.name, a.name)), '[]')
						FROM registry_incident_attackers a LEFT JOIN attackers entity ON entity.id = a.attacker_id
						WHERE a.incident_id = i.id) AS actors,
					(SELECT COALESCE(json_agg(DISTINCT s.source_category::text) FILTER (WHERE s.source_category IS NOT NULL), '[]') FROM registry_incident_evidence_sources s WHERE s.incident_id = i.id) AS sources,
					(SELECT COALESCE(json_agg(DISTINCT c.campaign_id), '[]') FROM registry_incident_campaigns c WHERE c.incident_id = i.id) AS campaigns
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
				LEFT JOIN registry_incident_verifications ver ON ver.incident_id = i.id
				LEFT JOIN registry_incident_impacts im ON im.incident_id = i.id
				WHERE true ${scope('i.id')}
				ORDER BY date ASC NULLS FIRST, i.id ASC
			`,
			// An incident has one type, so the rows of a sector add up to its incidents.
			query<SectorTypeRow[]>`
				SELECT
					COALESCE(v.sector::text, 'unknown') AS sector,
					i.incident_type::text AS type,
					count(DISTINCT i.id)::int AS count,
					count(DISTINCT i.id) FILTER (WHERE ver.has_official_statement IS TRUE)::int AS official
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_victims v ON v.incident_id = i.id
				LEFT JOIN registry_incident_verifications ver ON ver.incident_id = i.id
				WHERE true ${scope('i.id')}
				GROUP BY 1, 2
				ORDER BY count DESC, sector ASC, type ASC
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
			// row gives that denominator.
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
			query<EntityRow[]>`
				SELECT COALESCE(entity.name, v.name) AS label, min(v.victim_id::text) AS id, min(entity.logo_path) AS logo, count(DISTINCT v.incident_id)::int AS count
				FROM registry_incident_victims v
				LEFT JOIN victims entity ON entity.id = v.victim_id
				WHERE COALESCE(entity.name, v.name) IS NOT NULL
					AND COALESCE(entity.name, v.name) <> ''
					${scope('v.incident_id')}
				GROUP BY 1
				ORDER BY count DESC, label ASC
				LIMIT 12
			`,
			query<ActorRow[]>`
				SELECT
					COALESCE(entity.name, a.name) AS label,
					min(a.attacker_id::text) AS id,
					min(entity.logo_path) AS logo,
					min(entity.actor_type::text) AS actor_type,
					count(DISTINCT a.incident_id)::int AS count
				FROM registry_incident_attackers a
				LEFT JOIN attackers entity ON entity.id = a.attacker_id
				WHERE COALESCE(entity.name, a.name) IS NOT NULL
					AND COALESCE(entity.name, a.name) <> ''
					AND lower(COALESCE(entity.name, a.name)) NOT IN ('unknown', 'unknown threat actor')
					${scope('a.incident_id')}
				GROUP BY 1
				ORDER BY count DESC, label ASC
				LIMIT 12
			`,
			// Who comes back: targets hit more than once, actors seen only once.
			query<RepeatsRow[]>`
				WITH targets AS (
					SELECT v.victim_id, v.incident_id, count(*) OVER (PARTITION BY v.victim_id) AS times
					FROM registry_incident_victims v
					WHERE true ${scope('v.incident_id')}
				),
				actors AS (
					SELECT a.attacker_id, count(DISTINCT a.incident_id) AS times
					FROM registry_incident_attackers a
					WHERE lower(COALESCE(a.name, '')) NOT IN ('', 'unknown', 'unknown threat actor') ${scope('a.incident_id')}
					GROUP BY a.attacker_id
				)
				SELECT
					(SELECT count(DISTINCT victim_id)::int FROM targets WHERE times > 1) AS targets,
					(SELECT count(DISTINCT incident_id)::int FROM targets WHERE times > 1) AS incidents,
					(SELECT count(*)::int FROM actors) AS actors,
					(SELECT count(*)::int FROM actors WHERE times = 1) AS actors_once
			`,
			query<CampaignRow[]>`
				SELECT c.id, c.name
				FROM campaigns c
				WHERE EXISTS (SELECT 1 FROM registry_incident_campaigns ic WHERE ic.campaign_id = c.id ${scope('ic.incident_id')})
				ORDER BY c.id
			`,
			query<ActorTypeRow[]>`
				SELECT
					COALESCE(entity.actor_type::text, 'unknown') AS actor_type,
					i.incident_type::text AS type,
					count(DISTINCT i.id)::int AS count
				FROM main_registry_incidents i
				JOIN registry_incident_attackers a ON a.incident_id = i.id
				LEFT JOIN attackers entity ON entity.id = a.attacker_id
				WHERE true ${scope('i.id')}
				GROUP BY 1, 2
				ORDER BY count DESC, actor_type ASC, type ASC
			`,
			query<AttributionRow[]>`
				SELECT
					count(DISTINCT i.id)::int AS with_actor,
					count(DISTINCT i.id) FILTER (WHERE a.attribution_basis::text = 'actor_claim')::int AS self_claimed
				FROM main_registry_incidents i
				JOIN registry_incident_attackers a ON a.incident_id = i.id
				WHERE true ${scope('i.id')}
			`,
			query<CountRow[]>`
				SELECT COALESCE(source_category::text, 'unknown') AS label, count(*)::int AS count
				FROM registry_incident_evidence_sources
				WHERE true ${scope('registry_incident_evidence_sources.incident_id')}
				GROUP BY label
				ORDER BY count DESC, label ASC
			`,
			query<SourcesPerIncidentRow[]>`
				WITH counts AS (
					SELECT i.id, count(es.id)::int AS sources
					FROM main_registry_incidents i
					LEFT JOIN registry_incident_evidence_sources es ON es.incident_id = i.id
					WHERE true ${scope('i.id')}
					GROUP BY i.id
				)
				SELECT
					COALESCE(avg(sources), 0)::float8 AS avg,
					count(*) FILTER (WHERE sources = 1)::int AS one
				FROM counts
			`,
			loadStatsFilterOptions(query)
		]);

		// The rows name targets and actors by their place in the lists above.
		const placesOf = (list: { label: string }[]) => {
			const places = new Map(list.map(({ label }, i) => [label, i]));
			return (names: string[]) => names.flatMap((name) => places.get(name) ?? []);
		};
		const victimPlaces = placesOf(byVictim);
		const actorPlaces = placesOf(byAttacker);

		return {
			summary,
			incidents: incidents.map(({ victims, actors, ...row }) => ({
				...row,
				victims: victimPlaces(victims),
				actors: actorPlaces(actors),
				// Also when it shares the incident with a listed one.
				unlisted_actor: actorPlaces(actors).length < actors.length
			})),
			bySectorType,
			byAttackType,
			byEvidenceLevel,
			byPrimaryAsset,
			topAttackTechniques,
			attackCoverage,
			byVictim,
			byAttacker,
			repeats,
			campaigns,
			byActorType,
			attribution,
			bySourceCategory,
			sourcesPerIncident,
			filterOptions
		};
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load statistics from the database.');
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}

export type Statistics = Awaited<ReturnType<typeof loadStatistics>>;
