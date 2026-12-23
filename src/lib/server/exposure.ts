import { dbSql as sql } from '$lib/server/db';

/** What stands for the incident `i` on each basis, as `Exposed[]`: only amounts that may enter a total, and never files. */
export const exposedOfIncident = sql`(
	SELECT COALESCE(json_agg(json_build_object('basis', e.basis, 'amount', e.amount, 'group', e.overlap_group)), '[]')
	FROM (
		SELECT f.basis, max(f.amount) AS amount, min(f.overlap_group) AS overlap_group
		FROM registry_incident_exposure_figures f
		WHERE f.incident_id = i.id AND f.in_total AND f.unit <> 'files'
		GROUP BY f.basis
	) e
)`;
