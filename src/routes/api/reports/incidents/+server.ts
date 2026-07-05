import { json } from '@sveltejs/kit';

import { createDb, schema } from '$lib/server/db';
import { verifySubmissionProtection } from '$lib/server/submission-protection';
import { formatSubmissionErrors, newIncidentSubmissionSchema } from '$lib/submissions/schemas';

import type { RequestHandler } from './$types';

export const POST: RequestHandler = async (event) => {
	const { request } = event;
	let body: unknown;

	try {
		body = await request.json();
	} catch {
		return json({ message: 'Invalid JSON payload.', errors: { form: 'Invalid JSON payload.' } }, { status: 400 });
	}

	const protection = await verifySubmissionProtection(event, body);
	if (!protection.ok) {
		return json(
			{ message: protection.errors.form, errors: protection.errors },
			{ status: protection.status }
		);
	}

	const result = newIncidentSubmissionSchema.safeParse(body);
	if (!result.success) {
		return json(
			{ message: 'Check the highlighted fields.', errors: formatSubmissionErrors(result.error) },
			{ status: 400 }
		);
	}

	let connection: ReturnType<typeof createDb> | null = null;

	try {
		connection = createDb(event.platform);
		await connection.db.insert(schema.incidentSubmissions).values({
			title: result.data.title,
			description: result.data.description,
			incidentDate: result.data.incidentDate,
			targetName: result.data.targetName,
			attackerName: result.data.attackerName,
			links: result.data.links,
			contactEmail: result.data.contactEmail
		});

		return json({ ok: true }, { status: 201 });
	} catch (cause) {
		console.error(cause);
		return json(
			{ message: 'Unable to save the incident report right now.', errors: { form: 'Unable to save the incident report right now.' } },
			{ status: 500 }
		);
	} finally {
		await connection?.sql.end({ timeout: 1 });
	}
};
