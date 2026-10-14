import { json } from '@sveltejs/kit';

import { saveCorrectionReport } from '$lib/server/appwrite';
import { createDb, schema } from '$lib/server/db';
import { usesEmbeddedDatabase } from '$lib/server/db/runtime';
import { checkRateLimit, readJsonPayload, verifySameOrigin } from '$lib/server/request-protection';
import { verifySubmissionProtection } from '$lib/server/submission-protection';
import { createCorrectionReportSchema, formatSubmissionErrors } from '$lib/submissions/schemas';
import { submissionCopy } from '$lib/submissions/messages';

import type { RequestHandler } from './$types';

const MAX_BODY_BYTES = 48 * 1024;

export const POST: RequestHandler = async (event) => {
	const { request, locals } = event;
	const t = submissionCopy(locals.lang);

	const origin = verifySameOrigin(event);
	if (!origin.ok) return origin.response;

	const rateLimit = checkRateLimit(event, {
		namespace: 'report-correction',
		limit: 5,
		windowMs: 10 * 60 * 1000
	});
	if (!rateLimit.ok) return rateLimit.response;

	const payload = await readJsonPayload(request, MAX_BODY_BYTES, locals.lang);
	if (!payload.ok) return payload.response;
	const body = payload.body;

	const protection = await verifySubmissionProtection(event, body, { action: 'report-correction' });
	if (!protection.ok) {
		return json(
			{ message: protection.errors.form, errors: protection.errors },
			{ status: protection.status }
		);
	}

	const result = createCorrectionReportSchema(locals.lang).safeParse(body);
	if (!result.success) {
		return json(
			{ message: t.checkFields, errors: formatSubmissionErrors(result.error) },
			{ status: 400 }
		);
	}

	let connection: ReturnType<typeof createDb> | null = null;

	try {
		const report = {
			recordType: result.data.recordType,
			recordId: result.data.recordId,
			recordTitle: result.data.recordTitle,
			pageUrl: result.data.pageUrl,
			issue: result.data.issue,
			suggestedCorrection: result.data.suggestedCorrection,
			sourceUrl: result.data.sourceUrl,
			contactEmail: result.data.contactEmail
		};

		if (usesEmbeddedDatabase()) {
			await saveCorrectionReport(report);
		} else {
			connection = createDb(event.platform);
			await connection.db.insert(schema.recordCorrectionReports).values(report);
		}

		return json({ ok: true }, { status: 201 });
	} catch (cause) {
		console.error(cause);
		return json(
			{ message: t.saveCorrectionFailed, errors: { form: t.saveCorrectionFailed } },
			{ status: 500 }
		);
	} finally {
		await connection?.sql.end({ timeout: 1 });
	}
};
