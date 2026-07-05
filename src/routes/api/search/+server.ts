import { json } from '@sveltejs/kit';

import { searchAll } from '$lib/server/search';

import type { RequestHandler } from './$types';

export const GET: RequestHandler = async ({ locals, platform, url }) => {
	const q = url.searchParams.get('q') ?? url.searchParams.get('search');
	const results = await searchAll(q, locals.lang, platform);
	return json(results);
};
