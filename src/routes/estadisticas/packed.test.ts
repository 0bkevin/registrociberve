import { describe, expect, test } from 'bun:test';
import { packed } from './packed';

describe('packed', () => {
	test('marks fill the box without leaving it', () => {
		for (const [count, width, height] of [[145, 1280, 520], [145, 300, 400], [161, 60, 400], [7, 900, 90]]) {
			const { across, pitch } = packed(count, width, height, 1000);
			expect(across * pitch).toBeLessThanOrEqual(width + 1e-6);
			expect(Math.ceil(count / across) * pitch).toBeLessThanOrEqual(height + 1e-6);
			// Any larger and they would not fit.
			const more = pitch * 1.001;
			expect(Math.floor(width / more) * Math.floor(height / more)).toBeLessThan(count);
		}
	});
	test('a few marks stop growing and go side by side', () => {
		expect(packed(3, 1200, 500, 72)).toEqual({ across: 3, pitch: 72 });
		expect(packed(30, 1200, 500, 72)).toEqual({ across: 16, pitch: 72 });
		expect(packed(0, 1200, 500, 72).pitch).toBe(72);
	});
});
