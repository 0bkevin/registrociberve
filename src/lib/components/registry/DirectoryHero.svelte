<script lang="ts">
	/** The opening of a directory: its title and search on wine, and the registry drawn beside them. */
	import type { Snippet } from 'svelte';

	let {
		title,
		aside,
		search,
		children
	}: { title: string; aside?: Snippet; search: Snippet; children: Snippet } = $props();
</script>

<header class="hero wine-field" data-wine>
	<span class="hero-grain absolute inset-0" aria-hidden="true"></span>
	<div class="inner">
		<div class="words">
			<div class="flex items-end justify-between gap-x-4 gap-y-3 sm:flex-wrap sm:gap-x-6 lg:flex-col lg:items-start">
				<h1>{title}</h1>
				{#if aside}{@render aside()}{/if}
			</div>
			{@render search()}
		</div>
		<div class="figure">{@render children()}</div>
	</div>
</header>

<style>
	/* Runs up under the shell's bar, which stays transparent until scrolled. */
	.hero {
		--bar: calc(3.5rem + 1px + env(safe-area-inset-top));
		position: relative;
		margin-top: calc(-1 * var(--bar));
		padding-top: var(--bar);
	}
	.inner {
		position: relative;
		display: grid;
		max-width: 72rem;
		margin-inline: auto;
		gap: 1.75rem;
		padding: 1.5rem 1.25rem 1.5rem;
	}
	.words {
		display: flex;
		min-width: 0;
		flex-direction: column;
		justify-content: space-between;
		gap: 1.25rem;
	}
	.figure {
		min-width: 0;
	}
	h1 {
		font-size: clamp(2.15rem, 1.2rem + 4.2vw, 4rem);
		font-weight: 700;
		line-height: 0.98;
		letter-spacing: -0.05em;
		text-wrap: balance;
	}
	@media (min-width: 640px) {
		.inner {
			gap: 2.25rem;
			padding: 2.25rem 1.5rem 2rem;
		}
	}
	@media (min-width: 768px) {
		.hero {
			--bar: calc(4rem + 1px + env(safe-area-inset-top));
		}
	}
	@media (min-width: 1024px) {
		.inner {
			grid-template-columns: minmax(0, 21rem) minmax(0, 1fr);
			align-items: stretch;
			gap: 4.5rem;
			padding-block: 2.75rem 2.25rem;
		}
		.figure {
			display: flex;
			flex-direction: column;
			justify-content: flex-end;
		}
	}
</style>
