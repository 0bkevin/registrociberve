import { json } from '@sveltejs/kit';

import { db, schema } from '$lib/server/db';
import { formatSubmissionErrors, newIncidentSubmissionSchema } from '$lib/submissions/schemas';

import type { RequestHandler } from './$types';

export const POST: RequestHandler = async ({ request }) => {
	let body: unknown;

	try {
		body = await request.json();
	} catch {
		return json({ message: 'Invalid JSON payload.', errors: { form: 'Invalid JSON payload.' } }, { status: 400 });
	}

	const result = newIncidentSubmissionSchema.safeParse(body);
	if (!result.success) {
		return json(
			{ message: 'Check the highlighted fields.', errors: formatSubmissionErrors(result.error) },
			{ status: 400 }
		);
	}

	try {
		await db.insert(schema.incidentSubmissions).values({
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
	}
};
