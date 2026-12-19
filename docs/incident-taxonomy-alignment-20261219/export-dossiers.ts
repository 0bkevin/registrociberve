/**
 * Export the per-incident coding dossiers (stored registry text only) from a
 * runtime snapshot, in the 8 batches given to the coders.
 * bun run docs/incident-taxonomy-alignment-20261219/export-dossiers.ts RUNTIME.tar.gz OUT_DIR
 */
import { PGlite } from '@electric-sql/pglite';
const [input, outDir] = process.argv.slice(2);
if (!input || !outDir) throw new Error('Usage: export-dossiers.ts RUNTIME.tar.gz OUT_DIR');
const db = await PGlite.create(undefined, { loadDataDir: new Blob([await Bun.file(input).arrayBuffer()]) });
const { rows } = await db.query<{ d: unknown }>(`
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
const all = rows.map((r) => r.d);
await Bun.write(`${outDir}/all.json`, JSON.stringify(all));
const n = 8; const size = Math.ceil(all.length / n);
for (let b = 0; b < n; b++) await Bun.write(`${outDir}/batch-${b + 1}.json`, JSON.stringify(all.slice(b * size, (b + 1) * size), null, 1));
console.log(all.length, size, (JSON.stringify(all).length / 1024).toFixed(0) + 'KB');
await db.close();
