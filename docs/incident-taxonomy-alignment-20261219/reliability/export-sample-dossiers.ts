/**
 * Write the BLIND dossiers of the reliability sample, in sample order, so a
 * second coder can code them independently and validate with coding/validate.ts.
 *
 * Accepts EITHER:
 *   1. The pre-alignment snapshot directly (preferred — SHA-256 verified):
 *        bun run docs/incident-taxonomy-alignment-20261219/reliability/export-sample-dossiers.ts \
 *          .tmp/runtime-vecert-20261219-r2.tar.gz .tmp/reliability/sample-dossiers.json
 *   2. An `all.json` previously exported from the pre-alignment snapshot
 *      (checked to reject post-alignment secondary RSIT leakage):
 *        bun run docs/incident-taxonomy-alignment-20261219/reliability/export-sample-dossiers.ts \
 *          .tmp/dossiers/all.json .tmp/reliability/sample-dossiers.json
 */
import { dirname, join } from 'node:path';
import { exportBlindDossiersFromSnapshot } from '../export-dossiers.ts';

type DossierStub = { id: string; rsit?: { primary?: boolean }[] };

const [sourcePath, out] = process.argv.slice(2);
if (!sourcePath || !out) {
	throw new Error('Usage: export-sample-dossiers.ts <PRE_ALIGNMENT_RUNTIME.tar.gz|ALL.json> OUT.json');
}

const here = dirname(new URL(import.meta.url).pathname);
const sample = (await Bun.file(join(here, 'sample.json')).json()) as { units: { id: string }[] };

let all: DossierStub[];
if (sourcePath.endsWith('.tar.gz') || sourcePath.endsWith('.tgz')) {
	({ dossiers: all } = await exportBlindDossiersFromSnapshot(sourcePath));
} else {
	all = (await Bun.file(sourcePath).json()) as DossierStub[];
	// Pre-alignment r2 has exactly 2 pre-existing secondary RSIT rows across all
	// 440 public incidents; more indicates a post-alignment export that would
	// leak coder 1's secondary RSIT assignments to coder B.
	const secondaryCount = all.reduce(
		(sum, d) => sum + (d.rsit ?? []).filter((entry) => entry.primary === false).length,
		0
	);
	if (secondaryCount > 2) {
		throw new Error(
			`Refusing ${sourcePath}: found ${secondaryCount} secondary RSIT entries (expected <= 2 in pre-alignment r2). ` +
				`Export blind dossiers from the pre-alignment snapshot runtime-vecert-20261219-r2.tar.gz instead.`
		);
	}
}

const byId = new Map(all.map((d) => [d.id, d]));
const missing = sample.units.filter((u) => !byId.has(u.id)).map((u) => u.id);
if (missing.length) throw new Error(`Sample ids missing from ${sourcePath}: ${missing.join(', ')}`);
await Bun.write(out, JSON.stringify(sample.units.map((u) => byId.get(u.id)), null, 1));
console.log(`${sample.units.length} blind dossiers -> ${out}`);
