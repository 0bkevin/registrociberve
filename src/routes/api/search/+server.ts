import { json } from '@sveltejs/kit';

import { checkRateLimit } from '$lib/server/request-protection';
import { searchAll } from '$lib/server/search';

import type { RequestHandler } from './$types';

const MAX_QUERY_LENGTH = 120;

export const GET: RequestHandler = async (event) => {
	const { locals, platform, url } = event;
	const rateLimit = checkRateLimit(event, {
		namespace: 'api-search',
		limit: 30,
		windowMs: 10 * 1000
	});
	if (!rateLimit.ok) return rateLimit.response;

	const q = url.searchParams.get('q') ?? url.searchParams.get('search');
	if ((q?.trim().length ?? 0) > MAX_QUERY_LENGTH) {
		return json({ incidents: [], actors: [], objectives: [] }, { status: 400 });
	}

	const results = await searchAll(q, locals.lang, platform);
	return json(results);
};
