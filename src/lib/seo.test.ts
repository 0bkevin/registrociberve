/// <reference types="bun" />

import { expect, test } from 'bun:test';
import { localizedPath } from './seo';

test('localized navigation preserves encoded filters and fragments while replacing the language', () => {
	const path = '/incidentes?search=correo%3Fcontacto%3Dsi%26nombre%3DJos%C3%A9&lang=es#fuentes';
	const url = new URL(localizedPath(path, 'en'), 'https://example.com');
	expect(url.pathname).toBe('/incidentes');
	expect(url.searchParams.get('search')).toBe('correo?contacto=si&nombre=José');
	expect(url.searchParams.getAll('lang')).toEqual(['en']);
	expect(url.hash).toBe('#fuentes');
});
