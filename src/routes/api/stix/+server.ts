import { json } from '@sveltejs/kit';

import { LICENSE_LINK_HEADER } from '$lib/data-license';
import {
	dataModifiedAt,
	etagMatches,
	getOrBuildSerializedExport,
	httpLastModifiedHeader,
	loadRegistryExportRows,
	REGISTRY_SITE_URL,
	strongEtag
} from '$lib/server/registry-export';
import { checkRateLimit } from '$lib/server/request-protection';
import { buildStixBundle, rowsForIncident, STIX_MEDIA_TYPE } from '$lib/server/stix';

import type { RequestHandler } from './$types';

export const GET: RequestHandler = async (event) => {
	const rateLimit = checkRateLimit(event, {
		namespace: 'api-stix',
		limit: 30,
		windowMs: 60 * 1000
	});
	if (!rateLimit.ok) return rateLimit.response;

	const hasIncidentParam = event.url.searchParams.has('incident');
	const rawIncident = event.url.searchParams.get('incident')?.trim() ?? '';
	if (hasIncidentParam && !rawIncident) {
		return json({ error: 'Invalid incident parameter: provide a non-empty incident id.' }, { status: 400 });
	}
	const incidentId = hasIncidentParam ? rawIncident : undefined;
	const download = event.url.searchParams.get('download') === '1';

	const rows = await loadRegistryExportRows(event.platform);

	let body: string;
	let etag: string;
	let modifiedIso: string | null;

	if (incidentId) {
		const scoped = rowsForIncident(rows, incidentId);
		const bundle = scoped ? buildStixBundle(rows, { siteUrl: REGISTRY_SITE_URL, incidentId }) : null;
		if (!scoped || !bundle) {
			return json({ error: 'Incident not found in public registry' }, { status: 404 });
		}
		body = JSON.stringify(bundle);
		etag = strongEtag(body);
		modifiedIso = dataModifiedAt(scoped);
	} else {
		const cached = getOrBuildSerializedExport(rows, 'stix', () =>
			JSON.stringify(buildStixBundle(rows, { siteUrl: REGISTRY_SITE_URL })!)
		);
		body = cached.body;
		etag = cached.etag;
		modifiedIso = cached.modifiedAt;
	}

	const headers: Record<string, string> = {
		'Content-Type': `${STIX_MEDIA_TYPE}; charset=utf-8`,
		'Cache-Control': 'public, max-age=300',
		ETag: etag,
		Link: LICENSE_LINK_HEADER
	};

	const lastModified = httpLastModifiedHeader(modifiedIso);
	if (lastModified) headers['Last-Modified'] = lastModified;

	if (download) {
		const safeId = incidentId ? incidentId.replace(/[^a-zA-Z0-9_-]/g, '_') : null;
		const filename = safeId
			? `registrociberve-incident-${safeId}.stix.json`
			: 'registrociberve-stix-2.1.json';
		headers['Content-Disposition'] = `attachment; filename="${filename}"`;
	}

	if (etagMatches(event.request.headers.get('if-none-match'), etag)) {
		return new Response(null, { status: 304, headers });
	}

	return new Response(body, { headers });
};
