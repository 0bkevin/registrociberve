/**
 * From who attacks, through the sector hit, to what happened: the incidents as
 * bands across three columns. An incident with two sectors runs through both,
 * so a node is as tall as its bands but counts each incident once.
 */
import type { Statistics } from '$lib/server/statistics';

export const DIMS = ['actor', 'sector', 'type'] as const;
export type Dim = (typeof DIMS)[number];
/** Whether the first column holds kinds of actor or the most active ones by name. */
export type ActorView = 'kind' | 'name';

/** What the largest nodes leave out, and the incidents without a named actor. */
export const REST = ':rest';
export const NONE = ':none';

export type FlowPath = Record<Dim, string> & { count: number };
export type FlowNode = { dim: Dim; key: string; count: number };
export type Flow = { nodes: Record<Dim, FlowNode[]>; paths: FlowPath[]; pairs: Map<string, number> };

/** The most names a column holds before the rest go together. */
const MOST = { actors: 8, sectors: 7, types: Infinity };
export const FEWER: typeof MOST = { actors: 5, sectors: 5, types: 5 };

export function flowOf(data: Statistics, view: ActorView, most = MOST): Flow {
	const top = new Map<string, number>();
	for (const { sector, count } of data.bySectorType) if (sector !== 'unknown') top.set(sector, (top.get(sector) ?? 0) + count);
	const kept = new Set([...top].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0])).slice(0, most.sectors).map(([key]) => key));

	const byType = new Map<string, number>();
	for (const { type } of data.incidents) byType.set(type, (byType.get(type) ?? 0) + 1);
	const types = new Set([...byType].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0])).slice(0, most.types).map(([key]) => key));

	const actorsOf = (i: Statistics['incidents'][number]) => {
		if (!i.actor_types.length) return [NONE];
		if (view === 'kind') return i.actor_types;
		const named = i.actors.filter((place) => place < most.actors).map((place) => data.byAttacker[place].label);
		return i.unlisted_actor || named.length < i.actors.length ? [...named, REST] : named;
	};
	const sectorsOf = (i: Statistics['incidents'][number]) => [...new Set(i.sectors.length ? i.sectors.map((s) => (kept.has(s) ? s : REST)) : [REST])];

	const paths = new Map<string, FlowPath>();
	const pairs = new Map<string, number>();
	const counts: Record<Dim, Map<string, number>> = { actor: new Map(), sector: new Map(), type: new Map() };
	const add = (dim: Dim, key: string) => counts[dim].set(key, (counts[dim].get(key) ?? 0) + 1);
	const addPair = (a: Dim, ak: string, b: Dim, bk: string) => {
		const k = `${a}|${ak}|${b}|${bk}`;
		pairs.set(k, (pairs.get(k) ?? 0) + 1);
	};
	for (const incident of data.incidents) {
		const [actors, sectors] = [actorsOf(incident), sectorsOf(incident)];
		for (const actor of actors) add('actor', actor);
		for (const sector of sectors) add('sector', sector);
		const type = types.has(incident.type) ? incident.type : REST;
		add('type', type);
		for (const actor of actors) {
			addPair('actor', actor, 'type', type);
			for (const sector of sectors) {
				addPair('actor', actor, 'sector', sector);
				const key = `${actor}|${sector}|${type}`;
				const path = paths.get(key);
				if (path) path.count++;
				else paths.set(key, { actor, sector, type, count: 1 });
			}
		}
		for (const sector of sectors) addPair('sector', sector, 'type', type);
	}

	// The largest first; what groups others, or says nothing, closes the column.
	const last = [REST, 'unknown', 'undetermined', NONE];
	const nodesOf = (dim: Dim) =>
		[...counts[dim]]
			.map(([key, count]) => ({ dim, key, count }))
			.sort((a, b) => last.indexOf(a.key) - last.indexOf(b.key) || b.count - a.count || a.key.localeCompare(b.key));
	return { nodes: { actor: nodesOf('actor'), sector: nodesOf('sector'), type: nodesOf('type') }, paths: [...paths.values()], pairs };
}

/** Distinct incident count shared by one node and another in a different column. */
export function flowPairCount(flow: Flow, a: Dim, ak: string, b: Dim, bk: string) {
	const [first, second] = DIMS.indexOf(a) < DIMS.indexOf(b) ? [`${a}|${ak}`, `${b}|${bk}`] : [`${b}|${bk}`, `${a}|${ak}`];
	return flow.pairs.get(`${first}|${second}`) ?? 0;
}

/** Leading named node in each other column for a followed node, counting each incident once. */
export function flowTopOf(flow: Flow, own: Dim, key: string) {
	return DIMS.filter((dim) => dim !== own).flatMap((dim) => {
		const first = flow.nodes[dim]
			.filter((n) => n.key !== REST && n.key !== NONE)
			.map((n) => ({ dim, key: n.key, count: flowPairCount(flow, own, key, dim, n.key) }))
			.filter((n) => n.count > 0)
			.sort((a, b) => b.count - a.count || a.key.localeCompare(b.key))[0];
		return first ? [first] : [];
	});
}

export type Box = FlowNode & { x: number; y: number; h: number; center: number };
/** A band and the incidents it carries; `key` names what it joins. */
export type Band = FlowPath & { key: string; d: string };
const WIDTH = 1000;

/** Places the given columns in a box `height` px tall; x runs from 0 to 1000. */
export function layoutFlow(flow: Flow, dims: Dim[], { height, gap, slot, node }: { height: number; gap: number; slot: number; node: number }) {
	const weights = (dim: Dim) => {
		const sum = new Map<string, number>();
		for (const p of flow.paths) sum.set(p[dim], (sum.get(p[dim]) ?? 0) + p.count);
		return flow.nodes[dim].map((n) => sum.get(n.key) ?? 0);
	};
	// The scale at which the fullest column fits, giving every node room for its name.
	const fits = (scale: number) =>
		dims.every((dim) => {
			const all = weights(dim);
			return all.reduce((n, w) => n + Math.max(slot, w * scale), gap * (all.length - 1)) <= height;
		});
	let [low, high] = [0, height];
	for (let i = 0; i < 24; i++) {
		const middle = (low + high) / 2;
		if (fits(middle)) low = middle;
		else high = middle;
	}
	const scale = low;

	const boxes = {} as Record<Dim, Box[]>;
	dims.forEach((dim, column) => {
		const all = weights(dim);
		const used = all.reduce((n, w) => n + Math.max(slot, w * scale), gap * (all.length - 1));
		let top = (height - used) / 2;
		boxes[dim] = flow.nodes[dim].map((n, i) => {
			const h = all[i] * scale;
			const room = Math.max(slot, h);
			const box = { ...n, x: (column * (WIDTH - node)) / (dims.length - 1), y: top + (room - h) / 2, h, center: top + room / 2 };
			top += room + gap;
			return box;
		});
	});

	const place = new Map(dims.flatMap((dim) => boxes[dim].map((box, i) => [`${dim}|${box.key}`, i] as const)));
	const idOf = (p: FlowPath) => `${p.actor}|${p.sector}|${p.type}`;
	/** Where each band leaves or enters its node, ordered so that they cross as little as possible. */
	const stack = (dim: Dim, towards: Dim) => {
		const rest = DIMS.filter((d) => d !== dim && d !== towards);
		const order = [towards, ...rest].filter((d) => dims.includes(d));
		const at = new Map<string, number>();
		for (const box of boxes[dim]) {
			let y = box.y;
			const own = flow.paths.filter((p) => p[dim] === box.key).sort((a, b) => order.reduce((n, d) => n || place.get(`${d}|${a[d]}`)! - place.get(`${d}|${b[d]}`)!, 0) || idOf(a).localeCompare(idOf(b)));
			for (const p of own) {
				at.set(idOf(p), y);
				y += p.count * scale;
			}
		}
		return at;
	};
	const round = (n: number) => Math.round(n * 10) / 10;
	const bands: Band[] = dims.slice(1).flatMap((to, i) => {
		const from = dims[i];
		const [out, into] = [stack(from, to), stack(to, from)];
		const x0 = boxes[from][0]?.x + node;
		const x1 = boxes[to][0]?.x;
		const mid = round((x0 + x1) / 2);
		return flow.paths.map((p) => {
			const id = idOf(p);
			const [a, b, t] = [round(out.get(id)!), round(into.get(id)!), p.count * scale];
			const [c, d] = [round(a + t), round(b + t)];
			return { ...p, key: `${from}|${id}`, d: `M${round(x0)} ${a}C${mid} ${a} ${mid} ${b} ${round(x1)} ${b}V${d}C${mid} ${d} ${mid} ${c} ${round(x0)} ${c}Z` };
		});
	});
	return { boxes, bands };
}
