/// <reference types="bun" />

import { expect, test } from 'bun:test';
import { keepPage } from './kept-pages';

const nonceOf = (response: Response) => /'nonce-([^']+)'/.exec(response.headers.get('content-security-policy') ?? '')?.[1];
const page = (nonce: string) =>
	new Response(`<script nonce="${nonce}">1</script><script nonce="${nonce}">2</script>`, {
		headers: { 'content-security-policy': `script-src 'self' 'nonce-${nonce}'`, 'content-type': 'text/html', etag: '"a"' }
	});

test('a page is drawn once and every answer has its own nonce', async () => {
	let drawn = 0;
	const render = async () => (drawn++, page('first'));
	const answers = await Promise.all([keepPage('a', render), keepPage('a', render), keepPage('a', render)]);
	expect(drawn).toBe(1);
	const nonces = answers.map(nonceOf);
	expect(new Set([...nonces, 'first']).size).toBe(4);
	for (const [i, answer] of answers.entries()) {
		expect(answer.headers.get('etag')).toBeNull();
		expect(answer.headers.get('content-type')).toBe('text/html');
		expect(await answer.text()).toBe(`<script nonce="${nonces[i]}">1</script><script nonce="${nonces[i]}">2</script>`);
	}
});

test('changing the headers of an answer leaves the next one as it was', async () => {
	(await keepPage('b', () => page('x'))).headers.append('vary', 'Cookie');
	expect((await keepPage('b', () => page('x'))).headers.get('vary')).toBeNull();
});

test('errors are never kept', async () => {
	let drawn = 0;
	const broken = () => (drawn++, new Response('no', { status: 503 }));
	const both = await Promise.all([keepPage('c', broken), keepPage('c', broken)]);
	expect(both.map((r) => r.status)).toEqual([503, 503]);
	expect(await Promise.all(both.map((r) => r.text()))).toEqual(['no', 'no']);
	expect((await keepPage('c', () => page('x'))).status).toBe(200);
	expect(drawn).toBe(2);
	await expect(keepPage('d', () => Promise.reject(new Error('x')))).rejects.toThrow('x');
	expect((await keepPage('d', () => page('x'))).status).toBe(200);
});

test('unknown versions stop being kept at the limit', async () => {
	let drawn = 0;
	for (let i = 0; i < 80; i++) await keepPage(`host-${i}`, () => page('x'));
	await keepPage('host-79', () => (drawn++, page('x')));
	expect(drawn).toBe(1);
});
