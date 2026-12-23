import type { Attachment } from 'svelte/attachments';

const FOCUSABLE = 'a[href], button:not([disabled]), input:not([disabled]), select, textarea, [tabindex]:not([tabindex="-1"])';

/** Keeps Tab inside an overlay and gives focus back to whatever opened it. */
export const trapFocus: Attachment<HTMLElement> = (node) => {
	const opener = document.activeElement;
	const items = () => [...node.querySelectorAll<HTMLElement>(FOCUSABLE)].filter((el) => el.offsetParent !== null);
	if (!node.contains(document.activeElement)) items()[0]?.focus();

	const onkeydown = (event: KeyboardEvent) => {
		if (event.key !== 'Tab') return;
		const list = items();
		const first = list[0];
		const last = list[list.length - 1];
		if (!first || !last) return;
		if (event.shiftKey && document.activeElement === first) {
			event.preventDefault();
			last.focus();
		} else if (!event.shiftKey && document.activeElement === last) {
			event.preventDefault();
			first.focus();
		}
	};
	node.addEventListener('keydown', onkeydown);
	return () => {
		node.removeEventListener('keydown', onkeydown);
		if (opener instanceof HTMLElement && opener.isConnected) opener.focus({ preventScroll: true });
	};
};
