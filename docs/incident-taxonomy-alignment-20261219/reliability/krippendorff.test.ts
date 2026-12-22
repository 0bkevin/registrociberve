import { describe, expect, test } from 'bun:test';
import { alpha, interval, masi, masiAlpha, nominalAlpha } from './krippendorff.ts';

const _ = null;

// Krippendorff (2011), "Computing Krippendorff's Alpha-Reliability", section C:
// 4 observers x 12 units, values 1-5, with missing data. Published results:
// nominal alpha = 0.743, interval alpha = 0.849.
const canonical = [
	[1, 2, 3, 3, 2, 1, 4, 1, 2, _, _, _],
	[1, 2, 3, 3, 2, 2, 4, 1, 2, 5, _, 3],
	[_, 3, 3, 3, 2, 3, 4, 2, 2, 5, 1, _],
	[1, 2, 3, 3, 2, 4, 4, 1, 2, 5, 1, _]
];

describe('Krippendorff alpha', () => {
	test('reproduces the published nominal alpha (0.743) of the canonical 4x12 example', () => {
		const r = nominalAlpha(canonical);
		expect(r.alpha).toBeCloseTo(0.743, 3);
		// Unit 12 has a single value and is not pairable.
		expect(r.units).toBe(11);
		expect(r.pairable).toBe(40);
	});

	test('reproduces the published interval alpha (0.849) with the same coincidence matrix', () => {
		expect(alpha(canonical, interval).alpha).toBeCloseTo(0.849, 3);
	});

	test('reproduces the binary two-observer example (alpha = 0.095)', () => {
		const r = nominalAlpha([
			[0, 1, 0, 0, 0, 0, 0, 0, 1, 0],
			[1, 1, 1, 0, 0, 1, 0, 0, 0, 0]
		]);
		expect(r.alpha).toBeCloseTo(1 - (19 * 4) / (14 * 6), 10);
		expect(r.alpha).toBeCloseTo(0.095, 3);
	});

	test('hand-computed case: 2 coders, 4 units', () => {
		// o_aa = 2, o_ab = o_ba = 1, o_bb = 4; n_a = 3, n_b = 5, n = 8
		// alpha = 1 - (n - 1) * o_ab_total / (n_a * n_b * 2) = 1 - 7 * 2 / 30
		const r = nominalAlpha([
			['a', 'a', 'b', 'b'],
			['a', 'b', 'b', 'b']
		]);
		expect(r.alpha).toBeCloseTo(16 / 30, 12);
	});

	test('perfect agreement with variation gives 1', () => {
		expect(nominalAlpha([['x', 'y', 'z', 'x'], ['x', 'y', 'z', 'x'], ['x', 'y', _, 'x']]).alpha).toBe(1);
	});

	test('no variation is undefined (NaN), not 1', () => {
		const r = nominalAlpha([['x', 'x', 'x'], ['x', 'x', 'x']]);
		expect(r.expectedDisagreement).toBe(0);
		expect(r.alpha).toBeNaN();
	});

	test('fewer than two pairable values is undefined', () => {
		expect(nominalAlpha([['x', _], [_, 'y']]).alpha).toBeNaN();
	});

	test('systematic disagreement is negative', () => {
		expect(nominalAlpha([['a', 'b', 'a', 'b'], ['b', 'a', 'b', 'a']]).alpha).toBeLessThan(0);
	});

	test('nominal key does not conflate number 1 and string "1"', () => {
		const mixed: (number | string)[][] = [
			[1, '1', 1, '1'],
			['1', 1, '1', 1]
		];
		const r = nominalAlpha(mixed);
		expect(r.alpha).toBeLessThan(0);
	});
});

describe('MASI distance and alpha', () => {
	const s = (...x: string[]) => new Set(x);

	test('distance values from Passonneau (2006)', () => {
		expect(masi(s('a', 'b'), s('a', 'b'))).toBe(0);
		expect(masi(s('a', 'b'), s('a'))).toBeCloseTo(1 - (1 / 2) * (2 / 3), 12);
		expect(masi(s('a', 'b'), s('b', 'c'))).toBeCloseTo(1 - (1 / 3) * (1 / 3), 12);
		expect(masi(s('a'), s('b'))).toBe(1);
		expect(masi(s(), s())).toBe(0);
		expect(masi(s(), s('a'))).toBe(1);
	});

	test('equal sets in any order are one value; perfect agreement gives 1', () => {
		const r = masiAlpha([
			[s('a', 'b'), s(), s('c')],
			[s('b', 'a'), s(), s('c')]
		]);
		expect(r.alpha).toBe(1);
	});

	test('singleton sets reduce to nominal alpha', () => {
		const nominal = nominalAlpha(canonical).alpha;
		const sets = canonical.map((row) => row.map((v) => (v === null ? null : s(String(v)))));
		expect(masiAlpha(sets).alpha).toBeCloseTo(nominal, 12);
	});

	test('partial overlap is penalised less than disjoint sets', () => {
		const partial = masiAlpha([
			[s('a', 'b'), s('c'), s()],
			[s('a'), s('c'), s()]
		]).alpha;
		const disjoint = masiAlpha([
			[s('a', 'b'), s('c'), s()],
			[s('d'), s('c'), s()]
		]).alpha;
		expect(partial).toBeGreaterThan(disjoint);
		expect(partial).toBeLessThan(1);
	});
});
