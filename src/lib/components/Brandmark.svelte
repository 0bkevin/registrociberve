<script lang="ts">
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

	const DOTS = [[15.15, 8.75], [20.25, 5.59], [15.15, 13.8], [20.25, 10.64], [15.15, 18.85], [20.25, 15.69]];
</script>

<svg class={className} viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
	<path d="M1.6 3.4Q1.6 1.9 2.87 2.69L9.63 6.88Q10.9 7.67 10.9 9.17L10.9 20.37Q10.9 21.87 9.63 21.08L2.87 16.89Q1.6 16.1 1.6 14.6Z" />
	{#each DOTS as [x, y], i (i)}
		<circle cx={x} cy={y} r="2.15" style="--i: {i}" />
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
