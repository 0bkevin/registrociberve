/**
 * Export the per-incident blind coding dossiers (stored registry text only)
 * from the PRE-ALIGNMENT runtime snapshot, in the 8 batches given to coders.
 *
 * Refuses post-alignment snapshots so newly inserted secondary RSIT
 * classifications cannot leak into blind coding or reliability dossiers.
 *
 * bun run docs/incident-taxonomy-alignment-20261219/export-dossiers.ts PRE_ALIGNMENT_RUNTIME.tar.gz OUT_DIR
 */
import { PGlite } from '@electric-sql/pglite';
import { createHash } from 'node:crypto';

export const PRE_ALIGNMENT_SNAPSHOT_FILE = 'runtime-vecert-20261219-r2.tar.gz';
export const PRE_ALIGNMENT_SNAPSHOT_SHA256 = 'df27ff42b38d79785bc4ec0b03a46d37d96e40c367b33a23c5ecfb35e3991d94';

export async function exportBlindDossiersFromSnapshot(input: string, allowUnpinnedSnapshot = false) {
	const bytes = new Uint8Array(await Bun.file(input).arrayBuffer());
	const sha256 = createHash('sha256').update(bytes).digest('hex');
	if (!allowUnpinnedSnapshot && sha256 !== PRE_ALIGNMENT_SNAPSHOT_SHA256) {
		throw new Error(
			`Refusing to export blind coding dossiers from ${input} (sha256=${sha256}). ` +
				`Expected pre-alignment snapshot ${PRE_ALIGNMENT_SNAPSHOT_FILE} (${PRE_ALIGNMENT_SNAPSHOT_SHA256}) ` +
				`so post-study taxonomy rows cannot leak to coders.`
		);
	}

	const db = await PGlite.create(undefined, { loadDataDir: new Blob([bytes]) });
	try {
		const { rows: taxCheck } = await db.query<{ exists: boolean }>(
			`SELECT to_regclass('public.incident_assets') IS NOT NULL AS exists`
		);
		if (taxCheck[0]?.exists) {
			const { rows: counts } = await db.query<{ n: number }>(`SELECT count(*)::int AS n FROM incident_assets`);
			if ((counts[0]?.n ?? 0) > 0) {
				throw new Error(
					`Snapshot ${input} already contains ${counts[0].n} incident_assets rows (post-alignment). ` +
						`Blind dossiers MUST be exported from the pre-alignment snapshot (${PRE_ALIGNMENT_SNAPSHOT_FILE}).`
				);
			}
		}

		const { rows } = await db.query<{ d: { id: string; rsit?: { primary: boolean }[] } }>(`
SELECT jsonb_build_object(
 'id', i.id, 'title', i.title, 'description', i.description, 'incident_type', i.incident_type,
 'evidence_level', i.evidence_level, 'date', ds.primary_timeline_date,
 'rsit', (SELECT jsonb_agg(jsonb_build_object('cat', c.category, 'sub', c.subcategory, 'primary', c.is_primary)) FROM incident_classifications c WHERE c.incident_id=i.id),
 'legacy_vector', (SELECT jsonb_agg(jsonb_build_object('vector', v.vector, 'detail', v.vector_detail)) FROM incident_vectors v WHERE v.incident_id=i.id),
 'impact', (SELECT jsonb_build_object('systems', im.affected_system_types, 'data', im.exposed_data_types, 'c', im.confidentiality_impacted, 'i', im.integrity_impacted, 'a', im.availability_impacted, 'exfil_claimed', im.exfiltration_claimed, 'service_disrupted', im.service_disrupted, 'summary', left(im.impact_description, 400)) FROM incident_impacts im WHERE im.incident_id=i.id),
 'victims', (SELECT jsonb_agg(jsonb_build_object('name', v.name, 'sector', v.sector, 'role', v.incident_victim_role)) FROM incident_victims v WHERE v.incident_id=i.id),
 'actors', (SELECT jsonb_agg(jsonb_build_object('id', a.attacker_id, 'name', a.name, 'role', a.incident_role, 'basis', a.attribution_basis, 'summary', left(a.observed_summary, 300))) FROM incident_attackers a WHERE a.incident_id=i.id),
 'sources', (SELECT jsonb_agg(jsonb_build_object('id', s.id, 'title', s.title, 'publisher', s.publisher_name, 'date', s.published_at, 'origin', s.evidence_origin, 'claims', s.supported_claims, 'relevance', left(s.relevance_explanation, 300)) ORDER BY s.display_order) FROM incident_evidence_sources s WHERE s.incident_id=i.id)
) d
FROM incidents i JOIN main_registry_incidents m ON m.id=i.id
LEFT JOIN incident_date_summaries ds ON ds.incident_id=i.id
ORDER BY ds.primary_timeline_date NULLS LAST, i.id`);
		return { sha256, dossiers: rows.map((r) => r.d) };
	} finally {
		await db.close();
	}
}

if (import.meta.main) {
	const args = process.argv.slice(2);
	const allowUnpinned = args.includes('--allow-unpinned-snapshot');
	const positional = args.filter((a) => !a.startsWith('--'));
	const [input, outDir] = positional;
	if (!input || !outDir) throw new Error('Usage: export-dossiers.ts PRE_ALIGNMENT_RUNTIME.tar.gz OUT_DIR');
	const { dossiers: all } = await exportBlindDossiersFromSnapshot(input, allowUnpinned);
	await Bun.write(`${outDir}/all.json`, JSON.stringify(all));
	const n = 8;
	const size = Math.ceil(all.length / n);
	for (let b = 0; b < n; b++) {
		await Bun.write(`${outDir}/batch-${b + 1}.json`, JSON.stringify(all.slice(b * size, (b + 1) * size), null, 1));
	}
	console.log(all.length, size, (JSON.stringify(all).length / 1024).toFixed(0) + 'KB');
}
