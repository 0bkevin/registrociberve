<script lang="ts" module>
	import type { ChartFilterMeta } from './rows';

	export type YearRow = {
		key: string;
		label: string;
		/** Incident type whose dot motif opens the row. */
		glyph?: string;
		/** What the name means, for whoever meets it here for the first time. */
		meaning?: string;
		count: number;
		years: Map<string, number>;
	};
</script>

<script lang="ts">
	/**
	 * Kinds of something through the years: one circle per year, its area
	 * proportional to the incidents, on one scale for the whole grid. The row's
	 * name filters by it, a circle by it and the year.
	 */
	import TypeGlyph from '$lib/components/registry/TypeGlyph.svelte';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { percent } from './findings';
	import { firstRows, steadyRows } from './steady';

	let {
		rows,
		param,
		total,
		active,
		limit = Infinity,
		onpick
	}: {
		rows: YearRow[];
		/** The URL parameter the rows are values of. */
		param: string;
		total: number;
		/** The values the page is filtered by. */
		active: string[];
		limit?: number;
		onpick: (filter: ChartFilterMeta) => void;
	} = $props();
	const l = useLocale();

	const isOn = (row: YearRow) => active.length === 1 && active[0] === row.key;
	const steady = steadyRows<YearRow>((row) => row.key, (row) => ({ ...row, count: 0, years: new Map() }));
	const list = $derived(steady(rows, isOn));
	const years = $derived.by(() => {
		const all = [...list.full, ...list.rows].flatMap((row) => [...row.years.keys()].map(Number));
		if (!all.length) return [];
		const first = Math.min(...all);
		return Array.from({ length: Math.max(...all) - first + 1 }, (_, i) => String(first + i));
	});
	const max = $derived(Math.max(1, ...[...list.full, ...list.rows].flatMap((row) => [...row.years.values()])));

	let focus = $state<{ label: string; year: string; n: number } | null>(null);
	const incidents = (n: number) => `${l.fmt(n)} ${n === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}`;
</script>

<p class="reading" data-screen>
	{#if focus}
		<span class="font-semibold text-foreground">{focus.label}, {focus.year}:</span> {incidents(focus.n)}
	{/if}
</p>
<div class="grid-years" data-frame style="--n: {years.length}">
	<div class="axis" aria-hidden="true">
		{#each years as year, i (year)}<span class={{ sparse: (years.length - 1 - i) % 3 !== 0 }}><span class="short">{year.slice(2)}</span><span class="full">{year}</span></span>{/each}
	</div>
	{#each firstRows(list.rows, limit, isOn) as row (row.key)}
		{@const on = isOn(row)}
		<div class="row" class:on class:zero={!row.count} class:plain={!row.glyph} data-frame>
			<button type="button" class="name" aria-pressed={on} onclick={() => onpick({ filters: [{ param, values: on ? [] : [row.key] }] })}>
				{#if row.glyph}<TypeGlyph type={row.glyph} class="w-8 shrink-0 text-brand" />{/if}
				<span class="min-w-0">
					<span class="label">{row.label}</span>
					{#if row.meaning}<span class="meaning">{row.meaning}</span>{/if}
				</span>
				<span class="sr-only">{[...row.years].map(([year, n]) => `${year}: ${n}`).join(', ')}</span>
			</button>
			<div class="years" aria-hidden="true">
				{#each years as year (year)}
					{@const n = row.years.get(year) ?? 0}
					<span class="cell">
						{#if n}
							<button
								type="button"
								tabindex="-1"
								style="--d: {Math.sqrt(n / max)}"
								onclick={() => onpick({ range: { from: `${year}-01-01`, to: `${year}-12-31` }, filters: [{ param, values: [row.key] }] })}
								onpointerenter={() => (focus = { label: row.label, year, n })}
								onpointerleave={() => (focus = null)}
							>
								<i></i>{#if n / max > 0.2}<b class={{ tight: n / max < 0.5 }}>{l.fmt(n)}</b>{/if}
							</button>
						{/if}
					</span>
				{/each}
			</div>
			<p class="total tnum"><strong>{l.fmt(row.count)}</strong><span>{percent(row.count, total)}</span></p>
		</div>
	{/each}
</div>

<style>
	.reading {
		min-height: 1.4rem;
		margin-bottom: 0.25rem;
		font-size: 0.875rem;
		line-height: 1.4;
		color: var(--muted-foreground);
	}
	/* Touch has no pointer to read under: keep only the space above the figure. */
	@media (hover: none) {
		.reading {
			height: 0.75rem;
			min-height: 0;
			margin-bottom: 0;
			overflow: hidden;
			visibility: hidden;
		}
	}
	:global([data-fill]) > .grid-years {
		display: flex;
		flex: 1;
		flex-direction: column;
	}
	:global([data-fill]) > .grid-years > .row {
		max-height: 8rem;
		flex: 1 0 auto;
	}
	.axis,
	.years {
		display: grid;
		grid-template-columns: repeat(var(--n), minmax(0, 1fr));
	}
	.axis {
		padding-bottom: 0.35rem;
		text-align: center;
		font-size: 11px;
		font-variant-numeric: tabular-nums;
		color: var(--muted-foreground);
	}
	.full {
		display: none;
	}
	.row {
		display: grid;
		grid-template-columns: minmax(0, 1fr) 5.5rem;
		align-items: center;
		gap: 0.25rem 1rem;
		border-top: 1px solid var(--border);
		padding-block: 0.875rem 0.75rem;
	}
	.name {
		display: flex;
		min-width: 0;
		min-height: 1.75rem;
		align-items: center;
		gap: 0.75rem;
		border-radius: 8px;
		text-align: left;
		outline: none;
	}
	.name:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.label {
		display: block;
		font-size: 0.9375rem;
		font-weight: 600;
		line-height: 1.3;
		transition: color 150ms ease;
	}
	.meaning {
		display: block;
		margin-top: 0.15rem;
		font-size: 0.8125rem;
		line-height: 1.4;
		color: var(--muted-foreground);
	}
	.on .label {
		color: var(--brand);
	}
	.zero .label,
	.zero strong {
		color: var(--muted-foreground);
	}
	.years {
		grid-column: 1 / -1;
		grid-row: 2;
	}
	.cell {
		display: grid;
		height: 1.75rem;
		place-items: center;
	}
	.cell button {
		position: relative;
		display: grid;
		width: 100%;
		height: 100%;
		place-items: center;
	}
	i {
		grid-area: 1 / 1;
		/* Apart instead of in one min(), which Safari gets wrong in a zoomed picture. */
		width: calc(var(--d) * 100%);
		min-width: 4px;
		max-width: calc(var(--d) * 2.75rem);
		aspect-ratio: 1;
		border-radius: 50%;
		background: var(--brand);
	}
	b {
		display: none;
		grid-area: 1 / 1;
		z-index: 1;
		font-size: 12px;
		font-variant-numeric: tabular-nums;
		color: var(--background);
	}
	.total {
		text-align: right;
		font-size: 0.875rem;
	}
	.total strong {
		font-size: 1.0625rem;
	}
	.total span {
		display: inline-block;
		width: 3rem;
		color: var(--muted-foreground);
	}
	@media (max-width: 639px) {
		.sparse {
			visibility: hidden;
		}
	}
	@media (min-width: 640px) {
		.short {
			display: none;
		}
		.full {
			display: inline;
		}
		.cell {
			height: 2.75rem;
		}
		.plain .cell {
			height: 2.25rem;
		}
		.plain i {
			max-width: calc(var(--d) * 2.375rem);
		}
		b {
			display: block;
		}
	}
	@media (min-width: 1024px) {
		.row {
			grid-template-columns: 19rem minmax(0, 1fr) 5.5rem;
			gap: 1.5rem;
			padding-block: 0.625rem;
		}
		.years {
			grid-column: 2;
			grid-row: 1;
		}
		.axis {
			margin-inline: 20.5rem 7rem;
		}
		/* Narrower columns: smaller circles hold no number, and every other year is named. */
		:global([data-print]) .row {
			grid-template-columns: 16rem minmax(0, 1fr) 5.5rem;
			gap: 1rem;
		}
		:global([data-print]) .axis {
			margin-inline: 17rem 6.5rem;
		}
		/* Names speak for themselves; what they mean stays on the page. */
		:global([data-print]) .meaning {
			display: none;
		}
		:global([data-print]) b {
			font-size: 10px;
		}
		:global([data-print]) .tight {
			display: none;
		}
		:global([data-print]) .axis > :nth-last-child(even) {
			visibility: hidden;
		}
	}
	@media (min-width: 1024px) and (max-width: 1199px) {
		.axis > :nth-last-child(even) {
			visibility: hidden;
		}
		.tight {
			display: none;
		}
	}
	/* In its own window, narrower than the page. */
	@container sheet (max-width: 64rem) {
		.axis > :nth-last-child(even) {
			visibility: hidden;
		}
		.tight {
			display: none;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.name:hover .label {
			color: var(--brand);
		}
		.cell button:hover i {
			background: color-mix(in oklch, var(--brand) 78%, var(--foreground));
		}
	}
</style>
