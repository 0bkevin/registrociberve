import { afterNavigate, beforeNavigate } from '$app/navigation';

/** The filters each list had when the reader left it, by path. */
const left = new Map<string, string>();

/** Call from a list, during component initialisation, so its records can lead back to it as it was. */
export function rememberList() {
	beforeNavigate(({ type, willUnload }) => {
		// On a popstate the address bar already shows the page being entered.
		if (type !== 'popstate' && !willUnload) left.set(location.pathname, location.search);
	});
}

export const filtersLeftIn = (path: string) => left.get(path) ?? '';

const HISTORY_INDEX = 'sveltekit:history';
const historyIndex = () => Number(history.state?.[HISTORY_INDEX]);

/**
 * Steps back to the list when the record was opened from it, which restores its
 * filters, page and scroll position. Returns false when it has to be a link.
 */
export function useWayBack() {
	let arrivedAt = NaN;
	let from = '';
	afterNavigate((navigation) => {
		// Following a hash inside the record is a navigation too: keep the first one.
		if (navigation.type === 'popstate' || navigation.from?.url.pathname === navigation.to?.url.pathname) return;
		arrivedAt = historyIndex();
		from = navigation.from?.url.pathname ?? '';
	});
	return (path: string) => {
		const steps = historyIndex() - arrivedAt + 1;
		if (from !== path || !(steps > 0)) return false;
		history.go(-steps);
		return true;
	};
}
