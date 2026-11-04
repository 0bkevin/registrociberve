/// <reference types="bun" />

import { expect, test } from 'bun:test';

import { containsPattern } from './like';

test('search patterns match LIKE metacharacters literally', () => {
	expect(containsPattern('cantv')).toBe('%cantv%');
	expect(containsPattern('100%_a\\b')).toBe('%100\\%\\_a\\\\b%');
});
