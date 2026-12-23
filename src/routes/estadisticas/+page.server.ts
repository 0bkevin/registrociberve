import { oncePerSnapshot } from '$lib/server/db/once';
import { loadStatistics, parseStatisticsFilters } from '$lib/server/statistics';

import type { PageServerLoad } from './$types';
import { isFigure } from './names';

const NO_FILTERS = parseStatisticsFilters(new URLSearchParams());
const isWhole = (filters: typeof NO_FILTERS) => JSON.stringify(filters) === JSON.stringify(NO_FILTERS);
/** The unfiltered page, which is what nearly every visit asks for. */
const whole = oncePerSnapshot((_: 'whole', platform) => loadStatistics(NO_FILTERS, platform));

/** A link to a figure (`?chart=`) carries that figure's own filters: the page behind it stays whole. */
export const load: PageServerLoad = async ({ platform, url }) => {
	const asked = parseStatisticsFilters(url.searchParams);
	const name = url.searchParams.get('chart');
	const chart = isFigure(name) ? { name, view: url.searchParams.get('view') ?? '', filters: asked } : null;
	const filters = chart ? NO_FILTERS : asked;
	return {
		...(await (isWhole(filters) ? whole('whole', platform) : loadStatistics(filters, platform))),
		filters,
		chart
	};
};
