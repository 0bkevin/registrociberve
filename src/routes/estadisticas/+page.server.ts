import { loadStatistics, parseStatisticsFilters } from '$lib/server/statistics';

import type { PageServerLoad } from './$types';
import { isFigure } from './names';

/** A link to a figure (`?chart=`) carries that figure's own filters: the page behind it stays whole. */
export const load: PageServerLoad = async ({ platform, url }) => {
	const asked = parseStatisticsFilters(url.searchParams);
	const name = url.searchParams.get('chart');
	const chart = isFigure(name) ? { name, view: url.searchParams.get('view') ?? '', filters: asked } : null;
	const filters = chart ? parseStatisticsFilters(new URLSearchParams()) : asked;
	return {
		...(await loadStatistics(filters, platform)),
		filters,
		chart
	};
};
