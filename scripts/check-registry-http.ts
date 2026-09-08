/** Read-only HTTP regression checks for the explicitly scoped 360-record fixture.
 * Start the app against incident_registry_scope_test, then run:
 * bun run scripts/check-registry-http.ts http://127.0.0.1:4175
 */
import assert from 'node:assert/strict';

const origin = process.argv[2] ?? 'http://127.0.0.1:4175';
assert.ok(['localhost', '127.0.0.1', '[::1]'].includes(new URL(origin).hostname), 'Use a local test server');
const excluded = ['ZOwEqnbK63nHE7LiUxpR8', 'TOOkbj2cZAwK894SMniaH', 'S0g7rEt8ONiUsG1p7zbUn', 'IUeoBfj5zimDjHx88totF', 'GnyVTR6fkOJCKE2zgnFtE', 'esZJ-HeGTrF-4CoKzRqjS'];
const pending = ['KMOTtP5b7zIPSWQwOa2uP', '8pTQQTWU42StNDDDoTFqd'];
const outside = [...excluded, ...pending];
async function get(path: string) {
	const response = await fetch(`${origin}${path}`);
	assert.equal(response.status, 200, path);
	return response;
}
const all = new Set<string>();
let sources = 0;
for (let page = 1; page <= 6; page++) {
	const data = await (await get(`/api/incidents?show=60&page=${page}`)).json();
	assert.equal(data.total, 352);
	for (const row of data.incidents) {
		assert.ok(!outside.includes(row.id));
		assert.ok(!all.has(row.id), 'Pagination must not duplicate incidents');
		all.add(row.id);
		sources += row.evidence_count;
	}
}
assert.equal(all.size, 352);
assert.equal(sources, 1389);
for (const id of outside) {
	const data = await (await get(`/api/incidents?search=${encodeURIComponent(id)}`)).json();
	assert.equal(data.total, 0, 'Exact-ID main search must not return excluded/pending records');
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
const claims = await (await get('/reclamos?lang=en')).text();
for (const id of outside) assert.ok(claims.includes(`/incidentes/${id}?lang=en`));
const pendingPage = await (await get('/reclamos?status=pending_verification&lang=en')).text();
for (const id of pending) assert.ok(pendingPage.includes(`/incidentes/${id}?lang=en`));
for (const id of excluded) assert.ok(!pendingPage.includes(`/incidentes/${id}?lang=en`));
const excludedPage = await (await get('/reclamos?status=excluded&lang=en')).text();
for (const id of excluded) assert.ok(excludedPage.includes(`/incidentes/${id}?lang=en`));
for (const id of pending) assert.ok(!excludedPage.includes(`/incidentes/${id}?lang=en`));
assert.match(await (await get('/reclamos?search=no-such-registry-fixture&lang=en')).text(), /No records match these filters/);
assert.match(await (await get('/reclamos?status=included&page=NaN&lang=en')).text(), /8 records outside the main list/);
const statistics = await (await get('/estadisticas/datos')).json();
assert.deepEqual(statistics.summary, {total_incidents: 352, total_victims: 255, total_attackers: 81, total_sources: 1389, total_events: 701});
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
console.log('PASS: complete pagination, exact-ID/global search, all eight detail pages, bilingual claims/filter/empty states, main and filtered statistics, sitemap, home and directories.');
