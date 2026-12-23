<script lang="ts">
	/**
	 * The opening of a single record. The field behind it follows the same ink
	 * rule as the cards: solid wine for confirmed records and for the entities'
	 * own pages when asked, tinted or bare paper for the rest.
	 */
	import type { Snippet } from 'svelte';
	import { ArrowLeft } from '@lucide/svelte';

	import { useLocale } from '$lib/landing/locale.svelte';
	import { filtersLeftIn, useWayBack } from './trail';

	let {
		tone = 'claimed',
		back,
		actions,
		art,
		foot,
		children
	}: {
		tone?: 'confirmed' | 'corroborated' | 'claimed' | 'disputed';
		back: { href: string; label: string };
		actions?: Snippet;
		/** Large mark on the right; drops behind the heading's row on phones. */
		art?: Snippet;
		/** What the record rests on, across the whole width. */
		foot?: Snippet;
		children: Snippet;
	} = $props();
	const l = useLocale();

	const path = $derived(back.href.split('?')[0]);
	const filters = $derived(filtersLeftIn(path));
	const goBack = useWayBack();
	function followBack(event: MouseEvent) {
		if (event.button || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
		if (goBack(path)) event.preventDefault();
	}
</script>

<div class={['hero', tone === 'confirmed' && 'wine-field']} data-tone={tone} data-wine={tone === 'confirmed' ? '' : undefined}>
	{#if tone === 'confirmed'}<span class="hero-grain absolute inset-0" aria-hidden="true"></span>{/if}
	<div class="relative mx-auto max-w-6xl px-5 pt-4 pb-9 sm:px-6 sm:pt-6 sm:pb-14">
		<div class="flex items-center justify-between gap-4">
			<a href={filters ? path + filters : back.href} onclick={followBack} class="group -ml-2 tap inline-flex min-h-8 min-w-0 items-center gap-2 rounded-lg px-2 text-sm font-medium text-muted-foreground outline-none transition-colors hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring">
				<ArrowLeft class="size-4 shrink-0 transition-transform duration-150 group-hover:-translate-x-0.5" aria-hidden="true" />
				<span class="truncate">{filters ? l.L('Volver a los resultados', 'Back to results') : back.label}</span>
			</a>
			{@render actions?.()}
		</div>
		<div class="inner" class:with-art={!!art}>
			<div class="min-w-0">{@render children()}</div>
			{#if art}<div class="art" aria-hidden="true">{@render art()}</div>{/if}
		</div>
		{#if foot}<div class="foot">{@render foot()}</div>{/if}
	</div>
</div>

<style>
	/* Runs up under the shell's bar, which stays transparent until scrolled. */
	.hero {
		--bar: calc(3.5rem + 1px + env(safe-area-inset-top));
		position: relative;
		margin-top: calc(-1 * var(--bar));
		padding-top: var(--bar);
		overflow: hidden;
		border-bottom: 1px solid var(--border);
		color: var(--foreground);
	}
	.hero[data-tone='claimed'] {
		background: color-mix(in oklch, var(--brand) 5%, var(--background));
	}
	.hero[data-tone='corroborated'] {
		background: color-mix(in oklch, var(--brand) 13%, var(--background));
	}
	.hero[data-tone='disputed'] {
		background: repeating-linear-gradient(135deg, color-mix(in oklch, var(--foreground) 3.5%, var(--background)) 0 10px, var(--background) 10px 20px);
	}
	.hero[data-tone='confirmed'] {
		border-bottom-color: transparent;
	}
	.inner {
		position: relative;
		margin-top: 1.25rem;
	}
	.foot {
		margin-top: 1.75rem;
		border-top: 1px solid var(--border);
		padding-top: 1.25rem;
	}
	.hero:has(.foot) > :last-child {
		padding-bottom: 1.75rem;
	}
	.art {
		color: var(--brand);
	}
	@media (max-width: 767px) {
		.with-art .art {
			position: absolute;
			top: -0.5rem;
			right: 0;
			width: 4.25rem;
		}
	}
	@media (min-width: 768px) {
		.hero {
			--bar: calc(4rem + 1px + env(safe-area-inset-top));
		}
		.inner {
			margin-top: 2.25rem;
		}
		.foot {
			margin-top: 2.5rem;
			padding-top: 1.5rem;
		}
		.with-art {
			display: grid;
			grid-template-columns: minmax(0, 1fr) clamp(11rem, 21vw, 16rem);
			align-items: center;
			gap: 3rem;
		}
	}
</style>
