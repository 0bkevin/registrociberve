import { error } from '@sveltejs/kit';

import { loadVictimRecord, type VictimRecord } from '$lib/server/records/victim';

import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params, platform }) => {
	let record: VictimRecord | null;
	try {
		record = await loadVictimRecord(params.id, locals.lang, platform);
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load victim from the database.');
	}

	if (!record) {
		error(404, 'Victim not found.');
	}

	return { record };
};
