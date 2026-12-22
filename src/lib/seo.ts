import { DATA_LICENSE } from '$lib/data-license';

export const SITE_NAME = 'RegistroCiberVE';
const SITE_DESCRIPTION =
	'Registro de incidentes de ciberseguridad en Venezuela, con fechas, actores, objetivos y fuentes.';
export const DEFAULT_SOCIAL_IMAGE = '/brand/registrociberve-og.png';
export const DEFAULT_SOCIAL_IMAGE_ALT =
	'RegistroCiberVE, incidentes de ciberseguridad en Venezuela';
export const DEFAULT_SOCIAL_IMAGE_EN = '/brand/registrociberve-og-en.png';
export const DEFAULT_SOCIAL_IMAGE_ALT_EN =
	'RegistroCiberVE, cybersecurity incidents in Venezuela';
export const DEFAULT_SOCIAL_IMAGE_WIDTH = 1200;
export const DEFAULT_SOCIAL_IMAGE_HEIGHT = 630;

/** The language-matched default OG card for pages that don't supply their own. */
export function defaultSocialImageFor(lang: string | null | undefined) {
	return lang === 'en' ? DEFAULT_SOCIAL_IMAGE_EN : DEFAULT_SOCIAL_IMAGE;
}

export function defaultSocialImageAltFor(lang: string | null | undefined) {
	return lang === 'en' ? DEFAULT_SOCIAL_IMAGE_ALT_EN : DEFAULT_SOCIAL_IMAGE_ALT;
}
const DEFAULT_LOGO_IMAGE = '/brand/apple-touch-icon.png';
const DEFAULT_LOGO_IMAGE_WIDTH = 180;
const DEFAULT_LOGO_IMAGE_HEIGHT = 180;
export const DEFAULT_ROBOTS =
	'index, follow, max-snippet:-1, max-image-preview:large, max-video-preview:-1';

export type JsonLd = Record<string, unknown>;
export type SeoLang = 'es' | 'en';

export function buildSeoTitle(title: string) {
	return title.includes(SITE_NAME) ? title : `${title} | ${SITE_NAME}`;
}

export function compactText(value: string | null | undefined, fallback: string, maxLength = 220) {
	const text = (value ?? fallback).replace(/\s+/g, ' ').trim();
	if (text.length <= maxLength) return text;

	const sliced = text.slice(0, maxLength - 1).trimEnd();
	const sentenceEnd = Math.max(sliced.lastIndexOf('.'), sliced.lastIndexOf(';'), sliced.lastIndexOf(','));

	return `${(sentenceEnd > 80 ? sliced.slice(0, sentenceEnd) : sliced).trimEnd()}...`;
}

export function toAbsoluteUrl(value: string, origin: string) {
	if (/^https?:\/\//i.test(value)) return value;
	const path = value.startsWith('/') ? value : `/${value}`;
	return `${origin}${path}`;
}

export function localizedPath(path: string, lang: SeoLang) {
	const url = new URL(path, 'https://registrociberve.invalid');
	url.searchParams.set('lang', lang);
	return `${url.pathname}${url.search}${url.hash}`;
}

export function localizedUrl(path: string, origin: string, lang: SeoLang) {
	return toAbsoluteUrl(localizedPath(path, lang), origin);
}

export function localeFor(lang: string | null | undefined) {
	return lang === 'en' ? 'en_US' : 'es_VE';
}

export function schemaLanguageFor(lang: string | null | undefined) {
	return lang === 'en' ? 'en-US' : 'es-VE';
}

export function createOrganizationJsonLd(origin: string): JsonLd {
	return {
		'@type': 'Organization',
		'@id': `${origin}/#organization`,
		name: SITE_NAME,
		url: origin,
		description: SITE_DESCRIPTION,
		logo: {
			'@type': 'ImageObject',
			url: toAbsoluteUrl(DEFAULT_LOGO_IMAGE, origin),
			width: DEFAULT_LOGO_IMAGE_WIDTH,
			height: DEFAULT_LOGO_IMAGE_HEIGHT
		}
	};
}

export function createWebsiteJsonLd(origin: string, description = SITE_DESCRIPTION, lang = 'es'): JsonLd {
	return {
		'@type': 'WebSite',
		'@id': `${origin}/#website`,
		name: SITE_NAME,
		url: origin,
		description,
		inLanguage: schemaLanguageFor(lang),
		publisher: { '@id': `${origin}/#organization` }
	};
}

export function createRegistryDatasetJsonLd(
	origin: string,
	description = SITE_DESCRIPTION,
	lang = 'es'
): JsonLd {
	return {
		'@type': 'Dataset',
		'@id': `${origin}/#dataset`,
		name: SITE_NAME,
		description,
		url: origin,
		inLanguage: schemaLanguageFor(lang),
		creator: { '@id': `${origin}/#organization` },
		publisher: { '@id': `${origin}/#organization` },
		license: DATA_LICENSE.url,
		isAccessibleForFree: true,
		distribution: [
			['application/stix+json', '/api/stix'],
			['application/json', '/api/dataset'],
			['text/csv', '/api/dataset?format=csv']
		].map(([encodingFormat, path]) => ({
			'@type': 'DataDownload',
			encodingFormat,
			contentUrl: `${origin}${path}`
		})),
		spatialCoverage: {
			'@type': 'Place',
			name: 'Venezuela'
		},
		about: [
			{ '@type': 'Thing', name: 'Cybersecurity incidents' },
			{ '@type': 'Thing', name: 'Threat actors' },
			{ '@type': 'Thing', name: 'Cybersecurity evidence' }
		],
		keywords: [
			'ciberseguridad',
			'Venezuela',
			'incidentes de ciberseguridad',
			'cybersecurity incidents',
			'threat actors'
		]
	};
}

export function createBreadcrumbJsonLd(
	origin: string,
	items: { name: string; path: string }[]
): JsonLd {
	return {
		'@type': 'BreadcrumbList',
		itemListElement: items.map((item, index) => ({
			'@type': 'ListItem',
			position: index + 1,
			name: item.name,
			item: toAbsoluteUrl(item.path, origin)
		}))
	};
}

export function createItemListJsonLd(
	origin: string,
	items: { name: string; path: string; description?: string | null }[]
): JsonLd {
	return {
		'@type': 'ItemList',
		numberOfItems: items.length,
		itemListElement: items.map((item, index) => ({
			'@type': 'ListItem',
			position: index + 1,
			url: toAbsoluteUrl(item.path, origin),
			name: item.name,
			description: item.description || undefined
		}))
	};
}
