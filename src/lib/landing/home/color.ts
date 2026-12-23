/**
 * Resolves any CSS colour (tokens, color-mix, oklch) to sRGB numbers so the
 * canvas can blend between colours frame by frame. A probe element computes
 * the CSS value against the current theme; a 1×1 canvas converts it to RGB.
 */

export type RGBA = [number, number, number, number];

export function colorResolver() {
	const probe = document.createElement('span');
	probe.style.cssText = 'position:absolute;width:0;height:0;overflow:hidden;visibility:hidden';
	document.body.appendChild(probe);
	const c = document.createElement('canvas');
	c.width = c.height = 1;
	const ctx = c.getContext('2d', { willReadFrequently: true })!;
	const cache = new Map<string, RGBA>();
	return {
		get(css: string): RGBA {
			const hit = cache.get(css);
			if (hit) return hit;
			probe.style.color = '';
			probe.style.color = css;
			const computed = getComputedStyle(probe).color;
			ctx.clearRect(0, 0, 1, 1);
			ctx.fillStyle = '#000';
			ctx.fillStyle = computed;
			ctx.fillRect(0, 0, 1, 1);
			const d = ctx.getImageData(0, 0, 1, 1).data;
			const out: RGBA = [d[0], d[1], d[2], d[3] / 255];
			cache.set(css, out);
			return out;
		},
		reset: () => cache.clear(),
		destroy: () => probe.remove()
	};
}
