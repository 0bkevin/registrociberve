import { describe, expect, test } from 'bun:test';

import type { Statistics } from '$lib/server/statistics';
import { findingsOf, percent, splitOf } from './findings';

type Incident = Statistics['incidents'][number];
const incident = (type: string, year: number, level = 'claimed', more: Partial<Incident> = {}): Incident => ({
	id: crypto.randomUUID(), date: `${year}-05-01`, type, level, official: false, theft_claimed: false, theft_confirmed: false, ...more
});
const times = (n: number, make: () => Incident) => Array.from({ length: n }, make);

/** The payload the server would count for these incidents, all in one sector. */
function statistics(incidents: Incident[], more: Partial<Statistics> = {}): Statistics {
	const count = (key: 'type' | 'level') =>
		[...new Set(incidents.map((i) => i[key]))].map((label) => ({ label, count: incidents.filter((i) => i[key] === label).length })).sort((a, b) => b.count - a.count);
	return {
		summary: { total_incidents: incidents.length, total_victims: incidents.length, total_sources: incidents.length * 2 },
		incidents,
		bySectorType: count('type').map((r) => ({ sector: 'government', type: r.label, count: r.count, official: 0 })),
		byAttackType: count('type'),
		byEvidenceLevel: count('level'),
		byPrimaryAsset: [],
		topAttackTechniques: [],
		attackCoverage: { with_technique: 0 },
		byVictim: [],
		byAttacker: [],
		byActorType: [],
		attribution: { with_actor: incidents.length, self_claimed: 0 },
		bySourceCategory: [],
		sourcesPerIncident: { avg: 2, one: 0 },
		filterOptions: {
			types: [], evidenceLevels: [], assetTypes: [], tactics: [], techniques: [], sectors: [], orgTypes: [], victims: [], criticalities: [],
			actors: [], actorTypes: [], motivations: [], attributionConfidences: [], affectedScopes: [], sourceCategories: []
		},
		...more
	};
}
const read = (data: Statistics, lang: 'es' | 'en' = 'es') => findingsOf(data, lang).summary().map((p) => p.text).join('');

describe('statistics findings', () => {
	const data = statistics([...times(25, () => incident('service_disruption', 2024, 'confirmed')), ...times(40, () => incident('data_leak', 2026))]);

	test('names the leading type and the year another one led', () => {
		expect(findingsOf(data, 'es').types()).toBe('Filtración o venta de datos es el tipo más frecuente: 40 de 65 incidentes (62%). No siempre fue así: en 2024 predominó interrupción de servicio.');
	});
	test('contrasts the types whose evidence differs', () => {
		expect(findingsOf(data, 'en').evidence()).toContain('100% of service disruption is confirmed; of data leak or sale, 0%.');
	});
	test('drops what a filter makes empty or tied', () => {
		const one = statistics([incident('data_leak', 2026)]);
		expect(read(one)).toBe('En 2026, el registro documenta 1 incidente contra 1 organización o persona. ');
		const tied = statistics([...times(12, () => incident('data_leak', 2026)), ...times(12, () => incident('defacement', 2026))]);
		expect(findingsOf(tied, 'es').types()).toBe('');
		expect(findingsOf(tied, 'es').actors()).toBe('');
	});
	test('never turns a claim of stolen data into a theft', () => {
		const claims = statistics([incident('data_leak', 2026, 'claimed', { theft_claimed: true }), incident('data_leak', 2026, 'claimed', { theft_claimed: true })]);
		expect(findingsOf(claims, 'es').theft()).toEqual({ claims: 2, proven: 0, text: '2 incidentes incluyen un reclamo de robo de datos. En ninguno está confirmado el robo.' });
	});
	test('orders the types from criminals to hacktivists', () => {
		const actors = statistics([incident('defacement', 2026), incident('ransomware', 2026)], {
			byActorType: [{ actor_type: 'hacktivist', type: 'defacement', count: 4 }, { actor_type: 'criminal', type: 'ransomware', count: 3 }, { actor_type: 'unknown', type: 'ransomware', count: 9 }]
		});
		expect(splitOf(actors)).toMatchObject({ criminal: 3, hacktivist: 4, rows: [{ type: 'ransomware' }, { type: 'defacement' }] });
	});
	test('keeps a share that rounds to nothing visible', () => {
		expect([percent(1, 535), percent(0, 535), percent(3, 0)]).toEqual(['<1%', '0%', '0%']);
	});
});
