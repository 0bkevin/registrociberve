import { error } from '@sveltejs/kit';

import {
	INCIDENT_ALL_CHUNK,
	INCIDENT_PAGE_SIZE,
	loadIncidentFacetCounts,
	loadIncidentOptions,
	loadIncidentPage,
	loadIncidentSummary
} from '$lib/server/incidents';

import type { PageServerLoad } from './$types';

const PER_PAGE = new Set(['15', '30', '60', 'all']);

export const load: PageServerLoad = async ({ locals, platform, url }) => {
	try {
		const search = url.searchParams.get('search');
		const type = url.searchParams.get('type');
		const sector = url.searchParams.get('sector');
		const evidence = url.searchParams.get('evidence');
		const actor = url.searchParams.get('actor');
		const year = url.searchParams.get('year');
		const hasSources = url.searchParams.get('sources') === '1';
		const sort = url.searchParams.get('sort');

		// How many to show + which page. "all" = infinite scroll (load first chunk).
		const show = PER_PAGE.has(url.searchParams.get('show') ?? '')
			? (url.searchParams.get('show') as string)
			: '15';
		const requestedPage = Math.max(1, Number(url.searchParams.get('page')) || 1);
		const pageSize = show === 'all' ? INCIDENT_ALL_CHUNK : Number(show) || INCIDENT_PAGE_SIZE;
		const pageNumber = show === 'all' ? 1 : requestedPage;

		const filters = { search, type, sector, evidence, actor, year, hasSources };
		const filtered = Object.values(filters).some(Boolean);
		const [summary, options, facetCounts, allCounts, page] = await Promise.all([
			loadIncidentSummary(platform),
			loadIncidentOptions(platform),
			loadIncidentFacetCounts(filters, platform),
			filtered ? loadIncidentFacetCounts({}, platform) : undefined,
			loadIncidentPage({ ...filters, sort, page: pageNumber, pageSize }, locals.lang, platform)
		]);

		return {
			...page,
			summary,
			facetCounts,
			yearTotals: (allCounts ?? facetCounts).year,
			...options,
			filters: {
				search: search ?? '',
				type: type ?? '',
				sector: sector ?? '',
				evidence: evidence ?? '',
				actor: actor ?? '',
				year: year ?? '',
				sources: hasSources,
				sort: sort ?? 'date_desc',
				show,
				page: pageNumber
			}
		};
	} catch (cause) {
		console.error(cause);
		error(500, 'Unable to load incidents from the database.');
	}
};
