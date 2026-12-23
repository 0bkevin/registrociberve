import { describe, expect, test } from 'bun:test';

import { mix, stackedBars, type ChartTokens } from './statsOptions';

const tokens: ChartTokens = {
	brand: 'rgb(128, 32, 48)', foreground: 'rgb(32, 24, 24)', muted: 'rgb(96, 88, 88)',
	border: 'rgb(192, 184, 184)', track: 'rgb(240, 232, 232)', card: 'rgb(248, 240, 240)', font: 'sans-serif'
};

describe('shared chart images', () => {
	const series = [{ name: 'A', color: tokens.brand, values: [1, 2] }, { name: 'B', color: tokens.muted, values: [3, 4] }];

	test('stacks its series unless they are grouped', () => {
		const stacks = (grouped: boolean) => [stackedBars(['x', 'y'], series, tokens, String, { grouped }).series].flat().map((s) => (s && 'stack' in s ? s.stack : undefined));
		expect(stacks(false)).toEqual(['all', 'all']);
		expect(stacks(true)).toEqual([undefined, undefined]);
	});
	test('mixes two resolved colors', () => {
		expect(mix('rgb(0, 0, 0)', 'rgba(100, 200, 40, 0.5)', 0.5)).toBe('rgb(50, 100, 20)');
	});
});
