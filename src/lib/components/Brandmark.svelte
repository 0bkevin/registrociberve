<script lang="ts">
	import { MARK_DOTS, MARK_DOT_RADIUS, MARK_PAGE } from './brandmark';

	/**
	 * RegistroCiberVE mark: an open register. One page is solid, what is on record;
	 * the other is made of the site's dots, one per incident. The cut between them
	 * opens as the V of Venezuela. It fills with currentColor, so `text-brand`
	 * drives it on both themes. Size via a `class` like `size-5`. The same shapes
	 * are in `static/brand` for the icons and the social image.
	 *
	 * Inside a hovered `.group` (the name in the bar) the dots are written again,
	 * one after another.
	 */
	let { class: className = '' }: { class?: string } = $props();
</script>

<svg class={className} viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
	<path d={MARK_PAGE} />
	{#each MARK_DOTS as [x, y], i (i)}
		<circle cx={x} cy={y} r={MARK_DOT_RADIUS} style="--i: {i}" />
	{/each}
</svg>

<style>
	@media (hover: hover) and (pointer: fine) and (prefers-reduced-motion: no-preference) {
		:global(.group:hover) circle {
			animation: written 260ms var(--ease-out) calc(var(--i) * 45ms) backwards;
		}
	}
	circle {
		transform-box: fill-box;
		transform-origin: center;
	}
	@keyframes written {
		from {
			opacity: 0.25;
			transform: scale(0.4);
		}
	}
</style>
