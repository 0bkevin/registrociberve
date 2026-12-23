import { oncePerSnapshot } from '$lib/server/db/once';
import { loadLandingData } from '$lib/server/landing';

import type { PageServerLoad } from './$types';

const landing = oncePerSnapshot(loadLandingData);

export const load: PageServerLoad = async ({ locals, platform }) => landing(locals.lang, platform);
