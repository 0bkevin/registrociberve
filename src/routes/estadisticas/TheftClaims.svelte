<script lang="ts">
	/** Every claim of stolen data is a ring; only a confirmed exposure fills it. */
	import type { Snippet } from 'svelte';

	import { useLocale } from '$lib/landing/locale.svelte';
	import { packed } from './packed';

	let { claims, proven, text, use = 'page', actions }: { claims: number; proven: number; text: string; use?: 'page' | 'expanded' | 'print'; actions?: Snippet } = $props();
	const l = useLocale();

	// Expanded, the rings are as large as the window lets them all be.
	const expanded = $derived(use === 'expanded');
	let [width, height] = $state([0, 0]);
	const rings = $derived(packed(claims, width, height, 140));
</script>

<div class={['relative', use !== 'print' && 'wine-field overflow-hidden rounded-[18px] p-5 sm:p-8', { fills: expanded }]}>
	<span data-screen class="hero-grain pointer-events-none absolute inset-0" aria-hidden="true"></span>
	<div class={['relative grid gap-6', { inner: expanded }, use === 'page' && 'lg:grid-cols-[minmax(0,1fr)_minmax(0,1.5fr)] lg:gap-14']}>
		<div data-screen class="flex items-start justify-between gap-3">
			<div>
				<h3 class="text-xl leading-snug font-bold tracking-[-0.025em] text-pretty sm:text-2xl">{text}</h3>
			</div>
			{@render actions?.()}
		</div>
		<div class={{ field: expanded }}>
			<div class={['dots', use, { spread: claims > rings.across }]} style:--across={expanded ? rings.across : undefined} style:--pitch={expanded ? `${rings.pitch}px` : undefined} bind:clientWidth={width} bind:clientHeight={height} aria-hidden="true">{#each { length: claims }, i (i)}<i class:proven={i < proven}></i>{/each}</div>
			<ul class="mt-4 flex flex-wrap gap-x-5 gap-y-1.5 text-[13px] text-muted-foreground">
				<li class="flex items-center gap-1.5"><i class="proven" aria-hidden="true"></i>{l.L('Confirmado por el afectado o una autoridad', 'Confirmed by the affected party or an authority')}</li>
				<li class="flex items-center gap-1.5"><i aria-hidden="true"></i>{l.L('Solo reclamado', 'Only claimed')}</li>
			</ul>
		</div>
	</div>
</div>

<style>
	.dots {
		display: flex;
		flex-wrap: wrap;
		gap: 5px;
	}
	i {
		width: 13px;
		height: 13px;
		flex-shrink: 0;
		border-radius: 50%;
		box-shadow: inset 0 0 0 1.25px color-mix(in oklch, var(--foreground) 55%, transparent);
	}
	.proven {
		background: var(--foreground);
		box-shadow: none;
	}
	@media (min-width: 1024px) {
		.dots i {
			width: 16px;
			height: 16px;
		}
	}
	.print {
		gap: 10px;
	}
	.print i {
		width: 34px;
		height: 34px;
	}
	.fills,
	.inner,
	.field {
		display: flex;
		min-height: 0;
		flex: 1;
		flex-direction: column;
	}
	.dots.expanded {
		display: grid;
		min-height: 16rem;
		flex: 1 1 0;
		grid-template-columns: repeat(var(--across), var(--pitch));
		grid-auto-rows: var(--pitch);
		align-content: start;
		gap: 0;
		overflow: hidden;
	}
	/* Whole rows reach both edges. */
	.dots.expanded.spread {
		justify-content: space-between;
	}
	.dots.expanded i {
		width: 84%;
		height: 84%;
	}
</style>
