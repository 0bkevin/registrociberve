<script lang="ts">
	/**
	 * The parts of a long page, within reach while it scrolls. It rests right
	 * under the site's bar and takes its place when that one hides, so nothing
	 * ever shows between or above them. A mark slides to the part being read.
	 * A page with a free column can have it there as a list, and as the bar
	 * only where that column does not fit.
	 */
	import { untrack, type Snippet } from 'svelte';

	import { useLocale } from '$lib/landing/locale.svelte';

	let {
		sections,
		label,
		as = 'bar',
		children
	}: {
		sections: { id: string; label: string; count?: number }[];
		label: string;
		/** `narrow` is the bar, below 1024px alone. */
		as?: 'bar' | 'narrow' | 'side';
		/** Controls of the page, at the right. */
		children?: Snippet;
	} = $props();
	const l = useLocale();

	const first = () => sections[0]?.id ?? '';
	let current = $state(untrack(first));
	let bar = $state<HTMLElement>();
	let strip = $state<HTMLElement>();
	let docked = $state(false);
	let mark = $state<{ x: number; y: number; width: number; height: number }>();
	// The part just chosen stays marked while the page travels to it.
	let travelling = false;
	let settle: ReturnType<typeof setTimeout> | undefined;

	function read() {
		const at = bar?.getBoundingClientRect();
		docked = !!at?.height && at.top > -1 && at.top < 66;
		if (travelling) return arrived();
		const line = window.innerHeight * 0.35;
		const end = window.innerHeight + window.scrollY >= document.documentElement.scrollHeight - 2;
		const ids = sections.map((s) => s.id);
		current = (end ? ids.at(-1) : ids.findLast((id) => (document.getElementById(id)?.getBoundingClientRect().top ?? Infinity) <= line)) ?? first();
	}
	/** It has arrived once the page stops moving for a moment. */
	function arrived() {
		clearTimeout(settle);
		settle = setTimeout(() => (travelling = false), 160);
	}
	function choose(id: string) {
		current = id;
		travelling = true;
		arrived();
	}
	$effect(() => {
		untrack(read);
		return () => clearTimeout(settle);
	});

	const place = () => {
		const link = strip?.querySelector<HTMLElement>('[aria-current]');
		mark = link ? { x: link.offsetLeft, y: link.offsetTop, width: link.offsetWidth, height: link.offsetHeight } : undefined;
		return link;
	};
	// Keeps the active part visible when the strip itself scrolls.
	$effect(() => {
		void current;
		const link = place();
		if (!strip || !link) return;
		const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
		strip.scrollTo({ left: link.offsetLeft - strip.clientWidth / 2 + link.offsetWidth / 2, top: link.offsetTop - strip.clientHeight / 2 + link.offsetHeight / 2, behavior: still ? 'instant' : 'smooth' });
	});
	const follow = (node: HTMLElement) => {
		const size = new ResizeObserver(place);
		size.observe(node);
		for (const link of node.children) size.observe(link);
		return () => size.disconnect();
	};
</script>

<svelte:window onscroll={read} />

{#snippet links()}
	{#if mark}<i class="mark" style="width: {mark.width}px; height: {mark.height}px; translate: {mark.x}px {mark.y}px" aria-hidden="true"></i>{/if}
	{#each sections as s (s.id)}
		<a href="#{s.id}" aria-current={current === s.id ? 'true' : undefined} onclick={() => choose(s.id)}>{s.label}{#if s.count != null}<span class="tnum count">{l.fmt(s.count)}</span>{/if}</a>
	{/each}
{/snippet}

{#if as === 'side'}
	<nav bind:this={strip} class="side" aria-label={label} {@attach follow}>{@render links()}</nav>
{:else}
	<div bind:this={bar} class={['bar', { docked }, as === 'narrow' && 'lg:hidden']} data-section-nav={as}>
		<div class="mx-auto flex h-13 max-w-6xl items-center gap-2 px-5 sm:px-6">
			<nav bind:this={strip} class={['strip', !children && 'alone']} aria-label={label} {@attach follow}>{@render links()}</nav>
			{#if children}<div class="flex shrink-0 items-center gap-2">{@render children()}</div>{/if}
		</div>
	</div>
{/if}

<style>
	/* Anchored parts stop below this bar, not under it. */
	:global(html:has([data-section-nav])) {
		scroll-padding-top: 2.5rem;
	}
	@media (min-width: 1024px) {
		:global(html:has([data-section-nav='narrow'])) {
			scroll-padding-top: 0;
		}
	}
	.bar {
		position: sticky;
		top: var(--nav);
		z-index: 30;
		border-bottom: 1px solid var(--border);
		background: var(--background);
		/* In step with the site's bar. */
		transition: top 300ms var(--ease-out);
	}
	/* Together they are one bar, with one line below. */
	:global(html:has([data-section-nav].docked) header.sticky) {
		border-bottom-color: transparent;
	}
	.strip {
		position: relative;
		display: flex;
		min-width: 0;
		flex: 1;
		align-items: center;
		align-self: stretch;
		gap: 0.25rem;
		margin-inline: -0.75rem;
		overflow-x: auto;
		scrollbar-width: none;
	}
	/* With nothing beside it, it runs off the edge of the screen. */
	.alone {
		margin-inline: -1.25rem;
		padding-inline: 0.5rem;
	}
	@media (min-width: 640px) {
		.alone {
			margin-inline: -1.5rem;
			padding-inline: 0.75rem;
		}
	}
	.strip:not(.alone) {
		margin-right: 0;
		mask-image: linear-gradient(to right, black calc(100% - 1.5rem), transparent);
	}
	.strip:not(.alone) > a:last-child {
		margin-right: 1.5rem;
	}
	a {
		position: relative;
		display: flex;
		height: 2rem;
		flex-shrink: 0;
		align-items: baseline;
		border-radius: 8px;
		padding-inline: 0.75rem;
		font-size: 14px;
		font-weight: 600;
		line-height: 2rem;
		white-space: nowrap;
		color: var(--muted-foreground);
		outline: none;
		transition: color 150ms ease;
	}
	/* The whole height of the bar answers to a finger. */
	a::after {
		content: '';
		position: absolute;
		inset: -0.625rem -0.125rem;
	}
	a[aria-current] {
		color: var(--foreground);
	}
	a:focus-visible {
		box-shadow: inset 0 0 0 2px var(--ring);
	}
	.count {
		margin-left: 0.4rem;
		font-size: 12.5px;
		font-weight: 500;
		color: var(--muted-foreground);
	}
	.mark {
		position: absolute;
		top: 0;
		left: 0;
		border-radius: 8px;
		background: color-mix(in oklch, var(--brand) 14%, var(--background));
		transition:
			translate 260ms var(--ease-out),
			width 260ms var(--ease-out),
			height 260ms var(--ease-out);
	}
	.side {
		position: sticky;
		top: calc(var(--nav) + 2rem);
		display: flex;
		max-height: calc(100svh - 7rem);
		flex-direction: column;
		align-items: flex-start;
		margin-left: -0.75rem;
		overflow-y: auto;
		scrollbar-width: none;
		transition: top 300ms var(--ease-out);
	}
	.side a {
		height: auto;
		padding-block: 0.45rem;
		font-size: 13.5px;
		line-height: 1.3;
		white-space: normal;
	}
	.side a::after {
		content: none;
	}
	@media (hover: hover) and (pointer: fine) {
		a:hover {
			color: var(--foreground);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.bar,
		.side,
		.mark {
			transition: none;
		}
	}
	/* A phone on its side has no height to spare. */
	@media (max-height: 500px) {
		.bar {
			position: static;
		}
	}
</style>
