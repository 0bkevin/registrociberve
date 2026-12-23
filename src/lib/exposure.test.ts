import { describe, expect, test } from 'bun:test';

import { exposureTotals, recordsText, type Exposed } from './exposure';

const claim = (amount: number, group: string | null = null): { exposed: Exposed[] } => ({ exposed: [{ basis: 'claimed', amount, group }] });

describe('exposure totals', () => {
	test('counts the largest claim of a group once and keeps the full sum apart', () => {
		const { claimed } = exposureTotals([claim(30, 'identity'), claim(36, 'identity'), claim(8), claim(2), { exposed: [] }]);
		expect(claimed).toEqual({ incidents: 4, total: 76, distinct: 46, median: 19 });
	});
	test('never adds what a third party counted or a victim confirmed to the claims', () => {
		const both = exposureTotals([{ exposed: [{ basis: 'claimed', amount: 10, group: null }, { basis: 'counted', amount: 4, group: null }] }]);
		expect([both.claimed.total, both.counted.total, both.confirmed.total]).toEqual([10, 4, 0]);
	});
	test('reads large amounts rounded, in both languages', () => {
		expect(recordsText(597_696_192, 'es')).toBe('598 millones de registros');
		expect(recordsText(26_591_696, 'en')).toBe('26.6 million records');
		expect(recordsText(30_000, 'es')).toBe('30.000 registros');
	});
});
