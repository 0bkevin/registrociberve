<script lang="ts">
	import { getContext, onMount } from 'svelte';
	import { MediaQuery } from 'svelte/reactivity';
	import { goto, onNavigate } from '$app/navigation';
	import { navigating, page } from '$app/state';
	import { ArrowDownToLine, BookOpen, ExternalLink, SlidersHorizontal } from '@lucide/svelte';

	import { copy, formatNumber } from '$lib/i18n';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { ATTACK_VERSION, attackTechniqueUrl } from '$lib/taxonomy/crosswalks';
	import * as Dialog from '$lib/components/ui/dialog/index.js';
	import * as Drawer from '$lib/components/ui/drawer/index.js';
	import type { ChartFilterMeta, Row } from '$lib/components/charts/statsOptions';
	import EmptyState from '$lib/components/registry/EmptyState.svelte';
	import FilterChips from '$lib/components/registry/FilterChips.svelte';
	import FilterMenu from '$lib/components/registry/FilterMenu.svelte';
	import PageHeader from '$lib/components/registry/PageHeader.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { createBreadcrumbJsonLd, localeFor, localizedPath } from '$lib/seo';
	import Chapter from './Chapter.svelte';
	import DateRangeFilter from './DateRangeFilter.svelte';
	import { drawFigure, readTokens } from './drawFigure';
	import EvidenceBars from './EvidenceBars.svelte';
	import { FILTER_KEYS, facetGroups, facetParams, isFacetParam, looseLabel, type FacetParam } from './facets';
	import { by, csvOf, figuresOf, flowLabel, type Figure } from './figures';
	import FigureHead from './FigureHead.svelte';
	import { ENOUGH, monthsOf, peaksOf, STATE_ORGS } from './findings';
	import FlowBands from './FlowBands.svelte';
	import LevelYears from './LevelYears.svelte';
	import MonthField from './MonthField.svelte';
	import MonthPeaks from './MonthPeaks.svelte';
	import RankBars from './RankBars.svelte';
	import SectionBar from './SectionBar.svelte';
	import { composeShareImage } from './shareImage';
	import ShareMenu from './ShareMenu.svelte';
	import SourceLines from './SourceLines.svelte';
	import SplitBars from './SplitBars.svelte';
	import { firstRows, holdFrames, releaseFrames, steadyRows } from './steady';
	import TheftClaims from './TheftClaims.svelte';
	import Timelines from './Timelines.svelte';
	import YearGrid from './YearGrid.svelte';
	import YearTurn from './YearTurn.svelte';

	let { data } = $props();
	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const es = $derived(lang === 'es');
	const L = (spanish: string, english: string) => (es ? spanish : english);
	const fmt = (n: number) => formatNumber(n, lang);
	const total = $derived(data.summary.total_incidents);
	const { figures: shared, findings, rows, split, sides, trend } = $derived(figuresOf(data, lang));
	const theft = $derived(findings.theft());

	const t = $derived({
		title: L('Estadísticas del registro', 'Registry statistics'),
		filters: L('Filtros', 'Filters'),
		clearFilters: L('Limpiar filtros', 'Clear filters'),
		period: L('Periodo', 'Period')
	});

	// ── Filters: in the URL, so the server counts again and a view can be shared ──
	const pageFrom = $derived(data.filters.range?.from === '1970-01-01' ? '' : (data.filters.range?.from ?? ''));
	const pageTo = $derived(data.filters.range?.to === '2100-12-31' ? '' : (data.filters.range?.to ?? ''));
	const listParam = (name: FacetParam): string[] => data.filters[FILTER_KEYS[name]];
	const activeFilterCount = $derived(facetParams.reduce((n, name) => n + listParam(name).length, 0) + (pageFrom || pageTo ? 1 : 0));
	const groups = $derived(facetGroups(data.filterOptions, lang));
	let filtersOpen = $state(false);

	function queryParamsFor(from: string, to: string) {
		const params = new URLSearchParams(page.url.searchParams);
		params.set('lang', lang);
		params.delete('chart');
		params.delete('verification');
		if (from) params.set('from', from);
		else params.delete('from');
		if (to) params.set('to', to);
		else params.delete('to');
		return params;
	}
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
	const navigateWith = (params: URLSearchParams) => goto(`?${params}`, { noScroll: true, keepFocus: true });
	const setPageRange = (from: string, to: string) => navigateWith(queryParamsFor(from, to));
	function setPageList(name: FacetParam, values: string[]) {
		const params = queryParamsFor(pageFrom, pageTo);
		if (values.length) params.set(name, values.join(','));
		else params.delete(name);
		navigateWith(params);
	}
	function clearPageFilters() {
		const params = queryParamsFor('', '');
		for (const name of facetParams) params.delete(name);
		navigateWith(params);
	}
	function applyFilters(filter: ChartFilterMeta) {
		const params = queryParamsFor(filter.range?.from ?? pageFrom, filter.range?.to ?? pageTo);
		for (const { param, values } of filter.filters ?? []) {
			if (values.length) params.set(param, values.join(','));
			else params.delete(param);
		}
		navigateWith(params);
	}
	/** A row stays marked while it is what the page is filtered by. */
	const isOn = (row: Row) => {
		const filters = row.filter?.filters ?? [];
		return (
			filters.length > 0 &&
			filters.every(({ param, values }) => {
				const active = isFacetParam(param) ? listParam(param) : [];
				return active.length === values.length && values.every((v) => active.includes(v));
			})
		);
	};
	function pickRow(row: Row) {
		if (!row.filter) return;
		applyFilters(isOn(row) ? { filters: row.filter.filters?.map(({ param }) => ({ param, values: [] })) } : row.filter);
	}
	const pickRange = (from: string, to: string) => applyFilters({ range: { from, to } });
	const refreshing = $derived(navigating.to?.route.id === '/estadisticas');

	const rangeLabel = $derived.by(() => {
		const format = new Intl.DateTimeFormat(es ? 'es-VE' : 'en-US', { day: 'numeric', month: 'short', year: 'numeric' });
		const day = (s: string) => format.format(new Date(`${s}T00:00:00`));
		if (pageFrom && pageTo) return `${day(pageFrom)} – ${day(pageTo)}`;
		if (pageFrom) return `${L('Desde', 'From')} ${day(pageFrom)}`;
		if (pageTo) return `${L('Hasta', 'Until')} ${day(pageTo)}`;
		return L('Todo el registro', 'All time');
	});
	const chips = $derived([
		...(pageFrom || pageTo ? [{ key: 'range', label: rangeLabel, remove: () => setPageRange('', '') }] : []),
		...facetParams.flatMap((param) => {
			const facet = groups.flatMap((group) => group.facets).find((f) => f.param === param);
			const name = facet?.label ?? (param === 'publisher' ? L('Publicador', 'Publisher') : L('Dato expuesto', 'Exposed data'));
			return listParam(param).map((value) => ({
				key: `${param}:${value}`,
				label: `${name}: ${facet?.options.find((option) => option.value === value)?.label ?? looseLabel(param, value, lang)}`,
				remove: () => setPageList(param, listParam(param).filter((v) => v !== value))
			}));
		})
	]);

	type Technique = (typeof data.topAttackTechniques)[number];
	const steadyTechniques = steadyRows<Technique>((row) => row.attack_id, (row) => ({ ...row, count: 0 }));
	const techniqueRow = (row: Technique): Row => ({ label: row.attack_name, value: row.count, filter: by('technique', row.attack_id) });
	const techniques = $derived(firstRows(steadyTechniques(data.topAttackTechniques, (row) => isOn(techniqueRow(row))).rows, 8, (row) => isOn(techniqueRow(row))));

	const otherActors = $derived({
		unknown: data.byActorType.filter((r) => r.actor_type === 'unknown').reduce((n, r) => n + r.count, 0),
		state: data.byActorType.filter((r) => r.actor_type === 'state_linked').reduce((n, r) => n + r.count, 0)
	});
	const actorNote = $derived(
		data.attribution.self_claimed
			? L(
					`Atribuir es difícil: en ${fmt(data.attribution.self_claimed)} de los ${fmt(data.attribution.with_actor)} incidentes con un actor señalado, la base es lo que el propio actor afirmó.`,
					`Attribution is hard: in ${fmt(data.attribution.self_claimed)} of the ${fmt(data.attribution.with_actor)} incidents with a named actor, the basis is the actor’s own claim.`
				)
			: ''
	);
	const quarterNote = $derived(L('Cada círculo es un trimestre: cuanto más grande, más incidentes.', 'Each circle is a quarter: the larger, the more incidents.'));
	const turnNote = $derived(
		otherActors.unknown || otherActors.state
			? L(
					`No incluye a los actores de tipo desconocido (${fmt(otherActors.unknown)} incidentes) ni a los vinculados a un Estado (${fmt(otherActors.state)}).`,
					`It leaves out actors of unknown type (${fmt(otherActors.unknown)} incidents) and state-linked ones (${fmt(otherActors.state)}).`
				)
			: ''
	);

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

	// ── Sharing: a link to the figure with its filters, or its image ──
	type FigureKey = keyof typeof shared;
	const isFigure = (key: string | null): key is FigureKey => key !== null && key in shared;

	function linkTo(key: FigureKey) {
		const params = queryParamsFor(pageFrom, pageTo);
		params.set('chart', key);
		return `${page.url.origin}/estadisticas?${params}`;
	}
	async function copyImage(key: FigureKey, { title, imageTitle = title, finding, option }: Figure) {
		if (!option) return;
		const tokens = readTokens();
		const blob = await composeShareImage({
			chartDataUrl: await drawFigure(option(tokens), lang),
			title: imageTitle,
			rangeLabel,
			footnote: `${finding ? `${finding} ` : ''}${L('Incidentes de ciberseguridad en Venezuela. El código abre este gráfico con sus filtros.', 'Cybersecurity incidents in Venezuela. The code opens this chart with its filters.')}`,
			url: linkTo(key),
			tokens: { ...tokens, background: getComputedStyle(document.documentElement).getPropertyValue('--background').trim() }
		});
		// Clipboard first; if the browser refuses image writes, download instead.
		try {
			await navigator.clipboard.write([new ClipboardItem({ 'image/png': blob })]);
		} catch {
			save(blob, `registrociberve-${key}.png`);
		}
	}
	function save(blob: Blob, name: string) {
		const a = document.createElement('a');
		a.href = URL.createObjectURL(blob);
		a.download = name;
		a.click();
		URL.revokeObjectURL(a.href);
	}
	// The mark at the start tells spreadsheets that the accents are UTF-8.
	const saveData = (key: FigureKey, { table }: Figure) => save(new Blob(['\ufeff', csvOf(table())], { type: 'text/csv;charset=utf-8' }), `registrociberve-${key}.csv`);
	const sharedKey = $derived.by(() => {
		const key = page.url.searchParams.get('chart');
		return isFigure(key) ? key : null;
	});
	// A shared link opens the page at its figure.
	onMount(() => {
		if (sharedKey) document.getElementById(`figura-${sharedKey}`)?.scrollIntoView({ behavior: 'instant', block: 'start' });
	});

	const isDesktop = new MediaQuery('(min-width: 768px)');

	const headTitle = $derived(`${sharedKey ? `${shared[sharedKey].title} | ` : ''}${t.title} | RegistroCiberVE`);
	const headDescription = $derived(
		sharedKey
			? L(
					`${shared[sharedKey].title}. ${rangeLabel}. Datos del registro de incidentes de ciberseguridad en Venezuela.`,
					`${shared[sharedKey].title}. ${rangeLabel}. Data from RegistroCiberVE's cybersecurity incident registry.`
				)
			: L('Estadísticas sobre incidentes, fuentes e impacto en RegistroCiberVE.', 'Statistics on incidents, sources, and impact in RegistroCiberVE.')
	);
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
	socialPath={sharedKey ? `${page.url.pathname}${page.url.search}` : '/estadisticas'}
	locale={localeFor(lang)}
	{structuredData}
/>

{#snippet share(key: FigureKey)}
	{@const figure: Figure = shared[key]}
	<ShareMenu {lang} onCopyLink={() => navigator.clipboard.writeText(linkTo(key))} onCopyImage={figure.option ? () => copyImage(key, figure) : undefined} onDownload={() => saveData(key, figure)} />
{/snippet}

<!-- The sentence that already answers the chapter is not said again over its figure. -->
{#snippet head(key: FigureKey, note = '', finding = '')}
	<div class="mb-5">
		{#snippet actions()}{@render share(key)}{/snippet}
		<FigureHead title={shared[key].title} {finding} {note} {actions} />
	</div>
{/snippet}

<main class="bg-background pb-12 text-foreground">
	<PageHeader title={t.title}>
		{#if total}
			<p class="summary">
				{#each findings.summary() as { text, href }, i (i)}{#if href}<a {href}>{text}</a>{:else}{text}{/if}{/each}
			</p>
		{/if}
	</PageHeader>

	<div class="mt-8 sm:mt-10">
		<SectionBar sections={chapters}>
			<div class="hidden lg:block"><DateRangeFilter from={pageFrom} to={pageTo} {lang} onchange={setPageRange} /></div>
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
		</SectionBar>
	</div>

	<!-- svelte-ignore a11y_click_events_have_key_events, a11y_no_static_element_interactions -->
	<div bind:this={figures} onclickcapture={notePressed} {@attach releaseFrames} class={['mx-auto max-w-6xl px-5 transition-opacity duration-200 sm:px-6', refreshing && 'opacity-50']} aria-busy={refreshing}>
		<div class="min-h-13 pt-4"><FilterChips {chips} onclear={clearPageFilters} /></div>

		{#if total === 0}
			<div class="mt-10">
				<EmptyState
					title={L('Ningún incidente cumple estos filtros', 'No incident matches these filters')}
					body={L('Quita alguno de los filtros o amplía el periodo para volver a ver las estadísticas.', 'Remove one of the filters or widen the period to see the statistics again.')}
				>
					<button type="button" class="tap inline-flex h-9 items-center rounded-lg bg-primary px-3.5 text-sm font-semibold text-primary-foreground outline-none transition-transform active:scale-[0.98] focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background" onclick={clearPageFilters}>{t.clearFilters}</button>
				</EmptyState>
			</div>
		{:else}
			<div>
				<Chapter
					id="cuando"
					wide
					question={L('¿Cuándo ocurrieron?', 'When did they happen?')}
					answer={findings.activity()}
					note={L(
						'El registro solo recoge lo que se hace público. Más registros en un año no significa necesariamente más ataques.',
						'The registry only holds what becomes public. More records in a year do not necessarily mean more attacks.'
					)}
				>
					<div id="figura-activity">
						{#snippet activityActions()}{@render share('activity')}{/snippet}
						<MonthField incidents={data.incidents} actions={activityActions} onpick={pickRange} />
					</div>
					{#if monthsOf(data).length > 24 && peaksOf(data).length}
						<figure id="figura-peaks" data-frame>
							{@render head('peaks', '', findings.peaks())}
							<MonthPeaks {data} onpick={pickRange} />
						</figure>
					{/if}
				</Chapter>

				<Chapter id="tipos" wide question={L('¿Qué pasó?', 'What happened?')} answer={findings.types()}>
					<figure id="figura-types">
						{@render head('types')}
						<YearGrid rows={rows.types} param="type" {total} active={listParam('type')} onpick={applyFilters} />
					</figure>
				</Chapter>

				<Chapter id="afectados" wide question={L('¿A quién afectaron?', 'Who was affected?')} answer={findings.targets()}>
					<figure id="figura-sectors">
						{@render head('sectors', '', findings.sectorTime())}
						<YearGrid rows={rows.sectors} param="sector" {total} active={listParam('sector')} onpick={applyFilters} />
					</figure>
					{#if sides.left || sides.right}
						<figure id="figura-sides" class="beside">
							{@render head('sides', '', findings.sides())}
							<SplitBars
								split={sides}
								heads={{
									left: { name: L('Estado', 'State'), hint: L('Organismos y empresas públicas', 'Public bodies and companies'), filter: { param: 'org', values: STATE_ORGS } },
									right: { name: L('Empresas', 'Companies'), hint: L('Privadas', 'Private'), filter: { param: 'org', values: ['private'] } }
								}}
								onpick={applyFilters}
							/>
						</figure>
					{/if}
					{#if rows.victims.length}
						<figure id="figura-victims" data-frame>
							{@render head('victims', quarterNote, findings.repeats())}
							<Timelines rows={rows.victims} limit={8} {isOn} onpick={pickRow} />
						</figure>
					{/if}
				</Chapter>

				<Chapter id="actores" wide question={L('¿Quién está detrás?', 'Who is behind them?')} answer={findings.actors()} note={actorNote}>
					<figure id="figura-sankey" data-frame>
						{@render head('sankey')}
						<FlowBands {data} label={(dim, key, view) => flowLabel(dim, key, view, lang)} onpick={applyFilters} />
					</figure>
					{#if split.rows.length}
						<div class="grid gap-12 lg:grid-cols-2 lg:gap-16">
							<figure id="figura-turn">
								{@render head('turn', turnNote, findings.turn())}
								<YearTurn {data} onpick={applyFilters} />
							</figure>
							<figure id="figura-actorTypes">
								{@render head('actorTypes')}
								<SplitBars
									{split}
									heads={{
										left: { name: L('Criminales', 'Criminals'), hint: L('Buscan dinero', 'After money'), filter: { param: 'actor_type', values: ['criminal'] } },
										right: { name: L('Hacktivistas', 'Hacktivists'), hint: L('Defienden una causa', 'Defending a cause'), filter: { param: 'actor_type', values: ['hacktivist'] } }
									}}
									onpick={applyFilters}
								/>
							</figure>
						</div>
					{/if}
					{#if rows.actors.length}
						<figure id="figura-actors" data-frame>
							{@render head('actors', quarterNote, findings.newcomers())}
							<Timelines rows={rows.actors} limit={8} {isOn} onpick={pickRow} />
						</figure>
					{/if}
				</Chapter>

				<Chapter id="evidencia" wide question={L('¿Qué tan seguro es?', 'How certain is it?')} answer={findings.evidence()}>
					<figure id="figura-evidenceLevels" data-frame>
						{@render head('evidenceLevels')}
						<EvidenceBars {data} {isOn} onpick={applyFilters} />
					</figure>
					<figure id="figura-levelYears">
						{@render head('levelYears', L('Un incidente reciente todavía puede confirmarse más adelante.', 'A recent incident may still be confirmed later on.'), findings.levelTrend())}
						<LevelYears {data} onpick={pickRange} />
					</figure>
					{#if theft.claims}
						<div id="figura-theft" data-frame>
							{#snippet theftActions()}{@render share('theft')}{/snippet}
							<TheftClaims {...theft} actions={theftActions} />
						</div>
					{/if}
				</Chapter>

				<Chapter
					id="respuesta"
					question={L('¿Respondieron los afectados?', 'Did those affected respond?')}
					answer={findings.response()}
					note={L('Que no conste un comunicado no prueba que no exista.', 'No statement on record does not prove there was none.')}
				>
					<figure id="figura-responseTypes" data-frame>
						{@render head('responseTypes')}
						<RankBars rows={rows.officialByType} {isOn} onpick={pickRow} />
					</figure>
					<figure id="figura-response" data-frame>
						{@render head('response', L(`Incidentes con comunicado, sobre el total de cada sector con ${ENOUGH} o más.`, `Incidents with a statement, out of the total of each sector with ${ENOUGH} or more.`))}
						<RankBars rows={rows.officialBySector} {isOn} onpick={pickRow} />
					</figure>
				</Chapter>

				<Chapter id="fuentes" question={L('¿Cómo lo sabemos?', 'How do we know?')} answer={findings.sources()}>
					<figure id="figura-sourceMix" data-frame>
						{@render head('sourceMix')}
						<RankBars rows={rows.sources} total={data.summary.total_sources} {isOn} onpick={pickRow} />
					</figure>
					{#if trend.years.length > 1}
						<figure id="figura-sourceYears">
							{@render head('sourceYears', L('Depende también de qué fuentes se revisan para el registro en cada época.', 'It also depends on which sources are reviewed for the registry in each period.'), findings.sourceTrend())}
							<SourceLines {trend} />
						</figure>
					{/if}
				</Chapter>

				<Chapter
					id="tecnico"
					question={L('Detalle técnico', 'Technical detail')}
					answer={findings.technical()}
					note={L(
						`MITRE ATT&CK Enterprise v${ATTACK_VERSION}, con sus nombres oficiales. Una técnica se registra solo cuando una fuente describe el método.`,
						`MITRE ATT&CK Enterprise v${ATTACK_VERSION}, with its official names. A technique is recorded only when a source describes the method.`
					)}
				>
					<figure id="figura-assets" data-frame>
						{@render head('assets')}
						<RankBars rows={rows.assets} {total} limit={6} {isOn} onpick={pickRow} />
					</figure>
					{#if techniques.length}
						<figure id="figura-techniques" data-frame>
							{@render head('techniques')}
							<ul>
								{#each techniques as row (row.attack_id)}
									{@const on = isOn(techniqueRow(row))}
									<li class="flex items-center gap-1 border-b border-border">
										<button type="button" class={['technique', on && 'text-brand', !row.count && 'text-muted-foreground']} aria-pressed={on} onclick={() => pickRow(techniqueRow(row))}>
											<span class="min-w-0 flex-1 text-[14px] leading-snug">{row.attack_name}</span>
											<span class="tnum text-right text-[13px] font-semibold">{fmt(row.count)}</span>
										</button>
										<a
											href={attackTechniqueUrl(row.attack_id)}
											target="_blank"
											rel="noopener noreferrer"
											class="tnum inline-flex min-h-11 w-28 shrink-0 items-center justify-end gap-1.5 rounded-md text-[13px] font-medium text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring"
										>
											{row.attack_id}<ExternalLink class="size-3.5 opacity-70" aria-hidden="true" /><span class="sr-only">({L('abre attack.mitre.org', 'opens attack.mitre.org')})</span>
										</a>
									</li>
								{/each}
							</ul>
						</figure>
					{/if}
				</Chapter>
			</div>
			<section class="research">
				<h2>{L('Para investigar con estos datos', 'To research with this data')}</h2>
				<p>
					{L('Cada gráfico descarga su tabla en CSV, con los filtros puestos, desde el botón de compartir. También puedes llevarte el registro completo.', 'Each chart downloads its table as CSV, with the filters applied, from its share button. You can also take the whole registry.')}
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

<!-- Every filter in one place; each change applies at once. -->
{#snippet filterPanel()}
	<div class="space-y-6">
		<div class="lg:hidden">
			<h3 class="mb-2.5 text-sm font-semibold text-foreground">{t.period}</h3>
			<DateRangeFilter from={pageFrom} to={pageTo} {lang} onchange={setPageRange} />
		</div>
		{#each groups as group (group.title)}
			<section>
				<h3 class="mb-2.5 text-sm font-semibold text-foreground">{group.title}</h3>
				<div class="flex flex-wrap gap-2">
					{#each group.facets as facet (facet.param)}
						<FilterMenu size="sm" label={facet.label} options={facet.options} selected={listParam(facet.param)} onchange={(values) => setPageList(facet.param, values)} />
					{/each}
				</div>
			</section>
		{/each}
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
	.summary a:focus-visible,
	.technique:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	figure,
	[id^='figura-'] {
		min-width: 0;
		scroll-margin-top: 5rem;
	}
	.research {
		border-top: 1px solid var(--border);
		padding-block: 3rem 2rem;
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
	/* The words on the left and the figure on the right, when there is room. */
	@media (min-width: 1024px) {
		.beside {
			display: grid;
			grid-template-columns: 19rem minmax(0, 1fr);
			gap: 5rem;
		}
	}
	.technique {
		display: flex;
		min-width: 0;
		min-height: 2.75rem;
		flex: 1;
		align-items: center;
		gap: 0.75rem;
		border-radius: 8px;
		text-align: left;
		outline: none;
		transition: color 150ms ease;
	}
	@media (hover: hover) and (pointer: fine) {
		.summary a:hover {
			text-decoration-color: var(--brand);
		}
		.research a:hover {
			text-decoration: underline;
			text-underline-offset: 0.2em;
		}
		.technique:hover {
			color: var(--brand);
		}
	}
</style>
