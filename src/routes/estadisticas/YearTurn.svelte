<script lang="ts">
	/** Criminals above the line and hacktivists below it, year by year, on one scale. */
	import type { ChartFilterMeta } from '$lib/components/charts/statsOptions';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { Statistics } from '$lib/server/statistics';
	import { turnOf } from './findings';

	let { data, height, onpick }: { data: Statistics; height: number; onpick: (filter: ChartFilterMeta) => void } = $props();
	const l = useLocale();

	const SIDES = ['criminal', 'hacktivist'] as const;
	const years = $derived(turnOf(data));
	const tallest = $derived({ criminal: Math.max(1, ...years.map((y) => y.criminal)), hacktivist: Math.max(1, ...years.map((y) => y.hacktivist)) });
	// Pixels per incident, the same above and below the line.
	const unit = $derived(height / (tallest.criminal + tallest.hacktivist));
	const room = (side: (typeof SIDES)[number]) => `calc(${tallest[side] * unit}px + 1.4rem)`;
	const names = $derived({ criminal: l.L('Criminales', 'Criminals'), hacktivist: l.L('Hacktivistas', 'Hacktivists') });
	const incidents = (n: number) => `${l.fmt(n)} ${n === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}`;
</script>

<div class="turn" data-frame style="--n: {years.length}; grid-template-rows: {room('criminal')} auto {room('hacktivist')}">
	<p class="name" data-side="criminal">{names.criminal}</p>
	{#each years as y, column (y.year)}
		{#each SIDES as side (side)}
			{@const n = y[side]}
			<button
				type="button"
				data-side={side}
				style="grid-column: {column + 1}"
				disabled={!n}
				aria-label="{names[side]}, {y.year}: {incidents(n)}"
				onclick={() => onpick({ range: { from: `${y.year}-01-01`, to: `${y.year}-12-31` }, filters: [{ param: 'actor_type', values: [side] }] })}
			>
				{#if n}<i style="height: {n * unit}px"></i><span class="tnum">{l.fmt(n)}</span>{/if}
			</button>
		{/each}
		<span class="year tnum" style="grid-column: {column + 1}" aria-hidden="true"><span class="sm:hidden">{y.year.slice(2)}</span><span class="hidden sm:inline">{y.year}</span></span>
	{/each}
	<p class="name" data-side="hacktivist">{names.hacktivist}</p>
</div>

<style>
	.turn {
		position: relative;
		display: grid;
		grid-template-columns: repeat(var(--n), minmax(0, 1fr));
	}
	button {
		display: flex;
		min-height: 0;
		flex-direction: column;
		align-items: center;
		outline: none;
	}
	button[data-side='criminal'] {
		grid-row: 1;
		flex-direction: column-reverse;
	}
	button[data-side='hacktivist'] {
		grid-row: 3;
	}
	i {
		width: min(100% - 3px, 2.25rem);
		min-height: 3px;
		flex-shrink: 0;
		background: var(--brand);
		transition: background-color 150ms ease;
	}
	[data-side='criminal'] i {
		border-radius: 4px 4px 0 0;
	}
	[data-side='hacktivist'] i {
		border-radius: 0 0 4px 4px;
		background: color-mix(in oklch, var(--foreground) 62%, var(--background));
	}
	button span {
		font-size: 12px;
		font-weight: 600;
		line-height: 1.3rem;
	}
	.year {
		grid-row: 2;
		border-block: 1px solid var(--border);
		padding-block: 0.3rem;
		text-align: center;
		font-size: 11px;
		color: var(--muted-foreground);
	}
	.name {
		position: absolute;
		left: 0;
		font-size: 0.9375rem;
		font-weight: 600;
	}
	.name[data-side='criminal'] {
		top: 0;
		color: var(--brand);
	}
	.name[data-side='hacktivist'] {
		bottom: 0;
	}
	button:focus-visible {
		border-radius: 6px;
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		button:hover i {
			background: color-mix(in oklch, var(--brand) 78%, var(--foreground));
		}
		button[data-side='hacktivist']:hover i {
			background: var(--foreground);
		}
	}
</style>
