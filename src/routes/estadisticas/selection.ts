/**
 * What a set of figures is filtered by. The page keeps one in the URL and an
 * expanded figure keeps its own, so every rule about filters lives here.
 */
import type { ChartFilterMeta, Row } from '$lib/components/charts/statsOptions';
import type { StatsFilters } from '$lib/server/statistics';
import type { Lang } from '$lib/ui';
import { FILTER_KEYS, facetParams, isFacetParam, looseLabel, type FacetParam, type FacetGroup } from './facets';

export type Selection = {
	/** Empty when that end is open. */
	from: string;
	to: string;
	/** Only the parameters that filter something. */
	lists: ReadonlyMap<FacetParam, string[]>;
};

export const EVERYTHING: Selection = { from: '', to: '', lists: new Map() };

/** The filters the server parsed, whose range closes an open end with a far date. */
export const selectionOf = (filters: StatsFilters): Selection => ({
	from: !filters.range || filters.range.from === '1970-01-01' ? '' : filters.range.from,
	to: !filters.range || filters.range.to === '2100-12-31' ? '' : filters.range.to,
	lists: new Map(facetParams.flatMap((param) => (filters[FILTER_KEYS[param]].length ? [[param, filters[FILTER_KEYS[param]]] as const] : [])))
});

export function paramsOf({ from, to, lists }: Selection, lang: Lang) {
	const params = new URLSearchParams({ lang });
	if (from) params.set('from', from);
	if (to) params.set('to', to);
	for (const [param, values] of lists) params.set(param, values.join(','));
	return params;
}

/** The same filters, whatever the order they were chosen in. */
export const isSame = (a: Selection, b: Selection) => {
	const key = ({ from, to, lists }: Selection) => JSON.stringify([from, to, [...lists].map(([param, values]) => [param, values.toSorted()]).sort()]);
	return key(a) === key(b);
};

export const listOf = ({ lists }: Selection, param: FacetParam) => lists.get(param) ?? [];
export const countOf = ({ from, to, lists }: Selection) => [...lists.values()].reduce((n, values) => n + values.length, from || to ? 1 : 0);

export function withList(selection: Selection, param: FacetParam, values: string[]): Selection {
	const lists = new Map(selection.lists);
	if (values.length) lists.set(param, values);
	else lists.delete(param);
	return { ...selection, lists };
}

/** What a mark stands for, on top of the rest. */
export const withFilter = (selection: Selection, { range, filters = [] }: ChartFilterMeta): Selection =>
	filters.reduce((all, { param, values }) => (isFacetParam(param) ? withList(all, param, values) : all), range ? { ...selection, from: range.from, to: range.to } : selection);

/** A row stays marked while it is what the figures are filtered by. */
export const isOn = (selection: Selection, { filter }: Row) =>
	!!filter?.filters?.length &&
	filter.filters.every(({ param, values }) => {
		const active = isFacetParam(param) ? listOf(selection, param) : [];
		return active.length === values.length && values.every((value) => active.includes(value));
	});

export function withRow(selection: Selection, row: Row): Selection {
	if (!row.filter) return selection;
	return withFilter(selection, isOn(selection, row) ? { filters: row.filter.filters?.map(({ param }) => ({ param, values: [] })) } : row.filter);
}

export function periodOf({ from, to }: Selection, lang: Lang) {
	const L = (es: string, en: string) => (lang === 'es' ? es : en);
	const format = new Intl.DateTimeFormat(L('es-VE', 'en-US'), { day: 'numeric', month: 'short', year: 'numeric' });
	const day = (date: string) => format.format(new Date(`${date}T00:00:00`));
	if (from && to) return `${day(from)} – ${day(to)}`;
	if (from) return `${L('Desde', 'From')} ${day(from)}`;
	if (to) return `${L('Hasta', 'Until')} ${day(to)}`;
	return L('Todo el registro', 'All time');
}

/** Every filter in words, with the selection left once it is taken off. */
export function chipsOf(selection: Selection, groups: FacetGroup[], lang: Lang) {
	const facets = groups.flatMap((group) => group.facets);
	const loose: Partial<Record<FacetParam, string>> = lang === 'es' ? { publisher: 'Publicador', data_type: 'Dato expuesto' } : { publisher: 'Publisher', data_type: 'Exposed data' };
	const lists = [...selection.lists].flatMap(([param, values]) => {
		const facet = facets.find((f) => f.param === param);
		return values.map((value) => ({
			key: `${param}:${value}`,
			label: `${facet?.label ?? loose[param] ?? param}: ${facet?.options.find((option) => option.value === value)?.label ?? looseLabel(param, value, lang)}`,
			left: withList(selection, param, values.filter((v) => v !== value))
		}));
	});
	return selection.from || selection.to ? [{ key: 'range', label: periodOf(selection, lang), left: { ...selection, from: '', to: '' } }, ...lists] : lists;
}
