<script lang="ts">
	import { getContext, onMount } from 'svelte';
	import { MediaQuery } from 'svelte/reactivity';
	import { goto, onNavigate } from '$app/navigation';
	import { navigating, page } from '$app/state';
	import { ArrowDownToLine, BookOpen, SlidersHorizontal } from '@lucide/svelte';

	import { copy, formatNumber } from '$lib/i18n';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import * as Dialog from '$lib/components/ui/dialog/index.js';
	import * as Drawer from '$lib/components/ui/drawer/index.js';
	import EmptyState from '$lib/components/registry/EmptyState.svelte';
	import FilterChips from '$lib/components/registry/FilterChips.svelte';
	import PageHeader from '$lib/components/registry/PageHeader.svelte';
	import SectionNav from '$lib/components/registry/SectionNav.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { createBreadcrumbJsonLd, localeFor, localizedPath } from '$lib/seo';
	import Chapter from './Chapter.svelte';
	import DateRangeFilter from './DateRangeFilter.svelte';
	import { facetGroups } from './facets';
	import FigureDialog, { type Expanded } from './FigureDialog.svelte';
	import { figuresOf } from './figures';
	import FigureView from './FigureView.svelte';
	import FilterPanel from './FilterPanel.svelte';
	import { monthsOf, peaksOf } from './findings';
	import type { FigureName } from './names';
	import { chipsOf, countOf, EVERYTHING, paramsOf, periodOf, selectionOf, type Selection } from './selection';
	import { holdFrames, releaseFrames } from './steady';

	let { data } = $props();
	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const es = $derived(lang === 'es');
	const L = (spanish: string, english: string) => (es ? spanish : english);
	const fmt = (n: number) => formatNumber(n, lang);
	const total = $derived(data.summary.total_incidents);
	const drawn = $derived(figuresOf(data, lang));
	const { figures: shared, findings, split } = $derived(drawn);

	const t = $derived({
		title: L('Estadísticas del registro', 'Registry statistics'),
		filters: L('Filtros', 'Filters'),
		clearFilters: L('Limpiar filtros', 'Clear filters'),
		period: L('Periodo', 'Period')
	});

	// ── Filters: in the URL, so the server counts again and a view can be shared ──
	const selection = $derived(selectionOf(data.filters));
	const activeFilterCount = $derived(countOf(selection));
	const groups = $derived(facetGroups(data.filterOptions, lang));
	const chips = $derived(chipsOf(selection, groups, lang).map(({ key, label, left }) => ({ key, label, remove: () => select(left) })));
	let filtersOpen = $state(false);

	const select = (next: Selection) => goto(`?${paramsOf(next, lang)}`, { noScroll: true, keepFocus: true });
	const setPageRange = (from: string, to: string) => select({ ...selection, from, to });
	const clearPageFilters = () => select(EVERYTHING);

	let figures = $state<HTMLElement>();
	// Read from the click, not from the focus: Safari does not focus a clicked button.
	let pressed: Element | null = null;
	function notePressed({ target }: MouseEvent) {
		pressed = target instanceof Element ? target.closest('button') : null;
	}
	onNavigate(({ from, to, type }) => {
		const refilters = to?.route.id === from?.route.id && to?.url.searchParams.get('lang') === from?.url.searchParams.get('lang');
		// Going back restores its own scroll position.
		if (figures && refilters && type !== 'popstate') return holdFrames(figures, pressed);
	});
	const refreshing = $derived(navigating.to?.route.id === '/estadisticas');

	const chapters = $derived([
		{ id: 'cuando', label: L('Cuándo', 'When') },
		{ id: 'tipos', label: L('Qué', 'What') },
		{ id: 'afectados', label: L('A quién', 'To whom') },
		{ id: 'actores', label: L('Quién', 'By whom') },
		{ id: 'evidencia', label: L('Evidencia', 'Evidence') },
		{ id: 'respuesta', label: L('Respuesta', 'Response') },
		{ id: 'fuentes', label: L('Fuentes', 'Sources') },
		{ id: 'tecnico', label: L('Detalle técnico', 'Technical detail') }
	]);

	// ── A figure on its own, with filters that the page does not follow ──
	let expanded = $state.raw<Expanded>();
	let expandedOpen = $state(false);
	function expand(figure: Expanded) {
		expanded = figure;
		expandedOpen = true;
	}
	function setExpandedOpen(open: boolean) {
		expandedOpen = open;
		// The link that led to the figure has done its part: a reload stays on the page.
		if (!open && data.chart) goto(`?${paramsOf(EVERYTHING, lang)}`, { replaceState: true, noScroll: true, keepFocus: true });
	}
	// A shared link opens its figure, and leaves the page at it once closed.
	onMount(() => {
		if (!data.chart) return;
		const { name, view, filters } = data.chart;
		document.getElementById(`figura-${name}`)?.scrollIntoView({ behavior: 'instant', block: 'start' });
		expand({ name, view, selection: selectionOf(filters) });
	});

	const isDesktop = new MediaQuery('(min-width: 768px)');

	const headTitle = $derived(`${data.chart ? `${shared[data.chart.name].title} | ` : ''}${t.title} | RegistroCiberVE`);
	const headDescription = $derived.by(() => {
		if (!data.chart) return L('Estadísticas sobre incidentes, fuentes e impacto en RegistroCiberVE.', 'Statistics on incidents, sources, and impact in RegistroCiberVE.');
		const period = periodOf(selectionOf(data.chart.filters), lang);
		return L(
			`${shared[data.chart.name].title}. ${period}. Datos del registro de incidentes de ciberseguridad en Venezuela.`,
			`${shared[data.chart.name].title}. ${period}. Data from RegistroCiberVE's cybersecurity incident registry.`
		);
	});
	const structuredData = $derived(
		createBreadcrumbJsonLd(page.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: t.title, path: '/estadisticas' }
		])
	);
</script>

<SeoHead
	title={headTitle}
	description={headDescription}
	canonicalPath="/estadisticas"
	socialPath={data.chart ? `${page.url.pathname}${page.url.search}` : '/estadisticas'}
	locale={localeFor(lang)}
	{structuredData}
/>

<!-- What the chapter already answers is not said again over its figure. -->
{#snippet figure(name: FigureName, finding?: string)}
	{#if !shared[name].empty}
		<FigureView {name} {drawn} {selection} {finding} onselect={select} onexpand={(view) => expand({ name, selection, view })} />
	{/if}
{/snippet}

<main class="bg-background pb-12 text-foreground">
	<PageHeader title={t.title}>
		{#if total}
			<p class="summary">
				{#each findings.summary() as { text, href }, i (i)}{#if href}<a {href}>{text}</a>{:else}{text}{/if}{/each}
			</p>
		{/if}
	</PageHeader>

	<!-- Straight in the page: inside a wrapper it would have nothing to stick along. -->
	<div class="h-8 sm:h-10"></div>
	<SectionNav sections={chapters} label={L('Secciones de la página', 'Page sections')}>
		<div class="hidden lg:block"><DateRangeFilter from={selection.from} to={selection.to} {lang} onchange={setPageRange} /></div>
		<button
			type="button"
			class={[
				'tap inline-flex h-9 items-center gap-2 rounded-lg border px-3 text-sm font-medium outline-none transition-colors duration-150 hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring',
				activeFilterCount ? 'border-brand/50 bg-brand/8' : 'border-input'
			]}
			aria-haspopup="dialog"
			onclick={() => (filtersOpen = true)}
		>
			<SlidersHorizontal class="size-4" aria-hidden="true" />
			{t.filters}
			<!-- The slot is always there, so the count never pushes the date range. -->
			<span class={['tnum -mr-1 flex size-5 items-center justify-center rounded-full bg-primary text-[11px] font-semibold text-primary-foreground', !activeFilterCount && 'invisible']}>{activeFilterCount}</span>
		</button>
	</SectionNav>

	<!-- svelte-ignore a11y_click_events_have_key_events, a11y_no_static_element_interactions -->
	<div bind:this={figures} onclickcapture={notePressed} {@attach releaseFrames} class={['mx-auto max-w-6xl px-5 transition-opacity duration-200 sm:px-6', refreshing && 'opacity-50']} aria-busy={refreshing}>
		<div class="min-h-13 pt-4"><FilterChips {chips} onclear={clearPageFilters} /></div>

		{#if total === 0}
			<div class="mt-10">
				<EmptyState title={L('Ningún incidente cumple estos filtros', 'No incident matches these filters')}>
					<button type="button" class="tap inline-flex h-9 items-center rounded-lg bg-primary px-3.5 text-sm font-semibold text-primary-foreground outline-none transition-transform active:scale-[0.98] focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background" onclick={clearPageFilters}>{t.clearFilters}</button>
				</EmptyState>
			</div>
		{:else}
			<div>
				<Chapter id="cuando" wide question={L('¿Cuándo ocurrieron?', 'When did they happen?')} answer={findings.activity()} note={shared.activity.caveat}>
					{@render figure('activity')}
					<!-- Up to two years, the figure above already goes month by month. -->
					{#if monthsOf(data).length > 24 && peaksOf(data).length}{@render figure('peaks')}{/if}
				</Chapter>

				<Chapter id="tipos" wide question={L('¿Qué pasó?', 'What happened?')} answer={findings.types()}>
					{@render figure('types', '')}
				</Chapter>

				<Chapter id="afectados" wide question={L('¿A quién afectaron?', 'Who was affected?')} answer={findings.targets()}>
					{@render figure('sectors', findings.sectorTime())}
					{@render figure('sides')}
					{@render figure('victims')}
				</Chapter>

				<Chapter id="actores" wide question={L('¿Quién está detrás?', 'Who is behind them?')} answer={findings.actors()} note={shared.sankey.caveat}>
					{@render figure('sankey', '')}
					{#if split.rows.length}
						<div class="grid gap-12 lg:grid-cols-2 lg:gap-16">
							{@render figure('turn')}
							{@render figure('actorTypes')}
						</div>
					{/if}
					{@render figure('actors')}
				</Chapter>

				<Chapter id="evidencia" wide question={L('¿Qué tan seguro es?', 'How certain is it?')} answer={findings.evidence()}>
					{@render figure('evidenceLevels', '')}
					{@render figure('levelYears')}
					{@render figure('theft')}
					{@render figure('volume')}
				</Chapter>

				<Chapter id="respuesta" question={L('¿Respondieron los afectados?', 'Did those affected respond?')} answer={findings.response()} note={shared.response.caveat}>
					{@render figure('responseTypes', '')}
					{@render figure('response')}
				</Chapter>

				<Chapter id="fuentes" question={L('¿Cómo lo sabemos?', 'How do we know?')} answer={findings.sources()}>
					{@render figure('sourceMix', '')}
					{@render figure('sourceYears')}
				</Chapter>

				<Chapter id="tecnico" question={L('Detalle técnico', 'Technical detail')} answer={findings.technical()} note={shared.techniques.caveat}>
					{@render figure('assets')}
					{@render figure('techniques', '')}
				</Chapter>
			</div>
			<section class="research">
				<h2>{L('Para investigar con estos datos', 'To research with this data')}</h2>
				<p>
					{L('Cada gráfico descarga su tabla en CSV, con los filtros puestos, desde el botón de compartir.', 'Each chart downloads its table as CSV, with the filters applied, from its share button.')}
				</p>
				<ul>
					{#each copy(lang).about.exportsItems as item (item.href)}
						<li><a href={item.href} data-sveltekit-reload><ArrowDownToLine class="size-4" aria-hidden="true" />{item.label}</a></li>
					{/each}
					<li><a href={localizedPath('/acerca', lang)}><BookOpen class="size-4" aria-hidden="true" />{L('Cómo se clasifica cada incidente', 'How each incident is classified')}</a></li>
				</ul>
			</section>
		{/if}
	</div>
</main>

{#snippet filterPanel()}
	<div class="space-y-6">
		<div class="lg:hidden">
			<h3 class="mb-2.5 text-sm font-semibold text-foreground">{t.period}</h3>
			<DateRangeFilter from={selection.from} to={selection.to} {lang} onchange={setPageRange} />
		</div>
		<FilterPanel {groups} {selection} onselect={select} />
	</div>
{/snippet}
{#snippet filterFooter()}
	<div class="flex items-center justify-between gap-3">
		<button type="button" class="tap h-9 rounded-lg px-2 text-sm font-semibold text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring disabled:invisible" disabled={!activeFilterCount} onclick={clearPageFilters}>{t.clearFilters}</button>
		<button type="button" class="tap h-9 rounded-lg bg-primary px-3.5 text-sm font-semibold text-primary-foreground outline-none transition-transform active:scale-[0.98] focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-popover" aria-live="polite" onclick={() => (filtersOpen = false)}>
			{L(`Ver ${fmt(total)} ${total === 1 ? 'incidente' : 'incidentes'}`, `See ${fmt(total)} ${total === 1 ? 'incident' : 'incidents'}`)}
		</button>
	</div>
{/snippet}

{#if expanded}
	{#key expanded}
		<FigureDialog start={expanded} page={{ drawn, selection }} bind:open={() => expandedOpen, setExpandedOpen} />
	{/key}
{/if}

{#if isDesktop.current}
	<Dialog.Root bind:open={filtersOpen}>
		<Dialog.Content class="flex max-h-[88svh] flex-col gap-5 sm:max-w-2xl">
			<Dialog.Header><Dialog.Title class="text-xl font-bold tracking-[-0.025em]">{t.filters}</Dialog.Title></Dialog.Header>
			<div class="-mx-3 min-h-0 overflow-y-auto overscroll-contain px-3 py-1">{@render filterPanel()}</div>
			<div class="border-t border-border pt-4">{@render filterFooter()}</div>
		</Dialog.Content>
	</Dialog.Root>
{:else}
	<Drawer.Root bind:open={filtersOpen}>
		<Drawer.Content>
			<Drawer.Header class="text-left!"><Drawer.Title class="text-xl font-bold tracking-[-0.025em]">{t.filters}</Drawer.Title></Drawer.Header>
			<div class="min-h-0 overflow-y-auto overscroll-contain px-4 pb-5">{@render filterPanel()}</div>
			<div class="border-t border-border px-4 pt-3 pb-[max(0.75rem,env(safe-area-inset-bottom))]">{@render filterFooter()}</div>
		</Drawer.Content>
	</Drawer.Root>
{/if}

<style>
	/* The page in one breath, large enough to be read before anything else. */
	.summary {
		margin-top: 1.75rem;
		max-width: 46ch;
		font-size: clamp(1.25rem, 2.6vw, 1.875rem);
		font-weight: 500;
		line-height: 1.35;
		letter-spacing: -0.025em;
		color: var(--muted-foreground);
		text-wrap: pretty;
	}
	.summary a {
		border-radius: 4px;
		font-weight: 700;
		color: var(--foreground);
		text-decoration: underline;
		text-decoration-color: color-mix(in oklch, var(--brand) 55%, transparent);
		text-decoration-thickness: 2px;
		text-underline-offset: 0.2em;
		outline: none;
		transition: text-decoration-color 150ms ease;
	}
	.summary a:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.research {
		padding-block: 2.5rem 2rem;
	}
	.research h2 {
		font-size: 1.375rem;
		font-weight: 700;
		letter-spacing: -0.03em;
	}
	.research p {
		margin-top: 0.6rem;
		max-width: 62ch;
		font-size: 0.9375rem;
		line-height: 1.55;
		color: var(--muted-foreground);
		text-wrap: pretty;
	}
	.research ul {
		display: flex;
		flex-wrap: wrap;
		gap: 0.25rem 1.75rem;
		margin-top: 1rem;
	}
	.research a {
		display: inline-flex;
		min-height: 2.25rem;
		align-items: center;
		gap: 0.5rem;
		border-radius: 6px;
		font-size: 0.9375rem;
		font-weight: 600;
		color: var(--brand);
		outline: none;
	}
	.research a:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.summary a:hover {
			text-decoration-color: var(--brand);
		}
		.research a:hover {
			text-decoration: underline;
			text-underline-offset: 0.2em;
		}
	}
</style>
