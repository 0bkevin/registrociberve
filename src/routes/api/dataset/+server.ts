import { json } from '@sveltejs/kit';

import { LICENSE_LINK_HEADER } from '$lib/data-license';
import { buildDatasetCsv, buildDatasetJson, DATASET_SCHEMA_VERSION } from '$lib/server/dataset';
import {
	etagMatches,
	getOrBuildSerializedExport,
	httpLastModifiedHeader,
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
	const serialized =
		format === 'csv'
			? getOrBuildSerializedExport(rows, 'dataset-csv', () =>
					buildDatasetCsv(rows, REGISTRY_SITE_URL)
				)
			: getOrBuildSerializedExport(rows, 'dataset-json', () =>
					JSON.stringify(buildDatasetJson(rows, REGISTRY_SITE_URL))
				);

	const headers: Record<string, string> = {
		'Content-Type':
			format === 'csv' ? 'text/csv; charset=utf-8' : 'application/json; charset=utf-8',
		'Cache-Control': 'public, max-age=300',
		ETag: serialized.etag,
		Link: LICENSE_LINK_HEADER
	};

	const lastModified = httpLastModifiedHeader(serialized.modifiedAt);
	if (lastModified) headers['Last-Modified'] = lastModified;

	if (download) {
		const ext = format === 'csv' ? 'csv' : 'json';
		headers['Content-Disposition'] =
			`attachment; filename="registrociberve-dataset-${DATASET_SCHEMA_VERSION}.${ext}"`;
	}

	if (etagMatches(event.request.headers.get('if-none-match'), serialized.etag)) {
		return new Response(null, { status: 304, headers });
	}

	return new Response(serialized.body, { headers });
};
