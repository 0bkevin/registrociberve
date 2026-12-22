/**
 * Unit-chart layouts for the home story. Every layout places the same dots
 * (one per incident, by index) inside a W × H box in CSS pixels, so the chart
 * can tween each dot from one arrangement to the next.
 */

export type Dot = { x: number; y: number; r: number };
export type Group = { key: string; items: number[] };
export type GroupBox = {
	key: string;
	x: number;
	y: number;
	tx: number;
	ty: number;
	w: number;
};
export type Layout = { dots: Dot[]; boxes: GroupBox[]; pitch: number; kind: 'columns' | 'rows' | 'ledger'; base?: number; stacked?: boolean };

const R = 0.36;

export function columnsLayout(n: number, groups: Group[], W: number, H: number, cap = 16): Layout {
	const AXIS = 26;
	const TOP = 20;
	const GAP = 0.9;
	const g = groups.length || 1;
	const max = Math.max(1, ...groups.map((gr) => gr.items.length));
	let best = { p: 0, cw: 1 };
	for (let cw = 1; cw <= 24; cw++) {
		const p = Math.min(W / (g * cw + (g - 1) * GAP), (H - AXIS - TOP) / Math.ceil(max / cw), cap);
		if (p > best.p + 0.01) best = { p, cw };
	}
	const { p, cw } = best;
	const width = p * (g * cw + (g - 1) * GAP);
	const height = TOP + Math.ceil(max / cw) * p;
	const x0 = (W - width) / 2;
	const base = (H - AXIS - height) / 2 + height;
	const dots: Dot[] = Array(n);
	const boxes: GroupBox[] = groups.map((gr, gi) => {
		const left = x0 + gi * (cw + GAP) * p;
		gr.items.forEach((idx, k) => {
			dots[idx] = { x: left + ((k % cw) + 0.5) * p, y: base - (Math.floor(k / cw) + 0.5) * p, r: p * R };
		});
		const h = Math.ceil(gr.items.length / cw) * p;
		return { key: gr.key, x: left + (cw * p) / 2, y: base + 8, tx: left + (cw * p) / 2, ty: base - h - 4, w: cw * p };
	});
	return { dots, boxes, pitch: p, kind: 'columns', base };
}

export function rowsLayout(n: number, groups: Group[], W: number, H: number, cap = 14): Layout {
	const k = groups.length || 1;
	const tight = H < 360;
	const LH = tight ? (k >= 6 ? 16 : 19) : 24;
	const GAP = tight ? (k >= 6 ? 6 : 9) : 14;
	let best = { p: 0, per: 1 };
	for (let per = 4; per <= 160; per++) {
		const rows = groups.reduce((s, gr) => s + Math.max(1, Math.ceil(gr.items.length / per)), 0);
		const p = Math.min(W / per, (H - k * LH - (k - 1) * GAP) / rows, cap);
		if (p > best.p + 0.01 || (Math.abs(p - best.p) <= 0.01 && per > best.per)) best = { p, per };
	}
	const { p, per } = best;
	const total = groups.reduce((s, gr) => s + LH + Math.max(1, Math.ceil(gr.items.length / per)) * p, 0) + (k - 1) * GAP;
	let y = Math.max(0, (H - total) / 2);
	const dots: Dot[] = Array(n);
	const boxes: GroupBox[] = groups.map((gr) => {
		const top = y;
		gr.items.forEach((idx, j) => {
			dots[idx] = { x: ((j % per) + 0.5) * p, y: top + LH + (Math.floor(j / per) + 0.5) * p, r: p * R };
		});
		const rows = Math.max(1, Math.ceil(gr.items.length / per));
		y += LH + rows * p + GAP;
		return { key: gr.key, x: 0, y: top, tx: Math.min(gr.items.length, per) * p, ty: top + LH, w: per * p };
	});
	return { dots, boxes, pitch: p, kind: 'rows' };
}

/** Lines a label takes in a column `w` px wide, at about 7.5px per character. */
function linesOf(label: string, w: number) {
	const per = Math.max(6, Math.floor(w / 7.5));
	let lines = 1;
	let used = 0;
	for (const word of label.split(' ')) {
		if (used && used + 1 + word.length > per) {
			lines++;
			used = word.length;
		} else used += (used ? 1 : 0) + word.length;
	}
	return lines;
}

/**
 * Rows for narrow screens: labels in a left column and the dots starting on one
 * edge, so the groups compare like bars. The count sits under its label when
 * there is height for it and at the right end of the row when there is not.
 */
export function ledgerLayout(n: number, groups: (Group & { label: string })[], W: number, H: number, cap = 15): Layout {
	const label = Math.min(168, Math.max(120, W * 0.34));
	const LINE = 16;
	const MIN = 8;
	/** Small groups should fit on one line, so rows never get narrower than this. */
	const PER = 20;
	const k = groups.length || 1;
	const sum = (xs: number[]) => xs.reduce((a, b) => a + b, 0);
	const fit = (stacked: boolean) => {
		const room = W - label - (stacked ? 0 : 66);
		const least = groups.map((gr) => (linesOf(gr.label, label - 10) + (stacked ? 1 : 0)) * LINE);
		const heights = (per: number, p: number) => groups.map((gr, i) => Math.max(least[i], Math.ceil(gr.items.length / per) * p));
		const first = Math.max(PER, Math.floor(room / cap));
		for (let per = first; per <= 60; per++) {
			const p = Math.min(room / per, cap);
			const hs = heights(per, p);
			if (sum(hs) + (k - 1) * MIN <= H) return { stacked, per, p, hs, fits: true };
		}
		const p = room / 40;
		return { stacked, per: 40, p, hs: heights(40, p), fits: false };
	};
	const under = fit(true);
	const aside = fit(false);
	const { stacked, per, p, hs } = under.fits && under.p >= aside.p ? under : aside;
	const gap = k > 1 ? Math.min(30, Math.max(MIN, (H - sum(hs)) / (k - 1))) : 0;
	// The first row of dots is centred on the label's first line.
	const lead = Math.max(0, (LINE - p) / 2);
	let y = Math.max(0, (H - sum(hs) - gap * (k - 1)) / 2);
	const dots: Dot[] = Array(n);
	const boxes: GroupBox[] = groups.map((gr, gi) => {
		const top = y;
		gr.items.forEach((idx, j) => {
			dots[idx] = { x: label + ((j % per) + 0.5) * p, y: top + lead + (Math.floor(j / per) + 0.5) * p, r: p * R };
		});
		y += hs[gi] + gap;
		return { key: gr.key, x: 0, y: top, tx: label, ty: top, w: label - 10 };
	});
	return { dots, boxes, pitch: p, kind: 'ledger', stacked };
}
