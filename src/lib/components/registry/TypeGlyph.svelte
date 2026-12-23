<script lang="ts">
	/**
	 * The dot motif of an incident type. Decorative: whoever uses it prints the
	 * type label next to it. `outline` draws rings instead of solid dots, the
	 * registry's mark for something claimed but not verified.
	 */
	import type { ClassValue } from 'svelte/elements';

	import { GLYPH_BOX, glyphPath } from './glyphs';

	let {
		type,
		outline = false,
		class: className
	}: { type: string | null | undefined; outline?: boolean; class?: ClassValue } = $props();
</script>

<svg viewBox="0 0 {GLYPH_BOX} {GLYPH_BOX}" class={['glyph', className]} class:ringed={outline} aria-hidden="true">
	<path d={glyphPath(type)} />
</svg>

<style>
	.glyph {
		display: block;
		overflow: visible;
	}
	path {
		fill: currentColor;
	}
	.ringed path {
		fill: color-mix(in oklch, currentColor 16%, transparent);
		stroke: currentColor;
		stroke-width: 1;
	}
</style>
