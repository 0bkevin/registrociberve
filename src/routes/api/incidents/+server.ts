import { json } from '@sveltejs/kit';

import {
	INCIDENT_ALL_CHUNK,
	INCIDENT_PAGE_SIZE,
	loadIncidentFacetCounts,
	loadIncidentPage
} from '$lib/server/incidents';
import { checkRateLimit } from '$lib/server/request-protection';

import type { RequestHandler } from './$types';

const parsePage = (value: string | null) => {
	const page = Number(value);
	return Number.isFinite(page) ? page : 1;
};

// "all" loads in fixed chunks for infinite scroll; finite sizes paginate.
const parsePageSize = (show: string | null) => {
	if (show === 'all') return INCIDENT_ALL_CHUNK;
	const n = Number(show);
	return n === 15 || n === 30 || n === 60 ? n : INCIDENT_PAGE_SIZE;
};

export const GET: RequestHandler = async (event) => {
	const { locals, platform, url } = event;
	const rateLimit = checkRateLimit(event, {
		namespace: 'api-incidents',
		limit: 60,
		windowMs: 10 * 1000
	});
	if (!rateLimit.ok) return rateLimit.response;

	const filters = {
		search: url.searchParams.get('search'),
		type: url.searchParams.get('type'),
		sector: url.searchParams.get('sector'),
		evidence: url.searchParams.get('evidence'),
		actor: url.searchParams.get('actor'),
		year: url.searchParams.get('year'),
		hasSources: url.searchParams.get('sources') === '1'
	};
	const [page, facetCounts] = await Promise.all([
		loadIncidentPage(
			{
				...filters,
				sort: url.searchParams.get('sort'),
				page: parsePage(url.searchParams.get('page')),
				pageSize: parsePageSize(url.searchParams.get('show'))
			},
			locals.lang,
			platform
		),
		url.searchParams.get('facets') === '1' ? loadIncidentFacetCounts(filters, platform) : undefined
	]);

	return json({ ...page, facetCounts });
};
