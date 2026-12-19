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
export type Layout = { dots: Dot[]; boxes: GroupBox[]; pitch: number; kind: 'block' | 'columns' | 'rows'; base?: number };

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
