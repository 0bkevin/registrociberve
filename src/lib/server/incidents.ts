import { createDb, dbSql as sql, type DbSql } from '$lib/server/db';
import type { Lang } from '$lib/ui';
import { fieldRef, translateRefs } from '$lib/server/translation';

export type IncidentRow = {
	id: string;
	title: string | null;
	short_description: string | null;
	incident_type: string | null;
	evidence_level: string | null;
	victim_id: string | null;
	victim_name: string | null;
	victim_logo_path: string | null;
	victim_count: number;
	sector: string | null;
	industry: string | null;
	organization_type: string | null;
	country: string | null;
	attacker_id: string | null;
	attacker_name: string | null;
	attacker_logo_path: string | null;
	attacker_count: number;
	best_estimated_incident_date: string | null;
	actor_claim_date: string | null;
	first_public_report_date: string | null;
	victim_risk_level: string | null;
	impact_summary: string | null;
	evidence_count: number;
	primary_evidence_url: string | null;
};

/** A facet value can arrive as a single value or a comma-joined / array multi-select. */
type FacetParam = string | string[] | null | undefined;

type IncidentPageSqlRow = IncidentRow & {
	total_count: number;
};

export type IncidentListFilters = {
	search?: string | null;
	type?: FacetParam;
	sector?: FacetParam;
	evidence?: FacetParam;
	actor?: FacetParam;
	year?: FacetParam;
	hasSources?: boolean | null;
	sort?: string | null;
	page?: number | null;
	pageSize?: number | null;
};

export type IncidentSummary = {
	total: number;
	evidence_count: number;
};

export type FacetCount = { value: string; count: number };

/** Incidents per value of each facet, given every *other* active filter. */
export type IncidentFacetCounts = {
	type: FacetCount[];
	evidence: FacetCount[];
	year: FacetCount[];
};

export type IncidentListResult = {
	incidents: IncidentRow[];
	total: number;
	page: number;
	pageSize: number;
	hasMore: boolean;
};

export const INCIDENT_PAGE_SIZE = 15;
/** Chunk size used while progressively loading the "show all" (infinite-scroll) mode. */
export const INCIDENT_ALL_CHUNK = 48;
const MAX_PAGE_SIZE = 100;
const MAX_PAGE = 500;
const MAX_SEARCH_LENGTH = 160;
const MAX_FACET_VALUES = 40;

const finiteNumber = (value: number | null | undefined, fallback: number) =>
	Number.isFinite(value) ? (value as number) : fallback;
const normalizePage = (value: number | null | undefined) =>
	Math.min(MAX_PAGE, Math.max(1, Math.floor(finiteNumber(value, 1))));
const normalizePageSize = (value: number | null | undefined) =>
	Math.min(MAX_PAGE_SIZE, Math.max(1, Math.floor(finiteNumber(value, INCIDENT_PAGE_SIZE))));

const normalizeText = (value: string | null | undefined, maxLength = MAX_SEARCH_LENGTH) =>
	(value?.trim() ?? '').slice(0, maxLength);
const normalizeSort = (value: string | null | undefined) => {
	if (
		value === 'title_asc' ||
		value === 'victim_asc' ||
		value === 'date_asc' ||
		value === 'evidence_desc'
	)
		return value;
	return 'date_desc';
};

const valueList = (values: readonly (number | string)[]) =>
	sql.join(values.map((value) => sql`${value}`), sql.raw(', '));

const orderByFor = (sort: string): DbSql => {
	if (sort === 'title_asc') {
		return sql`title_sort ASC NULLS LAST, id ASC`;
	}

	if (sort === 'victim_asc') {
		return sql`victim_sort ASC NULLS LAST, title_sort ASC NULLS LAST, id ASC`;
	}

	if (sort === 'date_asc') {
		return sql`timeline_sort ASC NULLS LAST, title_sort ASC NULLS LAST, id ASC`;
	}

	if (sort === 'evidence_desc') {
		return sql`evidence_sort DESC NULLS LAST, timeline_sort DESC NULLS LAST, id ASC`;
	}

	return sql`timeline_sort DESC NULLS LAST, title_sort ASC NULLS LAST, id ASC`;
};

const sortColumnsFor = (sort: string): DbSql => {
	if (sort === 'victim_asc') {
		return sql`,
			(
				SELECT min(v_sort.name)
				FROM registry_incident_victims v_sort
				WHERE v_sort.incident_id = i.id
			) AS victim_sort`;
	}

	if (sort === 'evidence_desc') {
		return sql`,
			(
				SELECT count(*)
				FROM registry_incident_evidence_sources es_sort
				WHERE es_sort.incident_id = i.id
			) AS evidence_sort`;
	}

	return sql``;
};

/**
 * The shared filter predicate, reused verbatim by both the count and the page
 * queries so the two can never drift. Every facet is expressed against `i.id`
 * (free-text, type, evidence level, sector, actor, year, and has-sources),
 * so the fragment drops into any `FROM main_registry_incidents i` scope without extra joins.
 */
// Multi-select facets arrive as comma-joined strings (or arrays); split, trim,
// and drop the "all" sentinel. An empty list means the facet isn't constraining.
const toList = (value: FacetParam): string[] => {
	const raw = Array.isArray(value) ? value : (value ?? '').split(',');
	return raw
		.map((v) => String(v).trim())
		.filter((v) => v !== '' && v !== 'all')
		.slice(0, MAX_FACET_VALUES);
};

const incidentWhere = (filters: IncidentListFilters): DbSql => {
	const search = normalizeText(filters.search);
	const types = toList(filters.type);
	const sectors = toList(filters.sector);
	const evidenceLevels = toList(filters.evidence);
	const actors = toList(filters.actor);
	const years = toList(filters.year)
		.map((v) => Number(v))
		.filter((v) => Number.isInteger(v));
	const hasSources = filters.hasSources === true;

	return sql`
			(
				${search} = ''
				OR (COALESCE(i.title, '') || ' ' || COALESCE(i.description, '')) ILIKE ${`%${search}%`}
				OR i.incident_type::text ILIKE ${`%${search}%`}
				OR EXISTS (
					SELECT 1
					FROM registry_incident_classifications c_search
					WHERE
						c_search.incident_id = i.id
						AND concat_ws(' ', c_search.category, c_search.subcategory) ILIKE ${`%${search}%`}
				)
				OR EXISTS (
					SELECT 1
					FROM registry_incident_assets asset_search
					WHERE
						asset_search.incident_id = i.id
						AND asset_search.asset_type::text ILIKE ${`%${search}%`}
				)
				OR EXISTS (
					SELECT 1
					FROM registry_incident_attack_techniques tech_search
					WHERE
						tech_search.incident_id = i.id
						AND concat_ws(' ', tech_search.attack_id, tech_search.attack_name, tech_search.tactic) ILIKE ${`%${search}%`}
				)
				OR EXISTS (
					SELECT 1
					FROM registry_incident_campaigns camp_link
					JOIN campaigns camp ON camp.id = camp_link.campaign_id
					WHERE
						camp_link.incident_id = i.id
						AND concat_ws(' ', camp.name, camp.aliases::text) ILIKE ${`%${search}%`}
				)
				OR EXISTS (
					SELECT 1
					FROM registry_incident_victims v_search
					WHERE
						v_search.incident_id = i.id
						AND (
							(COALESCE(v_search.name, '') || ' ' || COALESCE(v_search.industry, '')) ILIKE ${`%${search}%`}
							OR (
								COALESCE(v_search.sector::text, '') || ' ' ||
								COALESCE(v_search.organization_type::text, '') || ' ' ||
								COALESCE(v_search.victim_kind::text, '') || ' ' ||
								COALESCE(v_search.criticality::text, '')
							) ILIKE ${`%${search}%`}
						)
				)
				OR EXISTS (
					SELECT 1
					FROM registry_incident_attackers a_search
					LEFT JOIN attackers at_search ON at_search.id = a_search.attacker_id
					WHERE
						a_search.incident_id = i.id
						AND (
							(
								COALESCE(a_search.name, '') || ' ' ||
								COALESCE(a_search.observed_summary, '')
							) ILIKE ${`%${search}%`}
							OR (
								COALESCE(a_search.incident_role::text, '') || ' ' ||
								COALESCE(a_search.attribution_basis::text, '') || ' ' ||
								COALESCE(at_search.actor_type::text, '') || ' ' ||
								COALESCE(at_search.actor_form::text, '') || ' ' ||
								COALESCE(at_search.motivation::text, '')
							) ILIKE ${`%${search}%`}
						)
				)
			)
			${
				types.length
					? sql`AND i.incident_type::text IN (${valueList(types)})`
					: sql``
			}
			${
				evidenceLevels.length
					? sql`AND i.evidence_level::text IN (${valueList(evidenceLevels)})`
					: sql``
			}
			${
				sectors.length
					? sql`AND (
						EXISTS (
							SELECT 1 FROM registry_incident_victims fv
							WHERE fv.incident_id = i.id AND COALESCE(fv.sector::text, 'unknown') IN (${valueList(sectors)})
						)
						${
							sectors.includes('unknown')
								? sql`OR NOT EXISTS (SELECT 1 FROM registry_incident_victims fv_none WHERE fv_none.incident_id = i.id)`
								: sql``
						}
					)`
					: sql``
			}
			${
				actors.length
					? sql`AND EXISTS (
						SELECT 1 FROM registry_incident_attackers fa
						LEFT JOIN attackers fa_entity ON fa_entity.id = fa.attacker_id
						WHERE fa.incident_id = i.id
							AND (COALESCE(fa_entity.name, fa.name) IN (${valueList(actors)}) OR fa.name IN (${valueList(actors)}))
					)`
					: sql``
			}
			${
				years.length
					? sql`AND EXTRACT(YEAR FROM (
						SELECT COALESCE(ds.primary_timeline_date, ds.attacker_claimed_at, ds.publicly_reported_at)
						FROM registry_incident_date_summaries ds
						WHERE ds.incident_id = i.id
					))::int IN (${valueList(years)})`
					: sql``
			}
			AND (
				${hasSources} = false
				OR EXISTS (
					SELECT 1 FROM registry_incident_evidence_sources fe WHERE fe.incident_id = i.id
				)
			)
		`;
};

export async function loadIncidentOptions(platform?: App.Platform | null) {
	const connection = createDb(platform);

	try {
		// Enum columns sort in their declared order, which is the public display order.
		const [types, evidenceLevels, sectors, actors, years] = await Promise.all([
			connection.db.execute<{ value: string }>(sql`
				SELECT incident_type::text AS value
				FROM main_registry_incidents
				GROUP BY incident_type
				ORDER BY incident_type
			`),
			connection.db.execute<{ value: string }>(sql`
				SELECT evidence_level::text AS value
				FROM main_registry_incidents
				GROUP BY evidence_level
				ORDER BY evidence_level
			`),
			connection.db.execute<{ value: string }>(sql`
				SELECT sector::text AS value
				FROM registry_incident_victims
				WHERE sector IS NOT NULL
				GROUP BY sector
				ORDER BY sector
			`),
			// Actors ranked by how many incidents they appear in: the menu surfaces
			// the most active first, capped so a long tail never floods the list.
			connection.db.execute<{ value: string }>(sql`
				SELECT COALESCE(entity.name, ia.name) AS value
				FROM registry_incident_attackers ia
				LEFT JOIN attackers entity ON entity.id = ia.attacker_id
				WHERE COALESCE(entity.name, ia.name) IS NOT NULL AND COALESCE(entity.name, ia.name) <> ''
				GROUP BY 1
				ORDER BY count(DISTINCT ia.incident_id) DESC, value ASC
				LIMIT 80
			`),
			connection.db.execute<{ value: number }>(sql`
				SELECT DISTINCT EXTRACT(YEAR FROM COALESCE(
					primary_timeline_date, attacker_claimed_at, publicly_reported_at
				))::int AS value
				FROM registry_incident_date_summaries
				WHERE COALESCE(primary_timeline_date, attacker_claimed_at, publicly_reported_at) IS NOT NULL
				ORDER BY value DESC
			`)
		]);

		return {
			typeOptions: types.map((row) => row.value),
			sectorOptions: sectors.map((row) => row.value),
			evidenceOptions: evidenceLevels.map((row) => row.value),
			actorOptions: actors.map((row) => row.value),
			yearOptions: years.map((row) => row.value)
		};
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}

export async function loadIncidentSummary(platform?: App.Platform | null) {
	const connection = createDb(platform);

	try {
		const [summary] = await connection.db.execute<IncidentSummary>(sql`
			SELECT
				count(*)::int AS total,
				(SELECT count(*)::int FROM registry_incident_evidence_sources) AS evidence_count
			FROM main_registry_incidents
		`);

		return summary;
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}

/**
 * Facet counts for the visual filters. Each facet ignores its own selection, so
 * the values that are not selected still show what choosing them would return.
 */
export async function loadIncidentFacetCounts(
	filters: IncidentListFilters = {},
	platform?: App.Platform | null
): Promise<IncidentFacetCounts> {
	const connection = createDb(platform);

	try {
		const [type, evidence, year] = await Promise.all([
			connection.db.execute<FacetCount>(sql`
				SELECT i.incident_type::text AS value, count(*)::int AS count
				FROM main_registry_incidents i
				WHERE ${incidentWhere({ ...filters, type: null })}
				GROUP BY i.incident_type
				ORDER BY i.incident_type
			`),
			connection.db.execute<FacetCount>(sql`
				SELECT i.evidence_level::text AS value, count(*)::int AS count
				FROM main_registry_incidents i
				WHERE ${incidentWhere({ ...filters, evidence: null })}
				GROUP BY i.evidence_level
				ORDER BY i.evidence_level
			`),
			connection.db.execute<FacetCount>(sql`
				SELECT
					EXTRACT(YEAR FROM COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at))::int::text AS value,
					count(*)::int AS count
				FROM main_registry_incidents i
				JOIN registry_incident_date_summaries t ON t.incident_id = i.id
				WHERE
					COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) IS NOT NULL
					AND ${incidentWhere({ ...filters, year: null })}
				GROUP BY 1
				ORDER BY 1
			`)
		]);

		return { type, evidence, year };
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}

export async function loadIncidentPage(
	filters: IncidentListFilters = {},
	lang: Lang = 'es',
	platform?: App.Platform | null
): Promise<IncidentListResult> {
	const connection = createDb(platform);
	const sort = normalizeSort(filters.sort);
	const page = normalizePage(filters.page);
	const pageSize = normalizePageSize(filters.pageSize);
	const offset = (page - 1) * pageSize;
	const orderBy = orderByFor(sort);
	const sortColumns = sortColumnsFor(sort);
	const where = incidentWhere(filters);

	try {
		const rows = await connection.db.execute<IncidentPageSqlRow>(sql`
			WITH filtered_incidents AS MATERIALIZED (
				SELECT
					i.id,
					i.title AS title_sort,
					COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) AS timeline_sort
					${sortColumns}
				FROM main_registry_incidents i
				LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
				WHERE ${where}
			),
			total AS (
				SELECT count(*)::int AS total_count
				FROM filtered_incidents
			),
			paged_incidents AS (
				SELECT row_number() OVER () AS row_order, ordered.*
				FROM (
					SELECT *
					FROM filtered_incidents
					ORDER BY ${orderBy}
					LIMIT ${pageSize}
					OFFSET ${offset}
				) ordered
			)
			SELECT
				total.total_count,
				i.id::text AS id,
				i.title,
				i.description AS short_description,
				i.incident_type::text AS incident_type,
				i.evidence_level::text AS evidence_level,
				v.victim_id,
				v.name AS victim_name,
				v.logo_path AS victim_logo_path,
				COALESCE(v.victim_count, 0) AS victim_count,
				v.sector,
				v.industry,
				v.organization_type,
				NULL::text AS country,
				a.attacker_id,
				a.name AS attacker_name,
				a.logo_path AS attacker_logo_path,
				COALESCE(a.attacker_count, 0) AS attacker_count,
				t.primary_timeline_date::text AS best_estimated_incident_date,
				t.attacker_claimed_at::text AS actor_claim_date,
				t.publicly_reported_at::text AS first_public_report_date,
				v.criticality AS victim_risk_level,
				imp.impact_description AS impact_summary,
				COALESCE(evidence.evidence_count, 0)::int AS evidence_count,
				evidence.primary_evidence_url
			FROM total
			LEFT JOIN paged_incidents page ON true
			LEFT JOIN main_registry_incidents i ON i.id = page.id
			LEFT JOIN LATERAL (
				SELECT
					v_item.name,
					v_item.victim_id::text,
					v_item.sector,
					v_item.industry,
					v_item.organization_type,
					v_item.criticality,
					vv.logo_path,
					(count(*) OVER ())::int AS victim_count
				FROM registry_incident_victims v_item
				LEFT JOIN victims vv ON vv.id = v_item.victim_id
				WHERE v_item.incident_id = i.id
				ORDER BY v_item.name ASC NULLS LAST, v_item.victim_id ASC
				LIMIT 1
			) v ON true
			LEFT JOIN LATERAL (
				SELECT
					a_item.name,
					a_item.attacker_id::text,
					aa.logo_path,
					(count(*) OVER ())::int AS attacker_count
				FROM registry_incident_attackers a_item
				LEFT JOIN attackers aa ON aa.id = a_item.attacker_id
				WHERE a_item.incident_id = i.id
				ORDER BY a_item.name ASC NULLS LAST, a_item.attacker_id ASC
				LIMIT 1
			) a ON true
			LEFT JOIN registry_incident_date_summaries t ON t.incident_id = i.id
			LEFT JOIN registry_incident_impacts imp ON imp.incident_id = i.id
			LEFT JOIN LATERAL (
				SELECT
					count(es.id)::int AS evidence_count,
					(
						SELECT es_primary.url
						FROM registry_incident_evidence_sources es_primary
						WHERE es_primary.incident_id = i.id
						ORDER BY
							CASE WHEN es_primary.evidence_purpose = 'primary' THEN 0 ELSE 1 END,
							es_primary.display_order ASC
						LIMIT 1
					) AS primary_evidence_url
				FROM registry_incident_evidence_sources es
				WHERE es.incident_id = i.id
			) evidence ON true
			ORDER BY page.row_order NULLS LAST
		`);

		const total = rows[0]?.total_count ?? 0;
		const incidents = rows
			.filter((row) => row.id)
			.map(({ total_count: _totalCount, ...incident }) => incident);

		await translateRefs(
			lang,
			incidents.flatMap((incident) => [
				fieldRef(incident, 'title', {
					context: 'Incident title',
					recordType: 'incident',
					recordId: incident.id,
					fieldName: 'title'
				}),
				fieldRef(incident, 'short_description', {
					context: 'Incident short description',
					recordType: 'incident',
					recordId: incident.id,
					fieldName: 'description'
				}),
				fieldRef(incident, 'industry', {
					context: 'Affected organization industry',
					recordType: 'incident_victim',
					recordId: incident.victim_id ? `${incident.id}:${incident.victim_id}` : null,
					fieldName: 'industry'
				}),
				fieldRef(incident, 'impact_summary', {
					context: 'Incident impact summary',
					recordType: 'incident_impact',
					recordId: incident.id,
					fieldName: 'impact_description'
				})
			]),
			platform
		);

		return {
			incidents,
			total,
			page,
			pageSize,
			hasMore: offset + incidents.length < total
		};
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}
