/// <reference types="bun" />

import { expect, test } from 'bun:test';
import { buildRecordSocialImagePath, type ShareImageSpec } from './recordShareContent';

function image(lang: 'es' | 'en'): ShareImageSpec {
	return {
		lang, kind: 'Registro', title: 'Título con ñ', metrics: [{ label: 'Incidentes', value: 12345 }],
		timeline: { title: 'Actividad', points: [{ year: 2025, value: 12345 }] },
		ranked: { title: 'Objetivos', items: [{ label: 'CANTV', value: 12345 }] }
	};
}

test('social image payloads retain language and apply its number format', () => {
	for (const lang of ['es', 'en'] as const) {
		const url = new URL(buildRecordSocialImagePath(image(lang)), 'https://example.com');
		const payload = JSON.parse(Buffer.from(url.searchParams.get('payload')!, 'base64url').toString());
		expect(payload.lang).toBe(lang);
		expect(payload.title).toBe('Título con ñ');
		expect(payload.ranked.items[0].value).toBe(lang === 'es' ? '12.345' : '12,345');
		expect(payload.metrics[0].value).toBe(lang === 'es' ? '12.345' : '12,345');
		expect(payload.timeline.points[0].value).toBe(12345);
	}
});

test('oversized social image payloads fall back to the image in the selected language', () => {
	const wide = '漢'.repeat(500);
	for (const lang of ['es', 'en'] as const) {
		const spec: ShareImageSpec = {
			...image(lang), kind: wide, eyebrow: wide, title: wide, description: wide, footnote: wide,
			metrics: Array.from({ length: 4 }, () => ({ label: wide, value: wide })),
			timeline: { title: wide, caption: wide, points: Array.from({ length: 12 }, () => ({ year: wide, value: 1 })) },
			highlight: { label: wide, value: wide, note: wide, context: wide },
			ranked: { title: wide, items: Array.from({ length: 4 }, () => ({ label: wide, value: 1 })) }
		};
		expect(buildRecordSocialImagePath(spec)).toBe(lang === 'es' ? '/brand/registrociberve-og.png' : '/brand/registrociberve-og-en.png');
	}
});
