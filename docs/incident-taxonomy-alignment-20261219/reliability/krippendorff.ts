/**
 * Krippendorff's alpha for m coders x n units with missing values, computed
 * with the coincidence-matrix method of Krippendorff (2011), "Computing
 * Krippendorff's Alpha-Reliability", Annenberg School for Communication.
 *
 *   alpha = 1 - D_o / D_e
 *   D_o = (1/n) * sum_c sum_k o_ck * delta(c,k)
 *   D_e = (1/(n(n-1))) * sum_c sum_k n_c * n_k * delta(c,k)
 *
 * where o_ck counts c-k pairs within a unit weighted by 1/(m_u - 1), units with
 * fewer than two values are not pairable, n_c are the marginals of o and n is
 * the number of pairable values.
 *
 * The distance delta is pluggable: nominal (0/1), interval (squared difference)
 * and MASI (Passonneau 2006) for set-valued codes.
 */

/** A coder's value for a unit; `null`/`undefined` is a missing value. */
export type Value<T> = T | null | undefined;
/** Reliability data: one row per coder, one column per unit. */
export type Data<T> = Value<T>[][];
export type Distance<T> = (a: T, b: T) => number;

export const nominal: Distance<unknown> = (a, b) => (a === b ? 0 : 1);
export const interval: Distance<number> = (a, b) => (a - b) ** 2;

/**
 * MASI distance (Passonneau 2006, "Measuring Agreement on Set-valued Items"):
 * 1 - J * M, where J is the Jaccard index and M is 1 for identical sets, 2/3
 * when one set is a proper subset of the other, 1/3 when they overlap
 * otherwise and 0 when they are disjoint. Two empty sets are identical (0).
 */
export function masi(a: ReadonlySet<string>, b: ReadonlySet<string>) {
	if (a.size === 0 && b.size === 0) return 0;
	let inter = 0;
	for (const x of a) if (b.has(x)) inter++;
	const union = a.size + b.size - inter;
	const jaccard = inter / union;
	const monotonicity =
		inter === a.size && inter === b.size ? 1 : inter === a.size || inter === b.size ? 2 / 3 : inter > 0 ? 1 / 3 : 0;
	return 1 - jaccard * monotonicity;
}

/** Canonical string key for a set, so equal sets collapse to one value. */
export const setKey = (s: ReadonlySet<string>) => JSON.stringify([...s].sort());

export type AlphaResult = {
	/** NaN when undefined: fewer than two pairable values, or no variation (D_e = 0). */
	alpha: number;
	/** Number of pairable values (sum of m_u over units with m_u >= 2). */
	pairable: number;
	/** Units with at least two values. */
	units: number;
	observedDisagreement: number;
	expectedDisagreement: number;
};

/**
 * Krippendorff's alpha. `key` maps a value to a string identity (needed for
 * sets); values with the same key must have distance 0.
 */
export function alpha<T>(
	data: Data<T>,
	distance: Distance<T>,
	key: (v: T) => string = (v) => `${typeof v}:${String(v)}`
): AlphaResult {
	const nUnits = Math.max(0, ...data.map((row) => row.length));
	const index = new Map<string, number>();
	const values: T[] = [];
	const id = (v: T) => {
		const k = key(v);
		let i = index.get(k);
		if (i === undefined) {
			i = values.length;
			index.set(k, i);
			values.push(v);
		}
		return i;
	};

	// Coincidence matrix, sparse: o[c][k].
	const o = new Map<number, Map<number, number>>();
	const add = (c: number, k: number, w: number) => {
		const row = o.get(c) ?? new Map<number, number>();
		row.set(k, (row.get(k) ?? 0) + w);
		o.set(c, row);
	};
	let pairable = 0;
	let units = 0;
	for (let u = 0; u < nUnits; u++) {
		const present = data.map((row) => row[u]).filter((v): v is T => v !== null && v !== undefined).map(id);
		const m = present.length;
		if (m < 2) continue;
		units++;
		pairable += m;
		for (let i = 0; i < m; i++) for (let j = 0; j < m; j++) if (i !== j) add(present[i], present[j], 1 / (m - 1));
	}

	const nc = new Map<number, number>();
	for (const [c, row] of o) nc.set(c, [...row.values()].reduce((a, b) => a + b, 0));

	const delta = (c: number, k: number) => (c === k ? 0 : distance(values[c], values[k]));
	let observed = 0;
	for (const [c, row] of o) for (const [k, w] of row) observed += w * delta(c, k);
	let expected = 0;
	for (const [c, a] of nc) for (const [k, b] of nc) expected += a * b * delta(c, k);

	const n = pairable;
	const observedDisagreement = n > 0 ? observed / n : NaN;
	const expectedDisagreement = n > 1 ? expected / (n * (n - 1)) : NaN;
	const value = n < 2 || expectedDisagreement === 0 ? NaN : 1 - observedDisagreement / expectedDisagreement;
	return { alpha: value, pairable, units, observedDisagreement, expectedDisagreement };
}

export const nominalAlpha = <T extends string | number | boolean>(data: Data<T>) => alpha(data, nominal);
export const masiAlpha = (data: Data<ReadonlySet<string>>) => alpha(data, masi, setKey);
