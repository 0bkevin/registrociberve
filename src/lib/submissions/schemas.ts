import { z } from 'zod';

import { isSafeExternalUrl } from '$lib/security/url';
import type { Lang } from '$lib/ui';
import { submissionCopy } from './messages';

const emptyToUndefined = (value: unknown) =>
	typeof value === 'string' && value.trim() === '' ? undefined : value;

function localizedFields(lang: Lang) {
	const t = submissionCopy(lang);
	const text = () => z.string({ error: t.invalidField }).trim();
	const requiredText = (label: string, min: number, max: number) =>
		text().min(min, t.tooShort(label)).max(max, t.tooLong(label));
	const optionalText = (max: number) =>
		z.preprocess(emptyToUndefined, text().max(max, t.fieldTooLong).optional());
	const url = text()
		.url(t.validUrl)
		.max(2048, t.urlTooLong)
		.refine((value) => isSafeExternalUrl(value, { allowHttp: true }), t.httpUrl);
	const optionalUrl = z.preprocess(emptyToUndefined, url.optional());
	const optionalEmail = z.preprocess(
		emptyToUndefined,
		text().email(t.validEmail).max(254, t.emailTooLong).optional()
	);
	const optionalDate = z.preprocess(
		emptyToUndefined,
		text().regex(/^\d{4}-\d{2}-\d{2}$/, t.dateFormat).optional()
	);
	return { t, requiredText, optionalText, url, optionalUrl, optionalEmail, optionalDate };
}

const recordReportTypes = ['incident', 'attacker', 'objective'] as const;

export function createCorrectionReportSchema(lang: Lang) {
	const { t, requiredText, optionalText, optionalUrl, optionalEmail } = localizedFields(lang);
	return z.object({
		recordType: z.enum(recordReportTypes, { error: t.invalidField }),
		recordId: requiredText(t.recordId, 1, 160),
		recordTitle: optionalText(240),
		pageUrl: optionalText(2048),
		issue: requiredText(t.issue, 12, 4000),
		suggestedCorrection: optionalText(4000),
		sourceUrl: optionalUrl,
		contactEmail: optionalEmail
	}, { error: t.invalidForm });
}

export function createNewIncidentSubmissionSchema(lang: Lang) {
	const { t, requiredText, optionalText, url, optionalEmail, optionalDate } = localizedFields(lang);
	const linkSchema = z.object({
		url,
		description: optionalText(500)
	}, { error: t.invalidField });
	return z.object({
		title: requiredText(t.incidentTitle, 5, 220),
		description: optionalText(4000),
		incidentDate: optionalDate,
		targetName: optionalText(240),
		attackerName: optionalText(240),
		links: z.array(linkSchema, { error: t.invalidField }).min(1, t.minLinks).max(10, t.maxLinks),
		contactEmail: optionalEmail
	}, { error: t.invalidForm });
}

export type CorrectionReportInput = z.infer<ReturnType<typeof createCorrectionReportSchema>>;
export type SubmissionErrors = Record<string, string>;

export function formatSubmissionErrors(error: z.ZodError): SubmissionErrors {
	const errors: SubmissionErrors = {};

	for (const issue of error.issues) {
		const key = issue.path.join('.') || 'form';
		if (!(key in errors)) errors[key] = issue.message;
	}

	return errors;
}
