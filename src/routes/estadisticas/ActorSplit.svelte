<script lang="ts">
	/**
	 * What criminals and hacktivists do, back to back on one scale. Types are
	 * ordered from the most criminal to the most hacktivist.
	 */
	import type { ChartFilterMeta } from '$lib/components/charts/statsOptions';
	import { typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { Statistics } from '$lib/server/statistics';
	import { splitOf } from './findings';

	let { data, onpick }: { data: Statistics; onpick: (filter: ChartFilterMeta) => void } = $props();
	const l = useLocale();

	const split = $derived(splitOf(data));
	const max = $derived(Math.max(1, ...split.rows.flatMap((row) => [row.criminal, row.hacktivist])));
	const SIDES = ['criminal', 'hacktivist'] as const;
	const heads = $derived({
		criminal: { name: l.L('Criminales', 'Criminals'), aim: l.L('Buscan dinero', 'After money') },
		hacktivist: { name: l.L('Hacktivistas', 'Hacktivists'), aim: l.L('Defienden una causa', 'Defending a cause') }
	});
	const incidents = (n: number) => `${l.fmt(n)} ${n === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}`;
</script>

<div class="split" data-frame>
	{#each SIDES as side (side)}
		<div class="head" data-side={side}>
			<p class="text-[15px] font-semibold">{heads[side].name} <span class="tnum font-normal text-muted-foreground">{l.fmt(split[side])}</span></p>
			<p class="text-[13px] text-muted-foreground">{heads[side].aim}</p>
		</div>
	{/each}
	{#each split.rows as row (row.type)}
		<p class="name">{typeLabel(row.type, l.lang)}</p>
		{#each SIDES as side (side)}
			{@const n = row[side]}
			<button
				type="button"
				class="side"
				data-side={side}
				disabled={!n}
				aria-label="{heads[side].name}, {typeLabel(row.type, l.lang)}: {incidents(n)}"
				onclick={() => onpick({ filters: [{ param: 'actor_type', values: [side] }, { param: 'type', values: [row.type] }] })}
			>
				<span class="bar" style="--share: {n / max}"></span>
				<span class="value tnum">{l.fmt(n)}</span>
			</button>
		{/each}
	{/each}
</div>

<style>
	.split {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		column-gap: 3px;
	}
	.head {
		padding-bottom: 0.75rem;
		line-height: 1.4;
	}
	.head[data-side='criminal'] {
		padding-right: 0.75rem;
		text-align: right;
	}
	.head[data-side='hacktivist'] {
		padding-left: 0.75rem;
	}
	.name {
		grid-column: 1 / -1;
		border-top: 1px solid var(--border);
		padding-top: 0.6rem;
		text-align: center;
		font-size: 0.875rem;
		font-weight: 500;
	}
	.side {
		display: flex;
		height: 2.25rem;
		align-items: center;
		gap: 0.6rem;
		border-radius: 6px;
		outline: none;
	}
	.side[data-side='criminal'] {
		flex-direction: row-reverse;
	}
	.bar {
		width: max(3px, calc(var(--share) * (100% - 2.75rem)));
		height: 1.125rem;
		background: var(--brand);
		transition: background-color 150ms ease;
	}
	[data-side='criminal'] .bar {
		border-radius: 4px 0 0 4px;
	}
	[data-side='hacktivist'] .bar {
		border-radius: 0 4px 4px 0;
		background: color-mix(in oklch, var(--foreground) 62%, var(--background));
	}
	:disabled .bar {
		width: 0;
	}
	.value {
		font-size: 0.875rem;
		font-weight: 600;
	}
	:disabled .value {
		font-weight: 400;
		color: var(--muted-foreground);
	}
	.side:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.side:hover .bar {
			background: color-mix(in oklch, var(--brand) 78%, var(--foreground));
		}
		[data-side='hacktivist']:hover .bar {
			background: var(--foreground);
		}
	}
</style>
