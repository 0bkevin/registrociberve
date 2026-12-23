import { loadStatistics, parseStatisticsFilters } from '$lib/server/statistics';

import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, platform, url }) => {
	const filters = parseStatisticsFilters(url.searchParams);
	return {
		...(await loadStatistics(filters, locals.lang, platform, { includeVisualDataset: true })),
		filters
	};
};
