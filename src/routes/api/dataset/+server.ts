import { json } from '@sveltejs/kit';

import { buildDatasetCsv, buildDatasetJson, DATASET_SCHEMA_VERSION } from '$lib/server/dataset';
import {
	dataModifiedAt,
	loadRegistryExportRows,
	REGISTRY_SITE_URL
} from '$lib/server/registry-export';
import { checkRateLimit } from '$lib/server/request-protection';

import type { RequestHandler } from './$types';

export const GET: RequestHandler = async (event) => {
	const rateLimit = checkRateLimit(event, {
		namespace: 'api-dataset',
		limit: 30,
		windowMs: 60 * 1000
	});
	if (!rateLimit.ok) return rateLimit.response;

	const format = (event.url.searchParams.get('format') ?? 'json').trim().toLowerCase();
	if (format !== 'json' && format !== 'csv') {
		return json({ error: 'Unsupported format. Use format=json or format=csv.' }, { status: 400 });
	}
	const download = event.url.searchParams.get('download') === '1';

	const rows = await loadRegistryExportRows(event.platform);
	const modified = dataModifiedAt(rows);
	const headers: Record<string, string> = {
		'Cache-Control': 'public, max-age=300'
	};
	if (modified) headers['Last-Modified'] = new Date(modified).toUTCString();

	if (format === 'csv') {
		headers['Content-Type'] = 'text/csv; charset=utf-8';
		if (download) {
			headers['Content-Disposition'] =
				`attachment; filename="registrociberve-dataset-${DATASET_SCHEMA_VERSION}.csv"`;
		}
		return new Response(buildDatasetCsv(rows, REGISTRY_SITE_URL), { headers });
	}

	headers['Content-Type'] = 'application/json; charset=utf-8';
	if (download) {
		headers['Content-Disposition'] =
			`attachment; filename="registrociberve-dataset-${DATASET_SCHEMA_VERSION}.json"`;
	}
	return new Response(JSON.stringify(buildDatasetJson(rows, REGISTRY_SITE_URL), null, 2), {
		headers
	});
};
