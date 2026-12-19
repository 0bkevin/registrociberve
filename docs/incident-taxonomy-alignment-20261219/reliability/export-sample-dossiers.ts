/**
 * Write the dossiers of the reliability sample, in sample order, so a second
 * coder can code them and validate with coding/validate.ts.
 * Dossiers hold registry text and are regenerated, not committed:
 *
 *   bun run docs/incident-taxonomy-alignment-20261219/export-dossiers.ts RUNTIME.tar.gz .tmp/dossiers
 *   bun run docs/incident-taxonomy-alignment-20261219/reliability/export-sample-dossiers.ts \
 *     .tmp/dossiers/all.json .tmp/reliability/sample-dossiers.json
 */
import { dirname, join } from 'node:path';

const [allPath, out] = process.argv.slice(2);
if (!allPath || !out) throw new Error('Usage: export-sample-dossiers.ts ALL.json OUT.json');
const here = dirname(new URL(import.meta.url).pathname);
const sample = (await Bun.file(join(here, 'sample.json')).json()) as { units: { id: string }[] };
const all = (await Bun.file(allPath).json()) as { id: string }[];
const byId = new Map(all.map((d) => [d.id, d]));
const missing = sample.units.filter((u) => !byId.has(u.id)).map((u) => u.id);
if (missing.length) throw new Error(`Sample ids missing from ${allPath}: ${missing.join(', ')}`);
await Bun.write(out, JSON.stringify(sample.units.map((u) => byId.get(u.id)), null, 1));
console.log(`${sample.units.length} dossiers -> ${out}`);
