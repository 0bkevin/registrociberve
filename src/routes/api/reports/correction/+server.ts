import { json } from '@sveltejs/kit';

import { db, schema } from '$lib/server/db';
import { correctionReportSchema, formatSubmissionErrors } from '$lib/submissions/schemas';

import type { RequestHandler } from './$types';

export const POST: RequestHandler = async ({ request }) => {
	let body: unknown;

	try {
		body = await request.json();
	} catch {
		return json({ message: 'Invalid JSON payload.', errors: { form: 'Invalid JSON payload.' } }, { status: 400 });
	}

	const result = correctionReportSchema.safeParse(body);
	if (!result.success) {
		return json(
			{ message: 'Check the highlighted fields.', errors: formatSubmissionErrors(result.error) },
			{ status: 400 }
		);
	}

	try {
		await db.insert(schema.recordCorrectionReports).values({
			recordType: result.data.recordType,
			recordId: result.data.recordId,
			recordTitle: result.data.recordTitle,
			pageUrl: result.data.pageUrl,
			issue: result.data.issue,
			suggestedCorrection: result.data.suggestedCorrection,
			sourceUrl: result.data.sourceUrl,
			contactEmail: result.data.contactEmail
		});

		return json({ ok: true }, { status: 201 });
	} catch (cause) {
		console.error(cause);
		return json(
			{ message: 'Unable to save the report right now.', errors: { form: 'Unable to save the report right now.' } },
			{ status: 500 }
		);
	}
};
