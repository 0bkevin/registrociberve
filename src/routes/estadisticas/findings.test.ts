import { describe, expect, test } from 'bun:test';

import type { Statistics } from '$lib/server/statistics';
import { csvOf, figuresOf } from './figures';
import { findingsOf, peaksOf, percent, sidesOf, splitOf } from './findings';
import { DIMS, flowOf, flowTopOf, layoutFlow, NONE, REST } from './flow';

type Incident = Statistics['incidents'][number];
const incident = (type: string, year: number, level = 'claimed', more: Partial<Incident> = {}): Incident => ({
	date: `${year}-05-01`, type, level, official: false, theft_claimed: false, theft_confirmed: false, exposed: [],
	sectors: ['government'], orgs: ['government'], victims: [], actor_types: [], actors: [], unlisted_actor: false, sources: [], campaigns: [], ...more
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
		repeats: { targets: 0, incidents: 0, actors: 0, actors_once: 0 },
		campaigns: [],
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
		expect(findingsOf(claims, 'es').theft()).toEqual({ claims: 2, proven: 0, text: '2 incidentes incluyen un reclamo de robo de datos. El afectado o una autoridad no confirmó la exposición en ninguno.' });
	});
	test('keeps the claimed, repeated and confirmed amounts apart', () => {
		const claim = (amount: number, group: string | null = null) => incident('data_leak', 2026, 'claimed', { exposed: [{ basis: 'claimed', amount, unit: 'records', group }] });
		const amounts = statistics([claim(36_000_000, 'identity'), claim(30_000_000, 'identity'), incident('data_leak', 2026, 'confirmed', { exposed: [{ basis: 'confirmed', amount: 30_000, unit: 'people', group: null }] })]);
		expect(findingsOf(amounts, 'es').volume().text).toBe('En 2 incidentes se reclama una cantidad: suman 66 millones de registros, o 36 millones si solo se cuenta una vez lo que podría repetirse. El mayor reclamo es de 36 millones; sin él quedan 30 millones. Lo confirmado son 30.000 personas, en 1 incidente.');
		expect(findingsOf(statistics([claim(500)]), 'en').volume().text).toBe('1 incident claims an amount: 500 records. No amount is confirmed.');
		expect(figuresOf(statistics([incident('data_leak', 2026)]), 'es').figures.volume.empty).toBe(true);
		expect(figuresOf(amounts, 'en').figures.volume.table('')[1]).toEqual(['Claimed', 2, 66_000_000, 36_000_000, 30_000_000, 33_000_000]);
	});
	test('orders the types from criminals to hacktivists', () => {
		const actors = statistics([
			...times(4, () => incident('defacement', 2026, 'claimed', { actor_types: ['hacktivist'] })),
			...times(3, () => incident('ransomware', 2026, 'claimed', { actor_types: ['criminal'] })),
			incident('ransomware', 2026, 'claimed', { actor_types: ['unknown'] })
		]);
		expect(splitOf(actors)).toMatchObject({ left: 3, right: 4, rows: [{ type: 'ransomware' }, { type: 'defacement' }] });
	});
	test('tells who led before and who leads now', () => {
		const turned = statistics([
			...times(21, () => incident('defacement', 2024, 'claimed', { actor_types: ['hacktivist'] })),
			...times(2, () => incident('ransomware', 2024, 'claimed', { actor_types: ['criminal'] })),
			...times(30, () => incident('ransomware', 2026, 'claimed', { actor_types: ['criminal'], orgs: ['private'] }))
		]);
		expect(findingsOf(turned, 'es').turn()).toBe('En 2024 predominaban los hacktivistas (21 incidentes frente a 2); en 2026, los criminales (30 incidentes frente a 0).');
		expect(findingsOf(turned, 'es').sides()).toBe('Contra el Estado, lo más frecuente es desfiguración o alteración (91%); contra las empresas, ransomware o extorsión (100%).');
		expect(sidesOf(turned)).toMatchObject({ left: 23, right: 30 });
	});
	test('names an actor or a campaign only when it explains the month', () => {
		const peaks = peaksOf(
			statistics([...times(12, () => incident('defacement', 2017, 'claimed', { actors: [0], campaigns: ['c1'] })), ...times(11, () => incident('data_leak', 2026)), incident('data_leak', 2026, 'claimed', { actors: [0] })], {
				byAttacker: [{ label: 'Grupo', id: 'a', logo: null, actor_type: 'hacktivist', count: 13 }],
				campaigns: [{ id: 'c1', name: 'Campaña' }]
			})
		);
		expect(peaks).toMatchObject([
			{ month: '2017-05', count: 12, actor: { name: 'Grupo', count: 12 }, campaign: { name: 'Campaña' } },
			{ month: '2026-05', count: 12, actor: null, campaign: null }
		]);
	});
	test('counts an incident once in the flow, however many bands it draws', () => {
		const flow = flowOf(
			statistics([incident('data_leak', 2026, 'claimed', { sectors: ['government', 'finance'], actor_types: ['criminal'] }), incident('data_leak', 2026)], {
				bySectorType: [{ sector: 'government', type: 'data_leak', count: 2, official: 0 }, { sector: 'finance', type: 'data_leak', count: 1, official: 0 }]
			}),
			'kind'
		);
		expect(flow.nodes.actor).toEqual([{ dim: 'actor', key: 'criminal', count: 1 }, { dim: 'actor', key: NONE, count: 1 }]);
		expect(flow.nodes.sector.map((n) => [n.key, n.count])).toEqual([['government', 2], ['finance', 1]]);
		expect(flow.nodes.type).toEqual([{ dim: 'type', key: 'data_leak', count: 2 }]);
		const { boxes, bands } = layoutFlow(flow, [...DIMS], { height: 300, gap: 6, slot: 24, node: 9 });
		expect(bands).toHaveLength(6);
		for (const dim of DIMS) expect(Math.max(...boxes[dim].map((b) => b.y + b.h))).toBeLessThanOrEqual(300.01);
	});
	test('writes a table a spreadsheet can open safely', () => {
		expect(csvOf([['Actor', 'Incidentes'], ['A, "B"', 2], ['=1+1', 3]])).toBe(['Actor,Incidentes', '"A, ""B""",2', "'=1+1,3", ''].join('\r\n'));
	});
	test('keeps a share that rounds to nothing visible', () => {
		expect([percent(1, 535), percent(0, 535), percent(3, 0)]).toEqual(['<1%', '0%', '0%']);
	});
	test('counts each incident once in flow hover summaries across multi-actor and multi-sector records', () => {
		const multi = statistics(
			[
				incident('data_leak', 2026, 'claimed', { sectors: ['government', 'finance'], actor_types: ['criminal', 'unknown'] }),
				incident('data_leak', 2026, 'claimed', { sectors: ['government'], actor_types: ['criminal'] })
			],
			{
				bySectorType: [
					{ sector: 'government', type: 'data_leak', count: 2, official: 0 },
					{ sector: 'finance', type: 'data_leak', count: 1, official: 0 }
				]
			}
		);
		const flow = flowOf(multi, 'kind');
		expect(flowTopOf(flow, 'sector', 'government')).toEqual([
			{ dim: 'actor', key: 'criminal', count: 2 },
			{ dim: 'type', key: 'data_leak', count: 2 }
		]);
		expect(flowTopOf(flow, 'type', 'data_leak')).toEqual([
			{ dim: 'actor', key: 'criminal', count: 2 },
			{ dim: 'sector', key: 'government', count: 2 }
		]);
	});
	test('counts under the other actors the incidents they share with a listed one', () => {
		const shared = incident('data_leak', 2026, 'claimed', { actor_types: ['criminal'], actors: [0], unlisted_actor: true });
		const alone = incident('data_leak', 2026, 'claimed', { actor_types: ['criminal'], actors: [], unlisted_actor: true });
		const flow = flowOf(statistics([shared, alone], { byAttacker: [{ label: 'LockBit', id: null, logo: null, actor_type: 'criminal', count: 1 }] }), 'name');
		expect(flow.nodes.actor.map(({ key, count }) => [key, count])).toEqual([['LockBit', 1], [REST, 2]]);
	});
	test('matches notes and singular grammar to small filtered subsets', () => {
		const small = statistics(
			[
				incident('data_leak', 2026, 'claimed', { actor_types: ['unknown'] }),
				incident('ransomware', 2026, 'confirmed'),
				incident('ransomware', 2026, 'confirmed')
			],
			{
				byActorType: [{ actor_type: 'unknown', type: 'data_leak', count: 1 }]
			}
		);
		expect(findingsOf(small, 'en').evidence()).toBe('1 of 3 incidents (33%) remains unverified.');
		const figs = figuresOf(small, 'es').figures;
		expect(figs.response.note).toBeUndefined();
		expect(figs.responseTypes.note).toBeUndefined();
		expect(figs.turn.note).toBe('No incluye a los actores de tipo desconocido (1 incidente).');
	});
});
