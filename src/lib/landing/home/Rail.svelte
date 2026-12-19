<script lang="ts">
	/**
	 * The vertical thread down the left margin; fills in brand as the reader
	 * scrolls through the page.
	 */
	import { onMount, type Snippet } from 'svelte';

	let { children }: { children: Snippet } = $props();
	let el = $state<HTMLElement | null>(null);
	let fill = $state(0);

	onMount(() => {
		let raf = 0;
		const update = () => {
			raf = 0;
			if (!el) return;
			const r = el.getBoundingClientRect();
			const k = (window.innerHeight * 0.62 - r.top) / Math.max(1, r.height);
			const v = k < 0 ? 0 : k > 1 ? 1 : k;
			if (Math.abs(v - fill) > 0.001) fill = v;
		};
		const on = () => {
			if (!raf) raf = requestAnimationFrame(update);
		};
		update();
		window.addEventListener('scroll', on, { passive: true });
		window.addEventListener('resize', on);
		return () => {
			if (raf) cancelAnimationFrame(raf);
			window.removeEventListener('scroll', on);
			window.removeEventListener('resize', on);
		};
	});
</script>

<div bind:this={el} class="rail relative" style="--fill: {fill}">
	<span class="line" aria-hidden="true"><span class="lit"></span></span>
	{@render children()}
</div>

<style>
	.line {
		position: absolute;
		top: 0;
		bottom: 1.5rem;
		left: calc(max(0px, (100% - 72rem) / 2) + var(--px) + var(--rail-x));
		width: 1px;
		background: color-mix(in oklch, var(--brand) 22%, var(--border));
		pointer-events: none;
	}
	.lit {
		position: absolute;
		inset: 0 0 auto 0;
		height: calc(var(--fill) * 100%);
		background: var(--brand);
	}
</style>
