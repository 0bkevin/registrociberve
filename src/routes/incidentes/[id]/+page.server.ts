import { error } from '@sveltejs/kit';

import { loadIncidentRecord, type IncidentRecord } from '$lib/server/records/incident';

import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params, platform }) => {
	let record: IncidentRecord | null;
	try {
		record = await loadIncidentRecord(params.id, locals.lang, platform);
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load incident from the database.');
	}

	if (!record) {
		error(404, 'Incident not found.');
	}

	return { record };
};
