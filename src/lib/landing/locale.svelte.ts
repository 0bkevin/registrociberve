/** Shared reactive language/formatting helpers (call during component init). */
import { getContext } from 'svelte';

import { UI_CONTEXT, type UIState } from '$lib/ui';
import { copy, formatNumber } from '$lib/i18n';

export function useLocale() {
	const ui = getContext<UIState>(UI_CONTEXT);
	return {
		get lang() {
			return ui.lang;
		},
		get t() {
			return copy(ui.lang);
		},
		get locale() {
			return ui.lang === 'es' ? 'es-VE' : 'en-US';
		},
		L: (es: string, en: string) => (ui.lang === 'es' ? es : en),
		fmt: (n: number) => formatNumber(n, ui.lang)
	};
}
