import { usesEmbeddedDatabase } from './runtime';

/**
 * Reads each key once and serves that result from then on. The embedded
 * snapshot only changes with a release, which starts a new process, so the
 * heaviest pages need not repeat their queries on every visit. Visits that
 * arrive together share one read; a failed one is not kept. Against a live
 * database nothing is kept.
 */
export function oncePerSnapshot<K, T>(load: (key: K, platform?: App.Platform | null) => Promise<T>) {
	const kept = new Map<K, Promise<T>>();
	return (key: K, platform?: App.Platform | null) => {
		if (!usesEmbeddedDatabase()) return load(key, platform);
		const known = kept.get(key);
		if (known) return known;
		const reading = load(key, platform);
		kept.set(key, reading);
		reading.catch(() => kept.delete(key));
		return reading;
	};
}
