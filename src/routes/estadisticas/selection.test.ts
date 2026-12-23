import { describe, expect, test } from 'bun:test';

import type { StatsFilters } from '$lib/server/statistics';
import { FILTER_KEYS, facetParams, type FacetGroup } from './facets';
import { by } from './figures';
import { chipsOf, countOf, EVERYTHING, isOn, isSame, listOf, paramsOf, periodOf, selectionOf, withFilter, withList, withRow } from './selection';

const ransomware = withList(EVERYTHING, 'type', ['ransomware']);
const row = { label: 'Ransomware', value: 3, filter: by('type', 'ransomware') };

/** What the server parses from a link; importing it here would ask for a database. */
function parsed(params: URLSearchParams) {
	const [from, to] = [params.get('from'), params.get('to')];
	const lists = facetParams.map((param) => [FILTER_KEYS[param], params.get(param)?.split(',') ?? []]);
	return { range: from || to ? { from: from ?? '1970-01-01', to: to ?? '2100-12-31' } : null, ...Object.fromEntries(lists) } as StatsFilters;
}

describe('a selection of filters', () => {
	test('comes back whole from the link that carries it', () => {
		const selection = withFilter(withList(ransomware, 'org', ['government', 'state_owned']), { range: { from: '2024-01-01', to: '2024-12-31' } });
		expect(isSame(selectionOf(parsed(paramsOf(selection, 'es'))), selection)).toBe(true);
	});
	test('keeps an open end open', () => {
		const since = { ...EVERYTHING, from: '2024-01-01' };
		expect(selectionOf(parsed(paramsOf(since, 'es')))).toEqual(since);
	});
	test('is the same in any order', () => {
		const other = withList(withList(EVERYTHING, 'sector', ['media', 'finance']), 'type', ['ransomware']);
		expect(isSame(withList(ransomware, 'sector', ['finance', 'media']), other)).toBe(true);
		expect(isSame(ransomware, EVERYTHING)).toBe(false);
	});
	test('a row adds its filter and takes it off again, without touching the rest', () => {
		const media = withList(EVERYTHING, 'sector', ['media']);
		const pressed = withRow(media, row);
		expect(isOn(pressed, row)).toBe(true);
		expect(listOf(pressed, 'sector')).toEqual(['media']);
		expect(isSame(withRow(pressed, row), media)).toBe(true);
		expect(countOf(media)).toBe(1);
	});
	test('reads each filter in words and says what is left without it', () => {
		const groups: FacetGroup[] = [{ title: 'Incidente', facets: [{ param: 'type', label: 'Tipo', options: [{ value: 'ransomware', label: 'Ransomware o extorsión' }] }] }];
		const chips = chipsOf({ ...ransomware, from: '2024-01-01' }, groups, 'es');
		expect(chips.map((chip) => chip.label)).toEqual([periodOf({ ...EVERYTHING, from: '2024-01-01' }, 'es'), 'Tipo: Ransomware o extorsión']);
		expect(isSame(chips[0].left, ransomware)).toBe(true);
		expect(countOf(chips[1].left)).toBe(1);
	});
});
