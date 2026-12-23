/**
 * Keeps a ranking whole while one of its own rows is the filter: the rest stay
 * in place at zero instead of vanishing, so the pressed row never moves.
 */
export function steadyRows<T>(keyOf: (row: T) => string, zero: (row: T) => T) {
	let full: T[] = [];
	return (rows: T[], isOn: (row: T) => boolean) => {
		if (!rows.some(isOn)) {
			full = rows;
			return { rows, full };
		}
		const now = new Map(rows.map((row) => [keyOf(row), row]));
		const known = new Set(full.map(keyOf));
		return { rows: [...full.map((row) => now.get(keyOf(row)) ?? zero(row)), ...rows.filter((row) => !known.has(keyOf(row)))], full };
	};
}

/** The first rows, always with the active one among them. */
export function firstRows<T>(rows: T[], limit: number, isOn: (row: T) => boolean) {
	const first = rows.slice(0, limit);
	const active = rows.find(isOn);
	return active && !first.includes(active) ? [...first.slice(0, -1), active] : first;
}

const FRAMES = '[data-frame], .sheet > div';

/**
 * Called right before new data is drawn: every figure keeps at least the
 * height it had. The returned function runs once it is drawn and leaves the
 * figure being read where it was on screen.
 */
export function holdFrames(root: HTMLElement) {
	const frames = [...root.querySelectorAll<HTMLElement>(FRAMES)];
	const boxes = new Map(frames.map((frame) => [frame, frame.getBoundingClientRect()]));
	for (const [frame, { height }] of boxes) if (height) frame.style.minHeight = `${height}px`;

	const inView = (node: Element) => {
		const { top, bottom } = node.getBoundingClientRect();
		return top < innerHeight && bottom > 0;
	};
	const pressed = document.activeElement;
	const middle = innerHeight / 2;
	const anchor =
		(pressed && inView(pressed) && frames.find((frame) => frame.contains(pressed))) ||
		frames.find((frame) => boxes.get(frame)!.top <= middle && boxes.get(frame)!.bottom >= middle);

	// The browser's own anchoring would correct the same distance twice.
	root.style.overflowAnchor = 'none';
	return () => {
		requestAnimationFrame(() => requestAnimationFrame(() => (root.style.overflowAnchor = '')));
		if (!anchor?.isConnected) return;
		const moved = anchor.getBoundingClientRect().top - boxes.get(anchor)!.top;
		if (Math.abs(moved) > 0.5) scrollBy({ top: moved, behavior: 'instant' });
	};
}

/** Another width lays every figure out again, so the kept heights no longer hold. */
export function releaseFrames(root: HTMLElement) {
	let width = root.clientWidth;
	const observer = new ResizeObserver(() => {
		if (root.clientWidth === width) return;
		width = root.clientWidth;
		for (const frame of root.querySelectorAll<HTMLElement>(FRAMES)) frame.style.minHeight = '';
	});
	observer.observe(root);
	return () => observer.disconnect();
}

/** Lets a dialog's content grow but not shrink, so changing the period does not resize the dialog. */
export function growOnly(node: HTMLElement) {
	let width = node.clientWidth;
	const observer = new ResizeObserver(() => {
		if (node.clientWidth !== width) {
			width = node.clientWidth;
			node.style.minHeight = '';
		}
		node.style.minHeight = `${node.offsetHeight}px`;
	});
	observer.observe(node);
	return () => observer.disconnect();
}
