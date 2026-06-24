/**
 * Shared open-state for the global command palette (search modal). Mounted once
 * in the root layout via <CommandSearch>, opened from anywhere: the navbar
 * trigger, the mobile sheet, the landing's own shell, and the ⌘K / Ctrl+K / "/"
 * shortcuts. A tiny rune store avoids threading context through every shell.
 */
export const searchModal = $state({ open: false });

export function openSearch() {
	searchModal.open = true;
}

export function closeSearch() {
	searchModal.open = false;
}
