export const SITE_NAME = 'RegistroCiberVE';
export const SITE_DESCRIPTION =
	'Registro publico de incidentes de ciberseguridad que afectan a Venezuela, con objetivos, actores, fechas y fuentes de evidencia.';
export const DEFAULT_SOCIAL_IMAGE = '/brand/registrociberve-og.png';
export const DEFAULT_SOCIAL_IMAGE_ALT =
	'RegistroCiberVE, registro publico de incidentes de ciberseguridad en Venezuela';
export const DEFAULT_SOCIAL_IMAGE_WIDTH = 1200;
export const DEFAULT_SOCIAL_IMAGE_HEIGHT = 630;
export const DEFAULT_ROBOTS =
	'index, follow, max-snippet:-1, max-image-preview:large, max-video-preview:-1';

export type JsonLd = Record<string, unknown>;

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

export function localeFor(lang: string | null | undefined) {
	return lang === 'en' ? 'en_US' : 'es_VE';
}

export function createOrganizationJsonLd(origin: string): JsonLd {
	return {
		'@type': 'Organization',
		'@id': `${origin}/#organization`,
		name: SITE_NAME,
		url: origin,
		logo: {
			'@type': 'ImageObject',
			url: toAbsoluteUrl('/brand/registrociberve-logo.png', origin),
			width: 1254,
			height: 1254
		}
	};
}

export function createWebsiteJsonLd(origin: string, description = SITE_DESCRIPTION): JsonLd {
	return {
		'@type': 'WebSite',
		'@id': `${origin}/#website`,
		name: SITE_NAME,
		url: origin,
		description,
		publisher: { '@id': `${origin}/#organization` }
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
