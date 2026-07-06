import { error } from '@sveltejs/kit';

import {
	INCIDENT_ALL_CHUNK,
	INCIDENT_PAGE_SIZE,
	loadIncidentOptions,
	loadIncidentPage,
	loadIncidentSummary
} from '$lib/server/incidents';

import type { PageServerLoad } from './$types';

const PER_PAGE = new Set(['15', '30', '60', 'all']);

export const load: PageServerLoad = async ({ locals, platform, url }) => {
	try {
		const search = url.searchParams.get('search');
		const status = url.searchParams.get('status');
		const type = url.searchParams.get('type');
		const sector = url.searchParams.get('sector');
		const orgType = url.searchParams.get('org');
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

		const [summary, options, page] = await Promise.all([
			loadIncidentSummary(platform),
			loadIncidentOptions(platform),
			loadIncidentPage({
				search,
				status,
				type,
				sector,
				orgType,
				actor,
				year,
				hasSources,
				sort,
				page: pageNumber,
				pageSize
			}, locals.lang, platform)
		]);

		return {
			...page,
			summary,
			...options,
			filters: {
				search: search ?? '',
				status: status ?? 'all',
				type: type ?? '',
				sector: sector ?? '',
				org: orgType ?? '',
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
