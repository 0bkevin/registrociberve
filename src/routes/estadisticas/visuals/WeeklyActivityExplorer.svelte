<script lang="ts">
	/**
	 * Weekly activity calendar paired with linked Types & Sectors small
	 * multiples (extracted from Mosaico). Clicking any small multiple filters
	 * the weekly calendar live; hovering any week reveals its incidents.
	 */
	import { X } from '@lucide/svelte';

	import { sectorLabel, typeLabel } from '$lib/i18n';
	import TypeGlyph from '$lib/components/registry/TypeGlyph.svelte';
	import { localizedPath } from '$lib/seo';
	import type { CountRow, RegistryIncident } from '$lib/landing/types';
	import { dayNumber, fromDayNumber, pct, todayNumber, ymd } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import FigureHead from '../FigureHead.svelte';

	let {
		incidents,
		byType,
		bySector
	}: {
		incidents: RegistryIncident[];
		byType: CountRow[];
		bySector: CountRow[];
	} = $props();
	const l = useLocale();

	type LocalFilter = { kind: 'type' | 'sector'; value: string } | null;
	let filter = $state<LocalFilter>(null);

	const matches = (it: RegistryIncident, f: LocalFilter) =>
		!f || (f.kind === 'type' ? it.type === f.value : it.sector === f.value);

	/** The records behind a cell, with the calendar's own filter. */
	function incidentsHref(f: LocalFilter, year: number) {
		const q = new URLSearchParams();
		if (f) q.set(f.kind, f.value);
		q.set('year', String(year));
		return localizedPath(`/incidentes?${q}`, l.lang);
	}

	// ── Calendar ─────────────────────────────────────────────────────────────
	const COLS = 54;
	const today = todayNumber();
	const thisYear = fromDayNumber(today).getUTCFullYear();
	const jan1 = (y: number) => Date.UTC(y, 0, 1) / 86_400_000;
	const offset = (y: number) => (new Date(Date.UTC(y, 0, 1)).getUTCDay() + 6) % 7;
	const colOf = (y: number, dn: number) => Math.floor((dn - jan1(y) + offset(y)) / 7);

	const years = $derived.by(() => {
		const ys = incidents.map((it) => ymd(it.date)?.[0]).filter((y): y is number => y != null);
		if (!ys.length) return [thisYear];
		const lo = Math.min(...ys);
		const hi = Math.max(thisYear, ...ys);
		return Array.from({ length: hi - lo + 1 }, (_, i) => hi - i);
	});
	const RECENT = 8;
	let showOld = $state(false);
	const visible = $derived(showOld ? years : years.slice(0, RECENT));
	const older = $derived(years.slice(RECENT));

	type Cell = { col: number; start: number; count: number; items: RegistryIncident[]; future: boolean; inYear: boolean };
	const rows = $derived.by(() => {
		const map = new Map<number, Cell[]>();
		for (const y of years) {
			const last = colOf(y, jan1(y + 1) - 1);
			map.set(
				y,
				Array.from({ length: COLS }, (_, c) => {
					const start = jan1(y) - offset(y) + c * 7;
					return { col: c, start, count: 0, items: [], future: start > today, inYear: c <= last };
				})
			);
		}
		const months = new Map<number, number[]>(years.map((y) => [y, Array(12).fill(0)]));
		for (const it of incidents) {
			if (!matches(it, filter)) continue;
			const p = ymd(it.date);
			const dn = dayNumber(it.date);
			if (!p || dn == null) continue;
			const cell = map.get(p[0])?.[colOf(p[0], dn)];
			if (cell) {
				cell.count++;
				cell.items.push(it);
			}
			const m = months.get(p[0]);
			if (m) m[p[1] - 1]++;
		}
		return { weeks: map, months };
	});

	const totals = $derived(new Map(years.map((y) => [y, rows.months.get(y)!.reduce((s, n) => s + n, 0)])));
	const weekMax = $derived(Math.max(1, ...visible.flatMap((y) => rows.weeks.get(y)!.map((c) => c.count))));
	const monthMax = $derived(Math.max(1, ...visible.flatMap((y) => rows.months.get(y)!)));
	const shown = $derived(visible.reduce((s, y) => s + (totals.get(y) ?? 0), 0));
	const ramp = (n: number, max: number) => (n ? 0.3 + Math.sqrt(n / max) * 0.7 : 0);

	const monthShort = $derived(new Intl.DateTimeFormat(l.locale, { month: 'short', timeZone: 'UTC' }));
	const dayFmt = $derived(new Intl.DateTimeFormat(l.locale, { day: 'numeric', month: 'short', year: 'numeric', timeZone: 'UTC' }));
	const monthTicks = $derived(
		Array.from({ length: 12 }, (_, m) => ({
			m,
			label: monthShort.format(new Date(Date.UTC(2026, m, 1))).replace('.', ''),
			x: (colOf(thisYear, Date.UTC(thisYear, m, 1) / 86_400_000) / COLS) * 100
		}))
	);
	const filterName = $derived(
		filter ? (filter.kind === 'type' ? typeLabel(filter.value, l.lang) : sectorLabel(filter.value, l.lang)) : ''
	);

	let frame = $state<HTMLElement | null>(null);
	let tip = $state<{ x: number; y: number; w: number; cell: Cell; year: number } | null>(null);
	function show(e: Event, cell: Cell, year: number) {
		if (!frame) return;
		const r = (e.currentTarget as HTMLElement).getBoundingClientRect();
		const f = frame.getBoundingClientRect();
		tip = { x: r.left + r.width / 2 - f.left, y: r.top - f.top, w: f.width, cell, year };
	}
	const weekLabel = (c: Cell, y: number) => dayFmt.format(fromDayNumber(Math.max(c.start, jan1(y))));

	// ── Small Multiples ──────────────────────────────────────────────────────
	const firstYear = $derived(Math.min(thisYear, ...incidents.map((it) => ymd(it.date)?.[0] ?? thisYear)));
	const Q = $derived(Math.max(1, thisYear - firstYear + 1));
	const qLabel = (i: number) => String(firstYear + i);

	function buildSeries(kind: 'type' | 'sector', value: string) {
		const key = (it: RegistryIncident) => (kind === 'type' ? it.type : it.sector);
		const s: number[] = Array(Q).fill(0);
		let total = 0;
		let last = 0;
		let prev = 0;
		for (const it of incidents) {
			if (key(it) !== value) continue;
			total++;
			const p = ymd(it.date);
			const dn = dayNumber(it.date);
			if (!p || dn == null) continue;
			const q = p[0] - firstYear;
			if (q >= 0 && q < Q) s[q]++;
			if (dn > today - 365) last++;
			else if (dn > today - 730) prev++;
		}
		return {
			kind,
			value,
			label: kind === 'type' ? typeLabel(value, l.lang) : sectorLabel(value, l.lang),
			series: s,
			total,
			delta: prev ? (last - prev) / prev : null
		};
	}

	const groups = $derived([
		{
			key: 'type',
			title: l.L('Por tipo', 'By type'),
			items: byType
				.filter((r) => r.label !== 'unknown' && r.label !== 'undetermined')
				.slice(0, 4)
				.map((r) => buildSeries('type', r.label))
		},
		{
			key: 'sector',
			title: l.L('Por sector', 'By sector'),
			items: bySector
				.filter((r) => r.label !== 'unknown' && r.label !== 'other')
				.slice(0, 4)
				.map((r) => buildSeries('sector', r.label))
		}
	]);
	const multMax = $derived(Math.max(1, ...groups.flatMap((g) => g.items.flatMap((it) => it.series))));
	const LEVELS = 8;
	const GAP = 2;
	const PITCH = 11;
	const litOf = (n: number) => (n ? Math.max(1, Math.round((n / multMax) * LEVELS)) : 0);

	let gw = $state(0);
	const perRow = $derived(gw >= 920 ? 4 : 2);
	const pad = $derived(gw >= 640 ? 18 : 12);
	const inner = $derived((gw - (perRow - 1) * 12) / perRow - pad * 2);
	const pitch = $derived(Math.max(5, Math.min(PITCH, Math.floor((inner + GAP) / Q))));
	const cell = $derived(Math.max(3, pitch - GAP));

	let hoverBar = $state<{ id: string; i: number } | null>(null);
	const isOn = (kind: string, value: string) => filter?.kind === kind && filter.value === value;
	const pick = (kind: 'type' | 'sector', value: string) => {
		filter = isOn(kind, value) ? null : { kind, value };
	};
</script>

<div class="explorer space-y-10">
	<!-- Weekly calendar -->
	<div>
		<FigureHead
			title={l.L('Calendario semana a semana', 'Week by week')}
			note={l.L('Un año por fila, un cuadro por semana. Elegir un tipo o un sector más abajo filtra este calendario.', 'One year per row, one cell per week. Picking a type or a sector below filters this calendar.')}
		/>

		<div class="mt-3 flex min-h-8 items-center gap-x-4 text-[13px] text-muted-foreground">
			<span class="shrink-0">
				<span class="tnum font-semibold text-foreground">{l.fmt(shown)}</span> {l.L('incidentes', 'incidents')} · {visible.at(-1)}–{visible[0]}
			</span>
			{#if filter}
				<button
					type="button"
					onclick={() => (filter = null)}
					class="inline-flex h-8 min-w-0 items-center gap-1.5 rounded-full bg-brand/10 px-3 text-[13px] font-medium text-foreground outline-none transition-colors hover:bg-brand/16 focus-visible:ring-2 focus-visible:ring-ring"
					aria-label={l.L(`Quitar filtro: ${filterName}`, `Clear filter: ${filterName}`)}
				>
					<span class="truncate">{filterName}</span>
					<X class="size-3.5 shrink-0 text-brand" aria-hidden="true" />
				</button>
			{/if}
			<!-- On a phone the active filter takes the place of the scale. -->
			<span class={['ml-auto flex shrink-0 items-center gap-1.5 text-xs', filter && 'max-sm:hidden']} aria-hidden="true">
				{l.L('Menos', 'Less')}
				{#each [0, 0.35, 0.55, 0.78, 1] as a (a)}
					<span class="size-3 rounded-[3px]" style="background: {a ? `color-mix(in oklch, var(--brand) ${a * 100}%, var(--cal-empty))` : 'var(--cal-empty)'}"></span>
				{/each}
				{l.L('Más', 'More')}
			</span>
		</div>

		<div bind:this={frame} class="relative mt-4" role="group" aria-label={l.L('Incidentes por semana y año', 'Incidents per week and year')}>
			<div class="hidden sm:block">
				<div class="cal-row text-[11px] text-muted-foreground" aria-hidden="true">
					<span></span>
					<span class="relative h-4">
						{#each monthTicks as tick (tick.m)}
							<span class="absolute" style="left: {tick.x}%">{tick.label}</span>
						{/each}
					</span>
					<span></span>
				</div>
				{#each visible as y (y)}
					<div class="cal-row mt-[3px]">
						<span class="tnum text-xs font-semibold {y === thisYear ? 'text-foreground' : 'text-muted-foreground'}">{y}</span>
						<span class="weeks">
							{#each rows.weeks.get(y)! as c (c.col)}
								{#if !c.inYear}
									<span></span>
								{:else}
									<a
										href={c.count ? incidentsHref(filter, y) : undefined}
										class="cell {c.count ? 'hot' : c.future ? 'future' : ''}"
										style="--a: {ramp(c.count, weekMax)}"
										aria-label={c.count ? `${weekLabel(c, y)}: ${c.count} ${l.L('incidentes', 'incidents')}` : undefined}
										aria-hidden={c.count ? undefined : 'true'}
										onmouseenter={(e) => c.count && show(e, c, y)}
										onmouseleave={() => (tip = null)}
										onfocus={(e) => c.count && show(e, c, y)}
										onblur={() => (tip = null)}
									></a>
								{/if}
							{/each}
						</span>
						<span class="tnum text-right text-xs font-semibold text-foreground">{totals.get(y) || ''}</span>
					</div>
				{/each}
			</div>

			<div class="sm:hidden">
				<div class="cal-row-m text-[10px] text-muted-foreground" aria-hidden="true">
					<span></span>
					{#each monthTicks as tick (tick.m)}<span class="text-center">{tick.label.slice(0, 1).toUpperCase()}</span>{/each}
					<span></span>
				</div>
				{#each visible as y (y)}
					<div class="cal-row-m mt-1">
						<span class="tnum text-[11px] font-semibold {y === thisYear ? 'text-foreground' : 'text-muted-foreground'}">{y}</span>
						{#each rows.months.get(y)! as n, m (m)}
							<a
								href={n ? incidentsHref(filter, y) : undefined}
								class="cell tnum flex items-center justify-center text-[11px] font-bold {n ? 'hot' : Date.UTC(y, m, 1) / 86_400_000 > today ? 'future' : ''} {ramp(n, monthMax) > 0.75 ? 'text-background' : ramp(n, monthMax) > 0.6 ? 'text-background dark:text-foreground' : 'text-foreground'}"
								style="--a: {ramp(n, monthMax)}"
								aria-label={n ? `${monthTicks[m].label} ${y}: ${n}` : undefined}
								aria-hidden={n ? undefined : 'true'}
							>{n || ''}</a>
						{/each}
						<span class="tnum text-right text-[11px] font-semibold text-foreground">{totals.get(y) || ''}</span>
					</div>
				{/each}
			</div>

			{#if tip}
				{@const list = tip.cell.items}
				<div
					class="pointer-events-none absolute z-20 w-64 rounded-lg bg-foreground px-3.5 py-3 text-background shadow-xl shadow-black/20"
					style="left: {Math.min(Math.max(tip.x, 128), tip.w - 128)}px; top: {tip.y}px; transform: translate(-50%, calc(-100% - 10px))"
				>
					<p class="text-xs font-medium opacity-75">{l.L('Semana del', 'Week of')} {weekLabel(tip.cell, tip.year)}</p>
					<p class="mt-0.5 text-sm font-bold">{tip.cell.count} {tip.cell.count === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}</p>
					<ul class="mt-2 space-y-1 border-t border-current/15 pt-2 text-xs leading-snug">
						{#each list.slice(0, 3) as it (it.id)}
							<li class="line-clamp-2">{it.title}</li>
						{/each}
						{#if list.length > 3}<li class="opacity-70">+{list.length - 3} {l.L('más', 'more')}</li>{/if}
					</ul>
				</div>
			{/if}
		</div>

		{#if older.length}
			<button
				type="button"
				onclick={() => (showOld = !showOld)}
				class="mt-3 tap min-h-8 rounded-md text-[13px] font-semibold text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring"
				aria-expanded={showOld}
			>
				{showOld
					? l.L(`Ocultar ${older.at(-1)}–${older[0]}`, `Hide ${older.at(-1)}–${older[0]}`)
					: l.L(`Mostrar ${older.at(-1)}–${older[0]}`, `Show ${older.at(-1)}–${older[0]}`)}
			</button>
		{/if}
	</div>

	<!-- Linked small multiples -->
	<div>
		<FigureHead
			title={l.L('Evolución anual por tipo y sector', 'Yearly change by type and sector')}
			note={l.L('Una columna por año, todas en la misma escala. El porcentaje compara los últimos 12 meses con los 12 anteriores.', 'One column per year, all on one scale. The percentage compares the last 12 months with the 12 before.')}
		/>

		<div bind:clientWidth={gw} class="mt-5 space-y-6">
			{#if gw > 0}
				{#each groups as g (g.key)}
					{#if g.items.length > 0}
						<p class="mb-2.5 text-sm font-semibold text-muted-foreground">{g.title}</p>
						<div class="grid gap-3 {perRow === 4 ? 'grid-cols-4' : 'grid-cols-2'}">
							{#each g.items as it (it.value)}
								{@const id = `${it.kind}:${it.value}`}
								{@const on = isOn(it.kind, it.value)}
								{@const h = hoverBar?.id === id ? hoverBar.i : null}
								<button
									type="button"
									onclick={() => pick(it.kind, it.value)}
									aria-pressed={on}
									class="card relative flex min-w-0 flex-col rounded-xl text-left outline-none transition-[border-color,background-color,opacity] duration-150 ease-[var(--ease-out)] focus-visible:z-10 focus-visible:ring-2 focus-visible:ring-ring {on ? 'on' : filter ? 'dim' : ''}"
									style="padding: {pad}px"
								>
									<span class="flex min-h-[2.6em] items-start gap-2.5 text-[13.5px] leading-tight font-semibold text-foreground">
										{#if it.kind === 'type'}<span class="hidden shrink-0 sm:block"><TypeGlyph type={it.value} class="w-6 text-brand" /></span>{/if}
										<span class="min-w-0 break-words hyphens-auto">{it.label}</span>
									</span>
									<span class="mt-2.5 flex items-baseline justify-between gap-2">
										<span class="figure-num tnum text-2xl font-bold tracking-tight text-foreground sm:text-3xl">{l.fmt(it.total)}</span>
										{#if it.delta != null}
											<span class="tnum shrink-0 rounded-[3px] px-1.5 py-0.5 text-xs font-semibold {it.delta > 0 ? 'bg-brand/12 text-brand' : 'bg-muted text-muted-foreground'}">
												{it.delta > 0 ? '↑' : it.delta < 0 ? '↓' : ''}{pct(Math.abs(it.delta))}
											</span>
										{/if}
									</span>
									<!-- svelte-ignore a11y_no_static_element_interactions -->
									<span
										class="relative mt-4 block"
										style="width: {Q * pitch - GAP}px; height: {LEVELS * pitch - GAP}px"
										aria-hidden="true"
										onpointermove={(e) => {
											const r = (e.currentTarget as HTMLElement).getBoundingClientRect();
											hoverBar = { id, i: Math.max(0, Math.min(Q - 1, Math.floor((e.clientX - r.left) / pitch))) };
										}}
										onpointerleave={() => (hoverBar = null)}
									>
										<svg width={Q * pitch - GAP} height={LEVELS * pitch - GAP} class="block overflow-visible">
											{#each it.series as n, i (i)}
												{@const lit = litOf(n)}
												{#each { length: LEVELS } as _, r (r)}
													{@const isLit = LEVELS - r <= lit}
													<rect
														x={i * pitch}
														y={r * pitch}
														width={cell}
														height={cell}
														rx="1.5"
														class="c {isLit ? 'lit' : ''} {h === i ? 'h' : h != null ? 'o' : ''}"
													/>
												{/each}
											{/each}
										</svg>
										{#if h != null}
											<span
												class="tnum pointer-events-none absolute -top-6 rounded-[4px] bg-foreground px-1.5 py-0.5 text-[10px] font-semibold whitespace-nowrap text-background {h > Q * 0.7 ? '-translate-x-full' : h < Q * 0.3 ? '' : '-translate-x-1/2'}"
												style="left: {h * pitch + cell / 2}px"
											>{qLabel(h)} · {it.series[h]}</span>
										{/if}
									</span>
									<span class="mt-1.5 flex text-xs text-muted-foreground" style="width: {Q * pitch - GAP}px" aria-hidden="true">
										<span class="flex-1">{qLabel(0)}</span><span>{qLabel(Q - 1)}</span>
									</span>
								</button>
							{/each}
						</div>
					{/if}
				{/each}
			{/if}
		</div>
	</div>
</div>

<style>
	.explorer {
		--cal-empty: color-mix(in oklch, var(--foreground) 7%, var(--background));
		--cell-empty: color-mix(in oklch, var(--foreground) 8%, var(--background));
	}
	.cal-row {
		display: grid;
		grid-template-columns: 2.75rem minmax(0, 1fr) 2.25rem;
		align-items: center;
		column-gap: 0.75rem;
	}
	.weeks {
		display: grid;
		grid-template-columns: repeat(54, minmax(0, 1fr));
		gap: 3px;
	}
	.cal-row-m {
		display: grid;
		grid-template-columns: 2.25rem repeat(12, minmax(0, 1fr)) 1.75rem;
		align-items: center;
		gap: 4px;
	}
	.cell {
		display: block;
		aspect-ratio: 1;
		border-radius: 3px;
		background: var(--cal-empty);
		transition:
			background-color 220ms ease-out,
			transform 150ms ease-out;
	}
	.cal-row-m .cell {
		display: flex;
	}
	.cell.future {
		background: transparent;
		box-shadow: inset 0 0 0 1px var(--border);
	}
	.cell.hot {
		background: color-mix(in oklch, var(--brand) calc(var(--a) * 100%), var(--cal-empty));
		outline: none;
	}
	.cell.hot:hover,
	.cell.hot:focus-visible {
		transform: scale(1.35);
		background: var(--foreground);
		position: relative;
		z-index: 1;
	}
	.card {
		border: 1px solid var(--border);
		transition:
			background-color 180ms ease-out,
			border-color 180ms ease-out,
			opacity 180ms ease-out;
	}
	.card:hover {
		background: color-mix(in oklch, var(--muted) 45%, var(--card));
	}
	.card.on {
		background: color-mix(in oklch, var(--brand) 7%, var(--card));
		border-color: var(--brand);
	}
	.card.dim {
		opacity: 0.5;
	}
	.card.dim:hover {
		opacity: 1;
	}
	.c {
		fill: var(--cell-empty);
		transition: opacity 140ms ease-out;
	}
	.c.lit {
		fill: var(--brand);
	}
	.c.o {
		opacity: 0.45;
	}
	.c.h.lit {
		fill: var(--foreground);
	}
</style>
