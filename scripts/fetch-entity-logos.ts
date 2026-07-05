import { mkdir, readdir, readFile, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

import postgres from 'postgres';
import sharp from 'sharp';

type VictimRecord = {
	id: string;
	name: string | null;
	domain: string | null;
	website_url: string | null;
};

type LogoSource = {
	name: string | null;
	domain: string | null;
	source_url: string;
	page_url: string;
	path: string;
};

type LinkCandidate = {
	url: string;
	score: number;
};

const root = dirname(dirname(fileURLToPath(import.meta.url)));
const outputRoot = join(root, 'static/entity-logos');
const victimsOutputDir = join(outputRoot, 'victims');
const attackersOutputDir = join(outputRoot, 'attackers');
const generatedModulePath = join(root, 'src/lib/entity-logos.generated.ts');
const sourcesPath = join(outputRoot, 'sources.json');
const maxImageBytes = 2_000_000;
const requestTimeoutMs = 6_000;

async function loadDotEnv() {
	try {
		const env = await readFile(join(root, '.env'), 'utf8');
		for (const line of env.split(/\r?\n/)) {
			const trimmed = line.trim();
			if (!trimmed || trimmed.startsWith('#')) continue;
			const match = /^([A-Za-z_][A-Za-z0-9_]*)=(.*)$/.exec(trimmed);
			if (!match) continue;
			const [, key, raw] = match;
			if (process.env[key]) continue;
			process.env[key] = raw.replace(/^["']|["']$/g, '');
		}
	} catch {
		// .env is optional; CI can provide DATABASE_URL directly.
	}
}

function toAbsoluteUrl(url: string | null | undefined, domain: string | null | undefined) {
	const raw = url?.trim() || domain?.trim();
	if (!raw) return null;

	try {
		return new URL(raw).toString();
	} catch {
		try {
			return new URL(`https://${raw.replace(/^\/+/, '')}`).toString();
		} catch {
			return null;
		}
	}
}

function originFallbacks(pageUrl: string, domain: string | null) {
	const url = new URL(pageUrl);
	const origins = new Set<string>([url.origin]);
	if (domain) {
		origins.add(`https://${domain}`);
		origins.add(`http://${domain}`);
	}

	return [...origins].flatMap((origin) => [
		new URL('/favicon.ico', origin).toString(),
		new URL('/favicon.png', origin).toString(),
		new URL('/apple-touch-icon.png', origin).toString(),
		new URL('/apple-touch-icon-precomposed.png', origin).toString()
	]);
}

function attrMap(tag: string) {
	const attrs = new Map<string, string>();
	const attrPattern = /([:\w-]+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`]+)))?/g;
	for (const match of tag.matchAll(attrPattern)) {
		const [, key, doubleQuoted, singleQuoted, unquoted] = match;
		attrs.set(key.toLowerCase(), doubleQuoted ?? singleQuoted ?? unquoted ?? '');
	}
	return attrs;
}

function sizeScore(sizes: string | undefined) {
	if (!sizes) return 0;
	if (sizes === 'any') return 80;
	const values = [...sizes.matchAll(/(\d+)x(\d+)/gi)]
		.map(([, width, height]) => Math.min(Number(width), Number(height)))
		.filter(Number.isFinite);
	if (values.length === 0) return 0;
	return Math.min(128, Math.max(...values));
}

function typeScore(type: string | undefined, href: string) {
	const value = `${type ?? ''} ${href}`.toLowerCase();
	if (value.includes('svg')) return 70;
	if (value.includes('png')) return 65;
	if (value.includes('webp')) return 60;
	if (value.includes('avif')) return 60;
	if (value.includes('jpg') || value.includes('jpeg')) return 45;
	if (value.includes('ico')) return 30;
	return 20;
}

function extractIconLinks(html: string, pageUrl: string) {
	const candidates: LinkCandidate[] = [];

	for (const match of html.matchAll(/<link\b[^>]*>/gi)) {
		const attrs = attrMap(match[0]);
		const rel = attrs.get('rel')?.toLowerCase() ?? '';
		if (!rel.includes('icon')) continue;

		const href = attrs.get('href');
		if (!href) continue;

		try {
			const url = new URL(href, pageUrl).toString();
			const relScore =
				rel.includes('apple-touch-icon') ? 120 : rel.includes('shortcut') ? 95 : rel.includes('icon') ? 100 : 0;
			candidates.push({
				url,
				score: relScore + sizeScore(attrs.get('sizes')) + typeScore(attrs.get('type'), href)
			});
		} catch {
			// Ignore malformed hrefs.
		}
	}

	return candidates;
}

async function fetchWithTimeout(url: string, init: RequestInit = {}) {
	const controller = new AbortController();
	const timeout = setTimeout(() => controller.abort(), requestTimeoutMs);
	try {
		return await fetch(url, {
			...init,
			redirect: 'follow',
			signal: controller.signal,
			headers: {
				'user-agent': 'RegistroCiberVE logo crawler (+https://registrociberve.org)',
				accept: 'text/html,image/avif,image/webp,image/png,image/svg+xml,image/*;q=0.8,*/*;q=0.4',
				...(init.headers ?? {})
			}
		});
	} finally {
		clearTimeout(timeout);
	}
}

async function readImageBuffer(url: string) {
	const response = await fetchWithTimeout(url);
	if (!response.ok) throw new Error(`HTTP ${response.status}`);

	const contentType = response.headers.get('content-type')?.toLowerCase() ?? '';
	const looksLikeImage =
		contentType.startsWith('image/') || /\.(avif|webp|png|jpe?g|svg|ico)(?:$|[?#])/i.test(new URL(response.url).pathname);
	if (!looksLikeImage) throw new Error(`Not an image (${contentType || 'unknown content type'})`);

	const contentLength = Number(response.headers.get('content-length'));
	if (Number.isFinite(contentLength) && contentLength > maxImageBytes) {
		throw new Error(`Image too large (${contentLength} bytes)`);
	}

	const arrayBuffer = await response.arrayBuffer();
	if (arrayBuffer.byteLength > maxImageBytes) throw new Error(`Image too large (${arrayBuffer.byteLength} bytes)`);
	return Buffer.from(arrayBuffer);
}

async function convertToAvif(source: Buffer) {
	const image = sharp(source, { animated: false, density: 256 }).rotate();
	const metadata = await image.metadata();
	if (!metadata.width || !metadata.height || metadata.width < 8 || metadata.height < 8) {
		throw new Error('Image is too small or unreadable');
	}

	return image
		.resize(96, 96, {
			fit: 'contain',
			withoutEnlargement: false,
			background: { r: 255, g: 255, b: 255, alpha: 0 }
		})
		.avif({ quality: 54, effort: 4 })
		.toBuffer();
}

async function collectCandidates(record: VictimRecord) {
	const pageUrl = toAbsoluteUrl(record.website_url, record.domain);
	if (!pageUrl) return [];

	const candidates: LinkCandidate[] = [];
	try {
		const response = await fetchWithTimeout(pageUrl);
		if (response.ok) {
			const contentType = response.headers.get('content-type')?.toLowerCase() ?? '';
			if (contentType.includes('html') || contentType === '') {
				const html = await response.text();
				candidates.push(...extractIconLinks(html, response.url));
				candidates.push(...originFallbacks(response.url, record.domain).map((url) => ({ url, score: 10 })));
			}
		}
	} catch {
		// Fall back to conventional favicon locations below.
	}

	candidates.push(...originFallbacks(pageUrl, record.domain).map((url) => ({ url, score: 5 })));

	const seen = new Set<string>();
	return candidates
		.sort((left, right) => right.score - left.score)
		.filter((candidate) => {
			if (seen.has(candidate.url)) return false;
			seen.add(candidate.url);
			return true;
		});
}

async function fetchVictimLogo(record: VictimRecord) {
	const candidates = await collectCandidates(record);
	for (const candidate of candidates) {
		try {
			const buffer = await readImageBuffer(candidate.url);
			const avif = await convertToAvif(buffer);
			const fileName = `${record.id}.avif`;
			const outputPath = join(victimsOutputDir, fileName);
			await writeFile(outputPath, avif);
			return {
				name: record.name,
				domain: record.domain,
				source_url: candidate.url,
				page_url: toAbsoluteUrl(record.website_url, record.domain) ?? candidate.url,
				path: `/entity-logos/victims/${fileName}`
			} satisfies LogoSource;
		} catch {
			// Try the next candidate. Many sites return HTML, bad certificates, or tiny legacy ICOs.
		}
	}

	return null;
}

async function mapConcurrent<T, R>(items: T[], concurrency: number, mapper: (item: T, index: number) => Promise<R>) {
	const results: R[] = new Array(items.length);
	let next = 0;

	await Promise.all(
		Array.from({ length: concurrency }, async () => {
			while (next < items.length) {
				const index = next++;
				results[index] = await mapper(items[index], index);
			}
		})
	);

	return results;
}

async function readCuratedAttackerLogos() {
	try {
		const files = await readdir(attackersOutputDir);
		return Object.fromEntries(
			files
				.filter((file) => file.endsWith('.avif'))
				.map((file) => [file.replace(/\.avif$/, ''), `/entity-logos/attackers/${file}`])
		);
	} catch {
		return {};
	}
}

function generatedModule(victims: Record<string, string>, attackers: Record<string, string>) {
	return `export const victimLogoPathById = ${JSON.stringify(victims, null, '\t')} as const;

export const attackerLogoPathById = ${JSON.stringify(attackers, null, '\t')} as const;

export function getVictimLogoPath(id: string | null | undefined) {
\treturn id ? (victimLogoPathById as Record<string, string>)[id] ?? null : null;
}

export function getAttackerLogoPath(id: string | null | undefined) {
\treturn id ? (attackerLogoPathById as Record<string, string>)[id] ?? null : null;
}
`;
}

await loadDotEnv();

if (!process.env.DATABASE_URL) {
	throw new Error('DATABASE_URL is not configured.');
}

await mkdir(victimsOutputDir, { recursive: true });
await mkdir(attackersOutputDir, { recursive: true });
await mkdir(dirname(generatedModulePath), { recursive: true });

const sql = postgres(process.env.DATABASE_URL, { max: 1 });

try {
	const victims = await sql<VictimRecord[]>`
		SELECT id::text, name, domain, website_url
		FROM victims
		WHERE domain IS NOT NULL OR website_url IS NOT NULL
		ORDER BY name ASC
	`;

	let done = 0;
	const sources = await mapConcurrent(victims, 8, async (victim) => {
		const source = await fetchVictimLogo(victim);
		done += 1;
		const status = source ? 'ok' : 'miss';
		console.log(`[${done}/${victims.length}] ${status} ${victim.name ?? victim.id}`);
		return [victim.id, source] as const;
	});

	const victimSources = Object.fromEntries(sources.filter((entry): entry is readonly [string, LogoSource] => Boolean(entry[1])));
	const victimPaths = Object.fromEntries(Object.entries(victimSources).map(([id, source]) => [id, source.path]));
	const attackerPaths = await readCuratedAttackerLogos();

	await writeFile(generatedModulePath, generatedModule(victimPaths, attackerPaths));
	await writeFile(
		sourcesPath,
		JSON.stringify(
			{
				generated_at: new Date().toISOString(),
				victims: victimSources,
				attackers: Object.fromEntries(
					Object.entries(attackerPaths).map(([id, path]) => [id, { path, source: 'curated-local' }])
				)
			},
			null,
			2
		)
	);

	console.log(`Generated ${Object.keys(victimPaths).length} victim logos.`);
} finally {
	await sql.end({ timeout: 1 });
}
