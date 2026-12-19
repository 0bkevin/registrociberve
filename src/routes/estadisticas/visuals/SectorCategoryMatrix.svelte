<script lang="ts">
	/**
	 * Proportional dot-on-thread Sector × Category matrix (extracted from Constelación).
	 */
	import type { RegistryIncident } from '$lib/landing/types';
	import { buildFlow, flowNameOf, pct } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';

	let { incidents }: { incidents: RegistryIncident[] } = $props();
	const l = useLocale();

	const flow = $derived(buildFlow(incidents));
	const rows = $derived(flow.nodes.sector);
	const cols = $derived(flow.nodes.category);
	const cell = (s: string, c: string) =>
		flow.paths.filter((p) => p.sector === s && p.category === c).reduce((n, p) => n + p.count, 0);
	const grid = $derived(rows.map((r) => cols.map((c) => cell(r.key, c.key))));
	const max = $derived(Math.max(1, ...grid.flat()));
	const peak = $derived.by(() => {
		let best = { r: 0, c: 0, n: -1 };
		grid.forEach((row, r) => row.forEach((n, c) => n > best.n && (best = { r, c, n })));
		return best;
	});

	let hover = $state<{ r: number; c: number } | null>(null);
	const at = $derived(hover ?? peak);
	const atCount = $derived(grid[at.r]?.[at.c] ?? 0);
</script>

{#if rows.length > 0 && cols.length > 0}
	<div>
		<h3 class="text-sm font-semibold text-foreground">{l.L('Cruce sector × categoría', 'Sector × category crossing')}</h3>
		<p class="mt-1 min-h-5 text-xs text-muted-foreground" aria-live="polite">
			{#if !hover}<span>{l.L('Máximo', 'Peak')}: </span>{/if}
			<span class="font-semibold text-foreground">{flowNameOf('sector', rows[at.r]?.key ?? '', l.lang)} × {flowNameOf('category', cols[at.c]?.key ?? '', l.lang)}</span>
			· <span class="tnum font-semibold text-foreground">{atCount}</span>
			{l.L('incidentes', 'incidents')} · {pct(atCount / (rows[at.r]?.count || 1))} {l.L('del sector', 'of the sector')}
		</p>

		<div class="matrix mt-3" style="--cols: {cols.length}">
			<span></span>
			{#each cols as c, j (c.key)}
				<span class="head {hover?.c === j ? 'text-foreground' : 'text-muted-foreground'}">{flowNameOf('category', c.key, l.lang)}</span>
			{/each}
			<span class="head text-muted-foreground">{l.L('Total', 'Total')}</span>

			{#each rows as r, i (r.key)}
				<span class="line-clamp-2 pr-2 text-xs leading-tight sm:truncate sm:pr-3 sm:text-[13px] {hover?.r === i ? 'font-semibold text-foreground' : 'text-foreground/85'}">{flowNameOf('sector', r.key, l.lang)}</span>
				{#each cols as c, j (c.key)}
					{@const n = grid[i][j]}
					{@const on = !hover || hover.r === i || hover.c === j}
					<button
						type="button"
						class="cell tnum"
						style="--r: {n ? 0.28 + Math.sqrt(n / max) * 0.72 : 0}; --a: {n ? 0.3 + (n / max) * 0.7 : 0}; opacity: {on ? 1 : 0.35}"
						data-ink={n / max > 0.3 ? 'light' : 'dark'}
						aria-label="{flowNameOf('sector', r.key, l.lang)} × {flowNameOf('category', c.key, l.lang)}: {n}"
						onmouseenter={() => (hover = { r: i, c: j })}
						onmouseleave={() => (hover = null)}
						onfocus={() => (hover = { r: i, c: j })}
						onblur={() => (hover = null)}
					>
						{#if n}<span class="dot" aria-hidden="true"></span><span class="num">{n}</span>{:else}<span class="empty" aria-hidden="true"></span>{/if}
					</button>
				{/each}
				<span class="tnum text-right text-[13px] font-semibold text-foreground">{r.count}</span>
			{/each}

			<span class="pt-1 text-xs text-muted-foreground">{l.L('Total', 'Total')}</span>
			{#each cols as c (c.key)}
				<span class="tnum pt-1 text-center text-[13px] font-semibold text-foreground">{c.count}</span>
			{/each}
			<span class="tnum pt-1 text-right text-[13px] font-semibold text-foreground">{flow.total}</span>
		</div>
	</div>
{/if}

<style>
	.matrix {
		display: grid;
		grid-template-columns: minmax(6.5rem, 11rem) repeat(var(--cols), minmax(0, 1fr)) 2.75rem;
		align-items: center;
		gap: 4px;
	}
	.head {
		align-self: end;
		justify-self: center;
		max-height: 8.5rem;
		padding-bottom: 0.4rem;
		font-size: 11px;
		line-height: 1.2;
		writing-mode: vertical-rl;
		transform: rotate(180deg);
		transition: color 150ms;
	}
	.cell {
		position: relative;
		display: grid;
		place-items: center;
		aspect-ratio: 1.12;
		border-radius: 0.65rem;
		font-size: 12px;
		font-weight: 600;
		background: linear-gradient(
			to bottom,
			transparent calc(50% - 0.5px),
			color-mix(in oklch, var(--brand) 22%, transparent) calc(50% - 0.5px),
			color-mix(in oklch, var(--brand) 22%, transparent) calc(50% + 0.5px),
			transparent calc(50% + 0.5px)
		);
		color: var(--foreground);
		outline: none;
		transition: opacity 200ms ease-out;
	}
	.dot {
		position: absolute;
		left: 50%;
		top: 50%;
		height: calc(var(--r) * 92%);
		aspect-ratio: 1;
		border-radius: 9999px;
		translate: -50% -50%;
		background: color-mix(in oklch, var(--brand) calc(var(--a) * 100%), var(--background));
		transition: scale 160ms var(--ease-out);
	}
	.num {
		position: relative;
	}
	.empty {
		width: 5px;
		height: 5px;
		border-radius: 9999px;
		border: 1px solid color-mix(in oklch, var(--brand) 35%, transparent);
		background: var(--background);
	}
	.cell[data-ink='light'] .num {
		color: var(--primary-foreground);
	}
	@media (hover: hover) and (pointer: fine) {
		.cell:hover .dot {
			scale: 1.12;
		}
	}
	.cell:focus-visible .dot {
		scale: 1.12;
	}
	.cell:active .dot {
		scale: 0.94;
	}
	.cell:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (min-width: 1024px) {
		.cell {
			aspect-ratio: auto;
			height: 3.1rem;
		}
	}
	@media (max-width: 639px) {
		.matrix {
			grid-template-columns: 6rem repeat(var(--cols), minmax(0, 1fr)) 2rem;
			gap: 3px;
		}
		.cell {
			aspect-ratio: 1;
			font-size: 11px;
		}
	}
</style>
