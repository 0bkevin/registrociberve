/// <reference types="bun" />

import { expect, test } from 'bun:test';

import {
	DEFAULT_STATISTICS_SECTIONS,
	excerpt,
	externalUrl,
	shapeIncident,
	recordUrl,
	shapeIncidentList,
	shapeStatistics,
	shapeVictim
} from './shape';

const ctx = { origin: 'https://registrociberve.com', lang: 'en' as const };

test('record URLs point at the localized public page', () => {
	expect(recordUrl('incident', 'kfc-claim', ctx)).toBe(
		'https://registrociberve.com/incidentes/kfc-claim?lang=en'
	);
	expect(recordUrl('victim', 'a/b', { ...ctx, lang: 'es' })).toBe(
		'https://registrociberve.com/victimas/a%2Fb?lang=es'
	);
	expect(recordUrl('attacker', 'x', ctx)).toBe('https://registrociberve.com/atacantes/x?lang=en');
});

test('excerpts cut long text on a word boundary and keep short text', () => {
	expect(excerpt(null)).toBeNull();
	expect(excerpt('  short\n text ')).toBe('short text');
	const long = 'palabra '.repeat(80);
	const cut = excerpt(long, 50)!;
	expect(cut.length).toBeLessThanOrEqual(50);
	expect(cut.endsWith('palabra…')).toBe(true);
});

test('incident lists carry excerpts and URLs, not full impact text', () => {
	const shaped = shapeIncidentList(
		{
			total: 1,
			page: 1,
			pageSize: 10,
			hasMore: false,
			incidents: [
				{
					id: 'i1',
					title: 'T',
					short_description: 'x'.repeat(1000),
					incident_type: null,
					impact_level: null,
					victim_id: 'v1',
					victim_name: 'V',
					sector: null,
					industry: null,
					organization_type: null,
					country: null,
					attacker_name: null,
					best_estimated_incident_date: null,
					actor_claim_date: null,
					first_public_report_date: null,
					victim_risk_level: null,
					impact_summary: 'long impact text',
					evidence_count: 2,
					primary_evidence_url: 'https://example.org/source'
				}
			]
		},
		ctx
	);
	const [row] = shaped.incidents;
	expect(shaped.scope).toBe('main_registry');
	expect(row.description_excerpt!.length).toBeLessThanOrEqual(280);
	expect(row).not.toHaveProperty('impact_summary');
	expect(row).not.toHaveProperty('short_description');
	expect(row.url).toBe('https://registrociberve.com/incidentes/i1?lang=en');
	expect(row.victim_url).toBe('https://registrociberve.com/victimas/v1?lang=en');
});

test('victim profiles drop presentation-only fields', () => {
	const shaped = shapeVictim(
		{
			victim: {
				id: 'v1',
				name: 'Org',
				website_url: 'https://org.example',
				domain: 'org.example',
				sector: 'government',
				industry: null,
				organization_type: 'government',
				victim_kind: 'organization',
				criticality: 'essential',
				public_service: true,
				country: null,
				country_code: null,
				state: null,
				city: null,
				employee_count_min: null,
				employee_count_max: null,
				social_links: [{ platform: 'x', url: 'https://x.com/org' }],
				logo_path: '/logos/org.png'
			},
			summary: { incident_count: 1, first_incident_date: null, last_incident_date: null, high_impact_count: 0 },
			share_stats: { registry_total: 1, victim_total: 1, rank: 1 },
			incidents: [
				{
					id: 'i1',
					title: 'T',
					short_description: null,
					incident_type: null,
					impact_level: null,
					incident_date: null,
					attacker_name: 'A',
					attacker_type: 'claimed_actor'
				}
			]
		},
		ctx
	);
	expect(shaped.victim).not.toHaveProperty('logo_path');
	expect(shaped.victim).not.toHaveProperty('social_links');
	expect(shaped).not.toHaveProperty('share_stats');
	expect(shaped.incidents[0].attacker_role).toBe('claimed_actor');
	expect(shaped.incidents[0]).not.toHaveProperty('attacker_type');
});

test('statistics keep requested sections, cap every list and report undated incidents', () => {
	const stats = {
		summary: { total_incidents: 5 },
		byMonth: [{ year: 2026, month: 1, count: 1 }],
		byYear: [
			{ year: 2019, count: 1 },
			{ year: 2025, count: 2 },
			{ year: 2026, count: 1 }
		],
		bySector: [
			{ label: 'a', count: 2 },
			{ label: 'b', count: 1 }
		],
		sankeyTriples: [{ count: 1 }],
		filterOptions: { sectors: ['a', 'b', 'c'] }
	};

	const compact = shapeStatistics(stats, DEFAULT_STATISTICS_SECTIONS, 2);
	expect(compact).not.toHaveProperty('sankeyTriples');
	expect(compact).not.toHaveProperty('byMonth');
	// Totals come from the full history, not the windowed monthly chart.
	expect(compact.byYear).toEqual([
		{ year: 2019, count: 1 },
		{ year: 2025, count: 2 }
	]);
	expect(compact.undated_incidents).toBe(1);
	expect(compact.truncated_lists).toEqual({ byYear: { returned: 2, total: 3 } });
	expect(compact.ranked_top_n).toEqual({});

	const extra = shapeStatistics(stats, ['filterOptions'], 2);
	expect(extra.filterOptions).toEqual({ sectors: ['a', 'b'] });
	expect(extra.truncated_lists).toEqual({ 'filterOptions.sectors': { returned: 2, total: 3 } });
});

test('external URLs keep only safe http(s) links', () => {
	expect(externalUrl('https://example.org/a')).toBe('https://example.org/a');
	expect(externalUrl('http://example.org/')).toBe('http://example.org/');
	expect(externalUrl('javascript:alert(1)')).toBeNull();
	expect(externalUrl('https://user:pass@example.org/')).toBeNull();
	expect(externalUrl(null)).toBeNull();
});

test('statistics flag top-N rankings and return exact sums as numbers', () => {
	const shaped = shapeStatistics(
		{
			byAttacker: [{ label: 'a', count: 3 }],
			impactSummary: { total_exposed_records: '1500', huge: '99999999999999999999', max_exposed_records: null }
		},
		['byAttacker', 'impactSummary'],
		25
	);
	expect(shaped.ranked_top_n).toEqual({ byAttacker: 12 });
	expect(shaped.impactSummary).toEqual({
		total_exposed_records: 1500,
		huge: '99999999999999999999',
		max_exposed_records: null
	});
});

test('incident records drop free text the public page never displays', () => {
	const record = {
		incident: { id: 'i1', title: 'T', short_description: 'D', detailed_description: 'D', classification_id: 'c1', registry_decided_at: '2026-10-13' },
		victim: { id: null, social_links: [], logo_path: null },
		additional_victims: [],
		attacker: { id: null, logo_path: null, attack_vector_id: null },
		additional_attackers: [],
		severity: {},
		timeline: { events: [] },
		impact: {},
		sources: [{ id: 's1', url: 'javascript:alert(1)', published_at_raw: null }],
		verification: {
			official_statement_exists: false,
			best_source_url: 'https://example.org',
			missing_evidence: ['official confirmation'],
			ambiguities_conflicts: ['Root re-rendered the post'],
			review_notes: ['Owner cli-340, session 01a0562e, gpt-5.6-luna/xhigh'],
			review_recommendation: null
		}
	} as unknown as Parameters<typeof shapeIncident>[0];

	const shaped = shapeIncident(record, ctx);
	const text = JSON.stringify(shaped);
	expect(shaped.verification).toEqual({ official_statement_exists: false, missing_evidence: ['official confirmation'] });
	expect(shaped.incident).not.toHaveProperty('registry_decided_at');
	expect(shaped.incident.description).toBe('D');
	expect(shaped.sources[0].url).toBeNull();
	expect(text).not.toMatch(/session|luna|Root re-rendered|example\.org/);
});
