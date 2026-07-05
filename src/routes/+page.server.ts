import { loadLandingData } from '$lib/server/landing';

import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, platform }) => loadLandingData(locals.lang, platform);
