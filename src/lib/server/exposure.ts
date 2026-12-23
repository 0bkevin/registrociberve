import { dbSql as sql } from '$lib/server/db';

/** What stands for the incident `i` on each basis, as `Exposed[]`: only amounts that may enter a total, never files, and nothing from a disputed incident. */
export const exposedOfIncident = sql`(
	SELECT COALESCE(json_agg(json_build_object('basis', e.basis, 'amount', e.amount, 'unit', e.unit, 'group', e.overlap_group)), '[]')
	FROM (
		SELECT DISTINCT ON (f.basis) f.basis, f.amount, f.unit, f.overlap_group
		FROM registry_incident_exposure_figures f
		WHERE f.incident_id = i.id AND f.in_total AND f.unit <> 'files' AND i.evidence_level IS DISTINCT FROM 'disputed'
		ORDER BY f.basis, f.amount DESC, f.unit
	) e
)`;
