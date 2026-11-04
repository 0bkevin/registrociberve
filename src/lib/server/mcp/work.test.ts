/// <reference types="bun" />

import { expect, test } from 'bun:test';

import { createResultCache, createWorkQueue, WorkQueueFullError } from './work';

const deferred = () => {
	let resolve!: () => void;
	const promise = new Promise<void>((done) => (resolve = done));
	return { promise, resolve };
};

test('the work queue caps concurrency, queues a few and rejects the rest', async () => {
	const queue = createWorkQueue({ concurrency: 2, maxQueued: 1, maxWaitMs: 1_000 });
	const gate = deferred();
	let running = 0;
	let peak = 0;
	const task = () =>
		queue.run(async () => {
			running += 1;
			peak = Math.max(peak, running);
			await gate.promise;
			running -= 1;
			return 'done';
		});

	const accepted = [task(), task(), task()];
	await Bun.sleep(5);
	expect(queue.stats()).toEqual({ active: 2, queued: 1 });
	expect(task()).rejects.toBeInstanceOf(WorkQueueFullError);

	gate.resolve();
	expect(await Promise.all(accepted)).toEqual(['done', 'done', 'done']);
	expect(peak).toBe(2);
	expect(queue.stats()).toEqual({ active: 0, queued: 0 });
});

test('queued work gives up after the wait limit and frees its place', async () => {
	const queue = createWorkQueue({ concurrency: 1, maxQueued: 1, maxWaitMs: 20 });
	const gate = deferred();
	const first = queue.run(() => gate.promise);
	const waiting = queue.run(async () => 'late');

	expect(waiting).rejects.toBeInstanceOf(WorkQueueFullError);
	await Bun.sleep(40);
	expect(queue.stats()).toEqual({ active: 1, queued: 0 });
	gate.resolve();
	await first;
	expect(await queue.run(async () => 'next')).toBe('next');
});

test('a rest ratio keeps the slot closed after each task', async () => {
	const queue = createWorkQueue({ concurrency: 1, maxQueued: 1, maxWaitMs: 1_000, restRatio: 1 });
	await queue.run(() => Bun.sleep(30));
	expect(queue.stats().active).toBe(1);
	const started = performance.now();
	await queue.run(async () => undefined);
	expect(performance.now() - started).toBeGreaterThanOrEqual(20);
	await Bun.sleep(5);
	expect(queue.stats().active).toBe(0);
});

test('a failing task releases its slot', async () => {
	const queue = createWorkQueue({ concurrency: 1, maxQueued: 0, maxWaitMs: 10 });
	expect(queue.run(() => Promise.reject(new Error('boom')))).rejects.toThrow('boom');
	await Bun.sleep(1);
	expect(await queue.run(async () => 'ok')).toBe('ok');
});

test('the result cache evicts least-recently-used entries by size', () => {
	const cache = createResultCache({ maxChars: 10, maxEntries: 10 });
	cache.set('a', '1234');
	cache.set('b', '1234');
	expect(cache.get('a')).toBe('1234');
	cache.set('c', '1234');
	expect(cache.get('b')).toBeUndefined();
	expect(cache.get('a')).toBe('1234');
	expect(cache.get('c')).toBe('1234');
	cache.set('huge', '12345678901');
	expect(cache.get('huge')).toBeUndefined();
	expect(cache.stats()).toEqual({ entries: 2, chars: 8 });
});
