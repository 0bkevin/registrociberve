<script lang="ts">
	/**
	 * The vertical thread down the left margin; fills in brand as the reader
	 * scrolls. The fill is a scroll-linked CSS animation, so it runs on the
	 * compositor. Browsers without scroll timelines get the same transform from
	 * a scroll listener, written to the line itself: a custom property on this
	 * wrapper would recalculate styles for the whole page on every frame.
	 */
	import { onMount, type Snippet } from 'svelte';

	let { children }: { children: Snippet } = $props();
	let el: HTMLElement;
	let lit: HTMLElement;

	onMount(() => {
		if (CSS.supports('animation-timeline: view()')) return;
		let raf = 0;
		const update = () => {
			raf = 0;
			const r = el.getBoundingClientRect();
			const k = (window.innerHeight * 0.62 - r.top) / Math.max(1, r.height);
			lit.style.transform = `scaleY(${Math.min(1, Math.max(0, k))})`;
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

<div bind:this={el} class="rail relative">
	<span class="line" aria-hidden="true"><span bind:this={lit} class="lit"></span></span>
	{@render children()}
</div>

<style>
	.rail {
		view-timeline: --rail block;
		/* Progress is read where the thread crosses 62% of the viewport height. */
		view-timeline-inset: 62% 37.9%;
	}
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
		inset: 0;
		background: var(--brand);
		transform: scaleY(0);
		transform-origin: top;
	}
	@supports (animation-timeline: view()) {
		.lit {
			animation: fill linear both;
			animation-timeline: --rail;
			animation-range: cover 0% cover 100%;
		}
	}
	@keyframes fill {
		from {
			transform: scaleY(0);
		}
		to {
			transform: scaleY(1);
		}
	}
</style>
