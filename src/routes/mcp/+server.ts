import { env } from '$env/dynamic/private';
import { WebStandardStreamableHTTPServerTransport } from '@modelcontextprotocol/sdk/server/webStandardStreamableHttp.js';

import { createRegistryMcpServer } from '$lib/server/mcp/server';
import { checkRateLimit } from '$lib/server/request-protection';

import type { RequestHandler } from './$types';

/**
 * Public, read-only MCP endpoint (Streamable HTTP, stateless, JSON responses).
 *
 * Stateless mode creates a fresh server per request: no sessions to keep in
 * memory on the single Appwrite Site instance and no long-lived SSE streams.
 * Set MCP_ENDPOINT=off to disable it without a code change, and
 * MCP_RATE_LIMIT_PER_MINUTE to tune the per-client request budget.
 */
const MAX_BODY_BYTES = 64 * 1024;
const DEFAULT_RATE_LIMIT_PER_MINUTE = 60;

const enabled = () => env.MCP_ENDPOINT?.trim().toLowerCase() !== 'off';

const rateLimitPerMinute = () => {
	const value = Number(env.MCP_RATE_LIMIT_PER_MINUTE);
	return Number.isInteger(value) && value > 0 ? value : DEFAULT_RATE_LIMIT_PER_MINUTE;
};

const jsonRpcError = (status: number, message: string, headers: Record<string, string> = {}) =>
	new Response(JSON.stringify({ jsonrpc: '2.0', error: { code: -32000, message }, id: null }), {
		status,
		headers: { 'content-type': 'application/json', 'cache-control': 'no-store', ...headers }
	});

export const POST: RequestHandler = async (event) => {
	if (!enabled()) return jsonRpcError(404, 'The MCP endpoint is disabled.');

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

	const server = createRegistryMcpServer({ origin: event.url.origin, platform: event.platform });
	const transport = new WebStandardStreamableHTTPServerTransport({
		sessionIdGenerator: undefined,
		enableJsonResponse: true,
		maxRequestBodySize: MAX_BODY_BYTES
	});

	try {
		await server.connect(transport);
		const response = await transport.handleRequest(event.request);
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
