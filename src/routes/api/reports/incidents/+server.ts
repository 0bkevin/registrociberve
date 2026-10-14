import { json } from '@sveltejs/kit';

import { saveIncidentSubmission } from '$lib/server/appwrite';
import { createDb, schema } from '$lib/server/db';
import { usesEmbeddedDatabase } from '$lib/server/db/runtime';
import { checkRateLimit, readJsonPayload, verifySameOrigin } from '$lib/server/request-protection';
import { verifySubmissionProtection } from '$lib/server/submission-protection';
import { createNewIncidentSubmissionSchema, formatSubmissionErrors } from '$lib/submissions/schemas';
import { submissionCopy } from '$lib/submissions/messages';

import type { RequestHandler } from './$types';

const MAX_BODY_BYTES = 48 * 1024;

export const POST: RequestHandler = async (event) => {
	const { request, locals } = event;
	const t = submissionCopy(locals.lang);

	const origin = verifySameOrigin(event);
	if (!origin.ok) return origin.response;

	const rateLimit = checkRateLimit(event, {
		namespace: 'report-incident',
		limit: 5,
		windowMs: 10 * 60 * 1000
	});
	if (!rateLimit.ok) return rateLimit.response;

	const payload = await readJsonPayload(request, MAX_BODY_BYTES, locals.lang);
	if (!payload.ok) return payload.response;
	const body = payload.body;

	const protection = await verifySubmissionProtection(event, body, { action: 'report-incident' });
	if (!protection.ok) {
		return json(
			{ message: protection.errors.form, errors: protection.errors },
			{ status: protection.status }
		);
	}

	const result = createNewIncidentSubmissionSchema(locals.lang).safeParse(body);
	if (!result.success) {
		return json(
			{ message: t.checkFields, errors: formatSubmissionErrors(result.error) },
			{ status: 400 }
		);
	}

	let connection: ReturnType<typeof createDb> | null = null;

	try {
		const submission = {
			title: result.data.title,
			description: result.data.description,
			incidentDate: result.data.incidentDate,
			targetName: result.data.targetName,
			attackerName: result.data.attackerName,
			links: result.data.links,
			contactEmail: result.data.contactEmail
		};

		if (usesEmbeddedDatabase()) {
			await saveIncidentSubmission(submission);
		} else {
			connection = createDb(event.platform);
			await connection.db.insert(schema.incidentSubmissions).values(submission);
		}

		return json({ ok: true }, { status: 201 });
	} catch (cause) {
		console.error(cause);
		return json(
			{ message: t.saveIncidentFailed, errors: { form: t.saveIncidentFailed } },
			{ status: 500 }
		);
	} finally {
		await connection?.sql.end({ timeout: 1 });
	}
};
