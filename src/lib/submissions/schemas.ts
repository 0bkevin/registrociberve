import { z } from 'zod';

import { isSafeExternalUrl } from '$lib/security/url';

const emptyToUndefined = (value: unknown) =>
	typeof value === 'string' && value.trim() === '' ? undefined : value;

const requiredText = (label: string, min: number, max: number) =>
	z
		.string()
		.trim()
		.min(min, `${label} is too short.`)
		.max(max, `${label} is too long.`);

const optionalText = (max: number) =>
	z.preprocess(emptyToUndefined, z.string().trim().max(max, 'This field is too long.').optional());

const optionalUrl = z.preprocess(
	emptyToUndefined,
	z
		.string()
		.trim()
		.url('Enter a valid URL.')
		.max(2048, 'URL is too long.')
		.refine((value) => isSafeExternalUrl(value, { allowHttp: true }), 'Enter an http(s) URL.')
		.optional()
);

const optionalEmail = z.preprocess(
	emptyToUndefined,
	z.string().trim().email('Enter a valid email address.').max(254, 'Email is too long.').optional()
);

const optionalDate = z.preprocess(
	emptyToUndefined,
	z
		.string()
		.trim()
		.regex(/^\d{4}-\d{2}-\d{2}$/, 'Use YYYY-MM-DD.')
		.optional()
);

const recordReportTypes = ['incident', 'attacker', 'objective'] as const;

export const correctionReportSchema = z.object({
	recordType: z.enum(recordReportTypes),
	recordId: requiredText('Record id', 1, 160),
	recordTitle: optionalText(240),
	pageUrl: optionalText(2048),
	issue: requiredText('What is wrong', 12, 4000),
	suggestedCorrection: optionalText(4000),
	sourceUrl: optionalUrl,
	contactEmail: optionalEmail
});

const incidentSubmissionLinkSchema = z.object({
	url: z
		.string()
		.trim()
		.url('Enter a valid URL.')
		.max(2048, 'URL is too long.')
		.refine((value) => isSafeExternalUrl(value, { allowHttp: true }), 'Enter an http(s) URL.'),
	description: optionalText(500)
});

export const newIncidentSubmissionSchema = z.object({
	title: requiredText('Incident title', 5, 220),
	description: optionalText(4000),
	incidentDate: optionalDate,
	targetName: optionalText(240),
	attackerName: optionalText(240),
	links: z
		.array(incidentSubmissionLinkSchema)
		.min(1, 'Add at least one source link.')
		.max(10, 'Add no more than 10 links.'),
	contactEmail: optionalEmail
});

export type CorrectionReportInput = z.infer<typeof correctionReportSchema>;
export type SubmissionErrors = Record<string, string>;

export function formatSubmissionErrors(error: z.ZodError): SubmissionErrors {
	const errors: SubmissionErrors = {};

	for (const issue of error.issues) {
		const key = issue.path.join('.') || 'form';
		if (!(key in errors)) errors[key] = issue.message;
	}

	return errors;
}
