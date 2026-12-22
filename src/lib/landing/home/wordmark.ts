/**
 * Where the hero's dots rest: on a hexagonal grid inside a rendered word, or on
 * a plain grid filling a box. Incident `i` in date order lands on point `i`.
 */

export type WordPoint = { x: number; y: number };
export type Wordmark = { points: WordPoint[]; r: number; pitch: number; w: number; h: number };

/** An even grid as wide as the box, with the largest spacing its height allows. */
export function fieldGrid(el: HTMLElement, n: number): Wordmark | null {
	const W = el.offsetWidth;
	const H = el.offsetHeight;
	if (!n || W < 10 || H < 10) return null;
	const R = 0.2;
	const pitchOf = (cols: number) => W / (cols - 1 + 2 * R);
	const heightOf = (cols: number) => (Math.ceil(n / cols) - 1 + 2 * R) * pitchOf(cols);
	let cols = 12;
	while (cols < 72 && heightOf(cols) > H) cols++;
	// A few more columns are worth it when they leave the last row full.
	const missing = (c: number) => Math.ceil(n / c) * c - n;
	const from = cols;
	for (let c = from + 1; c <= from + 6; c++) if (missing(c) < missing(cols)) cols = c;
	const pitch = pitchOf(cols);
	const top = Math.max(0, (H - heightOf(cols)) / 2);
	const points = Array.from({ length: n }, (_, i) => ({
		x: ((i % cols) + R) * pitch,
		y: top + (Math.floor(i / cols) + R) * pitch
	}));
	return { points, r: pitch * R, pitch, w: W, h: H };
}

export function sampleWord(el: HTMLElement, n: number): Wordmark | null {
	const text = el.textContent?.trim() ?? '';
	const W = Math.ceil(el.offsetWidth);
	const H = Math.ceil(el.offsetHeight);
	if (!text || !n || W < 10 || H < 10) return null;

	const cs = getComputedStyle(el);
	const fs = parseFloat(cs.fontSize);
	const lh = parseFloat(cs.lineHeight) || fs;
	const ls = parseFloat(cs.letterSpacing) || 0;
	const padTop = parseFloat(cs.paddingTop) || 0;
	const padLeft = parseFloat(cs.paddingLeft) || 0;

	const S = W < 700 ? 2 : 1;
	const canvas = document.createElement('canvas');
	canvas.width = W * S;
	canvas.height = H * S;
	const ctx = canvas.getContext('2d', { willReadFrequently: true });
	if (!ctx) return null;
	ctx.scale(S, S);
	ctx.font = `${cs.fontStyle} ${cs.fontWeight} ${fs}px ${cs.fontFamily}`;
	ctx.textBaseline = 'alphabetic';
	ctx.fillStyle = '#000';
	const m = ctx.measureText(text);
	const asc = m.fontBoundingBoxAscent ?? fs * 0.97;
	const desc = m.fontBoundingBoxDescent ?? fs * 0.24;
	const base = padTop + (lh - (asc + desc)) / 2 + asc;
	const c2 = ctx as CanvasRenderingContext2D & { letterSpacing?: string };
	if ('letterSpacing' in c2) {
		c2.letterSpacing = `${ls}px`;
		ctx.fillText(text, padLeft, base);
	} else {
		let x = padLeft;
		for (const ch of text) {
			ctx.fillText(ch, x, base);
			x += ctx.measureText(ch).width + ls;
		}
	}
	const alpha = ctx.getImageData(0, 0, W * S, H * S).data;
	const inside = (x: number, y: number) => {
		const px = Math.round(x * S);
		const py = Math.round(y * S);
		if (px < 0 || py < 0 || px >= W * S || py >= H * S) return false;
		return alpha[(py * W * S + px) * 4 + 3] > 140;
	};
	const grid = (p: number) => {
		const pts: WordPoint[] = [];
		const dy = p * 0.866;
		// Rows are counted up from the baseline, so every letter stands on one row.
		for (let row = 0, y = base - p * 0.46; y > 0; row++, y -= dy) {
			for (let x = (row % 2 ? p : p / 2); x < W; x += p) if (inside(x, y)) pts.push({ x, y });
		}
		return pts;
	};

	let lo = 0.6;
	let hi = Math.max(4, H / 2);
	for (let k = 0; k < 28; k++) {
		const mid = (lo + hi) / 2;
		if (grid(mid).length >= n) lo = mid;
		else hi = mid;
	}
	let pts = grid(lo);
	if (pts.length < n) return null;
	const extra = pts.length - n;
	if (extra > 0) {
		const drop = new Set<number>();
		for (let j = 0; j < extra; j++) drop.add(Math.floor(((j + 0.5) * pts.length) / extra));
		pts = pts.filter((_, i) => !drop.has(i)).slice(0, n);
		while (pts.length < n) pts.push(pts[pts.length - 1]);
	}
	pts.sort((a, b) => a.x - b.x || a.y - b.y);
	return { points: pts, r: lo * (W < 700 ? 0.42 : 0.38), pitch: lo, w: W, h: H };
}
