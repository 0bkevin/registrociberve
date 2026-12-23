<script lang="ts">
	/**
	 * Records per year, one dot each, as columns on a shared baseline. Every
	 * column is a filter button; years outside the selection turn pale.
	 */
	import { useLocale } from '$lib/landing/locale.svelte';

	let {
		counts,
		selected,
		ontoggle,
		unit
	}: {
		counts: { value: string; count: number }[];
		selected: string[];
		ontoggle: (year: string) => void;
		/** Singular and plural of what a dot stands for. */
		unit: [string, string];
	} = $props();
	const l = useLocale();

	const PER = 5;
	const years = $derived.by(() => {
		if (!counts.length) return [];
		const by = new Map(counts.map((c) => [Number(c.value), c.count]));
		const lo = Math.min(...by.keys());
		const hi = Math.max(...by.keys());
		return Array.from({ length: hi - lo + 1 }, (_, i) => ({ y: String(lo + i), n: by.get(lo + i) ?? 0 }));
	});
</script>

<ol class="years" style="--n: {years.length}">
	{#each years as { y, n } (y)}
		{@const on = selected.includes(y)}
		<li>
			<button
				type="button"
				class="col"
				class:off={selected.length > 0 && !on}
				aria-pressed={on}
				aria-label="{y}: {l.fmt(n)} {n === 1 ? unit[0] : unit[1]}"
				disabled={n === 0 && !on}
				onclick={() => ontoggle(y)}
			>
				<span class="count tnum">{l.fmt(n)}</span>
				<span class="pile" aria-hidden="true">
					{#if n % PER}<span class="row" style="--w: {n % PER}; --h: 1"></span>{/if}
					{#if n >= PER}<span class="row" style="--w: {PER}; --h: {Math.floor(n / PER)}"></span>{/if}
				</span>
				<span class="year tnum" aria-hidden="true"><span class="hidden sm:inline">{y}</span><span class="sm:hidden">’{y.slice(2)}</span></span>
			</button>
		</li>
	{/each}
</ol>

<style>
	.years {
		--dot: clamp(3.4px, calc((100vw - 2.5rem) / var(--n) / 5 - 0.65px), 7px);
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
		transition: opacity 160ms ease;
	}
	.count {
		margin-bottom: 6px;
		font-size: 11px;
		font-weight: 600;
		color: var(--muted-foreground);
	}
	.pile {
		display: flex;
		width: calc(var(--dot) * 5);
		flex-direction: column;
	}
	.row {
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
	.off {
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
		.col:not(:disabled):hover {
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
