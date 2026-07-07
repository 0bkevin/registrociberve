import { json, type RequestEvent } from '@sveltejs/kit';

type RateLimitConfig = {
	namespace: string;
	limit: number;
	windowMs: number;
};

type RateLimitBucket = {
	count: number;
	resetAt: number;
};

type ProtectionResult = { ok: true } | { ok: false; response: Response };
type JsonPayloadResult = { ok: true; body: unknown } | { ok: false; response: Response };

const buckets = new Map<string, RateLimitBucket>();
let lastPrune = 0;

function pruneBuckets(now: number) {
	if (now - lastPrune < 60_000) return;
	lastPrune = now;

	for (const [key, bucket] of buckets) {
		if (bucket.resetAt <= now) buckets.delete(key);
	}
}

export function clientAddress(event: RequestEvent) {
	try {
		return event.getClientAddress() ?? event.request.headers.get('cf-connecting-ip') ?? 'unknown';
	} catch {
		return event.request.headers.get('cf-connecting-ip') ?? 'unknown';
	}
}

export function checkRateLimit(event: RequestEvent, config: RateLimitConfig): ProtectionResult {
	const now = Date.now();
	pruneBuckets(now);

	const key = `${config.namespace}:${clientAddress(event)}`;
	const existing = buckets.get(key);
	const bucket =
		existing && existing.resetAt > now
			? existing
			: {
					count: 0,
					resetAt: now + config.windowMs
				};

	bucket.count += 1;
	buckets.set(key, bucket);

	if (bucket.count <= config.limit) return { ok: true };

	const retryAfter = Math.max(1, Math.ceil((bucket.resetAt - now) / 1000));
	return {
		ok: false,
		response: json(
			{
				message: 'Too many requests. Try again later.',
				errors: { form: 'Too many requests. Try again later.' }
			},
			{
				status: 429,
				headers: { 'retry-after': String(retryAfter) }
			}
		)
	};
}

export function verifySameOrigin(event: RequestEvent): ProtectionResult {
	const origin = event.request.headers.get('origin');
	if (!origin) return { ok: true };

	try {
		if (new URL(origin).origin === event.url.origin) return { ok: true };
	} catch {
		// Fall through to the generic rejection below.
	}

	return {
		ok: false,
		response: json(
			{ message: 'Invalid request origin.', errors: { form: 'Invalid request origin.' } },
			{ status: 403 }
		)
	};
}

function isJsonRequest(request: Request) {
	const contentType = request.headers.get('content-type')?.toLowerCase() ?? '';
	return contentType.split(';')[0]?.trim() === 'application/json';
}

async function readTextWithLimit(request: Request, maxBytes: number) {
	const declaredLength = Number(request.headers.get('content-length') ?? 0);
	if (Number.isFinite(declaredLength) && declaredLength > maxBytes) {
		throw new RangeError('Request body is too large.');
	}

	if (!request.body) return '';

	const reader = request.body.getReader();
	const chunks: Uint8Array[] = [];
	let received = 0;

	while (true) {
		const { done, value } = await reader.read();
		if (done) break;
		if (!value) continue;

		received += value.byteLength;
		if (received > maxBytes) {
			await reader.cancel();
			throw new RangeError('Request body is too large.');
		}
		chunks.push(value);
	}

	const body = new Uint8Array(received);
	let offset = 0;
	for (const chunk of chunks) {
		body.set(chunk, offset);
		offset += chunk.byteLength;
	}

	return new TextDecoder().decode(body);
}

export async function readJsonPayload(
	request: Request,
	maxBytes: number
): Promise<JsonPayloadResult> {
	if (!isJsonRequest(request)) {
		return {
			ok: false,
			response: json(
				{ message: 'Expected an application/json payload.', errors: { form: 'Expected an application/json payload.' } },
				{ status: 415 }
			)
		};
	}

	let text: string;
	try {
		text = await readTextWithLimit(request, maxBytes);
	} catch (cause) {
		if (cause instanceof RangeError) {
			return {
				ok: false,
				response: json(
					{ message: 'Request payload is too large.', errors: { form: 'Request payload is too large.' } },
					{ status: 413 }
				)
			};
		}
		throw cause;
	}

	try {
		return { ok: true, body: JSON.parse(text) };
	} catch {
		return {
			ok: false,
			response: json(
				{ message: 'Invalid JSON payload.', errors: { form: 'Invalid JSON payload.' } },
				{ status: 400 }
			)
		};
	}
}
