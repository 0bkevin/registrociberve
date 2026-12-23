<script lang="ts">
	import { getContext, onMount } from 'svelte';
	import { MediaQuery } from 'svelte/reactivity';
	import { goto, onNavigate } from '$app/navigation';
	import { navigating, page } from '$app/state';
	import { ExternalLink, SlidersHorizontal } from '@lucide/svelte';
	import type { EChartsOption } from 'echarts';

	import { assetTypeLabel, EVIDENCE_LEVELS, evidenceLevelLabel, formatNumber, sectorLabel, typeLabel } from '$lib/i18n';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { ATTACK_VERSION, attackTechniqueUrl } from '$lib/taxonomy/crosswalks';
	import * as Dialog from '$lib/components/ui/dialog/index.js';
	import * as Drawer from '$lib/components/ui/drawer/index.js';
	import { horizontalBar, mix, stackedBars, type ChartFilterMeta, type ChartTokens, type Row } from '$lib/components/charts/statsOptions';
	import EmptyState from '$lib/components/registry/EmptyState.svelte';
	import FilterChips from '$lib/components/registry/FilterChips.svelte';
	import FilterMenu from '$lib/components/registry/FilterMenu.svelte';
	import PageHeader from '$lib/components/registry/PageHeader.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { createBreadcrumbJsonLd, localeFor, localizedPath } from '$lib/seo';
	import ActorSplit from './ActorSplit.svelte';
	import Chapter from './Chapter.svelte';
	import DateRangeFilter from './DateRangeFilter.svelte';
	import { drawFigure, readTokens } from './drawFigure';
	import EvidenceBars from './EvidenceBars.svelte';
	import { FILTER_KEYS, facetGroups, facetParams, isFacetParam, looseLabel, sourceCategoryLabel, type FacetParam } from './facets';
	import FigureHead from './FigureHead.svelte';
	import { ENOUGH, findingsOf, levelsByType, sectorsOf, splitOf, tally } from './findings';
	import MonthField from './MonthField.svelte';
	import RankBars, { type RankRow } from './RankBars.svelte';
	import SectionBar from './SectionBar.svelte';
	import { composeShareImage } from './shareImage';
	import ShareMenu from './ShareMenu.svelte';
	import { firstRows, holdFrames, releaseFrames, steadyRows } from './steady';
	import TheftClaims from './TheftClaims.svelte';
	import TypeYears from './TypeYears.svelte';

	let { data } = $props();
	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const es = $derived(lang === 'es');
	const L = (spanish: string, english: string) => (es ? spanish : english);
	const fmt = (n: number) => formatNumber(n, lang);
	const total = $derived(data.summary.total_incidents);
	const findings = $derived(findingsOf(data, lang));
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
	const by = (param: FacetParam, value: string): ChartFilterMeta => ({ filters: [{ param, values: [value] }] });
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

	// ── Rows of the rankings ──
	const sectors = $derived(sectorsOf(data));
	const sectorRows = $derived<RankRow[]>(
		sectors.map(({ sector, count, top }) => ({
			label: sectorLabel(sector, lang),
			value: count,
			filter: by('sector', sector),
			part: top && count >= ENOUGH ? { value: top.count, note: `${typeLabel(top.key, lang)}: ${fmt(top.count)}` } : undefined
		}))
	);
	const entityRows = (rows: typeof data.byVictim, param: FacetParam, base: string): RankRow[] =>
		rows.map(({ label, count, id, logo }) => ({
			label,
			value: count,
			mark: { name: label, logo },
			filter: by(param, label),
			href: id ? localizedPath(`${base}/${id}`, lang) : undefined
		}));
	const victimRows = $derived(entityRows(data.byVictim, 'victim', '/victimas'));
	const actorRows = $derived(entityRows(data.byAttacker, 'actor', '/atacantes'));
	// A rate over a handful of cases misleads, so small sectors stay out while there are larger ones.
	const responseRows = $derived.by<RankRow[]>(() => {
		const enough = sectors.filter((s) => s.count >= ENOUGH);
		return (enough.length ? enough : sectors)
			.toSorted((a, b) => b.official / b.count - a.official / a.count || b.count - a.count)
			.map(({ sector, count, official }) => ({ label: sectorLabel(sector, lang), value: official, of: count, filter: by('sector', sector) }));
	});
	const sourceRows = $derived<RankRow[]>(data.bySourceCategory.map((r) => ({ label: sourceCategoryLabel(r.label, lang), value: r.count, filter: by('source', r.label) })));
	const assetRows = $derived<RankRow[]>(data.byPrimaryAsset.map((r) => ({ label: assetTypeLabel(r.label, lang), value: r.count, filter: by('asset', r.label) })));

	type Technique = (typeof data.topAttackTechniques)[number];
	const steadyTechniques = steadyRows<Technique>((row) => row.attack_id, (row) => ({ ...row, count: 0 }));
	const techniqueRow = (row: Technique): Row => ({ label: row.attack_name, value: row.count, filter: by('technique', row.attack_id) });
	const techniques = $derived(firstRows(steadyTechniques(data.topAttackTechniques, (row) => isOn(techniqueRow(row))).rows, 8, (row) => isOn(techniqueRow(row))));

	const split = $derived(splitOf(data));
	const otherActors = $derived({
		unknown: data.byActorType.filter((r) => r.actor_type === 'unknown').reduce((n, r) => n + r.count, 0),
		state: data.byActorType.filter((r) => r.actor_type === 'state_linked').reduce((n, r) => n + r.count, 0)
	});
	const actorNote = $derived(
		[
			data.attribution.self_claimed
				? L(
						`Atribuir es difícil: en ${fmt(data.attribution.self_claimed)} de los ${fmt(data.attribution.with_actor)} incidentes con un actor señalado, la base es lo que el propio actor afirmó.`,
						`Attribution is hard: in ${fmt(data.attribution.self_claimed)} of the ${fmt(data.attribution.with_actor)} incidents with a named actor, the basis is the actor’s own claim.`
					)
				: '',
			otherActors.unknown || otherActors.state
				? L(
						`El gráfico deja fuera a los actores de tipo desconocido (${fmt(otherActors.unknown)}) y a los vinculados a un Estado (${fmt(otherActors.state)}).`,
						`The chart leaves out actors of unknown type (${fmt(otherActors.unknown)}) and state-linked ones (${fmt(otherActors.state)}).`
					)
				: ''
		]
			.filter(Boolean)
			.join(' ')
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
	type Figure = {
		title: string;
		/** When the image draws less than the page does. */
		imageTitle?: string;
		/** The sentence printed under the shared image. */
		finding?: string;
		option?: (tokens: ChartTokens) => EChartsOption;
	};
	const ranking = (rows: Row[]) => (tokens: ChartTokens) => horizontalBar(rows.slice(0, 8), tokens, fmt);
	const levelSeries = (counts: Map<string, number>[], tokens: ChartTokens) =>
		EVIDENCE_LEVELS.map((level) => ({
			name: evidenceLevelLabel(level, lang),
			color: { confirmed: tokens.brand, corroborated: mix(tokens.brand, tokens.card, 0.45), claimed: mix(tokens.brand, tokens.card, 0.78), disputed: tokens.muted }[level],
			values: counts.map((levels) => levels.get(level) ?? 0)
		}));
	const shared = $derived({
		activity: {
			title: L('Incidentes por año y nivel de evidencia', 'Incidents by year and evidence level'),
			finding: findings.activity(),
			option: (tokens) => {
				const known = [...tally(data.incidents, (i) => i.date?.slice(0, 4)).keys()].map(Number).sort((a, b) => a - b);
				const years = known.length ? Array.from({ length: known[known.length - 1] - known[0] + 1 }, (_, i) => String(known[0] + i)) : [];
				return stackedBars(years, levelSeries(years.map((year) => tally(data.incidents.filter((i) => i.date?.startsWith(year)), (i) => i.level)), tokens), tokens, fmt);
			}
		},
		types: {
			title: L('Tipos de incidente, año por año', 'Incident types, year by year'),
			imageTitle: L('Incidentes por tipo', 'Incidents by type'),
			finding: findings.types(),
			option: ranking(data.byAttackType.map((r) => ({ label: typeLabel(r.label, lang), value: r.count })))
		},
		sectors: { title: L('Sectores afectados y su ataque más frecuente', 'Affected sectors and their most frequent attack'), imageTitle: L('Incidentes por sector', 'Incidents by sector'), finding: findings.targets(), option: ranking(sectorRows) },
		victims: { title: L('Organizaciones y personas con más incidentes', 'Organizations and people with the most incidents'), option: ranking(victimRows) },
		actorTypes: {
			title: L('Qué hacen los criminales y qué hacen los hacktivistas', 'What criminals do and what hacktivists do'),
			finding: findings.actors(),
			option: (tokens) =>
				stackedBars(
					split.rows.map((row) => typeLabel(row.type, lang)),
					[
						{ name: L('Criminales', 'Criminals'), color: tokens.brand, values: split.rows.map((row) => row.criminal) },
						{ name: L('Hacktivistas', 'Hacktivists'), color: mix(tokens.foreground, tokens.card, 0.38), values: split.rows.map((row) => row.hacktivist) }
					],
					tokens,
					fmt,
					{ horizontal: true, grouped: true }
				)
		},
		actors: { title: L('Actores con más incidentes', 'Actors with the most incidents'), option: ranking(actorRows) },
		evidenceLevels: {
			title: L('Nivel de evidencia por tipo de incidente', 'Evidence level by incident type'),
			finding: findings.evidence(),
			option: (tokens) => {
				const rows = levelsByType(data);
				return stackedBars(rows.map((row) => typeLabel(row.type, lang)), levelSeries(rows.map((row) => row.levels), tokens), tokens, fmt, { horizontal: true });
			}
		},
		theft: { title: L('Robo de datos: reclamado y confirmado', 'Data theft: claimed and confirmed') },
		response: {
			title: L('Comunicados oficiales por sector', 'Official statements by sector'),
			finding: findings.response(),
			option: (tokens) =>
				horizontalBar(
					responseRows.map(({ label, value, of = 0 }) => ({ label: `${label} (${fmt(value)} ${L('de', 'of')} ${fmt(of)})`, value: of ? Math.round((value / of) * 100) : 0 })),
					tokens,
					(n) => `${n}%`,
					100
				)
		},
		sourceMix: { title: L('De dónde vienen las fuentes', 'Where the sources come from'), finding: findings.sources(), option: ranking(sourceRows) },
		assets: { title: L('Qué fue atacado', 'What was attacked'), option: ranking(assetRows) },
		techniques: { title: L('Técnicas de ataque (MITRE ATT&CK)', 'Attack techniques (MITRE ATT&CK)'), finding: findings.technical(), option: ranking(data.topAttackTechniques.map(techniqueRow)) }
	} satisfies Record<string, Figure>);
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
			const a = document.createElement('a');
			a.href = URL.createObjectURL(blob);
			a.download = `registrociberve-${key}.png`;
			a.click();
			URL.revokeObjectURL(a.href);
		}
	}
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
	<ShareMenu {lang} onCopyLink={() => navigator.clipboard.writeText(linkTo(key))} onCopyImage={figure.option ? () => copyImage(key, figure) : undefined} />
{/snippet}

{#snippet head(key: FigureKey, note = '')}
	<div class="mb-4">
		{#snippet actions()}{@render share(key)}{/snippet}
		<FigureHead title={shared[key].title} {note} {actions} />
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
						<MonthField incidents={data.incidents} actions={activityActions} onpick={(from, to) => applyFilters({ range: { from, to } })} />
					</div>
				</Chapter>

				<Chapter id="tipos" wide question={L('¿Qué pasó?', 'What happened?')} answer={findings.types()}>
					<figure id="figura-types">
						{@render head('types')}
						<TypeYears {data} {isOn} onpick={applyFilters} />
					</figure>
				</Chapter>

				<Chapter id="afectados" question={L('¿A quién afectaron?', 'Who was affected?')} answer={findings.targets()}>
					<figure id="figura-sectors" data-frame>
						{@render head('sectors', L('La barra completa son los incidentes del sector; la parte intensa, su ataque más frecuente.', 'The whole bar is the sector’s incidents; the stronger part, its most frequent attack.'))}
						<RankBars rows={sectorRows} {total} limit={7} {isOn} onpick={pickRow} />
					</figure>
					<figure id="figura-victims" data-frame>
						{@render head('victims')}
						<RankBars rows={victimRows} limit={6} {isOn} onpick={pickRow} />
					</figure>
				</Chapter>

				<Chapter id="actores" question={L('¿Quién está detrás?', 'Who is behind them?')} answer={findings.actors()} note={actorNote}>
					{#if split.rows.length}
						<figure id="figura-actorTypes">
							{@render head('actorTypes')}
							<ActorSplit {data} onpick={applyFilters} />
						</figure>
					{/if}
					{#if actorRows.length}
						<figure id="figura-actors" data-frame>
							{@render head('actors')}
							<RankBars rows={actorRows} limit={6} {isOn} onpick={pickRow} />
						</figure>
					{/if}
				</Chapter>

				<Chapter id="evidencia" wide question={L('¿Qué tan seguro es?', 'How certain is it?')} answer={findings.evidence()}>
					<figure id="figura-evidenceLevels" data-frame>
						{@render head('evidenceLevels')}
						<EvidenceBars {data} {isOn} onpick={applyFilters} />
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
					<figure id="figura-response" data-frame>
						{@render head('response', L(`Incidentes con comunicado, sobre el total de cada sector con ${ENOUGH} o más.`, `Incidents with a statement, out of the total of each sector with ${ENOUGH} or more.`))}
						<RankBars rows={responseRows} {isOn} onpick={pickRow} />
					</figure>
				</Chapter>

				<Chapter id="fuentes" question={L('¿Cómo lo sabemos?', 'How do we know?')} answer={findings.sources()}>
					<figure id="figura-sourceMix" data-frame>
						{@render head('sourceMix')}
						<RankBars rows={sourceRows} total={data.summary.total_sources} {isOn} onpick={pickRow} />
					</figure>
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
						<RankBars rows={assetRows} {total} limit={6} {isOn} onpick={pickRow} />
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
		.technique:hover {
			color: var(--brand);
		}
	}
</style>
