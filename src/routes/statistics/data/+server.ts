import { json } from '@sveltejs/kit';

import { loadStatistics, parseRange } from '$lib/server/statistics';

import type { RequestHandler } from './$types';

/** Range-filtered statistics payload for the expanded-chart modal. */
export const GET: RequestHandler = async ({ url }) => {
	return json(await loadStatistics(parseRange(url.searchParams)));
};
