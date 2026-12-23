<script lang="ts" module>
	import type { ChartFilterMeta } from '$lib/components/charts/statsOptions';

	export type Matrix = {
		xs: { raw: string; label: string }[];
		ys: { raw: string; label: string }[];
		cells: { x: number; y: number; value: number; filter?: ChartFilterMeta }[];
		max: number;
	};
</script>

<script lang="ts">
	/** Two dimensions crossed; each cell is inked by its share of the busiest one. */
	import { useLocale } from '$lib/landing/locale.svelte';

	let { matrix, label, onpick }: { matrix: Matrix; label: string; onpick: (filter: ChartFilterMeta) => void } = $props();
	const l = useLocale();

	let at = $state<{ x: number; y: number } | null>(null);
	// The middle of the ramp is skipped: neither ink reads well on it.
	const heat = (n: number) => {
		const share = n ? 14 + Math.sqrt(n / matrix.max) * 86 : 0;
		return share > 55 ? 72 + ((share - 55) / 45) * 28 : share;
	};
</script>

<!-- Focusable so the keyboard can reach the columns that need scrolling. -->
<!-- svelte-ignore a11y_no_noninteractive_tabindex -->
<div class="scroller" role="region" aria-label={label} tabindex="0">
	<div class="grid-cells" style="--cols: {matrix.xs.length}" role="presentation" onpointerleave={() => (at = null)}>
		<span class="corner"></span>
		{#each matrix.xs as x, xi (x.raw)}<span class="head" class:lit={at?.x === xi}>{x.label}</span>{/each}
		{#each matrix.ys as y, yi (y.raw)}
			<span class="side" class:lit={at?.y === yi}>{y.label}</span>
			{#each matrix.cells.filter((c) => c.y === yi) as c (c.x)}
				<button
					type="button"
					class="cell tnum"
					class:strong={heat(c.value) > 55}
					style="--heat: {heat(c.value)}%"
					disabled={!c.filter}
					aria-label="{y.label}, {matrix.xs[c.x]?.label}: {l.fmt(c.value)}"
					onpointerenter={() => (at = { x: c.x, y: yi })}
					onfocus={() => (at = { x: c.x, y: yi })}
					onblur={() => (at = null)}
					onclick={() => c.filter && onpick(c.filter)}>{c.value || ''}</button
				>
			{/each}
		{/each}
	</div>
</div>

<style>
	.scroller {
		overflow-x: auto;
		overscroll-behavior-x: contain;
		border-radius: 8px;
		padding: 3px;
		margin: -3px;
		outline: none;
	}
	.scroller:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.grid-cells {
		display: grid;
		min-width: calc(8rem + var(--cols) * 4.75rem);
		grid-template-columns: minmax(8rem, 13rem) repeat(var(--cols), minmax(4.5rem, 1fr));
		gap: 3px;
	}
	.head {
		align-self: end;
		padding: 0 0.25rem 0.5rem;
		text-align: center;
		font-size: 12px;
		line-height: 1.2;
		hyphens: auto;
		color: var(--muted-foreground);
	}
	.corner,
	.side {
		position: sticky;
		left: -3px;
		z-index: 1;
		background: var(--card);
	}
	.side {
		display: flex;
		align-items: center;
		padding-right: 0.75rem;
		font-size: 13.5px;
		font-weight: 500;
		line-height: 1.25;
		color: var(--foreground);
	}
	.lit {
		font-weight: 700;
		color: var(--brand);
	}
	.cell {
		min-height: 2.75rem;
		border-radius: 6px;
		background: color-mix(in oklch, var(--primary) var(--heat), color-mix(in oklch, var(--foreground) 5%, var(--card)));
		font-size: 14px;
		font-weight: 600;
		color: var(--foreground);
		outline: none;
		transition: box-shadow 150ms ease;
	}
	.cell.strong {
		color: var(--primary-foreground);
	}
	.cell:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.cell:not(:disabled):hover {
			box-shadow: 0 0 0 2px var(--brand);
		}
	}
</style>
