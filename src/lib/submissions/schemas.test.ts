/// <reference types="bun" />

import { describe, expect, test } from 'bun:test';

import {
	createCorrectionReportSchema,
	createNewIncidentSubmissionSchema,
	formatSubmissionErrors
} from './schemas';

describe('localized submission validation', () => {
	test('valid submissions produce the same normalized data in both languages', () => {
		const input = {
			title: '  Incidente documentado  ',
			links: [{ url: ' https://example.com/source ', description: '  Fuente pública  ' }],
			contactEmail: ' '
		};
		const spanish = createNewIncidentSubmissionSchema('es').parse(input);
		const english = createNewIncidentSubmissionSchema('en').parse(input);
		expect(spanish).toEqual(english);
		expect(spanish.title).toBe('Incidente documentado');
		expect(spanish.contactEmail).toBeUndefined();
		expect(spanish.links[0]).toEqual({
			url: 'https://example.com/source',
			description: 'Fuente pública'
		});
	});

	test('Spanish and English schemas retain separate messages for nested and missing fields', () => {
		const spanishSchema = createNewIncidentSubmissionSchema('es');
		const englishSchema = createNewIncidentSubmissionSchema('en');
		const input = { links: [{ url: 'invalid' }] };
		const spanish = spanishSchema.safeParse(input);
		const english = englishSchema.safeParse(input);
		if (spanish.success || english.success) throw new Error('Invalid input was accepted.');
		expect(formatSubmissionErrors(spanish.error)).toEqual({
			title: 'Revisa este campo.',
			'links.0.url': 'Introduce una URL válida.'
		});
		expect(formatSubmissionErrors(english.error)).toEqual({
			title: 'Check this field.',
			'links.0.url': 'Enter a valid URL.'
		});
	});

	for (const lang of ['es', 'en'] as const) {
		test(`${lang}: malformed form bodies use localized messages without Zod defaults`, () => {
			const schema = createCorrectionReportSchema(lang);
			const result = schema.safeParse({ recordType: 'invalid', recordId: 42, issue: null, sourceUrl: 'ftp://example.com', contactEmail: 'invalid' });
			if (result.success) throw new Error('Malformed body was accepted.');
			const errors = formatSubmissionErrors(result.error);
			expect(errors.recordType).toBe(lang === 'es' ? 'Revisa este campo.' : 'Check this field.');
			expect(errors.recordId).toBe(errors.recordType);
			expect(errors.issue).toBe(errors.recordType);
			expect(errors.sourceUrl).toBe(lang === 'es' ? 'Introduce una URL que empiece por http:// o https://.' : 'Enter an http(s) URL.');
			expect(errors.contactEmail).toBe(lang === 'es' ? 'Introduce un correo electrónico válido.' : 'Enter a valid email address.');
			const empty = schema.safeParse(null);
			if (empty.success) throw new Error('Empty body was accepted.');
			expect(formatSubmissionErrors(empty.error).form).toBe(lang === 'es' ? 'Revisa los campos del formulario.' : 'Check the form fields.');
		});

		test(`${lang}: localization preserves source requirements and unsafe URL rejection`, () => {
			const incident = createNewIncidentSubmissionSchema(lang);
			const correction = createCorrectionReportSchema(lang);
			const title = 'Incidente documentado';
			expect(incident.safeParse({ title, links: [] }).success).toBe(false);
			expect(incident.safeParse({
				title,
				links: Array.from({ length: 11 }, () => ({ url: 'https://example.com/source' }))
			}).success).toBe(false);
			for (const url of ['javascript:alert(1)', 'ftp://example.com/source', 'https://user:pass@example.com']) {
				expect(incident.safeParse({ title, links: [{ url }] }).success).toBe(false);
				expect(correction.safeParse({
					recordType: 'incident',
					recordId: 'record-id',
					issue: 'La fecha requiere una revisión.',
					sourceUrl: url
				}).success).toBe(false);
			}
		});
	}
});
