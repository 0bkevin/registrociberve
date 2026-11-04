/**
 * Pure shaping for MCP tool results. These functions decide exactly which
 * fields leave the server: only what the public site already shows, without
 * presentation-only data (logos, share-card counters, social handles) and with
 * a canonical public URL on every record so answers can cite the registry.
 *
 * Kept free of database and environment imports so it can be unit tested.
 */
import type { ClaimPage } from '$lib/server/records/claims';
import type { AttackerRecord } from '$lib/server/records/attacker';
import type { IncidentRecord } from '$lib/server/records/incident';
import type { VictimRecord } from '$lib/server/records/victim';
import type { IncidentListResult } from '$lib/server/incidents';
import type { SearchResults } from '$lib/server/search';
import { localizedUrl } from '$lib/seo';
import { safeExternalUrl } from '$lib/security/url';
import type { Lang } from '$lib/ui';

export type UrlContext = { origin: string; lang: Lang };

export const recordUrl = (
	kind: 'incident' | 'victim' | 'attacker',
	id: string,
	{ origin, lang }: UrlContext
) => {
	const base = kind === 'incident' ? '/incidentes' : kind === 'victim' ? '/victimas' : '/atacantes';
	return localizedUrl(`${base}/${encodeURIComponent(id)}`, origin, lang);
};

/** External links pass the same check the website applies before rendering them. */
export const externalUrl = (value: string | null | undefined) =>
	safeExternalUrl(value, { allowHttp: true }) ?? null;

const urlOrNull = (kind: 'incident' | 'victim' | 'attacker', id: string | null, ctx: UrlContext) =>
	id ? recordUrl(kind, id, ctx) : null;

export function shapeSearchResults(results: SearchResults, ctx: UrlContext) {
	return {
		incidents: results.incidents.map((incident) => ({
			...incident,
			url: recordUrl('incident', incident.id, ctx)
		})),
		threat_actors: results.actors.map((actor) => ({
			...actor,
			url: recordUrl('attacker', actor.id, ctx)
		})),
		victims: results.objectives.map((victim) => ({
			...victim,
			url: recordUrl('victim', victim.id, ctx)
		}))
	};
}

/** Lists carry a short excerpt; get_incident returns the full text. */
export const LIST_EXCERPT_CHARS = 280;

export function excerpt(value: string | null, maxLength = LIST_EXCERPT_CHARS) {
	if (!value) return value;
	const text = value.replace(/\s+/g, ' ').trim();
	if (text.length <= maxLength) return text;
	const cut = text.slice(0, maxLength - 1);
	const wordEnd = cut.lastIndexOf(' ');
	return `${(wordEnd > maxLength * 0.6 ? cut.slice(0, wordEnd) : cut).trimEnd()}…`;
}

export function shapeIncidentList(result: IncidentListResult, ctx: UrlContext) {
	return {
		scope: 'main_registry' as const,
		total: result.total,
		page: result.page,
		page_size: result.pageSize,
		has_more: result.hasMore,
		incidents: result.incidents.map(
			({ country: _country, impact_summary: _impact, short_description, ...incident }) => ({
				...incident,
				description_excerpt: excerpt(short_description),
				primary_evidence_url: externalUrl(incident.primary_evidence_url),
				url: recordUrl('incident', incident.id, ctx),
				victim_url: urlOrNull('victim', incident.victim_id, ctx)
			})
		)
	};
}

export function shapeIncident(record: IncidentRecord, ctx: UrlContext) {
	const { incident, victim, attacker, verification } = record;
	// Free text leaves the server only where the public page displays it. The
	// page never shows analyst review notes (internal workflow logs: sessions,
	// tooling) or ambiguity notes, nor the decision timestamp; best_source_url
	// duplicates an entry in `sources`.
	const {
		detailed_description: _detailed,
		classification_id: _classificationId,
		registry_decided_at: _decidedAt,
		short_description: description,
		...incidentFields
	} = incident;
	const { social_links: _social, logo_path: _victimLogo, ...victimFields } = victim;
	const { logo_path: _attackerLogo, attack_vector_id: _vectorId, ...attackerFields } = attacker;
	const {
		review_recommendation: _recommendation,
		review_notes: _reviewNotes,
		ambiguities_conflicts: _ambiguities,
		best_source_url: _bestSource,
		...verificationFields
	} = verification;

	return {
		incident: {
			...incidentFields,
			description,
			url: recordUrl('incident', incident.id, ctx)
		},
		victim: victim.id
			? {
					...victimFields,
					website_url: externalUrl(victimFields.website_url),
					url: recordUrl('victim', victim.id, ctx)
				}
			: null,
		additional_victims: record.additional_victims.map(({ logo_path: _logo, ...item }) => ({
			...item,
			url: urlOrNull('victim', item.id, ctx)
		})),
		threat_actor: attacker.id
			? { ...attackerFields, url: recordUrl('attacker', attacker.id, ctx) }
			: null,
		additional_threat_actors: record.additional_attackers.map(({ logo_path: _logo, ...item }) => ({
			...item,
			url: urlOrNull('attacker', item.id, ctx)
		})),
		severity: record.severity,
		timeline: record.timeline,
		impact: record.impact,
		sources: record.sources.map(({ published_at_raw: _raw, ...source }) => ({
			...source,
			url: externalUrl(source.url)
		})),
		verification: verificationFields
	};
}

export function shapeVictim(record: VictimRecord, ctx: UrlContext) {
	const {
		social_links: _social,
		logo_path: _logo,
		country: _country,
		country_code: _countryCode,
		state: _state,
		city: _city,
		employee_count_min: _employeeMin,
		employee_count_max: _employeeMax,
		...victim
	} = record.victim;

	return {
		victim: {
			...victim,
			website_url: externalUrl(victim.website_url),
			url: recordUrl('victim', victim.id, ctx)
		},
		summary: record.summary,
		incidents: record.incidents.map(({ attacker_type: attackerRole, ...incident }) => ({
			...incident,
			attacker_role: attackerRole,
			url: recordUrl('incident', incident.id, ctx)
		}))
	};
}

export function shapeAttacker(record: AttackerRecord, ctx: UrlContext) {
	const {
		logo_path: _logo,
		malware_type: _malwareType,
		malware_family: _malwareFamily,
		variant: _variant,
		attack_vector: _attackVector,
		...actor
	} = record.attacker;

	return {
		threat_actor: { ...actor, url: recordUrl('attacker', actor.id, ctx) },
		summary: record.summary,
		incidents: record.incidents.map(({ victim_country: _country, ...incident }) => ({
			...incident,
			url: recordUrl('incident', incident.id, ctx)
		}))
	};
}

export function shapeClaimPage(result: ClaimPage, ctx: UrlContext) {
	return {
		scope: 'outside_main_registry' as const,
		total: result.total,
		page: result.page,
		total_pages: result.totalPages,
		status_filter: result.filters.status,
		records: result.records.map((record) => ({
			...record,
			url: recordUrl('incident', record.id, ctx)
		}))
	};
}

/** Statistics sections returned when the caller does not ask for specific ones. */
export const DEFAULT_STATISTICS_SECTIONS = [
	'summary',
	'recentWindows',
	'byYear',
	'bySector',
	'byAttackType',
	'byVector',
	'bySeverity',
	'byVictimCriticality',
	'publicServiceExposure',
	'byVictim',
	'byAttacker',
	'byActorMotivation',
	'byAttributionConfidence',
	'byAttributionBasis',
	'bySourceCategory',
	'evidencePerIncident',
	'evidenceStrength',
	'impactSummary',
	'officialResponse'
] as const;

/**
 * Sections the statistics queries already cut to a top-N ranking. Their rows
 * are the most frequent entries, not every entity in scope.
 */
export const RANKED_STATISTICS_SECTIONS: Partial<Record<string, number>> = {
	byVictim: 12,
	byAttacker: 12,
	topPublishers: 15,
	exposedDataTypes: 15,
	actorSectorMatrix: 40
};

/** Larger sections that are only returned on explicit request. */
export const EXTRA_STATISTICS_SECTIONS = [
	'byMonth',
	'byAffectedScope',
	'topPublishers',
	'byEvidenceBucket',
	'timelineLag',
	'byTimelineLagBucket',
	'sourceCoverage',
	'impactDimensions',
	'exposedRecordBuckets',
	'exposedDataTypes',
	'sectorTypeMatrix',
	'actorSectorMatrix',
	'orgTypeMatrix',
	'typesByMonth',
	'sankeyTriples',
	'kpiTrends',
	'filterOptions'
] as const;

export const STATISTICS_SECTIONS = [
	...DEFAULT_STATISTICS_SECTIONS,
	...EXTRA_STATISTICS_SECTIONS
] as const;

export type StatisticsSection = (typeof STATISTICS_SECTIONS)[number];

/**
 * Picks the requested sections out of the full statistics payload and caps
 * every list at `maxRows`, reporting which lists were cut so an answer never
 * presents a truncated ranking as complete. `byYear` covers the whole filtered
 * history (dated incidents); `undated_incidents` makes it add up to the total.
 */
export function shapeStatistics(
	stats: Record<string, unknown>,
	sections: readonly StatisticsSection[],
	maxRows: number
): Record<string, unknown> & {
	truncated_lists: Record<string, { returned: number; total: number }>;
	ranked_top_n: Record<string, number>;
} {
	const output: Record<string, unknown> = {};
	const truncated: Record<string, { returned: number; total: number }> = {};
	const ranked: Record<string, number> = {};

	const cap = (key: string, value: unknown) => {
		if (!Array.isArray(value) || value.length <= maxRows) return value;
		truncated[key] = { returned: maxRows, total: value.length };
		return value.slice(0, maxRows);
	};

	for (const section of sections) {
		if (!(section in stats)) continue;
		const value = stats[section];

		if (section === 'filterOptions' && value && typeof value === 'object') {
			output.filterOptions = Object.fromEntries(
				Object.entries(value).map(([key, list]) => [key, cap(`filterOptions.${key}`, list)])
			);
			continue;
		}

		if (section === 'byYear' && Array.isArray(value)) {
			const dated = value.reduce((sum, row) => sum + (Number(row?.count) || 0), 0);
			const total = Number((stats.summary as { total_incidents?: unknown } | undefined)?.total_incidents);
			if (Number.isFinite(total)) output.undated_incidents = Math.max(0, total - dated);
		}

		if (section === 'impactSummary' && value && typeof value === 'object') {
			// Large sums arrive as bigint strings; expose them as numbers when exact.
			output.impactSummary = Object.fromEntries(
				Object.entries(value).map(([key, field]) => {
					const number = typeof field === 'string' && /^\d+$/.test(field) ? Number(field) : NaN;
					return [key, Number.isSafeInteger(number) ? number : field];
				})
			);
			continue;
		}

		const limit = RANKED_STATISTICS_SECTIONS[section];
		if (limit !== undefined) ranked[section] = limit;
		output[section] = cap(section, value);
	}

	return { ...output, truncated_lists: truncated, ranked_top_n: ranked };
}
