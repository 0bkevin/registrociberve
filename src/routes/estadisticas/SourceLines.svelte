<script lang="ts">
	/**
	 * How many of each year's incidents each kind of source documents. Years with
	 * too few incidents are left out: their share would only draw noise.
	 */
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { SourceTrend } from './figures';

	let { trend }: { trend: SourceTrend } = $props();
	const l = useLocale();

	const HEIGHT = 288;
	const [first, last] = $derived([trend.years[0], trend.years[trend.years.length - 1]]);
	const x = (year: number) => ((year - first) / Math.max(1, last - first)) * 100;
	const y = (share: number) => (1 - share) * 100;
	// Names sit at the end of their line, pushed apart where lines end close together.
	const ends = $derived.by(() => {
		const gap = (38 / HEIGHT) * 100;
		const rows = trend.lines.map((line) => ({ line, at: y(line.shares[line.shares.length - 1]) })).sort((a, b) => a.at - b.at);
		for (let i = 1; i < rows.length; i++) rows[i].at = Math.max(rows[i].at, rows[i - 1].at + gap);
		const over = (rows[rows.length - 1]?.at ?? 0) - 100;
		if (over > 0) for (let i = rows.length - 1; i >= 0; i--) rows[i].at = Math.min(rows[i].at, 100 - (rows.length - 1 - i) * gap);
		return rows;
	});
	const pct = (share: number) => `${Math.round(share * 100)}%`;
	let focus = $state<string | null>(null);
</script>

<div class="chart" data-frame style="--height: {HEIGHT}px">
	<div class="plot">
		{#each [1, 0.5, 0] as tick (tick)}<span class="grid tnum" style="top: {y(tick)}%"><span>{pct(tick)}</span></span>{/each}
		<svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true">
			{#each trend.lines as line, i (line.key)}
				<polyline data-line={i} class={{ dim: focus && focus !== line.key }} points={line.shares.map((share, j) => `${x(trend.years[j])},${y(share)}`).join(' ')} />
			{/each}
		</svg>
		{#each trend.lines as line, i (line.key)}
			{#each line.shares as share, j (trend.years[j])}
				<span class={['point', { dim: focus && focus !== line.key }]} data-line={i} style="left: {x(trend.years[j])}%; top: {y(share)}%" aria-hidden="true">{#if focus === line.key}<b class="tnum">{pct(share)}</b>{/if}</span>
			{/each}
		{/each}
		<div class="axis" aria-hidden="true">
			{#each trend.years as year, i (year)}<span class={['tnum', { sparse: (trend.years.length - 1 - i) % 2 }]} style="left: {x(year)}%"><span class="sm:hidden">{String(year).slice(2)}</span><span class="hidden sm:inline">{year}</span></span>{/each}
		</div>
	</div>
	<ul>
		{#each ends as { line, at } (line.key)}
			<li style="top: {at}%">
				<button
					type="button"
					class={{ dim: focus && focus !== line.key }}
					aria-pressed={focus === line.key}
					onpointerenter={(e) => e.pointerType === 'mouse' && (focus = line.key)}
					onpointerleave={(e) => e.pointerType === 'mouse' && (focus = null)}
					onclick={() => (focus = focus === line.key ? null : line.key)}
				>
					<i data-line={trend.lines.indexOf(line)}></i>
					<span>{line.label} <strong class="tnum">{pct(line.shares[line.shares.length - 1])}</strong></span>
					<span class="sr-only">{trend.years.map((year, j) => `${year}: ${pct(line.shares[j])}`).join(', ')}</span>
				</button>
			</li>
		{/each}
	</ul>
</div>
<p class="foot">{l.L('Parte de los incidentes de cada año con al menos una fuente de ese tipo. Un incidente puede tener varias.', 'Part of each year’s incidents with at least one source of that kind. An incident can have several.')}</p>

<style>
	.chart {
		display: grid;
		grid-template-columns: minmax(0, 1fr) 7rem;
		gap: 1rem;
		padding-block: 0.75rem 2.75rem;
		padding-left: 2.75rem;
	}
	.plot,
	ul {
		position: relative;
		height: var(--height);
	}
	.grid {
		position: absolute;
		inset-inline: 0;
		border-top: 1px solid var(--border);
	}
	.grid span {
		position: absolute;
		right: 100%;
		margin-right: 0.75rem;
		font-size: 11px;
		line-height: 1;
		color: var(--muted-foreground);
		transform: translateY(-50%);
	}
	svg {
		position: absolute;
		inset: 0;
		width: 100%;
		height: 100%;
		overflow: visible;
	}
	[data-line='0'] {
		--ink: var(--brand);
	}
	[data-line='1'] {
		--ink: color-mix(in oklch, var(--foreground) 82%, var(--background));
	}
	[data-line='2'] {
		--ink: var(--chart-5);
	}
	[data-line='3'] {
		--ink: color-mix(in oklch, var(--foreground) 42%, var(--background));
	}
	polyline {
		fill: none;
		stroke: var(--ink);
		stroke-width: 2.5;
		stroke-linejoin: round;
		vector-effect: non-scaling-stroke;
		transition: opacity 150ms ease;
	}
	.point {
		position: absolute;
		width: 9px;
		height: 9px;
		border: 2px solid var(--background);
		border-radius: 50%;
		background: var(--ink);
		transform: translate(-50%, -50%);
		transition: opacity 150ms ease;
	}
	.point b {
		position: absolute;
		bottom: 100%;
		left: 50%;
		margin-bottom: 3px;
		border-radius: 4px;
		background: var(--background);
		padding: 0 3px;
		font-size: 11px;
		transform: translateX(-50%);
	}
	.axis span {
		position: absolute;
		top: calc(100% + 0.6rem);
		font-size: 11px;
		color: var(--muted-foreground);
		transform: translateX(-50%);
	}
	.axis span span {
		position: static;
		transform: none;
	}
	li {
		position: absolute;
		inset-inline: 0;
		transform: translateY(-50%);
	}
	button {
		display: flex;
		min-height: 1.75rem;
		align-items: center;
		gap: 0.5rem;
		border-radius: 6px;
		text-align: left;
		font-size: 0.8125rem;
		line-height: 1.25;
		outline: none;
		transition: opacity 150ms ease;
	}
	button i {
		width: 9px;
		height: 9px;
		flex-shrink: 0;
		border-radius: 50%;
		background: var(--ink);
	}
	button:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.dim {
		opacity: 0.22;
	}
	button.dim {
		opacity: 0.55;
	}
	.foot {
		font-size: 0.8125rem;
		line-height: 1.5;
		color: var(--muted-foreground);
	}
	/* Phones have room for every other year. */
	@media (max-width: 639px) {
		.sparse {
			visibility: hidden;
		}
	}
	@media (min-width: 640px) {
		.chart {
			grid-template-columns: minmax(0, 1fr) 11rem;
		}
	}
</style>
