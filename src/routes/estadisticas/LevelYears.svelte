<script lang="ts">
	/** How well each year is supported: columns of one height, so what is compared is the proportion. */
	import { EVIDENCE_LEVELS, evidenceLevelLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { Statistics } from '$lib/server/statistics';
	import { ENOUGH, inYear, levelsText, percent, tally, yearsOf } from './findings';

	let { data, height, onpick }: { data: Statistics; height: number; onpick: (from: string, to: string) => void } = $props();
	const l = useLocale();

	const years = $derived(
		yearsOf(data.incidents).map((year) => {
			const own = inYear(data, year);
			return { year, count: own.length, levels: tally(own, (i) => i.level) };
		})
	);
	// Weakest on top: the confirmed share grows from the ground.
	const stack = EVIDENCE_LEVELS.toReversed();
	const few = $derived(years.some((y) => y.count && y.count < ENOUGH));
	let focus = $state<string | null>(null);
	const at = $derived(years.find((y) => y.year === focus));
</script>

<p class="reading" data-screen>
	{#if at?.count}<span class="font-semibold text-foreground">{at.year}:</span> {levelsText(at.levels, EVIDENCE_LEVELS, l.lang)}{/if}
</p>
<div class="years" data-frame style="--n: {years.length}; --height: {height}px">
	{#each years as y (y.year)}
		{@const confirmed = y.levels.get('confirmed') ?? 0}
		<button
			type="button"
			disabled={!y.count}
			class={{ few: y.count < ENOUGH }}
			aria-label="{y.year}: {percent(confirmed, y.count)} {l.L('confirmado', 'confirmed')}. {levelsText(y.levels, EVIDENCE_LEVELS, l.lang)}"
			onclick={() => onpick(`${y.year}-01-01`, `${y.year}-12-31`)}
			onpointerenter={() => (focus = y.year)}
			onpointerleave={() => (focus = null)}
			onfocus={() => (focus = y.year)}
			onblur={() => (focus = null)}
		>
			<span class="column">
				{#each stack as level (level)}
					{@const n = y.levels.get(level) ?? 0}
					{#if n}<i data-level={level} style="flex: {n} 1 0"></i>{/if}
				{/each}
			</span>
			<b class="tnum">{#if y.count >= ENOUGH}{percent(confirmed, y.count).slice(0, -1)}<span class="hidden sm:inline">%</span>{:else}&nbsp;{/if}</b>
			<span class="year tnum"><span class="sm:hidden">{y.year.slice(2)}</span><span class="hidden sm:inline">{y.year}</span></span>
		</button>
	{/each}
</div>
<ul class="legend">
	{#each EVIDENCE_LEVELS as level (level)}<li><i data-level={level}></i>{evidenceLevelLabel(level, l.lang)}</li>{/each}
	{#if few}<li class="ml-auto">{l.L(`Atenuados, los años con menos de ${ENOUGH} incidentes.`, `Faded, the years with fewer than ${ENOUGH} incidents.`)}</li>{/if}
</ul>

<style>
	.reading {
		min-height: 1.4rem;
		margin-bottom: 0.5rem;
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
	.years {
		display: grid;
		/* A few years make columns, not walls. */
		grid-template-columns: repeat(var(--n), minmax(0, 7rem));
		justify-content: center;
	}
	button {
		padding-inline: clamp(1px, 0.35vw, 5px);
		outline: none;
	}
	.column {
		position: relative;
		display: flex;
		height: var(--height);
		flex-direction: column;
		gap: 2px;
	}
	.few .column {
		opacity: 0.38;
	}
	i {
		min-height: 2px;
		border-radius: 3px;
	}
	[data-level='confirmed'] {
		background: linear-gradient(150deg, var(--hero-glow), var(--hero-deep));
	}
	[data-level='corroborated'] {
		background: color-mix(in oklch, var(--brand) 50%, var(--card));
	}
	[data-level='claimed'] {
		border: 1px dashed color-mix(in oklch, var(--brand) 55%, transparent);
		background: color-mix(in oklch, var(--brand) 9%, var(--card));
	}
	/* On black the same tint would read as nothing at all. */
	:global(.dark) [data-level='claimed'] {
		background: color-mix(in oklch, var(--brand) 22%, var(--card));
	}
	[data-level='disputed'] {
		border: 1px solid var(--border);
		background: repeating-linear-gradient(135deg, color-mix(in oklch, var(--foreground) 20%, var(--card)) 0 3px, var(--card) 3px 6px);
	}
	b {
		display: block;
		margin-top: 0.45rem;
		text-align: center;
		font-size: 11px;
		line-height: 1.3;
	}
	.year {
		display: block;
		margin-top: 0.1rem;
		text-align: center;
		font-size: 11px;
		color: var(--muted-foreground);
	}
	.legend {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem 1.25rem;
		margin-top: 1rem;
		font-size: 0.8125rem;
		color: var(--muted-foreground);
	}
	.legend li {
		display: flex;
		align-items: center;
		gap: 0.45rem;
	}
	.legend i {
		width: 0.75rem;
		height: 0.75rem;
	}
	button:focus-visible {
		border-radius: 6px;
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (min-width: 640px) {
		b {
			font-size: 14px;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		button:not(:disabled):hover .year {
			color: var(--brand);
		}
	}
</style>
