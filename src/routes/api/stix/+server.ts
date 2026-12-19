import { json } from '@sveltejs/kit';

import {
	dataModifiedAt,
	loadRegistryExportRows,
	REGISTRY_SITE_URL
} from '$lib/server/registry-export';
import { checkRateLimit } from '$lib/server/request-protection';
import { buildStixBundle, STIX_MEDIA_TYPE } from '$lib/server/stix';

import type { RequestHandler } from './$types';

export const GET: RequestHandler = async (event) => {
	const rateLimit = checkRateLimit(event, {
		namespace: 'api-stix',
		limit: 30,
		windowMs: 60 * 1000
	});
	if (!rateLimit.ok) return rateLimit.response;

	const incidentId = event.url.searchParams.get('incident')?.trim() || undefined;
	const download = event.url.searchParams.get('download') === '1';

	const rows = await loadRegistryExportRows(event.platform);
	const bundle = buildStixBundle(rows, { siteUrl: REGISTRY_SITE_URL, incidentId });

	if (!bundle) {
		return json({ error: 'Incident not found in public registry' }, { status: 404 });
	}

	const headers: Record<string, string> = {
		'Content-Type': `${STIX_MEDIA_TYPE}; charset=utf-8`,
		'Cache-Control': 'public, max-age=300'
	};

	const modified = dataModifiedAt(rows);
	if (modified) headers['Last-Modified'] = new Date(modified).toUTCString();

	if (download) {
		const safeId = incidentId ? incidentId.replace(/[^a-zA-Z0-9_-]/g, '_') : null;
		const filename = safeId
			? `registrociberve-incident-${safeId}.stix.json`
			: 'registrociberve-stix-2.1.json';
		headers['Content-Disposition'] = `attachment; filename="${filename}"`;
	}

	return new Response(JSON.stringify(bundle, null, 2), { headers });
};
