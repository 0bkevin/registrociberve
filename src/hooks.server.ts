import type { Handle } from '@sveltejs/kit';

import { isLang, isTheme, type Lang, type Theme } from '$lib/ui';

const DEFAULT_THEME: Theme = 'light';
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

/** Pick the landing's default language from the browser's Accept-Language header. */
function preferredLang(header: string | null): Lang {
	if (!header) return 'es';
	for (const part of header.toLowerCase().split(',')) {
		const tag = part.split(';')[0]?.trim();
		if (tag?.startsWith('es')) return 'es';
		if (tag?.startsWith('en')) return 'en';
	}
	return 'es';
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
			: preferredLang(event.request.headers.get('accept-language'));

	event.locals.theme = theme;
	event.locals.lang = lang;

	const response = await resolve(event, {
		transformPageChunk: ({ html }) =>
			html.replace('%ciber.lang%', lang).replace('%ciber.theme%', theme === 'dark' ? 'dark' : '')
	});

	if (!event.url.pathname.startsWith('/imagen-compartir/')) {
		response.headers.append('Vary', 'Accept-Language, Cookie');
	}

	for (const [name, value] of Object.entries(SECURITY_HEADERS)) {
		response.headers.set(name, value);
	}

	return response;
};
