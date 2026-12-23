<script lang="ts">
	import { getContext, tick, untrack } from 'svelte';
	import { replaceState } from '$app/navigation';
	import { page as pageState } from '$app/state';
	import { ArrowRight } from '@lucide/svelte';

	import NewIncidentReportDialog from '$lib/components/NewIncidentReportDialog.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { Button } from '$lib/components/ui/button/index.js';
	import EmptyState from '$lib/components/registry/EmptyState.svelte';
	import FilterChips, { type FilterChip } from '$lib/components/registry/FilterChips.svelte';
	import FilterMenu from '$lib/components/registry/FilterMenu.svelte';
	import FilterSheet, { type SheetGroup } from '$lib/components/registry/FilterSheet.svelte';
	import IncidentCard from '$lib/components/registry/IncidentCard.svelte';
	import DirectoryHero from '$lib/components/registry/DirectoryHero.svelte';
	import EvidenceTabs from '$lib/components/registry/EvidenceTabs.svelte';
	import Pager from '$lib/components/registry/Pager.svelte';
	import SearchField from '$lib/components/registry/SearchField.svelte';
	import SelectMenu from '$lib/components/registry/SelectMenu.svelte';
	import { rememberList } from '$lib/components/registry/trail';
	import TypeTiles from '$lib/components/registry/TypeTiles.svelte';
	import YearDots from '$lib/components/registry/YearDots.svelte';
	import type { IncidentCardData } from '$lib/components/registry/types';
	import { copy, EVIDENCE_LEVELS, evidenceLevelLabel, evidenceLevelLetter, formatNumber, sectorLabel, typeLabel } from '$lib/i18n';
	import { textLink, ymd } from '$lib/landing/helpers';
	import { registryCopy } from '$lib/registry';
	import { buildSeoTitle, createBreadcrumbJsonLd, createItemListJsonLd, localeFor, localizedPath } from '$lib/seo';
	import { UI_CONTEXT, type UIState } from '$lib/ui';

	import type { PageData, Snapshot } from './$types';

	type Incident = PageData['incidents'][number];
	type Facet = 'type' | 'evidence' | 'sector' | 'actor' | 'year';
	type PerPage = '15' | '30' | '60' | 'all';
	type Sort = 'date_desc' | 'date_asc' | 'title_asc' | 'victim_asc' | 'evidence_desc';

	let { data }: { data: PageData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));
	const td = $derived(t.directory);
	const L = (es: string, en: string) => (lang === 'es' ? es : en);

	const seoTitle = $derived(buildSeoTitle(td.metaTitle));
	const incidentsStructuredData = $derived([
		createBreadcrumbJsonLd(pageState.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: td.title, path: '/incidentes' }
		]),
		createItemListJsonLd(
			pageState.url.origin,
			data.incidents.slice(0, 30).map((incident) => ({
				name: incident.title ?? 'Incident record',
				path: `/incidentes/${encodeURIComponent(incident.id)}`,
				description: incident.short_description
			}))
		)
	]);

	// ── Filters: every facet is multi-select and lives in the URL ───────────
	const parseList = (v: string) =>
		v
			.split(',')
			.map((s) => s.trim())
			.filter((s) => s !== '' && s !== 'all');
	const SORTS: Sort[] = ['date_desc', 'date_asc', 'title_asc', 'victim_asc', 'evidence_desc'];
	const PER_PAGE: PerPage[] = ['15', '30', '60', 'all'];

	const fromData = (d: PageData) => ({
		search: d.filters.search,
		type: parseList(d.filters.type),
		evidence: parseList(d.filters.evidence),
		sector: parseList(d.filters.sector),
		actor: parseList(d.filters.actor),
		year: parseList(d.filters.year),
		sources: d.filters.sources,
		sort: SORTS.find((s) => s === d.filters.sort) ?? 'date_desc',
		show: PER_PAGE.find((s) => s === d.filters.show) ?? '15'
	});

	let filters = $state(untrack(() => fromData(data)));
	let incidents = $state.raw<Incident[]>(untrack(() => data.incidents));
	let facetCounts = $state.raw(untrack(() => data.facetCounts));
	let total = $state(untrack(() => data.total));
	let page = $state(untrack(() => data.page));
	let hasMore = $state(untrack(() => data.hasMore));
	let isLoading = $state(false);
	let loadError = $state('');
	let sentinel = $state<HTMLDivElement>();
	let results = $state<HTMLElement>();
	let abortController: AbortController | null = null;
	let requestId = 0;

	const signature = $derived(JSON.stringify(filters));
	let lastSignature = untrack(() => signature);
	let lastData = untrack(() => data);

	// A navigation within the route (back, or the menu link) brings its own data.
	$effect.pre(() => {
		if (data === lastData) return;
		lastData = data;
		untrack(() => {
			abortController?.abort();
			requestId++;
			filters = fromData(data);
			lastSignature = JSON.stringify(filters);
			({ incidents, facetCounts, total, page, hasMore } = data);
			isLoading = false;
			loadError = '';
		});
	});

	rememberList();
	let address = untrack(() => pageState.url.search);
	// Going back, SvelteKit loads the address the list was first opened with, not
	// the one `replaceState` left. The view the reader had is kept instead.
	export const snapshot: Snapshot<{ query: string; view: Pick<PageData, 'incidents' | 'facetCounts' | 'total' | 'page' | 'hasMore'> & { filters: typeof filters }; top: number }> = {
		capture: () => ({
			query: address,
			view: { filters: $state.snapshot(filters), incidents, facetCounts, total, page, hasMore },
			top: scrollY
		}),
		restore: ({ query, view, top }) => {
			if (query !== location.search || (query === pageState.url.search && view.incidents.length <= incidents.length)) return;
			({ incidents, facetCounts, total, page, hasMore } = view);
			filters = view.filters;
			lastSignature = JSON.stringify(view.filters);
			address = query;
			tick().then(() => scrollTo({ top, behavior: 'instant' }));
		}
	};

	const toggle = (facet: Facet, value: string) => {
		const now = filters[facet];
		filters[facet] = now.includes(value) ? now.filter((v) => v !== value) : [...now, value];
	};
	const clearFilters = () => {
		Object.assign(filters, { search: '', type: [], evidence: [], sector: [], actor: [], year: [], sources: false });
	};

	const labelOf: Record<Facet, (v: string) => string> = {
		type: (v) => typeLabel(v, lang),
		evidence: (v) => `${evidenceLevelLetter(v)} · ${evidenceLevelLabel(v, lang)}`,
		sector: (v) => sectorLabel(v, lang),
		actor: (v) => v,
		year: (v) => v
	};
	const chips = $derived<FilterChip[]>([
		...(filters.search.trim()
			? [{ key: 'search', label: `“${filters.search.trim()}”`, remove: () => (filters.search = '') }]
			: []),
		...(['type', 'evidence', 'year', 'sector', 'actor'] as const).flatMap((facet) =>
			filters[facet].map((value) => ({
				key: `${facet}-${value}`,
				label: labelOf[facet](value),
				remove: () => toggle(facet, value)
			}))
		),
		...(filters.sources ? [{ key: 'sources', label: td.facets.sources, remove: () => (filters.sources = false) }] : [])
	]);

	/** Every facet but the year, which the chart above the list filters. */
	const sheetGroups = $derived<SheetGroup[]>([
		...(['type', 'evidence', 'sector', 'actor'] as const).map((facet) => ({
			key: facet,
			label: td.facets[facet],
			options: { type: data.typeOptions, evidence: EVIDENCE_LEVELS, sector: data.sectorOptions, actor: data.actorOptions }[facet].map((value) => ({
				value,
				label: facet === 'evidence' ? evidenceLevelLabel(value, lang) : labelOf[facet](value),
				count: facet === 'type' || facet === 'evidence' ? (facetCounts[facet].find((row) => row.value === value)?.count ?? 0) : undefined
			})),
			selected: filters[facet],
			onchange: (values: string[]) => (filters[facet] = values)
		})),
		{ key: 'sources', label: L('Fuentes', 'Sources'), options: [{ value: '1', label: td.facets.sources }], selected: filters.sources ? ['1'] : [], onchange: (values) => (filters.sources = values.length > 0) }
	]);

	// ── Loading ─────────────────────────────────────────────────────────────
	const isInfinite = $derived(filters.show === 'all');
	const totalPages = $derived(isInfinite ? 1 : Math.max(1, Math.ceil(total / Number(filters.show))));

	const queryParams = (targetPage: number) => {
		const params = new URLSearchParams({ lang });
		if (filters.search.trim()) params.set('search', filters.search.trim());
		for (const facet of ['type', 'sector', 'evidence', 'actor', 'year'] as const) {
			if (filters[facet].length) params.set(facet, filters[facet].join(','));
		}
		if (filters.sources) params.set('sources', '1');
		if (filters.sort !== 'date_desc') params.set('sort', filters.sort);
		if (filters.show !== '15') params.set('show', filters.show);
		params.set('page', String(targetPage));
		return params;
	};

	async function loadPage(targetPage: number, replace = false) {
		if (isLoading && !replace) return;

		abortController?.abort();
		abortController = new AbortController();
		const currentRequest = ++requestId;
		isLoading = true;
		loadError = '';

		try {
			const params = queryParams(targetPage);
			if (replace) params.set('facets', '1');
			const response = await fetch(`/api/incidents?${params}`, { signal: abortController.signal });
			if (!response.ok) throw new Error('Unable to load incidents.');

			const result = (await response.json()) as Pick<PageData, 'incidents' | 'total' | 'page' | 'hasMore'> &
				Partial<Pick<PageData, 'facetCounts'>>;
			if (currentRequest !== requestId) return;

			incidents = replace ? result.incidents : [...incidents, ...result.incidents];
			total = result.total;
			page = result.page;
			hasMore = result.hasMore;
			if (result.facetCounts) facetCounts = result.facetCounts;
		} catch (cause) {
			if (currentRequest === requestId && !(cause instanceof DOMException && cause.name === 'AbortError')) {
				loadError = td.loadError;
			}
		} finally {
			if (currentRequest === requestId) isLoading = false;
		}
	}

	function replaceUrl(targetPage: number) {
		const params = queryParams(targetPage);
		if (isInfinite || targetPage <= 1) params.delete('page');
		address = `?${params}`;
		replaceState(`/incidentes${address}`, pageState.state);
	}

	function loadNextPage() {
		if (!isInfinite || !hasMore || isLoading) return;
		loadPage(page + 1);
	}

	async function goToPage(target: number) {
		const clamped = Math.min(totalPages, Math.max(1, target));
		if (clamped === page) return;
		page = clamped;
		replaceUrl(clamped);
		await loadPage(clamped, true);
		await tick();
		results?.scrollIntoView({ block: 'start' });
	}

	// Re-query from page 1 whenever a filter, the order or the page size changes.
	$effect(() => {
		const next = signature;
		if (next === lastSignature) return;
		const typing = JSON.parse(next).search !== JSON.parse(lastSignature).search;
		const timer = setTimeout(
			() => {
				lastSignature = next;
				page = 1;
				replaceUrl(1);
				loadPage(1, true);
			},
			typing ? 300 : 60
		);
		return () => clearTimeout(timer);
	});

	$effect(() => {
		if (!isInfinite || !sentinel) return;
		const observer = new IntersectionObserver(
			(entries) => {
				if (entries.some((entry) => entry.isIntersecting)) loadNextPage();
			},
			{ rootMargin: '720px 0px' }
		);
		observer.observe(sentinel);
		return () => observer.disconnect();
	});

	$effect(() => {
		if (!isInfinite || isLoading || loadError) return;
		tick().then(() => {
			if (hasMore && sentinel && sentinel.getBoundingClientRect().top < window.innerHeight + 720) loadNextPage();
		});
	});

	// ── List: by date, records hang from their month ────────────────────────
	const toCard = (i: Incident): IncidentCardData => ({
		id: i.id,
		title: i.title,
		type: i.incident_type,
		evidence: i.evidence_level,
		date: i.best_estimated_incident_date ?? i.actor_claim_date ?? i.first_public_report_date,
		sources: i.evidence_count,
		victim: { name: i.victim_name, logo: i.victim_logo_path, sector: i.sector, more: i.victim_count - 1 },
		actor: { name: i.attacker_name, logo: i.attacker_logo_path, more: i.attacker_count - 1 }
	});
	const byDate = $derived(filters.sort === 'date_desc' || filters.sort === 'date_asc');
	const monthName = $derived(new Intl.DateTimeFormat(lang === 'es' ? 'es-VE' : 'en-US', { month: 'long', timeZone: 'UTC' }));
	const groups = $derived.by(() => {
		const out: { key: string; month: string; year: string; items: IncidentCardData[] }[] = [];
		for (const card of incidents.map(toCard)) {
			const parts = byDate ? ymd(card.date) : null;
			const key = byDate ? (parts ? `${parts[0]}-${parts[1]}` : 'undated') : 'all';
			let group = out[out.length - 1];
			if (group?.key !== key) {
				const month = parts ? monthName.format(new Date(Date.UTC(parts[0], parts[1] - 1, 1))) : byDate ? t.recent.undated : '';
				out.push((group = { key, month, year: parts ? String(parts[0]) : '', items: [] }));
			}
			group.items.push(card);
		}
		return out;
	});
</script>

<SeoHead
	title={seoTitle}
	description={td.metaDescription}
	canonicalPath="/incidentes"
	locale={localeFor(lang)}
	structuredData={incidentsStructuredData}
/>

<main class="bg-background pb-24 text-foreground">
	<DirectoryHero title={td.title}>
		{#snippet aside()}
			<NewIncidentReportDialog />
		{/snippet}
		{#snippet search()}
			<div class="flex flex-wrap items-center gap-2">
				<SearchField bind:value={filters.search} label={td.searchPlaceholder} class="flex-1 sm:basis-full" />
				<FilterSheet groups={sheetGroups} results={td.resultCount(total, total)} onclear={clearFilters} />
				<div class="contents max-sm:hidden">
					<FilterMenu
						label={td.facets.sector}
						options={data.sectorOptions.map((v) => ({ value: v, label: labelOf.sector(v) }))}
						selected={filters.sector}
						onchange={(v) => (filters.sector = v)}
					/>
					<FilterMenu
						label={td.facets.actor}
						options={data.actorOptions.map((v) => ({ value: v, label: v }))}
						selected={filters.actor}
						onchange={(v) => (filters.actor = v)}
					/>
					<button
						type="button"
						aria-pressed={filters.sources}
						class={['tap h-9 rounded-lg border px-3 text-sm font-medium outline-none transition-colors duration-150 hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring', filters.sources ? 'border-brand/50 bg-brand/8 text-foreground' : 'border-input text-foreground/85']}
						onclick={() => (filters.sources = !filters.sources)}>{td.facets.sources}</button
					>
				</div>
			</div>
		{/snippet}
		<!-- The whole registry: every incident is one of these dots. -->
		<YearDots totals={data.yearTotals} counts={facetCounts.year} selected={filters.year} unit={[L('incidente', 'incident'), L('incidentes', 'incidents')]} ontoggle={(y) => toggle('year', y)} />
	</DirectoryHero>

	<div class="mx-auto max-w-6xl space-y-2.5 px-6 pt-7 max-sm:hidden">
		<!-- Every type in the registry, so a tile never disappears while filtering. -->
		<TypeTiles options={data.typeOptions.map((value) => ({ value, count: facetCounts.type.find((row) => row.value === value)?.count ?? 0 }))} selected={filters.type} ontoggle={(v) => toggle('type', v)} />
		<EvidenceTabs counts={facetCounts.evidence} selected={filters.evidence} ontoggle={(v) => toggle('evidence', v)} />
	</div>

	<section bind:this={results} class="mx-auto max-w-6xl scroll-mt-16 px-5 pt-6 sm:px-6 sm:pt-7" aria-busy={isLoading}>
		<div class="flex flex-wrap items-center justify-between gap-x-3 gap-y-3 sm:gap-x-6">
			<!-- On a phone the chips go below the controls, which stay put. -->
			<div class="flex min-h-9 min-w-0 flex-1 flex-wrap items-center gap-x-4 gap-y-2 max-sm:contents">
				<p class="tnum text-lg leading-tight font-bold tracking-[-0.02em] max-sm:min-h-[2.65rem] max-sm:min-w-0 max-sm:flex-1 max-sm:content-center text-foreground" aria-live="polite">
					{td.resultCount(total, total)}
					{#if total !== data.summary.total}
						<span class="max-sm:block text-sm font-medium tracking-normal text-muted-foreground">{L('de', 'of')} {formatNumber(data.summary.total, lang)}</span>
					{/if}
				</p>
				<FilterChips {chips} class="max-sm:order-last max-sm:w-full" onclear={clearFilters} />
			</div>
			<div class="-mr-2.5 flex items-center">
				<div class="max-sm:hidden"><SelectMenu label={td.show} options={PER_PAGE.map((key) => ({ key, label: key === 'all' ? td.showAll : key }))} bind:value={filters.show} /></div>
				<SelectMenu label={td.sort} options={SORTS.map((key) => ({ key, label: td.sortOptions[key] }))} bind:value={filters.sort} />
			</div>
		</div>

		{#if incidents.length > 0}
			<div class={['transition-opacity duration-200', isLoading && !isInfinite && 'opacity-50']}>
				{#each groups as group (group.key)}
					<div class={['group-row', group.month && 'dated']}>
						{#if group.month}
							<h2 class="month">
								<span class="capitalize">{group.month}</span>
								{#if group.year}<span class="tnum font-medium text-muted-foreground">{group.year}</span>{/if}
							</h2>
						{/if}
						<ul class="sm:space-y-3.5">
							{#each group.items as card (card.id)}
								<li><IncidentCard incident={card} heading={group.month ? 'h3' : 'h2'} /></li>
							{/each}
						</ul>
					</div>
				{/each}
			</div>
		{:else if isLoading}
			<ul class="mt-8 space-y-2 sm:space-y-3.5" aria-label={td.loadingMore}>
				{#each { length: 5 }, i (i)}
					<li class="h-32 rounded-[14px] sm:h-[13.5rem] border border-border bg-muted/40 motion-safe:animate-pulse"></li>
				{/each}
			</ul>
		{:else if !loadError}
			<div class="mt-8">
				<EmptyState title={td.emptyTitle}>
					<Button variant="outline" class="tap px-3.5" onclick={clearFilters}>{td.clearFilters}</Button>
				</EmptyState>
			</div>
		{/if}

		{#if loadError}
			<div class="mt-8 flex flex-wrap items-center justify-between gap-3 rounded-xl border border-destructive/40 bg-destructive/8 px-4 py-3" role="alert">
				<p class="text-sm font-medium text-foreground">{loadError}</p>
				<Button variant="outline" onclick={() => (isInfinite && incidents.length ? loadNextPage() : loadPage(page, true))}>{td.retry}</Button>
			</div>
		{:else if isInfinite}
			<div bind:this={sentinel} class="flex min-h-20 items-center justify-center pt-8 text-sm text-muted-foreground">
				{#if isLoading && incidents.length > 0}
					<p>{td.loadingMore}</p>
				{:else if hasMore}
					<Button variant="outline" class="tap px-3.5" onclick={loadNextPage}>{td.loadMore}</Button>
				{:else if incidents.length > 0}
					<p>{td.endOfResults}</p>
				{/if}
			</div>
		{:else if incidents.length > 0}
			<div class="mt-10"><Pager {page} pages={totalPages} onpage={goToPage} /></div>
		{/if}

		<p class="mt-12 flex flex-wrap items-center gap-x-5 gap-y-1 text-sm text-muted-foreground">
			<span>{L('Hay reclamos y registros excluidos que no se cuentan en estos totales.', 'Some claims and excluded records are not counted in these totals.')}</span>
			<a class={textLink} href={localizedPath('/reclamos', lang)}>
				{registryCopy(lang).title}
				<ArrowRight class="size-4 transition-transform duration-150 group-hover:translate-x-0.5" aria-hidden="true" />
			</a>
		</p>
	</section>
</main>

<style>
	.group-row {
		padding-top: 1.5rem;
	}
	.month {
		display: flex;
		align-items: baseline;
		gap: 0.45rem;
		margin-bottom: 0.25rem;
		font-size: 1.25rem;
		font-weight: 700;
		letter-spacing: -0.03em;
	}
	@media (max-width: 639px) {
		/* The heading has said the year. */
		.dated :global(.y) {
			display: none;
		}
	}
	@media (min-width: 640px) {
		.group-row {
			padding-top: 2rem;
		}
		.month {
			margin-bottom: 1rem;
		}
	}
	@media (min-width: 1080px) {
		.dated {
			display: grid;
			grid-template-columns: 8.5rem minmax(0, 1fr);
			gap: 1.75rem;
			padding-top: 2.25rem;
		}
		.month {
			position: sticky;
			top: calc(var(--nav) + 1.5rem);
			transition: top 300ms var(--ease-out);
			align-self: start;
			flex-direction: column;
			gap: 0;
			margin: 0;
			line-height: 1.2;
		}
	}
</style>
