import { browser } from '$app/environment';
import { goto } from '$app/navigation';

export type Theme = 'light' | 'dark';
export type Lang = 'es' | 'en';

/** Per-request, reactive UI state. Created in the root layout and shared via context. */
export type UIState = {
	theme: Theme;
	lang: Lang;
};

export const UI_CONTEXT = Symbol('ui');

export function isTheme(value: string | undefined | null): value is Theme {
	return value === 'light' || value === 'dark';
}

export function isLang(value: string | undefined | null): value is Lang {
	return value === 'es' || value === 'en';
}

function persist(name: string, value: string) {
	if (!browser) return;
	// 1 year, root path; lax is enough for a same-site preference cookie.
	document.cookie = `${name}=${value};path=/;max-age=31536000;samesite=lax`;
}

export function setTheme(ui: UIState, theme: Theme) {
	ui.theme = theme;
	if (browser) document.documentElement.classList.toggle('dark', theme === 'dark');
	persist('theme', theme);
}

/** The layout takes the language from the new address, so text and data change together. */
export function setLang(lang: Lang) {
	persist('lang', lang);
	const url = new URL(window.location.href);
	url.searchParams.set('lang', lang);
	return goto(url, { noScroll: true, keepFocus: true, invalidateAll: true });
}
