<script lang="ts">
	/**
	 * The page's opening figure: every incident is a dot in the year, or the
	 * month, it happened, inked by how well it is evidenced. A column filters by
	 * its period.
	 */
	import type { Snippet } from 'svelte';

	import { EVIDENCE_LEVELS, evidenceLevelLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { Statistics } from '$lib/server/statistics';
	import { levelsText, tally, unitOf } from './findings';
	import { packed } from './packed';

	type Incident = Statistics['incidents'][number];

	let {
		incidents,
		view = $bindable(''),
		use = 'page',
		actions,
		onpick
	}: {
		incidents: Incident[];
		/** The unit chosen, "month" or "year"; empty until one is. */
		view?: string;
		/** Outside the page it goes under a title that already names it. */
		use?: 'page' | 'expanded' | 'print';
		actions?: Snippet;
		onpick: (from: string, to: string) => void;
	} = $props();
	const l = useLocale();

	type Column = { key: string; year: number; month: number | null; items: Incident[]; first: boolean };

	/** Months fit two years; beyond that, the view keeps the latest ones. */
	const MONTHS = 24;
	const dates = $derived(incidents.flatMap((i) => i.date ?? []).sort());
	const unit = $derived(view === 'month' || view === 'year' ? view : unitOf(incidents));

	const rank = (i: Incident) => EVIDENCE_LEVELS.findIndex((level) => level === i.level);
	const grouped = $derived.by(() => {
		const map = new Map<string, Incident[]>();
		for (const incident of incidents) {
			if (!incident.date) continue;
			const key = incident.date.slice(0, unit === 'year' ? 4 : 7);
			const list = map.get(key);
			if (list) list.push(incident);
			else map.set(key, [incident]);
		}
		for (const list of map.values()) list.sort((a, b) => rank(a) - rank(b));
		return map;
	});
	const columns = $derived.by<Column[]>(() => {
		if (unit === 'year') {
			const years = [...grouped.keys()].map(Number);
			if (!years.length) return [];
			const from = Math.min(...years);
			return Array.from({ length: Math.max(...years) - from + 1 }, (_, i) => {
				const key = String(from + i);
				return { key, year: from + i, month: null, items: grouped.get(key) ?? [], first: true };
			});
		}
		if (!dates.length) return [];
		const index = (date: string) => Number(date.slice(0, 4)) * 12 + Number(date.slice(5, 7)) - 1;
		const last = index(dates[dates.length - 1]);
		const from = Math.max(index(dates[0]), last - MONTHS + 1);
		return Array.from({ length: last - from + 1 }, (_, i) => {
			const year = Math.floor((from + i) / 12);
			const month = ((from + i) % 12) + 1;
			const key = `${year}-${String(month).padStart(2, '0')}`;
			return { key, year, month, items: grouped.get(key) ?? [], first: i === 0 || month === 1 };
		});
	});
	const shown = $derived(columns.reduce((n, c) => n + c.items.length, 0));
	const peak = $derived(columns.reduce<Column | null>((best, c) => (c.items.length > (best?.items.length ?? 0) ? c : best), null));
	const uniquePeak = $derived(!!peak && columns.filter((c) => c.items.length === peak.items.length).length === 1);
	/** In a picture the dots grow until the tallest column fills it, or the columns touch. */
	const printed = $derived.by(() => {
		const row = unit === 'year' ? 4 : 1;
		return { row, dot: Math.max(4, Math.min(24, 780 / columns.length / row - 3, 460 / Math.ceil((peak?.items.length ?? 1) / row) - 2)) };
	});
	// Expanded, the tallest column fills the window: what is left of it after the year or the month under it.
	const TICK = 32;
	let [width, height] = $state([0, 0]);
	const filled = $derived(packed(peak?.items.length ?? 0, width / Math.max(1, columns.length) - 8, height - TICK, 24));
	const levels = $derived(EVIDENCE_LEVELS.filter((level) => incidents.some((i) => i.level === level)));

	const monthLong = $derived(new Intl.DateTimeFormat(l.locale, { month: 'long', year: 'numeric', timeZone: 'UTC' }));
	const monthShort = $derived(new Intl.DateTimeFormat(l.locale, { month: 'short', timeZone: 'UTC' }));
	const name = (c: Column) => (c.month ? monthLong.format(new Date(Date.UTC(c.year, c.month - 1, 1))) : String(c.year));
	const short = (month: number) => monthShort.format(new Date(Date.UTC(2026, month - 1, 1))).replace('.', '');
	const upper = (s: string) => s.charAt(0).toLocaleUpperCase(l.locale) + s.slice(1);
	const split = (c: Column) => levelsText(tally(c.items, (i) => i.level), EVIDENCE_LEVELS, l.lang);

	let focus = $state<string | null>(null);
	const at = $derived(columns.find((c) => c.key === focus) ?? peak);
	const pick = (c: Column) => {
		if (!c.month) return onpick(`${c.year}-01-01`, `${c.year}-12-31`);
		const last = new Date(Date.UTC(c.year, c.month, 0)).getUTCDate();
		onpick(`${c.key}-01`, `${c.key}-${last}`);
	};
</script>

<section class={['relative', use === 'page' && 'field', use === 'expanded' && 'fills', use !== 'print' && 'wine-field overflow-hidden rounded-[18px] px-4 pt-5 pb-4 sm:px-8 sm:pt-7 sm:pb-6']}>
	<span class="hero-grain pointer-events-none absolute inset-0" data-screen aria-hidden="true"></span>
	<header data-screen class="relative flex items-center justify-between gap-x-4">
		<div class="min-w-0">
			{#if use === 'page'}
				<h3 class="text-[17px] leading-snug font-bold tracking-[-0.02em]">
					{unit === 'month' ? l.L('Incidentes por mes', 'Incidents by month') : l.L('Incidentes por año', 'Incidents by year')}
				</h3>
			{/if}
		</div>
		<div class="flex shrink-0 items-center gap-1.5">
			<div class="flex rounded-[10px] bg-muted p-[3px] text-[13px] font-semibold" role="group" aria-label={l.L('Agrupar por', 'Group by')}>
					{#each ['year', 'month'] as const as u (u)}
						<button type="button" class="unit" aria-pressed={unit === u} onclick={() => ((view = u), (focus = null))}>{u === 'month' ? l.L('Mes', 'Month') : l.L('Año', 'Year')}</button>
					{/each}
			</div>
			{@render actions?.()}
		</div>
	</header>
	<!-- On its own line, so a longer reading never pushes the controls. -->
	<p data-screen class="relative mt-1.5 min-h-[3.6rem] text-sm leading-snug text-muted-foreground sm:min-h-10 lg:min-h-5">
		{#if at?.items.length}
			{#if !focus && unit === 'month' && uniquePeak}{l.L('Mes con más incidentes: ', 'Busiest month: ')}{/if}<span class="font-semibold text-foreground">{focus || !uniquePeak ? upper(name(at)) : name(at)}</span>,
			<span class="tnum">{l.fmt(at.items.length)}</span>
			({split(at)})
		{:else if at}
			<span class="font-semibold text-foreground">{upper(name(at))}</span>, {l.L('sin incidentes registrados', 'no recorded incidents')}
		{/if}
	</p>

	<div class={['columns', use]} class:wide={use !== 'page'} bind:clientWidth={width} bind:clientHeight={height} data-frame data-unit={unit} style="--n: {columns.length}; --peak: {Math.max(1, peak?.items.length ?? 0)}; --own-dot: {use === 'print' ? printed.dot : Math.max(2, filled.pitch - 2)}px; --own-row: {use === 'print' ? printed.row : filled.across}" role="group" aria-label={l.L('Incidentes por periodo', 'Incidents by period')}>
		{#each columns as c, i (c.key)}
			<button
				type="button"
				class="column"
				class:start={c.first && i > 0 && unit === 'month'}
				disabled={!c.items.length}
				aria-label="{upper(name(c))}: {c.items.length} {c.items.length === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}"
				onclick={() => pick(c)}
				onpointerenter={() => (focus = c.key)}
				onpointerleave={() => (focus = null)}
				onfocus={() => (focus = c.key)}
				onblur={() => (focus = null)}
			>
				<span class="dots" aria-hidden="true">{#each c.items as incident (incident)}<i data-evidence={incident.level}></i>{/each}</span>
				<span class="tick" aria-hidden="true">
					{#if c.month}<span class="lg:hidden">{short(c.month).charAt(0).toUpperCase()}</span><span class="hidden lg:inline">{short(c.month)}</span>{:else}<span class="sm:hidden">{String(c.year).slice(2)}</span><span class="hidden sm:inline">{c.year}</span>{/if}
				</span>
			</button>
		{/each}
	</div>
	{#if unit === 'month'}
		<div class="years" class:wide={use !== 'page'} style="--n: {columns.length}" aria-hidden="true">
			{#each columns as c, i (c.key)}{#if c.first}<span class="tnum" style="grid-column-start: {i + 1}">{c.year}</span>{/if}{/each}
		</div>
	{/if}

	<ul class="relative mt-4 flex flex-wrap gap-x-5 gap-y-1.5 border-t border-border pt-4 text-[13px] text-muted-foreground">
		{#each levels as level (level)}<li class="flex items-center gap-1.5"><i data-evidence={level} aria-hidden="true"></i>{evidenceLevelLabel(level, l.lang)}</li>{/each}
		{#if shown < incidents.length}<li class="tnum sm:ml-auto">{l.L(`${l.fmt(shown)} de ${l.fmt(incidents.length)} en esta vista.`, `${l.fmt(shown)} of ${l.fmt(incidents.length)} in this view.`)}</li>{/if}
	</ul>
</section>

<style>
	.unit {
		min-height: 2rem;
		border-radius: 7px;
		padding-inline: 0.75rem;
		color: var(--muted-foreground);
		outline: none;
		transition:
			background-color 150ms ease,
			color 150ms ease;
	}
	.unit[aria-pressed='true'] {
		background: var(--foreground);
		color: var(--background);
	}
	.unit:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.columns {
		--base: 9px;
		--row: 2;
		position: relative;
		display: grid;
		grid-template-columns: repeat(var(--n), minmax(0, 5rem));
		align-items: stretch;
		margin-top: 1.25rem;
	}
	.columns[data-unit='year'] {
		--base: 4px;
		--row: 3;
	}
	.column {
		display: flex;
		min-width: 0;
		min-height: 11rem;
		flex-direction: column;
		justify-content: flex-end;
		border-radius: 8px;
		padding: 0.5rem 1px 0.35rem;
		outline: none;
		transition: background-color 150ms ease;
	}
	.column.start {
		position: relative;
	}
	.column.start::before {
		position: absolute;
		inset-block: 0;
		left: 0;
		width: 1px;
		background: var(--border);
		content: '';
	}
	.dots {
		--dot: var(--base);
		display: flex;
		max-width: calc(var(--row) * (var(--dot) + 2px));
		flex-wrap: wrap-reverse;
		align-content: flex-start;
		gap: 2px;
		margin-inline: auto;
	}
	.columns[data-unit='month'] .dots {
		--row: 1;
	}
	/* With few incidents the dots grow, as far as their column and its height allow. */
	.field {
		container-type: inline-size;
	}
	.page .dots {
		--dot: max(var(--base), min(18px, 100cqw / var(--n) / var(--row) - 4px, 10rem / (var(--peak) / var(--row) + 1) - 2px));
	}
	i {
		display: block;
		width: var(--dot, 10px);
		height: var(--dot, 10px);
		flex-shrink: 0;
		border-radius: 50%;
		box-shadow: inset 0 0 0 1px color-mix(in oklch, var(--foreground) 62%, transparent);
	}
	i[data-evidence='confirmed'] {
		background: var(--foreground);
		box-shadow: none;
	}
	i[data-evidence='corroborated'] {
		background: var(--hero-accent);
		box-shadow: none;
	}
	i[data-evidence='disputed'] {
		background: repeating-linear-gradient(135deg, var(--foreground) 0 1.5px, transparent 1.5px 3px);
	}
	.tick {
		margin-top: 0.5rem;
		text-align: center;
		font-size: 11px;
		line-height: 1;
		font-variant-numeric: tabular-nums;
		color: var(--muted-foreground);
	}
	.years {
		position: relative;
		display: grid;
		grid-template-columns: repeat(var(--n), minmax(0, 5rem));
		font-size: 13px;
		font-weight: 600;
	}
	.years span {
		width: 0;
		padding-left: 2px;
	}
	.column:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.column:focus-visible,
	.column:active {
		background: oklch(1 0 0 / 0.08);
	}
	@media (hover: hover) and (pointer: fine) {
		.column:not(:disabled):hover {
			background: oklch(1 0 0 / 0.08);
		}
	}
	@media (min-width: 640px) {
		.columns[data-unit='month'] {
			--base: 11px;
		}
		.columns[data-unit='year'] {
			--base: 4px;
			--row: 5;
		}
		.columns[data-unit='month'] .dots {
			--row: 2;
		}
	}
	@media (min-width: 1024px) {
		.columns[data-unit='month'] {
			--base: 14px;
		}
		.columns[data-unit='year'] {
			--base: 6px;
			--row: 6;
		}
		.column {
			min-height: 14.5rem;
		}
	}
	.wide {
		grid-template-columns: repeat(var(--n), minmax(0, 1fr));
	}
	.columns.print .dots,
	.columns.expanded .dots {
		--dot: var(--own-dot);
		--row: var(--own-row);
	}
	/* A picture is as tall as its longest column, not as the most it could hold. */
	.print .column {
		min-height: 9rem;
	}
	.fills {
		display: flex;
		flex: 1;
		flex-direction: column;
	}
	.columns.expanded {
		min-height: 18rem;
		flex: 1 1 0;
		grid-template-rows: minmax(0, 1fr);
	}
	.expanded .column {
		min-height: 0;
	}
</style>
