import { createDb, dbSql as sql } from '$lib/server/db';
import { matchAllTerms, searchTerms } from '$lib/server/db/like';
import { fieldRef, translateRefs } from '$lib/server/translation';
import type { RegistryStatus } from '$lib/registry';
import type { Lang } from '$lib/ui';

export type ClaimRow = {
	id: string;
	title: string;
	registry_status: RegistryStatus;
	registry_reason_code: string;
	registry_reason: string | null;
	date: string | null;
	evidence_count: number;
};

export type ClaimStatusFilter = 'all' | 'excluded' | 'pending_verification';

export type ClaimPage = {
	records: ClaimRow[];
	total: number;
	page: number;
	totalPages: number;
	filters: { search: string; status: ClaimStatusFilter };
};

export const CLAIM_PAGE_SIZE = 30;

export const normalizeClaimStatus = (value: string | null | undefined): ClaimStatusFilter =>
	value === 'excluded' || value === 'pending_verification' ? value : 'all';

/**
 * Records kept outside the main registry (pending verification or excluded),
 * with the editorial reason for each decision. Shared by /reclamos and the MCP
 * endpoint.
 */
export async function loadClaimPage(
	options: { search?: string | null; status?: string | null; page?: number | null },
	lang: Lang = 'es',
	platform?: App.Platform | null
): Promise<ClaimPage> {
	const search = (options.search ?? '').trim().slice(0, 120);
	const status = normalizeClaimStatus(options.status);
	const requestedPage = Number(options.page ?? 1);
	const pageSize = CLAIM_PAGE_SIZE;
	const connection = createDb(platform);
	const where = sql`i.registry_status <> 'included'
		${status === 'all' ? sql`` : sql`AND i.registry_status = ${status}`}
		AND ${matchAllTerms(searchTerms(search), (pattern) => sql`concat_ws(' ', i.title, i.description, i.registry_reason) ILIKE ${pattern}`)}`;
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
		await translateRefs(lang, records.flatMap(record => [
			fieldRef(record, 'title', { context: 'Claim or excluded record title', recordType: 'incident', recordId: record.id, fieldName: 'title' }),
			fieldRef(record, 'registry_reason', { context: 'Registry inclusion decision explanation', recordType: 'incident', recordId: record.id, fieldName: 'registry_reason' })
		]), platform);
		return { records, total: summary.total, page, totalPages, filters: { search, status } };
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}
