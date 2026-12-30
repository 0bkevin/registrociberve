/**
 * Pages kept as they were rendered. The home, the unfiltered statistics, and
 * victims are the heaviest to draw and only change with a release, which starts
 * a new process, so each version is drawn once and visits that arrive together
 * share it. Only the nonce of the content policy is new in every answer.
 */
type Page = { html: string[]; policy: string[]; headers: Headers };

/** Versions differ in path, language, theme and host; a made-up host cannot fill the memory. */
const LIMIT = 48;
const POLICY = 'content-security-policy';
const kept = new Map<string, Promise<Page | Response>>();

async function read(response: Response): Promise<Page | Response> {
	const policy = response.headers.get(POLICY) ?? '';
	const nonce = /'nonce-([^']+)'/.exec(policy)?.[1];
	if (response.status !== 200 || !nonce) return response;
	const headers = new Headers(response.headers);
	// The tag describes one exact body, and the nonce changes it.
	headers.delete('etag');
	headers.delete('content-length');
	return { html: (await response.text()).split(nonce), policy: policy.split(nonce), headers };
}

export async function keepPage(key: string, render: () => Response | Promise<Response>) {
	const known = kept.get(key);
	if (!known && kept.size >= LIMIT) return render();

	const reading = known ?? Promise.resolve(render()).then(read);
	if (!known) {
		kept.set(key, reading);
		reading.then(
			(page) => page instanceof Response && kept.delete(key),
			() => kept.delete(key)
		);
	}

	const page = await reading;
	// An answer that is not worth keeping belongs to whoever asked for it.
	if (page instanceof Response) return known ? render() : page;

	const nonce = btoa(String.fromCharCode(...crypto.getRandomValues(new Uint8Array(16))));
	const headers = new Headers(page.headers);
	headers.set(POLICY, page.policy.join(nonce));
	return new Response(page.html.join(nonce), { headers });
}
