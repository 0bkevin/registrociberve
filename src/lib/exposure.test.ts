import { describe, expect, test } from 'bun:test';

import { amountText, exposureTotals, type Exposed } from './exposure';

const claim = (amount: number, group: string | null = null): { exposed: Exposed[] } => ({ exposed: [{ basis: 'claimed', amount, unit: 'records', group }] });

describe('exposure totals', () => {
	test('counts the largest claim of a group once and keeps the full sum apart', () => {
		const { claimed } = exposureTotals([claim(30, 'identity'), claim(36, 'identity'), claim(8), claim(2), { exposed: [] }]);
		expect(claimed).toEqual({ incidents: 4, total: 76, distinct: 46, largest: 36, withoutLargest: 40, median: 19, unit: 'records' });
	});
	test('names people only for a single incident, because several may hold the same ones', () => {
		const people: { exposed: Exposed[] } = { exposed: [{ basis: 'confirmed', amount: 30_000, unit: 'people', group: null }] };
		expect(exposureTotals([people]).confirmed.unit).toBe('people');
		expect(exposureTotals([people, people]).confirmed.unit).toBe('records');
	});
	test('never adds what a third party counted or a victim confirmed to the claims', () => {
		const both = exposureTotals([{ exposed: [{ basis: 'claimed', amount: 10, unit: 'records', group: null }, { basis: 'counted', amount: 4, unit: 'records', group: null }] }]);
		expect([both.claimed.total, both.counted.total, both.confirmed.total]).toEqual([10, 4, 0]);
	});
	test('reads large amounts rounded, in both languages', () => {
		expect(amountText(597_696_192, 'records', 'es')).toBe('598 millones de registros');
		expect(amountText(26_591_696, 'records', 'en')).toBe('26.6 million records');
		expect(amountText(30_000, 'people', 'es')).toBe('30.000 personas');
	});
});
