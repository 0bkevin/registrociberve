/**
 * Bounded work queue and result cache for MCP tool calls.
 *
 * Production serves the registry from an in-memory PGlite snapshot that the
 * public website shares. PGlite runs PostgreSQL as WebAssembly on Node's main
 * thread, so every query blocks the event loop: running MCP calls "in
 * parallel" only queues more CPU work ahead of website requests. The queue
 * therefore runs a bounded number of calls and, after each one, keeps the slot
 * closed for a rest period proportional to the work (a duty cycle), so page
 * requests with several sequential queries run in the gaps instead of waiting
 * behind every queued MCP call. Excess calls are turned away quickly.
 * The cache serves repeated calls without touching the database; it is only
 * safe while the data is immutable.
 */

export class WorkQueueFullError extends Error {
	constructor() {
		super('The MCP work queue is full.');
		this.name = 'WorkQueueFullError';
	}
}

export function createWorkQueue({
	concurrency,
	maxQueued,
	maxWaitMs,
	restRatio = 0,
	maxRestMs = 1_000
}: {
	concurrency: number;
	maxQueued: number;
	maxWaitMs: number;
	/** Rest after each task, as a multiple of its duration (1 = at most 50% busy). */
	restRatio?: number;
	maxRestMs?: number;
}) {
	let active = 0;
	const waiting: { start: () => void; timer: ReturnType<typeof setTimeout> }[] = [];

	const release = () => {
		const next = waiting.shift();
		if (next) {
			clearTimeout(next.timer);
			next.start();
		} else {
			active -= 1;
		}
	};

	const acquire = () =>
		new Promise<void>((resolve, reject) => {
			if (active < concurrency) {
				active += 1;
				resolve();
				return;
			}
			if (waiting.length >= maxQueued) {
				reject(new WorkQueueFullError());
				return;
			}
			const entry = {
				// The slot passes directly from the releasing task to this one.
				start: () => resolve(),
				timer: setTimeout(() => {
					const index = waiting.indexOf(entry);
					if (index >= 0) waiting.splice(index, 1);
					reject(new WorkQueueFullError());
				}, maxWaitMs)
			};
			waiting.push(entry);
		});

	return {
		async run<T>(task: () => Promise<T>): Promise<T> {
			await acquire();
			const started = performance.now();
			try {
				// Let I/O that arrived meanwhile (e.g. website requests) run first.
				await new Promise<void>((resolve) => setImmediate(resolve));
				return await task();
			} finally {
				const rest = Math.min(maxRestMs, (performance.now() - started) * restRatio);
				if (rest >= 1) setTimeout(release, rest);
				else release();
			}
		},
		stats: () => ({ active, queued: waiting.length })
	};
}

/** Least-recently-used cache bounded by the total size of its string values. */
export function createResultCache({ maxChars, maxEntries }: { maxChars: number; maxEntries: number }) {
	const entries = new Map<string, string>();
	let size = 0;

	return {
		get(key: string) {
			const value = entries.get(key);
			if (value === undefined) return undefined;
			entries.delete(key);
			entries.set(key, value);
			return value;
		},
		set(key: string, value: string) {
			if (value.length > maxChars) return;
			const previous = entries.get(key);
			if (previous !== undefined) {
				size -= previous.length;
				entries.delete(key);
			}
			entries.set(key, value);
			size += value.length;
			for (const [oldest, oldValue] of entries) {
				if (size <= maxChars && entries.size <= maxEntries) break;
				entries.delete(oldest);
				size -= oldValue.length;
			}
		},
		stats: () => ({ entries: entries.size, chars: size })
	};
}
