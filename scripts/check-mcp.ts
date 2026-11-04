/** Read-only smoke checks for the public MCP endpoint, through the official MCP client.
 * Safe against any deployment (it only reads), e.g.:
 * bun run scripts/check-mcp.ts http://127.0.0.1:5173
 * bun run scripts/check-mcp.ts https://registrociberve.com
 */
import assert from 'node:assert/strict';
import { Client } from '@modelcontextprotocol/sdk/client/index.js';
import { StreamableHTTPClientTransport } from '@modelcontextprotocol/sdk/client/streamableHttp.js';

const origin = (process.argv[2] ?? 'http://127.0.0.1:5173').replace(/\/$/, '');
const endpoint = new URL('/mcp', origin);

const EXPECTED_TOOLS = [
	'get_incident',
	'get_statistics',
	'get_threat_actor',
	'get_victim',
	'list_claims_and_exclusions',
	'list_filter_values',
	'list_incidents',
	'search_registry'
];
const PRIVATE_KEYS = /"(contact_email|links_json|suggested_correction|issue)"\s*:/;

const client = new Client({ name: 'registrociberve-check', version: '1.0.0' });
await client.connect(new StreamableHTTPClientTransport(endpoint));

type Result = { isError?: boolean; content: { type: string; text?: string }[] };

async function call<T = Record<string, unknown>>(name: string, args: Record<string, unknown> = {}) {
	const result = (await client.callTool({ name, arguments: args })) as Result;
	const text = result.content[0]?.text ?? '';
	assert.ok(!result.isError, `${name} failed: ${text}`);
	assert.doesNotMatch(text, PRIVATE_KEYS, `${name} must not expose private submission fields`);
	return JSON.parse(text) as T;
}

async function callError(name: string, args: Record<string, unknown>) {
	const result = (await client.callTool({ name, arguments: args })) as Result;
	assert.ok(result.isError, `${name} should fail for ${JSON.stringify(args)}`);
	return result.content[0]?.text ?? '';
}

const isPublicUrl = (value: unknown) => typeof value === 'string' && value.startsWith(`${origin}/`);

// Handshake and tool contract.
assert.equal(client.getServerVersion()?.name, 'registrociberve');
assert.match(client.getInstructions() ?? '', /read-only/);
const { tools } = await client.listTools();
assert.deepEqual(tools.map((tool) => tool.name).sort(), EXPECTED_TOOLS);
for (const tool of tools) {
	assert.equal(tool.annotations?.readOnlyHint, true, `${tool.name} must be read-only`);
	assert.equal(tool.annotations?.destructiveHint, false, `${tool.name} must be non-destructive`);
}

// Search, then resolve one record of each kind.
type Search = Record<'incidents' | 'threat_actors' | 'victims', { id: string; url: string }[]>;
const search = await call<Search>('search_registry', { query: 'a' });
for (const group of ['incidents', 'threat_actors', 'victims'] as const) {
	assert.ok(search[group].length > 0, `search returns ${group}`);
	assert.ok(search[group].every((row) => isPublicUrl(row.url)), `${group} carry public URLs`);
}

const incident = await call<{ incident: { id: string; registry_status: string; url: string }; sources: unknown[] }>(
	'get_incident',
	{ id: search.incidents[0].id, lang: 'en' }
);
assert.equal(incident.incident.id, search.incidents[0].id);
assert.ok(isPublicUrl(incident.incident.url) && incident.incident.url.includes('lang=en'));
assert.ok(Array.isArray(incident.sources));

const victim = await call<{ victim: { id: string }; incidents: unknown[] }>('get_victim', { id: search.victims[0].id });
assert.equal(victim.victim.id, search.victims[0].id);
assert.ok(victim.incidents.length > 0);

const actor = await call<{ threat_actor: { id: string } }>('get_threat_actor', { id: search.threat_actors[0].id });
assert.equal(actor.threat_actor.id, search.threat_actors[0].id);

// The main registry and the claims/exclusions list must be disjoint and complete.
type IncidentPage = { total: number; has_more: boolean; incidents: { id: string }[] };
const mainIds = new Set<string>();
let mainTotal = 0;
for (let page = 1; ; page++) {
	const result = await call<IncidentPage>('list_incidents', { page, page_size: 25 });
	mainTotal = result.total;
	for (const row of result.incidents) {
		assert.ok(!mainIds.has(row.id), 'list_incidents pagination must not repeat records');
		mainIds.add(row.id);
	}
	if (!result.has_more) break;
}
assert.equal(mainIds.size, mainTotal);

type ClaimPage = { total: number; total_pages: number; records: { id: string; registry_status: string }[] };
const outside: ClaimPage['records'] = [];
for (let page = 1, pages = 1; page <= pages; page++) {
	const result = await call<ClaimPage>('list_claims_and_exclusions', { page });
	pages = result.total_pages;
	outside.push(...result.records);
}
assert.ok(outside.length > 0);
for (const record of outside) {
	assert.notEqual(record.registry_status, 'included');
	assert.ok(!mainIds.has(record.id), `${record.id} is outside the main registry`);
}
const excluded = await call<{ incident: { registry_status: string } }>('get_incident', { id: outside[0].id });
assert.equal(excluded.incident.registry_status, outside[0].registry_status);

// Statistics agree with the list and stay compact by default.
const stats = await call<{ summary: { total_incidents: number }; truncated_lists: object }>('get_statistics');
assert.equal(stats.summary.total_incidents, mainTotal);
const filtered = await call<{ summary: { total_incidents: number } }>('get_statistics', {
	from: '2025-01-01',
	to: '2025-12-31',
	sections: ['summary']
});
assert.ok(filtered.summary.total_incidents <= mainTotal);

const options = await call<{ sectors: string[] }>('list_filter_values');
const bySector = await call<IncidentPage>('list_incidents', { sectors: [options.sectors[0]], page_size: 1 });
assert.ok(bySector.total > 0 && bySector.total <= mainTotal);

// Unknown and malformed input fails cleanly.
assert.match(await callError('get_incident', { id: 'does-not-exist' }), /No incident/);
await callError('get_victim', { id: "x' OR 1=1 --" });
await callError('list_incidents', { page_size: 1000 });

// Yearly totals cover the whole history and reconcile with the summary.
const yearly = await call<{ summary: { total_incidents: number }; byYear: { count: number }[]; undated_incidents: number }>(
	'get_statistics',
	{ sections: ['summary', 'byYear'], max_rows: 200 }
);
assert.equal(yearly.byYear.reduce((sum, row) => sum + row.count, 0) + yearly.undated_incidents, yearly.summary.total_incidents);

// Facet names containing commas stay intact (they used to be split).
const victimOptions = await call<{ filterOptions: { victims: string[] } }>('get_statistics', {
	sections: ['filterOptions'],
	max_rows: 200
});
const commaVictim = victimOptions.filterOptions.victims.find((name) => name.includes(','));
if (commaVictim) {
	const scoped = await call<{ summary: { total_incidents: number } }>('get_statistics', {
		victims: [commaVictim],
		sections: ['summary']
	});
	assert.ok(scoped.summary.total_incidents > 0, `statistics filter keeps "${commaVictim}" intact`);
}

// Impossible dates are rejected before reaching the database.
assert.match(await callError('get_statistics', { from: '2026-13-45' }), /calendar date/);

// LIKE metacharacters are literal: "%" must not match the whole registry.
const percent = await call<IncidentPage>('list_incidents', { query: '%', page_size: 1 });
assert.ok(percent.total < mainTotal, 'a "%" search must not match every record');

// Multi-word searches match every word in any order (not the exact phrase).
const sample = await call<{ incident: { id: string; title: string } }>('get_incident', { id: search.incidents[0].id });
const words = sample.incident.title.split(/\s+/).filter((word) => /^[\p{L}\p{N}]{5,}$/u.test(word)).slice(0, 2).reverse();
if (words.length === 2) {
	const both = await call<IncidentPage>('list_incidents', { query: words.join(' '), page_size: 1 });
	assert.ok(both.total >= 1, `"${words.join(' ')}" (reversed title words) finds at least its source incident`);
}

// Internal review notes and process metadata never leave the server.
const verification = (await call<{ verification: object }>('get_incident', { id: search.incidents[0].id })).verification;
for (const hidden of ['review_notes', 'ambiguities_conflicts', 'best_source_url']) {
	assert.ok(!(hidden in verification), `get_incident must not expose ${hidden}`);
}

await client.close();

// Only POST is served; GET must not open an event stream.
const get = await fetch(endpoint, { headers: { accept: 'text/event-stream' } });
assert.equal(get.status, 405);

const post = (body: unknown, headers: Record<string, string> = {}) =>
	fetch(endpoint, {
		method: 'POST',
		headers: { 'content-type': 'application/json', accept: 'application/json, text/event-stream', ...headers },
		body: JSON.stringify(body)
	});
const ping = { jsonrpc: '2.0', id: 1, method: 'ping' };

// One JSON-RPC message per request: batches would bypass the rate limit and work queue.
const batch = await post([ping, { ...ping, id: 2 }]);
assert.equal(batch.status, 400);
assert.equal((await batch.json()).error.code, -32600);

// Browsers from other sites are refused; native clients send no Origin.
assert.equal((await post(ping, { origin: 'https://attacker.example' })).status, 403);
assert.equal((await post(ping, { origin: 'null' })).status, 403);
assert.equal((await post(ping)).status, 200);

console.log(
	`MCP OK at ${endpoint}: ${tools.length} read-only tools, ${mainTotal} main-registry incidents, ${outside.length} records outside it.`
);
