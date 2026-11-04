import { env } from '$env/dynamic/private';
import { WebStandardStreamableHTTPServerTransport } from '@modelcontextprotocol/sdk/server/webStandardStreamableHttp.js';

import { createRegistryMcpServer } from '$lib/server/mcp/server';
import { checkRateLimit, readTextWithLimit } from '$lib/server/request-protection';

import type { RequestHandler } from './$types';

/**
 * Public, read-only MCP endpoint (Streamable HTTP, stateless, JSON responses).
 *
 * Stateless mode creates a fresh server per request: no sessions to keep in
 * memory on the single Appwrite Site instance and no long-lived SSE streams.
 * Set MCP_ENDPOINT=off to disable it without a code change,
 * MCP_RATE_LIMIT_PER_MINUTE to tune the per-client request budget, and
 * MCP_ALLOWED_ORIGINS (comma-separated) to admit extra browser origins.
 *
 * One HTTP request carries at most one JSON-RPC message: batches are rejected
 * so the rate limit and the shared work queue (lib/server/mcp/work.ts) see
 * every tool call.
 */
const MAX_BODY_BYTES = 64 * 1024;
const DEFAULT_RATE_LIMIT_PER_MINUTE = 60;
/** get_statistics runs dozens of aggregate queries; it gets its own, smaller budget. */
const STATISTICS_CALLS_PER_MINUTE = 12;

const enabled = () => env.MCP_ENDPOINT?.trim().toLowerCase() !== 'off';

const rateLimitPerMinute = () => {
	const value = Number(env.MCP_RATE_LIMIT_PER_MINUTE);
	return Number.isInteger(value) && value > 0 ? value : DEFAULT_RATE_LIMIT_PER_MINUTE;
};

const jsonRpcError = (
	status: number,
	message: string,
	headers: Record<string, string> = {},
	code = -32000
) =>
	new Response(JSON.stringify({ jsonrpc: '2.0', error: { code, message }, id: null }), {
		status,
		headers: { 'content-type': 'application/json', 'cache-control': 'no-store', ...headers }
	});

/**
 * Native MCP clients send no Origin. A browser always does; per the MCP
 * transport spec, refuse origins other than this site and any configured ones
 * (DNS-rebinding and cross-site protection). "null" origins are refused too.
 */
function originAllowed(origin: string | null, own: string) {
	if (origin === null) return true;
	if (origin === own) return true;
	const extra = (env.MCP_ALLOWED_ORIGINS ?? '')
		.split(',')
		.map((value) => value.trim())
		.filter(Boolean);
	return extra.includes(origin);
}

const isToolCall = (message: unknown, name: string) =>
	!!message &&
	typeof message === 'object' &&
	(message as { method?: unknown }).method === 'tools/call' &&
	(message as { params?: { name?: unknown } }).params?.name === name;

const isJson = (request: Request) =>
	(request.headers.get('content-type') ?? '').split(';')[0]?.trim().toLowerCase() === 'application/json';

export const POST: RequestHandler = async (event) => {
	if (!enabled()) return jsonRpcError(404, 'The MCP endpoint is disabled.');
	if (!originAllowed(event.request.headers.get('origin'), event.url.origin)) {
		return jsonRpcError(403, 'Forbidden origin.');
	}

	const rateLimit = checkRateLimit(event, {
		namespace: 'mcp',
		limit: rateLimitPerMinute(),
		windowMs: 60 * 1000
	});
	if (!rateLimit.ok) {
		return jsonRpcError(429, 'Too many requests. Slow down and retry later.', {
			'retry-after': rateLimit.response.headers.get('retry-after') ?? '60'
		});
	}

	// Read the body ourselves (bounded) so batches never reach the SDK. A
	// non-JSON content type is left to the transport, which answers 415.
	let parsedBody: unknown;
	if (isJson(event.request)) {
		let text: string;
		try {
			text = await readTextWithLimit(event.request, MAX_BODY_BYTES);
		} catch (cause) {
			if (cause instanceof RangeError) return jsonRpcError(413, 'Request body is too large.');
			throw cause;
		}
		try {
			parsedBody = JSON.parse(text);
		} catch {
			return jsonRpcError(400, 'Parse error: Invalid JSON', {}, -32700);
		}
		if (Array.isArray(parsedBody)) {
			return jsonRpcError(400, 'Batch requests are not supported. Send one JSON-RPC message per request.', {}, -32600);
		}
		if (isToolCall(parsedBody, 'get_statistics')) {
			const statsLimit = checkRateLimit(event, {
				namespace: 'mcp-statistics',
				limit: STATISTICS_CALLS_PER_MINUTE,
				windowMs: 60 * 1000
			});
			if (!statsLimit.ok) {
				return jsonRpcError(429, 'Too many get_statistics calls. Reuse earlier results or retry later.', {
					'retry-after': statsLimit.response.headers.get('retry-after') ?? '60'
				});
			}
		}
	}

	const server = createRegistryMcpServer({ origin: event.url.origin, platform: event.platform });
	const transport = new WebStandardStreamableHTTPServerTransport({
		sessionIdGenerator: undefined,
		enableJsonResponse: true,
		maxRequestBodySize: MAX_BODY_BYTES
	});

	try {
		await server.connect(transport);
		const response = await transport.handleRequest(
			event.request,
			parsedBody === undefined ? undefined : { parsedBody }
		);
		response.headers.set('cache-control', 'no-store');
		return response;
	} finally {
		await server.close();
	}
};

// Stateless server: there is no server-to-client stream to open and no session to end.
const methodNotAllowed: RequestHandler = () =>
	enabled()
		? jsonRpcError(405, 'Method not allowed. Send MCP JSON-RPC messages with POST.', { allow: 'POST' })
		: jsonRpcError(404, 'The MCP endpoint is disabled.');

export const GET = methodNotAllowed;
export const DELETE = methodNotAllowed;
