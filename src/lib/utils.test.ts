import { expect, test } from 'bun:test';

import { otherNames } from './utils';

test('keeps only the aliases that add something to the name', () => {
	expect(otherNames('#Op15O (2013)', ['#Op15O'])).toEqual([]);
	expect(otherNames('N33 (2011)', ['Campaña N33'])).toEqual([]);
	expect(otherNames('Operación Hecatombe Venezuela (2026)', ['Operation Hecatombe', 'OpHecatombeVzla'])).toEqual(['Operation Hecatombe', 'OpHecatombeVzla']);
});
