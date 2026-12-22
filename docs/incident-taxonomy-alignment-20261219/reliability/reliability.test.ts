import { describe, expect, test } from 'bun:test';
import { campaignKey, validateCodingRecord, verdict } from './compare.ts';
import { allocate } from './sample.ts';

describe('reliability helpers', () => {
	test('allocate rejects totals smaller than the per-stratum floor sum and sums exactly to total', () => {
		const strata = new Map([
			['a', 100],
			['b', 50],
			['c', 10],
			['d', 5]
		]);
		expect(() => allocate(strata, 6, 2)).toThrow(RangeError);
		const alloc = allocate(strata, 33, 2);
		const sum = [...alloc.values()].reduce((x, y) => x + y, 0);
		expect(sum).toBe(33);
		for (const [, count] of alloc) expect(count).toBeGreaterThanOrEqual(2);
	});

	test('campaignKey keeps #OpVenezuela and #OPVenezuela distinct while unifying Binary Guardians aliases', () => {
		expect(campaignKey('#OpVenezuela')).toBe('campaign-anonymous-cyber-hunters-2024');
		expect(campaignKey('#OPVenezuela')).toBe('campaign-glorysec-opvenezuela-2024');
		expect(campaignKey('#OpVenezuela')).not.toBe(campaignKey('#OPVenezuela'));

		expect(campaignKey('Campaña de The Binary Guardians contra portales gubernamentales')).toBe(
			'campaign-the-binary-guardians-2017'
		);
		expect(campaignKey('Campaña de The Binary Guardians contra portales venezolanos (7 de agosto de 2017)')).toBe(
			'campaign-the-binary-guardians-2017'
		);
	});

	test('validateCodingRecord rejects incomplete records missing coding arrays', () => {
		expect(() => validateCodingRecord({ id: 'inc-1' }, 'test.json')).toThrow(/missing required array/);
		expect(() =>
			validateCodingRecord(
				{ id: 'inc-1', assets: [], techniques: [], campaigns: [], secondary_rsit: [] },
				'test.json'
			)
		).toThrow(/at least one asset/);
		const valid = validateCodingRecord(
			{
				id: 'inc-1',
				assets: [{ asset_type: 'website', primary: true }],
				techniques: [],
				campaigns: [],
				secondary_rsit: []
			},
			'test.json'
		);
		expect(valid.id).toBe('inc-1');
	});

	test('verdict evaluates thresholds on unrounded alpha', () => {
		expect(verdict(0.79999)).toBe('tentative');
		expect(verdict(0.8)).toBe('reliable');
		expect(verdict(0.66699)).toBe('unreliable');
		expect(verdict(0.667)).toBe('tentative');
		expect(verdict(null)).toBe('undefined');
	});
});
