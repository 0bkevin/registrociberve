import { error } from '@sveltejs/kit';

import { loadAttackerRecord, type AttackerRecord } from '$lib/server/records/attacker';

import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params, platform }) => {
	let record: AttackerRecord | null;
	try {
		record = await loadAttackerRecord(params.id, locals.lang, platform);
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load attacker from the database.');
	}

	if (!record) {
		error(404, 'Attacker not found.');
	}

	return { record };
};
