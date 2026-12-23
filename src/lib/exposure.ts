/**
 * How much data the incidents are said to have exposed, by who gives the
 * amount. A record is a row of data, not a person, and amounts of different
 * incidents may hold the same rows: see GUIDE §15.
 */
import type { Lang } from '$lib/ui';

/** From the weakest to the strongest: whoever claims it, a third party that had the data, the victim or an authority. */
export const EXPOSURE_BASES = ['claimed', 'counted', 'confirmed'] as const;
export type ExposureBasis = (typeof EXPOSURE_BASES)[number];
export type ExposureUnit = 'records' | 'people' | 'accounts' | 'files';

/** What stands for an incident on one basis: its largest amount of records, people or accounts. */
export type Exposed = {
	basis: ExposureBasis;
	amount: number;
	/** Incidents of the same group may hold the same data. */
	group: string | null;
};
export type ExposureTotal = {
	incidents: number;
	total: number;
	/** With only the largest incident of each group. */
	distinct: number;
	median: number;
};

export function exposureTotals(incidents: { exposed: Exposed[] }[]): Record<ExposureBasis, ExposureTotal> {
	const totalOf = (basis: ExposureBasis): ExposureTotal => {
		const rows = incidents.flatMap((i) => i.exposed.filter((e) => e.basis === basis));
		const amounts = rows.map((r) => r.amount).sort((a, b) => a - b);
		const largest = new Map<string, number>();
		for (const { group, amount } of rows) if (group) largest.set(group, Math.max(largest.get(group) ?? 0, amount));
		const middle = Math.floor(amounts.length / 2);
		return {
			incidents: rows.length,
			total: amounts.reduce((n, a) => n + a, 0),
			distinct: rows.reduce((n, r) => n + (r.group ? 0 : r.amount), 0) + [...largest.values()].reduce((n, a) => n + a, 0),
			median: amounts.length % 2 ? amounts[middle] : amounts.length ? Math.round((amounts[middle - 1] + amounts[middle]) / 2) : 0
		};
	};
	return { claimed: totalOf('claimed'), counted: totalOf('counted'), confirmed: totalOf('confirmed') };
}

/** "598 millones", "26,6 million" or "30.000": claims do not deserve more digits. */
export function roundAmount(n: number, lang: Lang) {
	const locale = lang === 'es' ? 'es-VE' : 'en-US';
	return new Intl.NumberFormat(locale, n < 1e6 ? {} : { notation: 'compact', compactDisplay: 'long', maximumSignificantDigits: 3 }).format(n);
}

/** The same with its unit: Spanish says "598 millones de registros" but "30.000 registros". */
export function recordsText(n: number, lang: Lang) {
	if (lang === 'en') return `${roundAmount(n, lang)} ${n === 1 ? 'record' : 'records'}`;
	return `${roundAmount(n, lang)}${n < 1e6 ? '' : ' de'} ${n === 1 ? 'registro' : 'registros'}`;
}
