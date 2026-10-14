import type { LayoutServerLoad } from './$types';
import { isLang } from '$lib/ui';

export const load: LayoutServerLoad = ({ locals, url }) => {
	// Track this parameter so client navigation reloads the language context.
	const requestedLang = url.searchParams.get('lang');
	return {
		theme: locals.theme,
		lang: isLang(requestedLang) ? requestedLang : locals.lang
	};
};
