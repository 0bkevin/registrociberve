import { access, mkdir, readdir, readFile, writeFile } from 'node:fs/promises';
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
	source_kind?: string;
};

type LinkCandidate = {
	url: string;
	score: number;
	kind: string;
	pageUrl?: string;
};

type StoredSources = {
	generated_at?: string;
	victims?: Record<string, LogoSource>;
	attackers?: Record<string, { path: string; source?: string }>;
};

const root = dirname(dirname(fileURLToPath(import.meta.url)));
const outputRoot = join(root, 'static/entity-logos');
const victimsOutputDir = join(outputRoot, 'victimas');
const attackersOutputDir = join(outputRoot, 'atacantes');
const generatedModulePath = join(root, 'src/lib/entity-logos.generated.ts');
const sourcesPath = join(outputRoot, 'sources.json');
const maxImageBytes = 2_000_000;
const requestTimeoutMs = 6_000;
const logoSurface = { r: 250, g: 249, b: 249 };

const curatedVictimLogoOverrides: Record<
	string,
	{
		source_url: string;
		page_url: string;
		source_kind: string;
	}
> = {
	'L5lM5pAglCmZlMohYi4Z7': {
		source_url:
			'https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/48/6d/2b/486d2bea-ac18-6228-1beb-9e27813f122c/AppIcon-0-0-1x_U007epad-0-1-85-220.png/512x512bb.jpg',
		page_url: 'https://apps.apple.com/us/app/kontigo-global/id6503321392',
		source_kind: 'curated-user-request'
	},
	'-U0ZklreOm7v_B_uGacLm': {
		source_url: 'https://upload.wikimedia.org/wikipedia/commons/1/1d/Escudo_de_la_Armada_Bolivariana.svg',
		page_url: 'https://commons.wikimedia.org/wiki/File:Escudo_de_la_Armada_Bolivariana.svg',
		source_kind: 'curated-user-request'
	},
	'ZkQvJl7irXnTvIfniKSzn': {
		source_url:
			'https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/dc/e6/83/dce6833e-ed53-0792-dc10-c2c5096c8c29/AppIcon-0-0-1x_U007epad-0-1-85-220.png/512x512bb.jpg',
		page_url: 'https://apps.apple.com/us/app/bancamiga-suite/id1245606185',
		source_kind: 'curated-user-request'
	},
	'TL5p0R1i72Z_Qg3xMGcH1': {
		source_url: 'https://www.asambleanacional.gob.ve/img/logo.png',
		page_url: 'https://www.asambleanacional.gob.ve/',
		source_kind: 'curated-user-request'
	},
	'pbgNtlCHzJ-qBdB_PvPN5': {
		source_url: 'https://static.cdnlogo.com/logos/e/40/escudo-aviacion-bolivariana.svg',
		page_url: 'https://cdnlogo.com/logo/escudo-aviacion-bolivariana_22421.html',
		source_kind: 'curated-user-request'
	},
	'otkya2SH9pzm4quxp6WzN': {
		source_url: 'https://images.seeklogo.com/logo-png/53/1/dgcim-logo-png_seeklogo-535323.png',
		page_url: 'https://seeklogo.com/vector-logo/535323/dgcim',
		source_kind: 'curated-user-request'
	},
	'wLCNBdRypyGmzPrY-HksY': {
		source_url: 'https://images.seeklogo.com/logo-png/17/1/seniat-logo-png_seeklogo-177661.png',
		page_url: 'https://seeklogo.com/vector-logo/177661/seniat',
		source_kind: 'curated-user-request'
	},
	'mQ4EnVu3TZ3C0sXM6uwtH': {
		source_url: 'https://play-lh.googleusercontent.com/_Yv_pyPWTvcQqytlOGeU4QBER_LlMQAPEVXe78e7do1885Ng78BFTCAsQO3adnFvahW78X9Jop_zY8g8YcrxdSQ',
		page_url: 'https://play.google.com/store/apps/details?id=com.banfanb.mobile',
		source_kind: 'curated-user-request'
	},
	'f3L78NGkVQxlk0uei7ER6': {
		source_url: 'https://upload.wikimedia.org/wikipedia/commons/6/63/CNE_logo.svg',
		page_url: 'https://commons.wikimedia.org/wiki/File:CNE_logo.svg',
		source_kind: 'curated-user-request'
	},
	'oUnmuwyjzTRH5d9ngJ7Xm': {
		source_url: 'https://upload.wikimedia.org/wikipedia/commons/3/3c/IVSS_%28rojo%29.svg',
		page_url: 'https://commons.wikimedia.org/wiki/File:IVSS_(rojo).svg',
		source_kind: 'curated-user-request'
	},
	'gycboi5e5gwHrJFP0WLnF': {
		source_url: 'https://commons.wikimedia.org/wiki/Special:Redirect/file/Seal%20of%20SEBIN.png',
		page_url: 'https://commons.wikimedia.org/wiki/File:Seal_of_SEBIN.png',
		source_kind: 'curated-user-request'
	},
	'T_tRxcmrwVj84ZFTbSbIJ': {
		source_url: 'https://upload.wikimedia.org/wikipedia/commons/1/1d/Escudo_de_la_Armada_Bolivariana.svg',
		page_url: 'https://commons.wikimedia.org/wiki/File:Escudo_de_la_Armada_Bolivariana.svg',
		source_kind: 'curated-user-request'
	}
};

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

function normalizeDomain(domain: string | null | undefined) {
	if (!domain) return null;
	const trimmed = domain.trim().replace(/^https?:\/\//i, '').replace(/^www\./i, '').split('/')[0]?.toLowerCase();
	return trimmed || null;
}

function decodeHtmlEntities(value: string) {
	return value
		.replace(/&amp;/gi, '&')
		.replace(/&quot;/gi, '"')
		.replace(/&#39;/g, "'")
		.replace(/&apos;/gi, "'")
		.replace(/&lt;/gi, '<')
		.replace(/&gt;/gi, '>');
}

function safeDecodeUriComponent(value: string) {
	try {
		return decodeURIComponent(value);
	} catch {
		return value;
	}
}

function imageUrlFrom(value: string, pageUrl: string) {
	const decoded = decodeHtmlEntities(value.trim());
	if (!decoded || decoded.startsWith('data:') || decoded.startsWith('blob:')) return null;

	try {
		return new URL(decoded, pageUrl).toString();
	} catch {
		return null;
	}
}

function publicPathToFile(path: string) {
	return join(root, 'static', path.replace(/^\/+/, ''));
}

async function fileExists(path: string) {
	try {
		await access(path);
		return true;
	} catch {
		return false;
	}
}

function entityTerms(record: VictimRecord) {
	const terms = new Set<string>(['logo', 'logotipo', 'brand', 'marca']);
	const domain = normalizeDomain(record.domain);
	const domainBase = domain?.split('.')[0];
	if (domainBase && domainBase.length >= 3) terms.add(domainBase);

	for (const value of [record.name, record.domain]) {
		for (const token of value?.toLowerCase().match(/[a-z0-9]{3,}/g) ?? []) {
			if (
				[
					'com',
					've',
					'gob',
					'www',
					'http',
					'https',
					'anonima',
					'nacional',
					'venezuela',
					'venezolana',
					'bolivariana',
					'municipio',
					'corporacion',
					'compania',
					'empresa'
				].includes(token)
			) {
				continue;
			}
			terms.add(token);
		}
	}

	for (const acronym of record.name?.match(/\(([A-Z0-9]{2,12})\)/g) ?? []) {
		terms.add(acronym.replace(/[()]/g, '').toLowerCase());
	}

	return terms;
}

function scoreImagePath(haystack: string, record: VictimRecord) {
	const value = haystack.toLowerCase();
	let score = 0;
	if (/\blogo\b|logotipo|brand|marca/.test(value)) score += 90;
	if (/header|navbar|nav-|site-logo|custom-logo|main-logo/.test(value)) score += 30;
	if (/footer/.test(value)) score += 10;
	if (/banner|hero|background|slider|carousel|cover|photo|galeria|gallery/.test(value)) score -= 45;
	if (/blanco|white|blank|inverse|inverso|invertido/.test(value)) score -= 85;
	if (/brand_default|manufacturer|product|category|thumbnail|thumb|sponsor|partner|aliado/.test(value)) score -= 120;

	for (const term of entityTerms(record)) {
		if (term.length >= 3 && value.includes(term)) score += term === 'logo' ? 0 : 28;
	}

	return score;
}

function normalizedTextTokens(value: string | null | undefined) {
	return value?.toLowerCase().match(/[a-z0-9]{2,}/g) ?? [];
}

function logoFileMatchesRecord(record: VictimRecord, fileNameOrUrl: string) {
	const decoded = safeDecodeUriComponent(fileNameOrUrl);
	const fileTokens = new Set(normalizedTextTokens(decoded));
	const compactFile = decoded.toLowerCase().replace(/[^a-z0-9]+/g, '');
	const domainBase = normalizeDomain(record.domain)?.split('.')[0];
	const nameTokens = normalizedTextTokens(record.name);
	const acronyms = record.name?.match(/\(([A-Z0-9]{2,12})\)/g)?.map((value) => value.replace(/[()]/g, '').toLowerCase()) ?? [];

	if (domainBase && domainBase.length >= 4 && fileTokens.has(domainBase)) return true;

	for (const acronym of acronyms) {
		if (fileTokens.has(acronym)) return true;
		if (acronym.length >= 5 && compactFile.includes(acronym)) return true;
	}

	for (const token of nameTokens) {
		if (token.length < 5) continue;
		if (
			[
				'anonima',
				'nacional',
				'venezuela',
				'venezolana',
				'bolivariana',
				'municipio',
				'corporacion',
				'compania',
				'empresa',
				'ministerio',
				'poder',
				'popular',
				'instituto',
				'nacional'
			].includes(token)
		) {
			continue;
		}
		if (fileTokens.has(token)) return true;
	}

	return false;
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

function remoteFallbacks(domain: string | null) {
	const normalized = normalizeDomain(domain);
	if (!normalized) return [];

	return [
		{ url: `https://logo.clearbit.com/${normalized}`, score: 76, kind: 'logo-service-clearbit' },
		{ url: `https://www.google.com/s2/favicons?domain=${normalized}&sz=256`, score: 62, kind: 'favicon-service-google' },
		{ url: `https://icons.duckduckgo.com/ip3/${normalized}.ico`, score: 56, kind: 'favicon-service-duckduckgo' }
	] satisfies LinkCandidate[];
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

function dimensionScore(attrs: Map<string, string>) {
	const width = Number(attrs.get('width'));
	const height = Number(attrs.get('height'));
	if (!Number.isFinite(width) || !Number.isFinite(height) || width <= 0 || height <= 0) return 0;

	const smallSide = Math.min(width, height);
	if (smallSide >= 128) return 36;
	if (smallSide >= 64) return 24;
	if (smallSide >= 32) return 12;
	return -10;
}

function srcsetUrls(srcset: string | undefined, pageUrl: string) {
	if (!srcset) return [];

	return srcset
		.split(',')
		.map((candidate) => candidate.trim().split(/\s+/)[0])
		.map((candidate) => imageUrlFrom(candidate, pageUrl))
		.filter((candidate): candidate is string => Boolean(candidate));
}

function addCandidate(candidates: LinkCandidate[], rawUrl: string | null | undefined, pageUrl: string, score: number, kind: string) {
	if (!rawUrl) return;
	const url = imageUrlFrom(rawUrl, pageUrl);
	if (!url) return;
	candidates.push({ url, score, kind });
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
				score: relScore + sizeScore(attrs.get('sizes')) + typeScore(attrs.get('type'), href),
				kind: 'link-icon'
			});
		} catch {
			// Ignore malformed hrefs.
		}
	}

	return candidates;
}

function extractManifestLinks(html: string, pageUrl: string) {
	const links: string[] = [];

	for (const match of html.matchAll(/<link\b[^>]*>/gi)) {
		const attrs = attrMap(match[0]);
		const rel = attrs.get('rel')?.toLowerCase() ?? '';
		if (!rel.includes('manifest')) continue;
		const href = attrs.get('href');
		const url = href ? imageUrlFrom(href, pageUrl) : null;
		if (url) links.push(url);
	}

	return links;
}

function extractMetaImages(html: string, pageUrl: string, record: VictimRecord) {
	const candidates: LinkCandidate[] = [];

	for (const match of html.matchAll(/<meta\b[^>]*>/gi)) {
		const attrs = attrMap(match[0]);
		const key = `${attrs.get('property') ?? ''} ${attrs.get('name') ?? ''}`.toLowerCase();
		if (!/(^|\s)(og:image|twitter:image|msapplication-tileimage|image)(\s|$)/i.test(key)) continue;

		const content = attrs.get('content');
		if (!content) continue;
		const score = 88 + scoreImagePath(`${content} ${key}`, record) + typeScore(attrs.get('type'), content);
		addCandidate(candidates, content, pageUrl, score, 'meta-image');
	}

	return candidates;
}

function extractImgCandidates(html: string, pageUrl: string, record: VictimRecord) {
	const candidates: LinkCandidate[] = [];

	for (const match of html.matchAll(/<img\b[^>]*>/gi)) {
		const attrs = attrMap(match[0]);
		const haystack = [...attrs.entries()].map(([key, value]) => `${key}=${value}`).join(' ');
		const pathScore = scoreImagePath(haystack, record);
		if (pathScore < 80) continue;

		const score = 118 + pathScore + dimensionScore(attrs);
		for (const key of ['src', 'data-src', 'data-lazy-src', 'data-original', 'data-defer-src', 'data-retina']) {
			addCandidate(candidates, attrs.get(key), pageUrl, score + typeScore(undefined, attrs.get(key) ?? ''), 'page-image');
		}
		for (const key of ['srcset', 'data-srcset']) {
			for (const url of srcsetUrls(attrs.get(key), pageUrl)) {
				candidates.push({ url, score: score + typeScore(undefined, url), kind: 'page-image-srcset' });
			}
		}
	}

	return candidates;
}

function extractLooseImageCandidates(html: string, pageUrl: string, record: VictimRecord) {
	const candidates: LinkCandidate[] = [];
	const imagePattern = /(?:url\(\s*['"]?([^'")]+)['"]?\s*\)|["']([^"']+\.(?:avif|webp|png|jpe?g|gif|svg|ico)(?:\?[^"']*)?)["'])/gi;

	for (const match of html.matchAll(imagePattern)) {
		const rawUrl = match[1] ?? match[2];
		const pathScore = scoreImagePath(rawUrl, record);
		if (pathScore < 90) continue;
		addCandidate(candidates, rawUrl, pageUrl, 112 + pathScore + typeScore(undefined, rawUrl), 'html-image-reference');
	}

	return candidates;
}

function collectLogoValues(value: unknown): string[] {
	if (typeof value === 'string') return [value];
	if (Array.isArray(value)) return value.flatMap((item) => collectLogoValues(item));
	if (!value || typeof value !== 'object') return [];

	const object = value as Record<string, unknown>;
	const direct = ['url', 'contentUrl', '@id', 'src'].flatMap((key) => {
		const field = object[key];
		return typeof field === 'string' ? [field] : [];
	});

	return [...direct, ...Object.values(object).flatMap((field) => collectLogoValues(field))];
}

function findJsonLdLogoValues(value: unknown): string[] {
	if (Array.isArray(value)) return value.flatMap((item) => findJsonLdLogoValues(item));
	if (!value || typeof value !== 'object') return [];

	const object = value as Record<string, unknown>;
	const logos = Object.entries(object).flatMap(([key, field]) => {
		if (key.toLowerCase() === 'logo') return collectLogoValues(field);
		return findJsonLdLogoValues(field);
	});

	return logos;
}

function extractJsonLdLogos(html: string, pageUrl: string) {
	const candidates: LinkCandidate[] = [];

	for (const match of html.matchAll(/<script\b[^>]*type=["']application\/ld\+json["'][^>]*>([\s\S]*?)<\/script>/gi)) {
		const body = decodeHtmlEntities(match[1].trim());
		if (!body) continue;
		try {
			const parsed = JSON.parse(body);
			for (const logo of findJsonLdLogoValues(parsed)) {
				addCandidate(candidates, logo, pageUrl, 210 + typeScore(undefined, logo), 'json-ld-logo');
			}
		} catch {
			// Structured data is often malformed; ignore it and continue with other signals.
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

async function fetchManifestCandidates(manifestUrl: string) {
	try {
		const response = await fetchWithTimeout(manifestUrl, { headers: { accept: 'application/manifest+json,application/json,*/*' } });
		if (!response.ok) return [];
		const manifest = (await response.json()) as { icons?: Array<{ src?: string; sizes?: string; type?: string }> };
		return (manifest.icons ?? [])
			.flatMap((icon) => {
				const src = icon.src ? imageUrlFrom(icon.src, manifestUrl) : null;
				return src
					? [
							{
								url: src,
								score: 104 + sizeScore(icon.sizes) + typeScore(icon.type, icon.src ?? ''),
								kind: 'manifest-icon'
							}
						]
					: [];
			})
			.sort((left, right) => right.score - left.score);
	} catch {
		return [];
	}
}

function searchTermsForWikidata(record: VictimRecord) {
	const terms = new Set<string>();
	const acronyms = record.name?.match(/\(([A-Z0-9]{2,12})\)/g)?.map((value) => value.replace(/[()]/g, '')) ?? [];
	for (const acronym of acronyms) terms.add(acronym);
	if (record.name) terms.add(record.name.replace(/\([^)]*\)/g, '').trim());

	const domain = normalizeDomain(record.domain);
	const domainBase = domain?.split('.')[0];
	if (domainBase && domainBase.length >= 4) terms.add(domainBase);

	return [...terms].filter((term) => term.length >= 3).slice(0, 3);
}

function wikidataMatchScore(record: VictimRecord, entity: { label?: string; description?: string; aliases?: string[] }) {
	const haystack = [entity.label, entity.description, ...(entity.aliases ?? [])]
		.filter(Boolean)
		.join(' ')
		.toLowerCase();
	let score = 0;

	for (const term of entityTerms(record)) {
		if (term.length >= 4 && haystack.includes(term)) score += 30;
	}

	for (const acronym of record.name?.match(/\(([A-Z0-9]{2,12})\)/g) ?? []) {
		const value = acronym.replace(/[()]/g, '').toLowerCase();
		if (haystack.split(/\W+/).includes(value)) score += 75;
	}

	const domainBase = normalizeDomain(record.domain)?.split('.')[0];
	if (domainBase && domainBase.length >= 4 && haystack.includes(domainBase)) score += 55;

	return score;
}

function commonsRedirectUrl(fileName: string) {
	return `https://commons.wikimedia.org/wiki/Special:Redirect/file/${encodeURIComponent(fileName)}`;
}

async function wikidataLogoCandidates(record: VictimRecord) {
	const candidates: LinkCandidate[] = [];

	for (const search of searchTermsForWikidata(record)) {
		try {
			const searchUrl = new URL('https://www.wikidata.org/w/api.php');
			searchUrl.searchParams.set('action', 'wbsearchentities');
			searchUrl.searchParams.set('format', 'json');
			searchUrl.searchParams.set('language', 'en');
			searchUrl.searchParams.set('uselang', 'en');
			searchUrl.searchParams.set('limit', '3');
			searchUrl.searchParams.set('search', search);

			const searchResponse = await fetchWithTimeout(searchUrl.toString(), { headers: { accept: 'application/json' } });
			if (!searchResponse.ok) continue;
			const searchJson = (await searchResponse.json()) as {
				search?: Array<{ id?: string; label?: string; description?: string; aliases?: string[] }>;
			};

			const matched = (searchJson.search ?? [])
				.map((entity) => ({ entity, score: wikidataMatchScore(record, entity) }))
				.filter((entry) => entry.entity.id && entry.score >= 70)
				.sort((left, right) => right.score - left.score)[0]?.entity;
			if (!matched?.id) continue;

			const entityUrl = new URL('https://www.wikidata.org/w/api.php');
			entityUrl.searchParams.set('action', 'wbgetentities');
			entityUrl.searchParams.set('format', 'json');
			entityUrl.searchParams.set('props', 'claims');
			entityUrl.searchParams.set('ids', matched.id);

			const entityResponse = await fetchWithTimeout(entityUrl.toString(), { headers: { accept: 'application/json' } });
			if (!entityResponse.ok) continue;
			const entityJson = (await entityResponse.json()) as {
				entities?: Record<
					string,
					{
						claims?: Record<string, Array<{ mainsnak?: { datavalue?: { value?: unknown } } }>>;
					}
				>;
			};
			const claims = entityJson.entities?.[matched.id]?.claims;
			const fileName = claims?.P154?.[0]?.mainsnak?.datavalue?.value;
			if (typeof fileName !== 'string') continue;
			if (!logoFileMatchesRecord(record, fileName)) continue;
			candidates.push({
				url: commonsRedirectUrl(fileName),
				score: 198,
				kind: 'wikidata-logo'
			});

			if (candidates.length > 0) break;
		} catch {
			// Search APIs may throttle or time out; continue with local candidates.
		}
	}

	return candidates;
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

async function hasVisibleLightSurfaceContrast(source: Buffer) {
	const { data, info } = await sharp(source, { animated: false })
		.resize(96, 96, {
			fit: 'contain',
			withoutEnlargement: false,
			background: { ...logoSurface, alpha: 0 }
		})
		.ensureAlpha()
		.raw()
		.toBuffer({ resolveWithObject: true });

	let contrastPixels = 0;
	const totalPixels = info.width * info.height;
	for (let index = 0; index < data.length; index += 4) {
		const alpha = data[index + 3] / 255;
		const red = data[index] * alpha + logoSurface.r * (1 - alpha);
		const green = data[index + 1] * alpha + logoSurface.g * (1 - alpha);
		const blue = data[index + 2] * alpha + logoSurface.b * (1 - alpha);
		const contrast = Math.abs(red - logoSurface.r) + Math.abs(green - logoSurface.g) + Math.abs(blue - logoSurface.b);
		if (contrast > 48) contrastPixels += 1;
	}

	return contrastPixels >= 120 && contrastPixels / totalPixels >= 0.0048;
}

async function collectCandidates(record: VictimRecord) {
	const curated = curatedVictimLogoOverrides[record.id];
	const pageUrl = toAbsoluteUrl(record.website_url, record.domain);
	if (!pageUrl && !curated) return [];

	const candidates: LinkCandidate[] = [];
	if (curated) {
		candidates.push({
			url: curated.source_url,
			score: 1_000,
			kind: curated.source_kind,
			pageUrl: curated.page_url
		});
	}

	try {
		if (!pageUrl) throw new Error('No page URL for victim');
		const response = await fetchWithTimeout(pageUrl);
		if (response.ok) {
			const contentType = response.headers.get('content-type')?.toLowerCase() ?? '';
			if (contentType.includes('html') || contentType === '') {
				const html = await response.text();
				candidates.push(...extractJsonLdLogos(html, response.url));
				candidates.push(...extractImgCandidates(html, response.url, record));
				candidates.push(...extractLooseImageCandidates(html, response.url, record));
				candidates.push(...extractMetaImages(html, response.url, record));
				candidates.push(...extractIconLinks(html, response.url));
				for (const manifestUrl of extractManifestLinks(html, response.url)) {
					candidates.push(...(await fetchManifestCandidates(manifestUrl)));
				}
				candidates.push(...originFallbacks(response.url, record.domain).map((url) => ({ url, score: 18, kind: 'origin-fallback' })));
			}
		}
	} catch {
		// Fall back to conventional favicon locations below.
	}

	if (pageUrl) {
		candidates.push(...originFallbacks(pageUrl, record.domain).map((url) => ({ url, score: 12, kind: 'origin-fallback' })));
	}
	candidates.push(...(await wikidataLogoCandidates(record)));
	candidates.push(...remoteFallbacks(record.domain));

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
			if (!(await hasVisibleLightSurfaceContrast(avif))) throw new Error('Logo has too little visible contrast');
			const fileName = `${record.id}.avif`;
			const outputPath = join(victimsOutputDir, fileName);
			await writeFile(outputPath, avif);
			return {
				name: record.name,
				domain: record.domain,
				source_url: candidate.url,
				page_url: candidate.pageUrl ?? toAbsoluteUrl(record.website_url, record.domain) ?? candidate.url,
				path: `/entity-logos/victimas/${fileName}`,
				source_kind: candidate.kind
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
				.map((file) => [file.replace(/\.avif$/, ''), `/entity-logos/atacantes/${file}`])
		);
	} catch {
		return {};
	}
}

async function readStoredSources() {
	try {
		return JSON.parse(await readFile(sourcesPath, 'utf8')) as StoredSources;
	} catch {
		return {};
	}
}

function storedSourceMatchesRecord(source: LogoSource, record: VictimRecord | undefined) {
	if (!record) return true;
	const curated = curatedVictimLogoOverrides[record.id];
	if (curated) return source.source_url === curated.source_url && source.source_kind === curated.source_kind;

	const sourceUrl = source.source_url.toLowerCase();
	const domainBase = normalizeDomain(record.domain)?.split('.')[0];
	if (/brand_default|manufacturer|product|category|thumbnail|thumb|sponsor|partner|aliado/.test(sourceUrl)) return false;
	if (domainBase && domainBase.length <= 3 && sourceUrl.includes(`lac${domainBase}`)) return false;
	if (source.source_kind === 'wikidata-image') return false;
	if (source.source_kind === 'wikidata-logo') return logoFileMatchesRecord(record, source.source_url);
	return true;
}

async function hasUsableStoredSource(source: LogoSource | undefined, record?: VictimRecord) {
	if (!source?.path || !storedSourceMatchesRecord(source, record)) return false;
	const filePath = publicPathToFile(source.path);
	if (!(await fileExists(filePath))) return false;

	try {
		return await hasVisibleLightSurfaceContrast(await readFile(filePath));
	} catch {
		return false;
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
		ORDER BY name ASC
	`;

	const storedSources = await readStoredSources();
	const victimSources: Record<string, LogoSource> = { ...(storedSources.victims ?? {}) };
	const refresh = process.env.LOGO_FETCH_REFRESH === '1' || process.argv.includes('--refresh') || process.argv.includes('--all');
	const victimsToFetch: VictimRecord[] = [];
	for (const victim of victims) {
		if (refresh || !(await hasUsableStoredSource(victimSources[victim.id], victim))) victimsToFetch.push(victim);
	}

	let done = 0;
	const fetchedSources = await mapConcurrent(victimsToFetch, 6, async (victim) => {
		const source = await fetchVictimLogo(victim);
		done += 1;
		const status = source ? 'ok' : 'miss';
		console.log(`[${done}/${victimsToFetch.length}] ${status} ${victim.name ?? victim.id}`);
		return [victim.id, source] as const;
	});

	for (const [id, source] of fetchedSources) {
		if (source) victimSources[id] = source;
	}

	const knownVictimIds = new Set(victims.map((victim) => victim.id));
	const victimsById = new Map(victims.map((victim) => [victim.id, victim]));
	for (const id of Object.keys(victimSources)) {
		if (!knownVictimIds.has(id) || !(await hasUsableStoredSource(victimSources[id], victimsById.get(id)))) delete victimSources[id];
	}

	const victimPaths = Object.fromEntries(
		Object.entries(victimSources)
			.sort(([, left], [, right]) => (left.name ?? '').localeCompare(right.name ?? ''))
			.map(([id, source]) => [id, source.path])
	);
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

	console.log(
		`Generated ${Object.keys(victimPaths).length} victim logos (${fetchedSources.filter((entry) => entry[1]).length} new, ${
			victimsToFetch.length - fetchedSources.filter((entry) => entry[1]).length
		} still missing from this pass).`
	);
} finally {
	await sql.end({ timeout: 1 });
}
