/// <reference types="bun" />

import { expect, test } from 'bun:test';

import { containsPattern, MAX_SEARCH_TERMS, searchTerms } from './like';

test('search patterns match LIKE metacharacters literally', () => {
	expect(containsPattern('cantv')).toBe('%cantv%');
	expect(containsPattern('100%_a\\b')).toBe('%100\\%\\_a\\\\b%');
});

test('search text splits into distinct words that must all match', () => {
	expect(searchTerms('  CANTV   ransomware ')).toEqual(['CANTV', 'ransomware']);
	expect(searchTerms('¿CANTV? "filtración",')).toEqual(['CANTV', 'filtración']);
	expect(searchTerms('cantv CANTV Cantv')).toEqual(['cantv']);
	expect(searchTerms('Movilnet, C.A.')).toEqual(['Movilnet', 'C.A']);
	expect(searchTerms('a1 b2 c3 d4 e5 f6 g7 h8 i9 j10')).toHaveLength(MAX_SEARCH_TERMS);
	expect(MAX_SEARCH_TERMS).toBe(5);
});

test('single letters and stopwords are skipped when other words remain', () => {
	expect(searchTerms('ataque a la CANTV')).toEqual(['ataque', 'CANTV']);
	expect(searchTerms('attack on the CANTV network')).toEqual(['attack', 'CANTV', 'network']);
	expect(searchTerms('a e i o u s r n')).toEqual(['a', 'e', 'i', 'o', 'u']);
	expect(searchTerms('de')).toEqual(['de']);
});

test('empty and punctuation-only searches never widen to everything', () => {
	expect(searchTerms('')).toEqual([]);
	expect(searchTerms('   ')).toEqual([]);
	expect(searchTerms(null)).toEqual([]);
	// Only punctuation: kept as one literal term instead of being dropped.
	expect(searchTerms('%')).toEqual(['%']);
	expect(searchTerms('_ %')).toEqual(['_ %']);
});
