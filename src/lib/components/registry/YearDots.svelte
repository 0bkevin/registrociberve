<script lang="ts">
	/**
	 * Records per year, one dot each, as columns on a shared baseline. Every
	 * column is a filter button. The columns always hold every record, pale, and
	 * the ones in the current results are inked: filtering never resizes them.
	 */
	import { useLocale } from '$lib/landing/locale.svelte';

	let {
		totals,
		counts,
		selected,
		ontoggle,
		unit
	}: {
		/** Records per year before any filter. They set the years and heights. */
		totals: { value: string; count: number }[];
		counts: { value: string; count: number }[];
		selected: string[];
		ontoggle: (year: string) => void;
		/** Singular and plural of what a dot stands for. */
		unit: [string, string];
	} = $props();
	const l = useLocale();

	const PER = 5;
	const years = $derived.by(() => {
		if (!totals.length) return [];
		const all = new Map(totals.map((c) => [Number(c.value), c.count]));
		const now = new Map(counts.map((c) => [Number(c.value), c.count]));
		const lo = Math.min(...all.keys());
		const hi = Math.max(...all.keys());
		return Array.from({ length: hi - lo + 1 }, (_, i) => ({ y: String(lo + i), n: now.get(lo + i) ?? 0, all: all.get(lo + i) ?? 0 }));
	});
</script>

{#snippet dots(n: number)}
	{#if n % PER}<span class="row" style="--w: {n % PER}; --h: 1"></span>{/if}
	{#if n >= PER}<span class="row" style="--w: {PER}; --h: {Math.floor(n / PER)}"></span>{/if}
{/snippet}

<ol class="years" style="--n: {years.length}">
	{#each years as { y, n, all } (y)}
		{@const on = selected.includes(y)}
		<li>
			<button
				type="button"
				class="col"
				class:off={selected.length > 0 && !on}
				aria-pressed={on}
				disabled={n === 0 && !on}
				onclick={() => ontoggle(y)}
			>
				<span class="count tnum">{l.fmt(n)}<span class="sr-only"> {n === 1 ? unit[0] : unit[1]}, {y}</span></span>
				<span class="pile" aria-hidden="true">
					{#if n < all}<span class="all">{@render dots(all)}</span>{/if}
					<span class={{ now: n < all }}>{@render dots(n)}</span>
				</span>
				<span class="year tnum" aria-hidden="true"><span class="hidden sm:inline">{y}</span><span class="sm:hidden">’{y.slice(2)}</span></span>
			</button>
		</li>
	{/each}
</ol>

<style>
	.years {
		--dot: clamp(3px, calc((100vw - 2.5rem) / var(--n) / 5 - 0.65px), 5.75px);
		display: grid;
		grid-template-columns: repeat(var(--n), minmax(0, 1fr));
		align-items: end;
	}
	.col {
		position: relative;
		display: flex;
		width: 100%;
		min-height: 5rem;
		flex-direction: column;
		align-items: center;
		justify-content: flex-end;
		border-radius: 8px;
		outline: none;
	}
	.count {
		margin-bottom: 6px;
		font-size: 11px;
		font-weight: 600;
		color: var(--muted-foreground);
	}
	.pile {
		position: relative;
		width: calc(var(--dot) * 5);
		transition: opacity 160ms ease;
	}
	.all {
		display: block;
		opacity: 0.2;
	}
	.now {
		position: absolute;
		inset: auto 0 0;
	}
	.row {
		display: block;
		width: calc(var(--dot) * var(--w));
		height: calc(var(--dot) * var(--h));
		background: radial-gradient(circle closest-side, var(--brand) 72%, transparent 84%) 0 0 / var(--dot) var(--dot);
	}
	.year {
		width: 100%;
		margin-top: 7px;
		padding-block: 7px;
		border-top: 1px solid var(--border);
		text-align: center;
		font-size: 11.5px;
		font-weight: 600;
		color: var(--muted-foreground);
		transition: color 150ms ease;
	}
	/* Only the drawing fades: the words keep their contrast. */
	.off .pile {
		opacity: 0.32;
	}
	.col[aria-pressed='true'] .year,
	.col[aria-pressed='true'] .count {
		color: var(--brand);
	}
	.col[aria-pressed='true'] .year {
		border-color: var(--brand);
	}
	.col:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.col:disabled {
		cursor: default;
	}
	@media (hover: hover) and (pointer: fine) {
		.col:not(:disabled):hover .pile {
			opacity: 1;
		}
		.col:not(:disabled):hover .year,
		.col:not(:disabled):hover .count {
			color: var(--foreground);
		}
	}
	@media (max-width: 420px) {
		.count {
			font-size: 9.5px;
		}
		.year {
			font-size: 10px;
		}
	}
</style>
