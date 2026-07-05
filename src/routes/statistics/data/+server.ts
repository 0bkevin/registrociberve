import { json } from '@sveltejs/kit';

import { loadStatistics, parseStatisticsFilters } from '$lib/server/statistics';

import type { RequestHandler } from './$types';

/** Filtered statistics payload for the expanded-chart modal. */
export const GET: RequestHandler = async ({ locals, platform, url }) => {
	return json(await loadStatistics(parseStatisticsFilters(url.searchParams), locals.lang, platform));
};
