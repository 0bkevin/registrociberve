import { localizedPath, type SeoLang } from '$lib/seo';
import { createDb, dbSql as sql } from '$lib/server/db';
import { hasDatabaseConnection } from '$lib/server/db/runtime';
import type { RequestHandler } from './$types';

type SitemapEntry = {
	path: string;
	lastmod?: string | null;
	priority?: string;
	changefreq?: string;
};

const staticEntries: SitemapEntry[] = [
	{ path: '/', priority: '1.0', changefreq: 'daily' },
	{ path: '/incidentes', priority: '0.9', changefreq: 'daily' },
	{ path: '/estadisticas', priority: '0.8', changefreq: 'daily' },
	{ path: '/victimas', priority: '0.8', changefreq: 'weekly' },
	{ path: '/atacantes', priority: '0.8', changefreq: 'weekly' },
	{ path: '/campanas', priority: '0.6', changefreq: 'weekly' },
	{ path: '/acerca', priority: '0.6', changefreq: 'monthly' }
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

async function loadDynamicEntries(platform?: App.Platform | null): Promise<SitemapEntry[]> {
	if (!hasDatabaseConnection(platform)) return [];

	const connection = createDb(platform);

	try {
		const [incidents, victims, attackers, campaigns] = await Promise.all([
			connection.db.execute<{ id: string; updated_at: string | null }>(sql`
				SELECT id::text, updated_at::text
				FROM main_registry_incidents
				ORDER BY updated_at DESC NULLS LAST
			`),
			connection.db.execute<{ id: string; updated_at: string | null }>(sql`
				SELECT id::text, updated_at::text
				FROM victims v
				WHERE EXISTS (SELECT 1 FROM registry_incident_victims iv WHERE iv.victim_id = v.id)
				ORDER BY updated_at DESC NULLS LAST
			`),
			connection.db.execute<{ id: string; updated_at: string | null }>(sql`
				SELECT id::text, updated_at::text
				FROM attackers a
				WHERE EXISTS (SELECT 1 FROM registry_incident_attackers ia WHERE ia.attacker_id = a.id)
				ORDER BY updated_at DESC NULLS LAST
			`),
			connection.db.execute<{ id: string; updated_at: string | null }>(sql`
				SELECT id, updated_at::text
				FROM campaigns c
				WHERE EXISTS (SELECT 1 FROM registry_incident_campaigns ic WHERE ic.campaign_id = c.id)
				ORDER BY updated_at DESC NULLS LAST
			`)
		]);

		return [
			...incidents.map((entry) => ({
				path: `/incidentes/${encodeURIComponent(entry.id)}`,
				lastmod: entry.updated_at,
				priority: '0.8',
				changefreq: 'weekly'
			})),
			...victims.map((entry) => ({
				path: `/victimas/${encodeURIComponent(entry.id)}`,
				lastmod: entry.updated_at,
				priority: '0.7',
				changefreq: 'weekly'
			})),
			...attackers.map((entry) => ({
				path: `/atacantes/${encodeURIComponent(entry.id)}`,
				lastmod: entry.updated_at,
				priority: '0.7',
				changefreq: 'weekly'
			})),
			...campaigns.map((entry) => ({
				path: `/campanas/${encodeURIComponent(entry.id)}`,
				lastmod: entry.updated_at,
				priority: '0.6',
				changefreq: 'weekly'
			}))
		];
	} catch (cause) {
		console.error('Unable to build dynamic sitemap entries.', cause);
		return [];
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}

export const GET: RequestHandler = async ({ platform, url }) => {
	const origin = url.origin;
	const entries = [...staticEntries, ...(await loadDynamicEntries(platform))];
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
