import { json } from '@sveltejs/kit';

import { checkRateLimit } from '$lib/server/request-protection';
import { loadStatistics, parseStatisticsFilters } from '$lib/server/statistics';

import type { RequestHandler } from './$types';

/** The page's statistics as JSON, with the same filters. */
export const GET: RequestHandler = async (event) => {
	const { platform, url } = event;
	const rateLimit = checkRateLimit(event, {
		namespace: 'statistics-data',
		limit: 30,
		windowMs: 10 * 1000
	});
	if (!rateLimit.ok) return rateLimit.response;

	return json(await loadStatistics(parseStatisticsFilters(url.searchParams), platform));
};
