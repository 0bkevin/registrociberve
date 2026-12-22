/**
 * Build the folder to upload to Zenodo from the live public exports.
 *
 * bun run scripts/build-zenodo-deposit.ts [OUT_DIR]
 *
 * It refuses to write a deposit when the live counts differ from
 * docs/incident-registry-counts.json, so run it from the released commit.
 */
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { mkdir } from 'node:fs/promises';
import { join } from 'node:path';

import manifest from '../docs/incident-registry-counts.json';

const ORIGIN = 'https://registrociberve.com';
const out = process.argv[2] ?? '.tmp/zenodo-deposit';

async function download(path: string) {
	const response = await fetch(`${ORIGIN}${path}`);
	assert.equal(response.status, 200, path);
	assert.match(response.headers.get('link') ?? '', /rel="license"/, `${path} does not declare its licence`);
	return response.text();
}

const [stix, dataset, csv] = await Promise.all([
	download('/api/stix'),
	download('/api/dataset'),
	download('/api/dataset?format=csv')
]);

const { counts } = JSON.parse(dataset);
for (const key of ['incidents', 'victims', 'attackers', 'sources'] as const) {
	assert.equal(counts[key], manifest.publicScope[key], `Live ${key} differ from the released manifest`);
}
const incidents = JSON.parse(stix).objects.filter((o: { type: string }) => o.type === 'incident');
assert.equal(incidents.length, counts.incidents, 'STIX and dataset disagree');

const files: Record<string, string> = {
	'registrociberve.stix.json': stix,
	'registrociberve-dataset.json': dataset,
	'registrociberve-incidents.csv': csv,
	'CLASSIFICATION-GUIDE.md': await Bun.file('docs/incident-classification-20261104/GUIDE.md').text(),
	'README.md': await Bun.file('docs/data-publication/DEPOSIT-README.md').text(),
	'LICENSE.txt': await Bun.file('LICENSES/CC-BY-4.0.txt').text()
};
await mkdir(out, { recursive: true });
for (const [name, body] of Object.entries(files)) await Bun.write(join(out, name), body);
await Bun.write(
	join(out, 'SHA256SUMS.txt'),
	Object.entries(files)
		.map(([name, body]) => `${createHash('sha256').update(body).digest('hex')}  ${name}\n`)
		.join('')
);
console.log(`${Object.keys(files).length + 1} files -> ${out}`, counts);
