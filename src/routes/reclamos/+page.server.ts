import { loadClaimPage } from '$lib/server/records/claims';

import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ url, platform, locals }) =>
	loadClaimPage(
		{
			search: url.searchParams.get('search'),
			status: url.searchParams.get('status'),
			page: Number(url.searchParams.get('page') ?? 1)
		},
		locals.lang,
		platform
	);
