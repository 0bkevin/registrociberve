import type { Handle } from '@sveltejs/kit';

import { usesEmbeddedDatabase } from '$lib/server/db/runtime';
import { keepPage } from '$lib/server/kept-pages';
import { isLang, isTheme, type Lang, type Theme } from '$lib/ui';

const DEFAULT_THEME: Theme = 'light';
const COUNTRY_DISPLAY_NAMES = new Intl.DisplayNames(['en'], { type: 'region' });
const SPANISH_SPEAKING_COUNTRY_CODES = new Set([
	'AR',
	'BO',
	'CL',
	'CO',
	'CR',
	'CU',
	'DO',
	'EC',
	'ES',
	'GQ',
	'GT',
	'HN',
	'MX',
	'NI',
	'PA',
	'PE',
	'PR',
	'PY',
	'SV',
	'UY',
	'VE'
]);
const UNRECOGNIZED_COUNTRY_CODES = new Set(['A1', 'A2', 'EU', 'O1', 'T1', 'UN', 'XX', 'ZZ']);
const SECURITY_HEADERS = {
	'cross-origin-opener-policy': 'same-origin',
	'permissions-policy': [
		'accelerometer=()',
		'autoplay=()',
		'camera=()',
		'display-capture=()',
		'encrypted-media=()',
		'geolocation=()',
		'gyroscope=()',
		'magnetometer=()',
		'microphone=()',
		'midi=()',
		'payment=()',
		'usb=()'
	].join(', '),
	'referrer-policy': 'strict-origin-when-cross-origin',
	'strict-transport-security': 'max-age=31536000',
	'x-content-type-options': 'nosniff',
	'x-frame-options': 'DENY'
};

function countryCode(event: Parameters<Handle>[0]['event']) {
	return (event.platform?.cf?.country ?? event.request.headers.get('cf-ipcountry') ?? '')
		.trim()
		.toUpperCase();
}

function isRecognizedCountryCode(country: string) {
	if (!/^[A-Z]{2}$/.test(country) || UNRECOGNIZED_COUNTRY_CODES.has(country)) return false;

	try {
		return COUNTRY_DISPLAY_NAMES.of(country) !== country;
	} catch {
		return false;
	}
}

function defaultLangForCountry(country: string): Lang {
	if (!isRecognizedCountryCode(country)) return 'es';
	return SPANISH_SPEAKING_COUNTRY_CODES.has(country) ? 'es' : 'en';
}

/** Whole pages that only change with a release: the home, the unfiltered statistics, and victims. */
function isKept({ request, url, isDataRequest }: Parameters<Handle>[0]['event']) {
	return (
		usesEmbeddedDatabase() &&
		request.method === 'GET' &&
		!isDataRequest &&
		['/', '/estadisticas', '/victimas'].includes(url.pathname) &&
		['', '?lang=es', '?lang=en'].includes(url.search)
	);
}

export const handle: Handle = async ({ event, resolve }) => {
	const cookieTheme = event.cookies.get('theme');
	const cookieLang = event.cookies.get('lang');
	const queryLang = event.url.searchParams.get('lang');

	const theme: Theme = isTheme(cookieTheme) ? cookieTheme : DEFAULT_THEME;
	const lang: Lang = isLang(queryLang)
		? queryLang
		: isLang(cookieLang)
			? cookieLang
			: defaultLangForCountry(countryCode(event));

	event.locals.theme = theme;
	event.locals.lang = lang;

	const render = () =>
		resolve(event, {
			// The text font comes with the styles, so the first paint already uses it.
			preload: ({ type, path }) => type === 'js' || type === 'css' || (type === 'font' && path.includes('inter-latin-wght')),
			transformPageChunk: ({ html }) =>
				html.replace('%ciber.lang%', lang).replace('%ciber.theme%', theme === 'dark' ? 'dark' : '')
		});
	let response = isKept(event) ? await keepPage(`${event.url.href} ${lang} ${theme}`, render) : await render();

	// SvelteKit's static fallback bypasses transformPageChunk. It also works on
	// the client, where its CSS follows the document's existing language.
	if (response.status >= 400 && response.headers.get('content-type')?.includes('text/html')) {
		const html = await response.clone().text();
		if (html.includes('data-fallback-error')) {
			const headers = new Headers(response.headers);
			headers.delete('content-length');
			response = new Response(html.replace('<html lang="es" data-fallback-error>', `<html lang="${lang}" data-fallback-error>`), {
				status: response.status,
				statusText: response.statusText,
				headers
			});
		}
	}

	response.headers.append('Vary', 'CF-IPCountry, Cookie');

	for (const [name, value] of Object.entries(SECURITY_HEADERS)) {
		response.headers.set(name, value);
	}

	return response;
};
