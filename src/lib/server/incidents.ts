import { createSql, type Sql } from '$lib/server/db/runtime';
import type { Lang } from '$lib/ui';
import { fieldRef, translateRefs } from '$lib/server/translation';

export type IncidentRow = {
	id: string;
	source_key: string;
	title: string | null;
	slug: string | null;
	short_description: string | null;
	incident_type: string | null;
	incident_status: string | null;
	verification_status: string | null;
	impact_level: string | null;
	victim_id: string | null;
	victim_name: string | null;
	sector: string | null;
	industry: string | null;
	organization_type: string | null;
	country: string | null;
	attacker_name: string | null;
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

export type IncidentListFilters = {
	search?: string | null;
	status?: string | null;
	type?: FacetParam;
	sector?: FacetParam;
	orgType?: FacetParam;
	actor?: FacetParam;
	year?: FacetParam;
	hasSources?: boolean | null;
	sort?: string | null;
	page?: number | null;
	pageSize?: number | null;
};

export type IncidentSummary = {
	total: number;
	verified: number;
	partial: number;
	unverified: number;
	evidence_count: number;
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

const normalizePage = (value: number | null | undefined) => Math.max(1, Math.floor(value ?? 1));
const normalizePageSize = (value: number | null | undefined) =>
	Math.min(MAX_PAGE_SIZE, Math.max(1, Math.floor(value ?? INCIDENT_PAGE_SIZE)));

const normalizeText = (value: string | null | undefined) => value?.trim() ?? '';
const normalizeOption = (value: string | null | undefined) => {
	const normalized = value?.trim();
	return normalized && normalized !== 'all' ? normalized : '';
};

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

const orderByFor = (sql: Sql, sort: string) => {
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

/**
 * The shared filter predicate, reused verbatim by both the count and the page
 * queries so the two can never drift. Every facet is expressed against `i.id`
 * (free-text, type, sector, org type, actor, year, has-sources, and the legacy
 * verification status), so the fragment drops into any `FROM incidents i` scope
 * without extra joins.
 */
// Multi-select facets arrive as comma-joined strings (or arrays); split, trim,
// and drop the "all" sentinel. An empty list means the facet isn't constraining.
const toList = (value: FacetParam): string[] => {
	const raw = Array.isArray(value) ? value : (value ?? '').split(',');
	return raw.map((v) => String(v).trim()).filter((v) => v !== '' && v !== 'all');
};

const incidentWhere = (sql: Sql, filters: IncidentListFilters) => {
	const search = normalizeText(filters.search);
	const status = normalizeOption(filters.status) || null;
	const types = toList(filters.type);
	const sectors = toList(filters.sector);
	const orgTypes = toList(filters.orgType);
	const actors = toList(filters.actor);
	const years = toList(filters.year)
		.map((v) => Number(v))
		.filter((v) => Number.isInteger(v));
	const hasSources = filters.hasSources === true;

	return sql`
			(
				${search} = ''
				OR concat_ws(' ', i.title, i.incident_type, i.description) ILIKE ${`%${search}%`}
				OR EXISTS (
					SELECT 1
					FROM incident_victims v_search
					WHERE
						v_search.incident_id = i.id
						AND concat_ws(' ', v_search.name, v_search.sector, v_search.industry, v_search.organization_type) ILIKE ${`%${search}%`}
				)
				OR EXISTS (
					SELECT 1
					FROM incident_attackers a_search
					WHERE
						a_search.incident_id = i.id
						AND concat_ws(' ', a_search.name, a_search.incident_role, a_search.observed_summary) ILIKE ${`%${search}%`}
				)
			)
			AND (${status}::text IS NULL OR i.verification_status::text = ${status})
			${
				types.length
					? sql`AND i.incident_type::text IN ${sql(types)}`
					: sql``
			}
			${
				sectors.length
					? sql`AND EXISTS (
						SELECT 1 FROM incident_victims fv
						WHERE fv.incident_id = i.id AND fv.sector::text IN ${sql(sectors)}
					)`
					: sql``
			}
			${
				orgTypes.length
					? sql`AND EXISTS (
						SELECT 1 FROM incident_victims fo
						WHERE fo.incident_id = i.id AND fo.organization_type::text IN ${sql(orgTypes)}
					)`
					: sql``
			}
			${
				actors.length
					? sql`AND EXISTS (
						SELECT 1 FROM incident_attackers fa
						WHERE fa.incident_id = i.id AND fa.name IN ${sql(actors)}
					)`
					: sql``
			}
			${
				years.length
					? sql`AND EXTRACT(YEAR FROM (
						SELECT COALESCE(ds.primary_timeline_date, ds.attacker_claimed_at, ds.publicly_reported_at)
						FROM incident_date_summaries ds
						WHERE ds.incident_id = i.id
					))::int IN ${sql(years)}`
					: sql``
			}
			AND (
				${hasSources} = false
				OR EXISTS (
					SELECT 1 FROM incident_evidence_sources fe WHERE fe.incident_id = i.id
				)
			)
		`;
};

export async function loadIncidentOptions(platform?: App.Platform | null) {
	const sql = createSql(platform);

	try {
		const [types, statuses, sectors, orgTypes, actors, years] = await Promise.all([
			sql<{ value: string }[]>`
				SELECT DISTINCT incident_type AS value
				FROM incidents
				WHERE incident_type IS NOT NULL
				ORDER BY incident_type ASC
			`,
			sql<{ value: string }[]>`
				SELECT DISTINCT verification_status AS value
				FROM incidents
				WHERE verification_status IS NOT NULL
				ORDER BY verification_status ASC
			`,
			sql<{ value: string }[]>`
				SELECT DISTINCT sector AS value
				FROM incident_victims
				WHERE sector IS NOT NULL
				ORDER BY sector ASC
			`,
			sql<{ value: string }[]>`
				SELECT DISTINCT organization_type AS value
				FROM incident_victims
				WHERE organization_type IS NOT NULL
				ORDER BY organization_type ASC
			`,
			// Actors ranked by how many incidents they appear in: the menu surfaces
			// the most active first, capped so a long tail never floods the list.
			sql<{ value: string }[]>`
				SELECT name AS value
				FROM incident_attackers
				WHERE name IS NOT NULL AND name <> ''
				GROUP BY name
				ORDER BY count(DISTINCT incident_id) DESC, name ASC
				LIMIT 80
			`,
			sql<{ value: number }[]>`
				SELECT DISTINCT EXTRACT(YEAR FROM COALESCE(
					primary_timeline_date, attacker_claimed_at, publicly_reported_at
				))::int AS value
				FROM incident_date_summaries
				WHERE COALESCE(primary_timeline_date, attacker_claimed_at, publicly_reported_at) IS NOT NULL
				ORDER BY value DESC
			`
		]);

		return {
			typeOptions: types.map((row) => row.value),
			statusOptions: statuses.map((row) => row.value),
			sectorOptions: sectors.map((row) => row.value),
			orgTypeOptions: orgTypes.map((row) => row.value),
			actorOptions: actors.map((row) => row.value),
			yearOptions: years.map((row) => row.value)
		};
	} finally {
		await sql.end({ timeout: 1 });
	}
}

export async function loadIncidentSummary(platform?: App.Platform | null) {
	const sql = createSql(platform);

	try {
		const [summary] = await sql<IncidentSummary[]>`
			SELECT
				count(*)::int AS total,
				count(*) FILTER (WHERE verification_status = 'verified')::int AS verified,
				count(*) FILTER (WHERE verification_status = 'partially_verified')::int AS partial,
				count(*) FILTER (WHERE verification_status = 'unverified')::int AS unverified,
				(SELECT count(*)::int FROM incident_evidence_sources) AS evidence_count
			FROM incidents
		`;

		return summary;
	} finally {
		await sql.end({ timeout: 1 });
	}
}

export async function loadIncidentPage(
	filters: IncidentListFilters = {},
	lang: Lang = 'es',
	platform?: App.Platform | null
): Promise<IncidentListResult> {
	const sql = createSql(platform);
	const sort = normalizeSort(filters.sort);
	const page = normalizePage(filters.page);
	const pageSize = normalizePageSize(filters.pageSize);
	const offset = (page - 1) * pageSize;
	const orderBy = orderByFor(sql, sort);
	const where = incidentWhere(sql, filters);

	try {
		const [totalRow] = await sql<{ total: number }[]>`
			SELECT count(DISTINCT i.id)::int AS total
			FROM incidents i
			WHERE ${where}
		`;

		const incidents = await sql<IncidentRow[]>`
			WITH filtered_incidents AS (
				SELECT
					i.id,
					i.title AS title_sort,
					(
						SELECT min(v_sort.name)
						FROM incident_victims v_sort
						WHERE v_sort.incident_id = i.id
					) AS victim_sort,
					COALESCE(t.primary_timeline_date, t.attacker_claimed_at, t.publicly_reported_at) AS timeline_sort,
					(
						SELECT count(*)
						FROM incident_evidence_sources es_sort
						WHERE es_sort.incident_id = i.id
					) AS evidence_sort
				FROM incidents i
				LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
				WHERE ${where}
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
				i.id::text AS id,
				i.id::text AS source_key,
				i.title,
				i.id::text AS slug,
				i.description AS short_description,
				i.incident_type,
				i.incident_status,
				i.verification_status,
				i.impact_level,
				v.victim_id,
				v.name AS victim_name,
				v.sector,
				v.industry,
				v.organization_type,
				NULL::text AS country,
				a.name AS attacker_name,
				t.primary_timeline_date::text AS best_estimated_incident_date,
				t.attacker_claimed_at::text AS actor_claim_date,
				t.publicly_reported_at::text AS first_public_report_date,
				imp.victim_risk_rating AS victim_risk_level,
				imp.impact_description AS impact_summary,
				COALESCE(evidence.evidence_count, 0)::int AS evidence_count,
				evidence.primary_evidence_url
			FROM paged_incidents page
			JOIN incidents i ON i.id = page.id
			LEFT JOIN LATERAL (
				SELECT
					v_item.name,
					v_item.victim_id::text,
					v_item.sector,
					v_item.industry,
					v_item.organization_type
				FROM incident_victims v_item
				WHERE v_item.incident_id = i.id
				ORDER BY v_item.name ASC NULLS LAST, v_item.victim_id ASC
				LIMIT 1
			) v ON true
			LEFT JOIN LATERAL (
				SELECT a_item.name
				FROM incident_attackers a_item
				WHERE a_item.incident_id = i.id
				ORDER BY a_item.name ASC NULLS LAST, a_item.attacker_id ASC
				LIMIT 1
			) a ON true
			LEFT JOIN incident_date_summaries t ON t.incident_id = i.id
			LEFT JOIN incident_impacts imp ON imp.incident_id = i.id
			LEFT JOIN LATERAL (
				SELECT
					count(es.id)::int AS evidence_count,
					(
						SELECT es_primary.url
						FROM incident_evidence_sources es_primary
						WHERE es_primary.incident_id = i.id
						ORDER BY
							CASE WHEN es_primary.evidence_purpose = 'primary' THEN 0 ELSE 1 END,
							es_primary.display_order ASC
						LIMIT 1
					) AS primary_evidence_url
				FROM incident_evidence_sources es
				WHERE es.incident_id = i.id
			) evidence ON true
			ORDER BY page.row_order
		`;

		const total = totalRow?.total ?? 0;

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
		await sql.end({ timeout: 1 });
	}
}
