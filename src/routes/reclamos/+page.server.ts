import { createDb, dbSql as sql } from '$lib/server/db';
import { fieldRef, translateRefs } from '$lib/server/translation';
import type { RegistryStatus } from '$lib/registry';
import type { PageServerLoad } from './$types';

type ClaimRow = {
	id: string;
	title: string;
	registry_status: RegistryStatus;
	registry_reason_code: string;
	registry_reason: string | null;
	date: string | null;
	evidence_count: number;
};

export const load: PageServerLoad = async ({ url, platform, locals }) => {
	const search = (url.searchParams.get('search') ?? '').trim().slice(0, 120);
	const requestedStatus = url.searchParams.get('status');
	const status = requestedStatus === 'excluded' || requestedStatus === 'pending_verification'
		? requestedStatus : 'all';
	const requestedPage = Number(url.searchParams.get('page') ?? 1);
	const pageSize = 30;
	const connection = createDb(platform);
	const where = sql`i.registry_status <> 'included'
		${status === 'all' ? sql`` : sql`AND i.registry_status = ${status}`}
		${search ? sql`AND concat_ws(' ', i.title, i.description, i.registry_reason) ILIKE ${`%${search}%`}` : sql``}`;
	try {
		const [summary] = await connection.db.execute<{ total: number }>(sql`
			SELECT count(*)::int AS total FROM incidents i WHERE ${where}
		`);
		const totalPages = Math.max(1, Math.ceil(summary.total / pageSize));
		const page = Math.min(totalPages, Number.isSafeInteger(requestedPage) ? Math.max(1, requestedPage) : 1);
		const records = await connection.db.execute<ClaimRow>(sql`
			SELECT i.id, i.title, i.registry_status, i.registry_reason_code, i.registry_reason,
				COALESCE(d.primary_timeline_date, d.publicly_reported_at)::text AS date,
				(SELECT count(*)::int FROM incident_evidence_sources s WHERE s.incident_id = i.id) AS evidence_count
			FROM incidents i
			LEFT JOIN incident_date_summaries d ON d.incident_id = i.id
			WHERE ${where}
			ORDER BY COALESCE(d.primary_timeline_date, d.publicly_reported_at) DESC NULLS LAST, i.id
			LIMIT ${pageSize} OFFSET ${(page - 1) * pageSize}
		`);
		await translateRefs(locals.lang, records.flatMap(record => [
			fieldRef(record, 'title', { context: 'Claim or excluded record title', recordType: 'incident', recordId: record.id, fieldName: 'title' }),
			fieldRef(record, 'registry_reason', { context: 'Registry inclusion decision explanation', recordType: 'incident', recordId: record.id, fieldName: 'registry_reason' })
		]), platform);
		return { records, total: summary.total, page, totalPages, filters: { search, status } };
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
};
