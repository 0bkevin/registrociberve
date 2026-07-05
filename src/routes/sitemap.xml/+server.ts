import { DATABASE_URL } from '$env/static/private';
import { localizedPath, type SeoLang } from '$lib/seo';
import type { RequestHandler } from './$types';
import postgres from 'postgres';

type SitemapEntry = {
	path: string;
	lastmod?: string | null;
	priority?: string;
	changefreq?: string;
};

const staticEntries: SitemapEntry[] = [
	{ path: '/', priority: '1.0', changefreq: 'daily' },
	{ path: '/incidents', priority: '0.9', changefreq: 'daily' },
	{ path: '/statistics', priority: '0.8', changefreq: 'daily' },
	{ path: '/victims', priority: '0.8', changefreq: 'weekly' },
	{ path: '/attackers', priority: '0.8', changefreq: 'weekly' },
	{ path: '/about', priority: '0.6', changefreq: 'monthly' }
];

function escapeXml(value: string) {
	return value
		.replaceAll('&', '&amp;')
		.replaceAll('<', '&lt;')
		.replaceAll('>', '&gt;')
		.replaceAll('"', '&quot;')
		.replaceAll("'", '&apos;');
}

function toIsoDate(value: string | null | undefined) {
	if (!value) return null;
	const date = new Date(value);
	return Number.isNaN(date.valueOf()) ? null : date.toISOString();
}

function renderAlternateLinks(origin: string, path: string) {
	return `\t\t<xhtml:link rel="alternate" hreflang="es-VE" href="${escapeXml(`${origin}${localizedPath(path, 'es')}`)}" />
\t\t<xhtml:link rel="alternate" hreflang="en" href="${escapeXml(`${origin}${localizedPath(path, 'en')}`)}" />
\t\t<xhtml:link rel="alternate" hreflang="x-default" href="${escapeXml(`${origin}${path}`)}" />`;
}

async function loadDynamicEntries(): Promise<SitemapEntry[]> {
	if (!DATABASE_URL) return [];

	const sql = postgres(DATABASE_URL, { max: 1 });

	try {
		const [incidents, victims, attackers] = await Promise.all([
			sql<{ id: string; updated_at: string | null }[]>`
				SELECT id::text, updated_at::text
				FROM incidents
				ORDER BY updated_at DESC NULLS LAST
			`,
			sql<{ id: string; updated_at: string | null }[]>`
				SELECT id::text, updated_at::text
				FROM victims
				ORDER BY updated_at DESC NULLS LAST
			`,
			sql<{ id: string; updated_at: string | null }[]>`
				SELECT id::text, updated_at::text
				FROM attackers
				ORDER BY updated_at DESC NULLS LAST
			`
		]);

		return [
			...incidents.map((entry) => ({
				path: `/incidents/${encodeURIComponent(entry.id)}`,
				lastmod: entry.updated_at,
				priority: '0.8',
				changefreq: 'weekly'
			})),
			...victims.map((entry) => ({
				path: `/victims/${encodeURIComponent(entry.id)}`,
				lastmod: entry.updated_at,
				priority: '0.7',
				changefreq: 'weekly'
			})),
			...attackers.map((entry) => ({
				path: `/attackers/${encodeURIComponent(entry.id)}`,
				lastmod: entry.updated_at,
				priority: '0.7',
				changefreq: 'weekly'
			}))
		];
	} catch (cause) {
		console.error('Unable to build dynamic sitemap entries.', cause);
		return [];
	} finally {
		await sql.end({ timeout: 1 });
	}
}

export const GET: RequestHandler = async ({ url }) => {
	const origin = url.origin;
	const entries = [...staticEntries, ...(await loadDynamicEntries())];
	const seen = new Set<string>();
	const langs: SeoLang[] = ['es', 'en'];

	const body = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">
${entries
	.filter((entry) => {
		if (seen.has(entry.path)) return false;
		seen.add(entry.path);
		return true;
	})
	.flatMap((entry) => langs.map((lang) => ({ ...entry, locPath: localizedPath(entry.path, lang) })))
	.map((entry) => {
		const lastmod = toIsoDate(entry.lastmod);
		return `\t<url>
\t\t<loc>${escapeXml(`${origin}${entry.locPath}`)}</loc>
${renderAlternateLinks(origin, entry.path)}
${lastmod ? `\t\t<lastmod>${lastmod}</lastmod>\n` : ''}${entry.changefreq ? `\t\t<changefreq>${entry.changefreq}</changefreq>\n` : ''}${entry.priority ? `\t\t<priority>${entry.priority}</priority>\n` : ''}\t</url>`;
	})
	.join('\n')}
</urlset>
`;

	return new Response(body, {
		headers: {
			'content-type': 'application/xml; charset=utf-8',
			'cache-control': 'public, max-age=3600'
		}
	});
};
