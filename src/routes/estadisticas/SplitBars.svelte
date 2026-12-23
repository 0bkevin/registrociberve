<script lang="ts">
	/**
	 * Two sides back to back on one scale, type by type, ordered from what leans
	 * most to the left to what leans most to the right.
	 */
	import type { ChartFilterMeta, Row } from './rows';
	import { typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { Split } from './findings';
	import { steadyRows } from './steady';

	const SIDES = ['left', 'right'] as const;
	type Side = { name: string; hint: string; filter: { param: string; values: string[] } };

	let {
		split,
		heads,
		isOn,
		onpick
	}: { split: Split; heads: Record<(typeof SIDES)[number], Side>; isOn: (row: Row) => boolean; onpick: (row: Row) => void } = $props();
	const l = useLocale();

	const rowOf = (type: string, side: (typeof SIDES)[number]): Row => {
		const filter: ChartFilterMeta = { filters: [heads[side].filter, { param: 'type', values: [type] }] };
		return { label: type, value: 0, filter };
	};
	const steady = steadyRows<Split['rows'][number]>((row) => row.type, (row) => ({ ...row, left: 0, right: 0 }));
	const list = $derived(steady(split.rows, (row) => SIDES.some((side) => isOn(rowOf(row.type, side)))));
	const max = $derived(Math.max(1, ...[...list.full, ...list.rows].flatMap((row) => [row.left, row.right])));
	const incidents = (n: number) => `${l.fmt(n)} ${n === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}`;
</script>

<div class="split" data-frame style="--rows: {list.rows.length}">
	{#each SIDES as side (side)}
		<div class="head" data-side={side}>
			<p class="text-[15px] font-semibold">{heads[side].name} <span class="tnum font-normal text-muted-foreground">{l.fmt(split[side])}</span></p>
			<p class="text-[13px] text-muted-foreground">{heads[side].hint}</p>
		</div>
	{/each}
	{#each list.rows as row (row.type)}
		<p class="name">{typeLabel(row.type, l.lang)}</p>
		{#each SIDES as side (side)}
			{@const n = row[side]}
			{@const on = isOn(rowOf(row.type, side))}
			<button
				type="button"
				class="side"
				data-side={side}
				disabled={!n && !on}
				aria-pressed={on}
				aria-label="{heads[side].name}, {typeLabel(row.type, l.lang)}: {incidents(n)}"
				onclick={() => onpick(rowOf(row.type, side))}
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
	/* Expanded, the bars and the space around them share out the height. */
	:global([data-fill]) > .split {
		max-height: calc(4rem + var(--rows) * 7rem);
		flex: 1;
		grid-template-rows: auto repeat(var(--rows), auto minmax(2.25rem, 1fr));
	}
	:global([data-fill]) > .split > .side {
		height: auto;
	}
	:global([data-fill]) > .split .bar {
		height: clamp(1.125rem, 48%, 2rem);
	}
	.head {
		padding-bottom: 0.75rem;
		line-height: 1.4;
	}
	.head[data-side='left'] {
		padding-right: 0.75rem;
		text-align: right;
	}
	.head[data-side='right'] {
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
	.side[data-side='left'] {
		flex-direction: row-reverse;
	}
	.bar {
		width: max(3px, calc(var(--share) * (100% - 2.75rem)));
		height: 1.125rem;
		background: var(--brand);
		transition: background-color 150ms ease;
	}
	[data-side='left'] .bar {
		border-radius: 4px 0 0 4px;
	}
	[data-side='right'] .bar {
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
		[data-side='right']:hover .bar {
			background: var(--foreground);
		}
	}
</style>
