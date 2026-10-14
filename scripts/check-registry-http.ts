/** Read-only HTTP regression checks against the reviewed embedded snapshot.
 * Start the app with APPWRITE_EMBEDDED_DATABASE=on, then run:
 * bun run scripts/check-registry-http.ts http://127.0.0.1:4175
 */
import assert from 'node:assert/strict';
import manifest from '../docs/incident-registry-counts.json';
import { PGlite } from '@electric-sql/pglite';
import { embeddedDatabaseSnapshot } from '../src/lib/server/db/snapshot.generated';

const origin = process.argv[2] ?? 'http://127.0.0.1:4175';
assert.ok(['localhost', '127.0.0.1', '[::1]'].includes(new URL(origin).hostname), 'Use a local test server');
const snapshot = await PGlite.create(undefined, {
	loadDataDir: new Blob([Buffer.from(embeddedDatabaseSnapshot, 'base64')])
});
const { rows: dispositions } = await snapshot.query<{ id: string; registry_status: string }>(
	"SELECT id, registry_status FROM incidents WHERE registry_status <> 'included' ORDER BY id"
);
await snapshot.close();
const excluded = dispositions.filter(r => r.registry_status === 'excluded').map(r => r.id);
const pending = dispositions.filter(r => r.registry_status === 'pending_verification').map(r => r.id);
assert.equal(excluded.length, manifest.registryStatuses.excluded);
assert.equal(pending.length, manifest.registryStatuses.pending_verification);
const outside = [...excluded, ...pending];
async function get(path: string) {
	// Stay below the production read limiter while covering the larger reviewed fixture.
	await Bun.sleep(220);
	const response = await fetch(`${origin}${path}`);
	assert.equal(response.status, 200, path);
	return response;
}
const all = new Set<string>();
let sources = 0;
for (let page = 1; page <= Math.ceil(manifest.publicScope.incidents / 60); page++) {
	const data = await (await get(`/api/incidents?show=60&page=${page}`)).json();
	assert.equal(data.total, manifest.publicScope.incidents);
	for (const row of data.incidents) {
		assert.ok(!outside.includes(row.id));
		assert.ok(!all.has(row.id), 'Pagination must not duplicate incidents');
		all.add(row.id);
		sources += row.evidence_count;
	}
}
assert.equal(all.size, manifest.publicScope.incidents);
assert.equal(sources, manifest.publicScope.sources);
for (const id of outside) {
	const data = await (await get(`/api/incidents?search=${encodeURIComponent(id)}`)).json();
	// Full-text search may find an included record that refers to a retained record's ID.
	assert.ok(data.incidents.every((r: { id: string }) => !outside.includes(r.id)), 'Main search must not return excluded/pending records');
	const html = await (await get(`/incidentes/${id}?lang=en`)).text();
	assert.match(html, /Outside the main registry and its statistics/);
	assert.match(html, /noindex, follow/);
	assert.ok(html.includes(pending.includes(id) ? 'Pending verification' : 'Excluded / contextual'));
}
for (const q of ['SAREN', 'NIC.ve', 'TVES', 'IPASME', 'Smartmatic']) {
	const data = await (await get(`/api/search?q=${encodeURIComponent(q)}`)).json();
	assert.ok(data.incidents.every((r: { id: string }) => !outside.includes(r.id)), 'Global OR search must respect scope');
	assert.ok([...data.actors, ...data.objectives].every((r: { incident_count: number }) => r.incident_count > 0));
}
// Collect every claims page, then verify status filters against the source snapshot.
for (const [status, expected] of [['all', outside], ['pending_verification', pending], ['excluded', excluded]] as const) {
	const found = new Set<string>();
	for (let page = 1; page <= Math.ceil(expected.length / 30); page++) {
		const html = await (await get(`/reclamos?status=${status}&page=${page}&lang=en`)).text();
		for (const match of html.matchAll(/href="\/incidentes\/([^"?]+)\?lang=en"/g)) found.add(match[1]);
	}
	assert.deepEqual([...found].sort(), [...expected].sort(), `Claims pagination and ${status} filter must match source dispositions`);
}
assert.match(await (await get('/reclamos?search=no-such-registry-fixture&lang=en')).text(), /No records match these filters/);
assert.match(await (await get('/reclamos?status=included&page=NaN&lang=en')).text(), new RegExp(`${outside.length} records outside the main list`));
const statistics = await (await get('/estadisticas/datos')).json();
assert.deepEqual(statistics.summary, {total_incidents: manifest.publicScope.incidents, total_victims: manifest.publicScope.victims, total_attackers: manifest.publicScope.attackers, total_sources: manifest.publicScope.sources, total_events: manifest.publicScope.events});
const scoped = await (await get('/estadisticas/datos?from=2024-01-01&to=2024-12-31')).json();
const yearList = await (await get('/api/incidents?year=2024')).json();
assert.equal(scoped.summary.total_incidents, yearList.total, 'Filtered statistics and list must agree');
const sitemap = await (await get('/sitemap.xml')).text();
for (const id of outside) assert.ok(!sitemap.includes(`/incidentes/${id}`));
for (const id of all) assert.ok(sitemap.includes(`/incidentes/${id}`));
for (const path of ['/', '/incidentes', '/estadisticas', '/victimas', '/atacantes', '/reclamos?lang=es']) {
	const html = await (await get(path)).text();
	assert.match(html, /<h1[\s>]/);
}
// Entity pages must not reintroduce non-included relationships.
for (const prefix of ['/victimas', '/atacantes']) {
	const directory = await (await get(prefix)).text();
	const entityPath = directory.match(new RegExp(`href="(${prefix}/[^"?]+)`))?.[1];
	assert.ok(entityPath, `Expected an entity link in ${prefix}`);
	const entity = await (await get(entityPath)).text();
	for (const id of outside) assert.ok(!entity.includes(`href="/incidentes/${id}`));
}
// A representative included record still loads normally without exclusion metadata.
const includedHtml = await (await get(`/incidentes/${[...all][0]}?lang=en`)).text();
assert.ok(!includedHtml.includes('Outside the main registry and its statistics'));
console.log('PASS: complete pagination, exact-ID/global search, all retained non-included detail pages, bilingual claims/filter/empty states, main and filtered statistics, sitemap, home and directories.');
