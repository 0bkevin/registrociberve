import { loadStatistics, parseRange } from '$lib/server/statistics';

import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ url }) => {
	const range = parseRange(url.searchParams);
	return { ...(await loadStatistics(range)), range };
};
