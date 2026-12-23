/**
 * One dot motif per public incident type, drawn on the homepage's dot grid.
 * Each motif is a single SVG path, so a list of hundreds of records costs one
 * element per record. `N` columns by `N` rows, `STEP` units apart.
 */
const N = 9;
const STEP = 10;
const MAX = 4.1;
export const GLYPH_BOX = N * STEP;

/** The eight public types in the order the methodology presents them. */
export const TYPE_ORDER = ['data_leak', 'service_disruption', 'ransomware', 'defacement', 'account_takeover', 'intrusion', 'fraud', 'undetermined'];

/** Radius share (0 to 1) for the dot at column x, row y. */
type Motif = (x: number, y: number) => number;

const C = (N - 1) / 2;
const dist = (x: number, y: number, cx = C, cy = C) => Math.hypot(x - cx, y - cy);

const MOTIFS: Record<string, Motif> = {
	// A solid block that breaks up as it leaves to the right.
	data_leak: (x, y) => (x < 3 ? 1 : (x * 7 + y * 5) % 9 < 11 - x * 1.35 ? 1 - (x - 2) * 0.115 : 0),
	// Columns that hold a rhythm, drop to nothing, and come back.
	service_disruption: (x, y) => {
		const reach = [3.4, 4.4, 3.8, 1.2, 0.2, 0.2, 1.2, 3.8, 4.4][x];
		return Math.abs(y - C) <= reach ? 1 - Math.abs(y - C) * 0.12 : 0.16;
	},
	// A sealed frame around a core that can no longer be reached.
	ransomware: (x, y) => {
		const ring = Math.max(Math.abs(x - C), Math.abs(y - C));
		return ring === 4 ? 1 : ring === 3 ? 0.2 : ring === 2 ? 0.72 : ring === 1 ? 0.2 : 1;
	},
	// The page with a band painted over it.
	defacement: (x, y) => {
		const d = x + y - (N - 1);
		return Math.abs(d) <= 1 ? 1 : d < 0 ? 0.34 : 0.52;
	},
	// One identity in the middle, surrounded.
	account_takeover: (x, y) => {
		const d = dist(x, y);
		return d < 1.5 ? 1 : d < 2.6 ? 0 : d < 3.7 ? 0.62 : d < 4.6 ? 0.26 : 0;
	},
	// A path that crosses the field and reaches the centre.
	intrusion: (x, y) => {
		if (dist(x, y) < 1.2) return 1;
		return x === y && x < C ? 0.45 + x * 0.12 : 0.24;
	},
	// The original and, over it, the copy that poses as it.
	fraud: (x, y) => {
		const copy = x >= 3 && y >= 3;
		if (copy) return x === 3 || y === 3 || x === 8 || y === 8 ? 1 : 0.58;
		return x <= 5 && y <= 5 && (x === 0 || y === 0 || x === 5 || y === 5) ? 0.5 : 0;
	},
	undetermined: (x, y) => ((x + y) % 2 === 0 ? 0.42 : 0.14)
};

const cache = new Map<string, string>();

function build(type: string) {
	const motif = MOTIFS[type] ?? MOTIFS.undetermined;
	let d = '';
	for (let y = 0; y < N; y++) {
		for (let x = 0; x < N; x++) {
			const r = Math.max(0, Math.min(1, motif(x, y))) * MAX;
			if (r < 0.35) continue;
			const cx = x * STEP + STEP / 2;
			const cy = y * STEP + STEP / 2;
			d += `M${(cx - r).toFixed(1)} ${cy}a${r.toFixed(2)} ${r.toFixed(2)} 0 1 0 ${(r * 2).toFixed(2)} 0a${r.toFixed(2)} ${r.toFixed(2)} 0 1 0 ${(-r * 2).toFixed(2)} 0Z`;
		}
	}
	return d;
}

export function glyphPath(type: string | null | undefined) {
	const key = type && type in MOTIFS ? type : 'undetermined';
	let path = cache.get(key);
	if (!path) cache.set(key, (path = build(key)));
	return path;
}
