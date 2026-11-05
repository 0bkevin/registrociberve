<script lang="ts">
	import { page as pageState } from '$app/state';
	import { getContext, tick, untrack } from 'svelte';
	import {
		ArrowUpDown,
		Check,
		ChevronDown,
		ChevronLeft,
		ChevronRight,
		ListFilter,
		Search,
		X
	} from '@lucide/svelte';

	import NewIncidentReportDialog from '$lib/components/NewIncidentReportDialog.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { registryCopy } from '$lib/registry';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import EvidenceBadge from '$lib/components/EvidenceBadge.svelte';
	import {
		copy,
		evidenceLevelLabel,
		evidenceLevelLetter,
		formatDate,
		sectorLabel,
		typeLabel
	} from '$lib/i18n';
	import { buildSeoTitle, createBreadcrumbJsonLd, createItemListJsonLd, localeFor, localizedPath } from '$lib/seo';

	type Incident = {
		id: string;
		title: string | null;
		short_description: string | null;
		incident_type: string | null;
		evidence_level: string | null;
		victim_name: string | null;
		sector: string | null;
		organization_type: string | null;
		attacker_name: string | null;
		best_estimated_incident_date: string | null;
		actor_claim_date: string | null;
		first_public_report_date: string | null;
		evidence_count: number;
	};

	type IncidentsPageData = {
		incidents: Incident[];
		total: number;
		page: number;
		pageSize: number;
		hasMore: boolean;
		typeOptions: string[];
		sectorOptions: string[];
		evidenceOptions: string[];
		actorOptions: string[];
		yearOptions: number[];
		filters: {
			search: string;
			type: string;
			sector: string;
			evidence: string;
			actor: string;
			year: string;
			sources: boolean;
			sort: string;
			show: string;
			page: number;
		};
		summary: { total: number };
	};

	type PerPage = '15' | '30' | '60' | 'all';

	let { data }: { data: IncidentsPageData } = $props();
	const initialData = untrack(() => data);

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));
	const td = $derived(t.directory);
	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));
	const fmt = $derived((n: number) => nf.format(n));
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

	// ── Filter + sort state (facets are multi-select arrays) ─────────────────
	const parseList = (v: string) =>
		v
			.split(',')
			.map((s) => s.trim())
			.filter((s) => s !== '' && s !== 'all');

	let search = $state(initialData.filters.search);
	let typeFilter = $state<string[]>(parseList(initialData.filters.type));
	let sectorFilter = $state<string[]>(parseList(initialData.filters.sector));
	let evidenceFilter = $state<string[]>(parseList(initialData.filters.evidence));
	let actorFilter = $state<string[]>(parseList(initialData.filters.actor));
	let yearFilter = $state<string[]>(parseList(initialData.filters.year));
	let sourcesOnly = $state(initialData.filters.sources);
	let sortBy = $state(initialData.filters.sort);
	let perPage = $state<PerPage>(initialData.filters.show as PerPage);

	// ── Result state ────────────────────────────────────────────────────────
	let incidents = $state.raw<Incident[]>(initialData.incidents);
	let total = $state(initialData.total);
	let page = $state(initialData.page);
	let hasMore = $state(initialData.hasMore);
	let isLoading = $state(false);
	let loadError = $state('');
	let sentinel = $state<HTMLDivElement>();
	let abortController: AbortController | null = null;
	let debounceTimer: ReturnType<typeof setTimeout> | null = null;
	let requestId = 0;

	// ── Facet model ─────────────────────────────────────────────────────────
	type FacetKey = 'type' | 'evidence' | 'sector' | 'actor' | 'year';

	const facetMeta = $derived([
		{
			key: 'type' as const,
			label: td.facets.type,
			values: typeFilter,
			options: data.typeOptions.map(String),
			toLabel: (v: string) => typeLabel(v, lang)
		},
		{
			key: 'evidence' as const,
			label: td.facets.evidence,
			values: evidenceFilter,
			options: data.evidenceOptions.map(String),
			toLabel: (v: string) => `${evidenceLevelLetter(v)} · ${evidenceLevelLabel(v, lang)}`
		},
		{
			key: 'sector' as const,
			label: td.facets.sector,
			values: sectorFilter,
			options: data.sectorOptions.map(String),
			toLabel: (v: string) => sectorLabel(v, lang)
		},
		{
			key: 'actor' as const,
			label: td.facets.actor,
			values: actorFilter,
			options: data.actorOptions.map(String),
			toLabel: (v: string) => v
		},
		{
			key: 'year' as const,
			label: td.facets.year,
			values: yearFilter,
			options: data.yearOptions.map(String),
			toLabel: (v: string) => v
		}
	]);

	const hasActiveFilters = $derived(
		search.trim() !== '' || facetMeta.some((f) => f.values.length > 0) || sourcesOnly
	);
	// How many facets are constrained (drives the count badge on the Filters button).
	const activeFilterCount = $derived(
		facetMeta.filter((f) => f.values.length > 0).length + (sourcesOnly ? 1 : 0)
	);

	// The label shown inline on a facet row: the single value, or "N selected".
	function facetSummary(f: { values: string[]; toLabel: (v: string) => string }) {
		if (f.values.length === 1) return f.toLabel(f.values[0]);
		return td.selectedCount(f.values.length);
	}

	function toggleValue(key: FacetKey, value: string) {
		const next = (arr: string[]) =>
			arr.includes(value) ? arr.filter((v) => v !== value) : [...arr, value];
		if (key === 'type') typeFilter = next(typeFilter);
		else if (key === 'sector') sectorFilter = next(sectorFilter);
		else if (key === 'evidence') evidenceFilter = next(evidenceFilter);
		else if (key === 'actor') actorFilter = next(actorFilter);
		else if (key === 'year') yearFilter = next(yearFilter);
	}

	function clearFacet(key: FacetKey) {
		if (key === 'type') typeFilter = [];
		else if (key === 'sector') sectorFilter = [];
		else if (key === 'evidence') evidenceFilter = [];
		else if (key === 'actor') actorFilter = [];
		else if (key === 'year') yearFilter = [];
	}

	function resetFilters() {
		search = '';
		typeFilter = [];
		sectorFilter = [];
		evidenceFilter = [];
		actorFilter = [];
		yearFilter = [];
		sourcesOnly = false;
		sortBy = 'date_desc';
	}

	// ── Menu state ──────────────────────────────────────────────────────────
	// One "Filters" dropdown; each facet row flies out its own value submenu.
	let filtersOpen = $state(false);
	let sortOpen = $state(false);
	let showOpen = $state(false);
	let openSub = $state<FacetKey | null>(null);
	let valueQuery = $state('');

	function closeFilters() {
		filtersOpen = false;
		openSub = null;
		valueQuery = '';
	}
	function closeAllMenus() {
		closeFilters();
		sortOpen = false;
		showOpen = false;
	}
	function openSubmenu(key: FacetKey) {
		if (openSub === key) return;
		openSub = key;
		valueQuery = '';
	}
	// A facet's values, filtered by the in-menu search box (long lists only).
	function optionsFor(f: { options: string[]; toLabel: (v: string) => string }) {
		const mapped = f.options.map((v) => ({ value: v, label: f.toLabel(v) }));
		const q = valueQuery.trim().toLowerCase();
		return q ? mapped.filter((o) => o.label.toLowerCase().includes(q)) : mapped;
	}

	const sortKeys = ['date_desc', 'date_asc', 'title_asc', 'victim_asc', 'evidence_desc'] as const;
	const perPageOptions: PerPage[] = ['15', '30', '60', 'all'];

	// Close on outside click; keep the trigger + popover in one wrapper.
	function clickOutside(node: HTMLElement, onOutside: () => void) {
		const handler = (event: MouseEvent) => {
			if (!node.contains(event.target as Node)) onOutside();
		};
		document.addEventListener('mousedown', handler, true);
		return {
			destroy() {
				document.removeEventListener('mousedown', handler, true);
			}
		};
	}

	// ── Helpers ─────────────────────────────────────────────────────────────
	const rawDate = (i: Incident) =>
		i.best_estimated_incident_date ?? i.actor_claim_date ?? i.first_public_report_date ?? null;
	const incidentHref = (i: Incident) => localizedPath(`/incidentes/${encodeURIComponent(i.id)}`, lang);

	// ── Paging ────────────────────────────────────────────────────────────────
	// "all" = infinite scroll; a numeric size = classic pagination.
	const isInfinite = $derived(perPage === 'all');
	const totalPages = $derived(isInfinite ? 1 : Math.max(1, Math.ceil(total / Number(perPage))));
	// A windowed page list (with gaps) for the pager: 1 … current-1 current current+1 … N.
	const pageItems = $derived.by<(number | 'gap')[]>(() => {
		const tp = totalPages;
		if (tp <= 7) return Array.from({ length: tp }, (_, i) => i + 1);
		const wanted = new Set<number>([1, 2, tp - 1, tp, page, page - 1, page + 1]);
		const nums = [...wanted].filter((n) => n >= 1 && n <= tp).sort((a, b) => a - b);
		const out: (number | 'gap')[] = [];
		let prev = 0;
		for (const n of nums) {
			if (prev && n - prev > 1) out.push('gap');
			out.push(n);
			prev = n;
		}
		return out;
	});

	const currentSignature = $derived(
		[
			search,
			typeFilter.join(','),
			sectorFilter.join(','),
			evidenceFilter.join(','),
			actorFilter.join(','),
			yearFilter.join(','),
			sourcesOnly,
			sortBy,
			perPage
		].join('|')
	);
	const f0 = initialData.filters;
	let lastSignature = [
		f0.search,
		parseList(f0.type).join(','),
		parseList(f0.sector).join(','),
		parseList(f0.evidence).join(','),
		parseList(f0.actor).join(','),
		parseList(f0.year).join(','),
		f0.sources,
		f0.sort,
		f0.show
	].join('|');

	const queryParams = (targetPage: number) => {
		const params = new URLSearchParams({ lang });
		if (search.trim()) params.set('search', search.trim());
		if (typeFilter.length) params.set('type', typeFilter.join(','));
		if (sectorFilter.length) params.set('sector', sectorFilter.join(','));
		if (evidenceFilter.length) params.set('evidence', evidenceFilter.join(','));
		if (actorFilter.length) params.set('actor', actorFilter.join(','));
		if (yearFilter.length) params.set('year', yearFilter.join(','));
		if (sourcesOnly) params.set('sources', '1');
		if (sortBy !== 'date_desc') params.set('sort', sortBy);
		if (perPage !== '15') params.set('show', perPage);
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
			const response = await fetch(`/api/incidents?${queryParams(targetPage)}`, {
				signal: abortController.signal
			});
			if (!response.ok) throw new Error('Unable to load incidents.');

			const result = (await response.json()) as {
				incidents: Incident[];
				total: number;
				page: number;
				hasMore: boolean;
			};
			if (currentRequest !== requestId) return;

			incidents = replace ? result.incidents : [...incidents, ...result.incidents];
			total = result.total;
			page = result.page;
			hasMore = result.hasMore;
		} catch (cause) {
			if (currentRequest === requestId && (cause as DOMException).name !== 'AbortError') {
				loadError = td.loadError;
			}
		} finally {
			if (currentRequest === requestId) isLoading = false;
		}
	}

	function replaceUrl(targetPage: number) {
		const params = queryParams(targetPage);
		if (isInfinite || targetPage <= 1) params.delete('page');
		const query = params.toString();
		history.replaceState(history.state, '', query ? `/incidentes?${query}` : '/incidentes');
	}

	// Infinite scroll: append the next chunk.
	function loadNextPage() {
		if (!isInfinite || !hasMore || isLoading) return;
		loadPage(page + 1);
	}

	// Pagination: jump to a page, replace the list, return to the top.
	function goToPage(target: number) {
		const clamped = Math.min(totalPages, Math.max(1, target));
		if (clamped === page || isLoading) return;
		page = clamped;
		replaceUrl(clamped);
		loadPage(clamped, true);
		window.scrollTo({ top: 0, behavior: 'smooth' });
	}

	// Re-query (debounced) whenever filters, sort, or page size change → page 1.
	$effect(() => {
		const signature = currentSignature;
		if (signature === lastSignature) return;
		lastSignature = signature;

		if (debounceTimer) clearTimeout(debounceTimer);
		debounceTimer = setTimeout(() => {
			page = 1;
			replaceUrl(1);
			loadPage(1, true);
		}, 300);

		return () => {
			if (debounceTimer) clearTimeout(debounceTimer);
		};
	});

	// Infinite-scroll observers run only in "all" mode.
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
		if (!isInfinite || isLoading) return;
		tick().then(() => {
			const target = sentinel;
			if (hasMore && target && target.getBoundingClientRect().top < window.innerHeight + 720) {
				loadNextPage();
			}
		});
	});
</script>

<SeoHead
	title={seoTitle}
	description={td.metaDescription}
	canonicalPath="/incidentes"
	locale={localeFor(lang)}
	structuredData={incidentsStructuredData}
/>

<svelte:window onkeydown={(e) => e.key === 'Escape' && closeAllMenus()} />

<main class="bg-background text-foreground">
	<!-- ── Header + controls: a compact masthead, in normal flow (not sticky) ─ -->
	<section>
		<div class="mx-auto max-w-5xl px-5 pt-12 pb-6 sm:px-6 sm:pt-20">
			<!-- Title row: name left, a live-count pill (brand dot) right on the baseline -->
			<div class="flex flex-wrap items-end justify-between gap-x-4 gap-y-2">
				<h1 class="text-3xl font-bold tracking-tight text-balance sm:text-4xl">{td.title}</h1>
				<div class="flex flex-wrap items-center justify-end gap-2">
					<span
						class="tnum inline-flex shrink-0 items-center gap-2 rounded-full border border-border bg-card px-3 py-1 text-xs font-medium text-muted-foreground"
					>
						<span class="size-1.5 rounded-full bg-brand" aria-hidden="true"></span>
						{td.resultCount(total, total)}
					</span>
					<NewIncidentReportDialog size="sm" />
				</div>
			</div>

			<p class="mt-3 text-sm text-muted-foreground">
				<a class="underline underline-offset-4 hover:text-foreground focus-visible:text-foreground" href={localizedPath(`/reclamos?lang=${lang}`, lang)}>{registryCopy(lang).title}</a>
				<span> · {lang === 'es' ? 'Fuera de estos totales' : 'Not included in these totals'}</span>
			</p>

			<!-- One control bar: search grows, controls sit to its right -->
			<div class="mt-6 flex flex-wrap items-center gap-2">
				<!-- Search -->
				<label class="relative min-w-[14rem] flex-1">
					<Search
						class="pointer-events-none absolute top-1/2 left-3.5 size-4 -translate-y-1/2 text-muted-foreground"
					/>
					<input
						bind:value={search}
						type="search"
						class="h-11 w-full rounded-lg border border-transparent bg-muted/50 pr-3.5 pl-10 text-sm text-foreground transition-colors outline-none placeholder:text-muted-foreground focus-visible:border-ring focus-visible:bg-background focus-visible:ring-2 focus-visible:ring-ring/30"
						placeholder={td.searchPlaceholder}
						aria-label={td.searchPlaceholder}
					/>
				</label>
					<!-- Filters dropdown -->
					<div class="relative" use:clickOutside={closeFilters}>
						<button
							type="button"
							onclick={() => {
								filtersOpen = !filtersOpen;
								openSub = null;
								sortOpen = false;
							}}
							aria-expanded={filtersOpen}
							aria-haspopup="menu"
							class={[
								'inline-flex h-9 items-center gap-2 rounded-lg border bg-transparent px-3 text-sm transition-colors outline-none focus-visible:ring-2 focus-visible:ring-ring/30 aria-expanded:bg-muted',
								activeFilterCount
									? 'border-brand/30 font-medium text-foreground'
									: 'border-border text-muted-foreground hover:bg-muted hover:text-foreground'
							]}
						>
							<ListFilter class="size-4 {activeFilterCount ? 'text-brand' : 'opacity-70'}" />
							{td.addFilter}
							{#if activeFilterCount}
								<span
									class="tnum inline-flex h-5 min-w-5 items-center justify-center rounded-full bg-brand px-1.5 text-[11px] font-bold text-primary-foreground"
								>
									{activeFilterCount}
								</span>
							{/if}
							<ChevronDown class="size-3.5 opacity-60" />
						</button>

						{#if filtersOpen}
							<div
								role="menu"
								tabindex="-1"
								class="absolute left-0 z-40 mt-2 w-64 origin-top-left rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg"
							>
								{#each facetMeta as f (f.key)}
									{@const active = f.values.length > 0}
									<div class="relative">
										<button
											type="button"
											role="menuitem"
											aria-haspopup="menu"
											aria-expanded={openSub === f.key}
											onmouseenter={() => openSubmenu(f.key)}
											onclick={() => {
												openSub = openSub === f.key ? null : f.key;
												valueQuery = '';
											}}
											class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-2 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted aria-expanded:bg-muted"
										>
											<span class="flex-1">{f.label}</span>
											{#if active}
												<span class="max-w-[7.5rem] truncate text-xs font-medium text-brand">
													{facetSummary(f)}
												</span>
											{/if}
											<ChevronRight class="size-4 shrink-0 text-muted-foreground" />
										</button>

										{#if openSub === f.key}
											<!-- value submenu: flyout right on desktop, stacked on mobile.
											     Multi-select: clicking toggles a value and keeps the menu open. -->
											<div
												role="menu"
												tabindex="-1"
												class="absolute top-full left-0 z-50 mt-1 w-[calc(100%-0.5rem)] rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg sm:top-0 sm:left-full sm:mt-0 sm:ml-1.5 sm:w-56"
											>
												{#if f.options.length > 10}
													<div class="px-1 pb-1.5">
														<!-- svelte-ignore a11y_autofocus -->
														<input
															bind:value={valueQuery}
															autofocus
															type="text"
															placeholder={td.filterValueSearch}
															aria-label={td.filterValueSearch}
															class="h-8 w-full rounded-md border border-border bg-card px-2.5 text-sm text-foreground outline-none placeholder:text-muted-foreground focus-visible:border-ring focus-visible:ring-2 focus-visible:ring-ring/30"
														/>
													</div>
												{/if}
												<div class="max-h-60 overflow-y-auto">
													<button
														type="button"
														role="menuitemradio"
														aria-checked={f.values.length === 0}
														onclick={() => clearFacet(f.key)}
														class={[
															'flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm transition-colors outline-none hover:bg-muted focus-visible:bg-muted',
															f.values.length === 0 ? 'text-foreground' : 'text-muted-foreground'
														]}
													>
														<span class="flex-1">{td.anyOption}</span>
														{#if f.values.length === 0}<Check class="size-4 text-brand" />{/if}
													</button>
													{#each optionsFor(f) as opt (opt.value)}
														{@const checked = f.values.includes(opt.value)}
														<button
															type="button"
															role="menuitemcheckbox"
															aria-checked={checked}
															onclick={() => toggleValue(f.key, opt.value)}
															class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
														>
															<span
																class={[
																	'flex size-4 shrink-0 items-center justify-center rounded-[4px] border transition-colors',
																	checked
																		? 'border-brand bg-brand text-primary-foreground'
																		: 'border-muted-foreground/40'
																]}
															>
																{#if checked}<Check class="size-3" />{/if}
															</span>
															<span class="flex-1 truncate">{opt.label}</span>
														</button>
													{:else}
														<p class="px-2.5 py-3 text-center text-xs text-muted-foreground">—</p>
													{/each}
												</div>
											</div>
										{/if}
									</div>
								{/each}

								<div class="my-1.5 h-px bg-border"></div>

								<!-- With-sources toggle -->
								<button
									type="button"
									role="menuitemcheckbox"
									aria-checked={sourcesOnly}
									onmouseenter={() => (openSub = null)}
									onclick={() => (sourcesOnly = !sourcesOnly)}
									class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-2 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
								>
									<span class="flex-1">{td.facets.sources}</span>
									<span
										class={[
											'flex size-4 items-center justify-center rounded-[4px] border transition-colors',
											sourcesOnly
												? 'border-brand bg-brand text-primary-foreground'
												: 'border-muted-foreground/40'
										]}
									>
										{#if sourcesOnly}<Check class="size-3" />{/if}
									</span>
								</button>

								{#if hasActiveFilters}
									<div class="my-1.5 h-px bg-border"></div>
									<button
										type="button"
										onmouseenter={() => (openSub = null)}
										onclick={() => {
											resetFilters();
											closeFilters();
										}}
										class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-2 text-left text-sm text-muted-foreground transition-colors outline-none hover:bg-muted hover:text-foreground focus-visible:bg-muted"
									>
										<X class="size-4" />
										<span class="flex-1">{td.clearAll}</span>
									</button>
								{/if}
							</div>
						{/if}
					</div>

					<!-- Show (page size) + Sort, grouped just after Filter -->
					<div class="flex items-center gap-2">
						<!-- Show dropdown -->
						<div class="relative" use:clickOutside={() => (showOpen = false)}>
							<button
								type="button"
								onclick={() => {
									showOpen = !showOpen;
									filtersOpen = false;
									sortOpen = false;
								}}
								aria-expanded={showOpen}
								aria-haspopup="listbox"
								class="inline-flex h-9 items-center gap-1.5 rounded-lg border border-border bg-transparent px-3 text-sm text-muted-foreground transition-colors outline-none hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring/30 aria-expanded:bg-muted aria-expanded:text-foreground"
							>
								<span class="hidden sm:inline">{td.show}:</span>
								<span class="font-medium text-foreground">
									{perPage === 'all' ? td.showAll : perPage}
								</span>
								<ChevronDown class="size-3.5 opacity-60" />
							</button>

							{#if showOpen}
								<div
									role="listbox"
									tabindex="-1"
									class="absolute right-0 z-40 mt-2 w-32 origin-top-right rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg"
								>
									{#each perPageOptions as opt (opt)}
										<button
											type="button"
											role="option"
											aria-selected={perPage === opt}
											onclick={() => {
												perPage = opt;
												showOpen = false;
											}}
											class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-2 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
										>
											<span class="flex-1">{opt === 'all' ? td.showAll : opt}</span>
											{#if perPage === opt}<Check class="size-4 text-brand" />{/if}
										</button>
									{/each}
								</div>
							{/if}
						</div>

						<!-- Sort dropdown -->
						<div class="relative" use:clickOutside={() => (sortOpen = false)}>
							<button
								type="button"
								onclick={() => {
									sortOpen = !sortOpen;
									filtersOpen = false;
									showOpen = false;
								}}
								aria-expanded={sortOpen}
								aria-haspopup="listbox"
								class="inline-flex h-9 items-center gap-1.5 rounded-lg border border-border bg-transparent px-3 text-sm text-muted-foreground transition-colors outline-none hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring/30 aria-expanded:bg-muted aria-expanded:text-foreground"
							>
								<ArrowUpDown class="size-3.5 opacity-70" />
								<span class="hidden sm:inline">{td.sort}:</span>
								<span class="font-medium text-foreground">
									{td.sortOptions[sortBy as keyof typeof td.sortOptions]}
								</span>
								<ChevronDown class="size-3.5 opacity-60" />
							</button>

							{#if sortOpen}
								<div
									role="listbox"
									tabindex="-1"
									class="absolute right-0 z-40 mt-2 w-48 origin-top-right rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg"
								>
									{#each sortKeys as key (key)}
										<button
											type="button"
											role="option"
											aria-selected={sortBy === key}
											onclick={() => {
												sortBy = key;
												sortOpen = false;
											}}
											class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-2 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
										>
											<span class="flex-1">{td.sortOptions[key]}</span>
											{#if sortBy === key}<Check class="size-4 text-brand" />{/if}
										</button>
									{/each}
								</div>
							{/if}
						</div>
					</div>
				</div>
			</div>
		</section>

	<!-- ── Results: a quiet stack of cards ─────────────────────────────────── -->
	<section class="mx-auto max-w-5xl px-5 py-4 sm:px-6 sm:py-6">
		{#if incidents.length > 0}
			<ul class="space-y-3">
				{#each incidents as incident (incident.id)}
					<li>
						<a
							href={incidentHref(incident)}
							class="group relative flex items-center gap-4 rounded-xl border border-border bg-card px-5 py-4 outline-none transition duration-200 [transition-timing-function:cubic-bezier(0.22,1,0.36,1)] hover:-translate-y-px hover:border-brand/40 hover:shadow-[0_10px_28px_-12px] hover:shadow-brand/35 focus-visible:border-brand/40 focus-visible:ring-2 focus-visible:ring-brand"
						>
							<div class="min-w-0 flex-1">
								<!-- kicker: type label + date -->
								<div class="flex flex-col gap-0.5 sm:flex-row sm:items-center sm:justify-between sm:gap-3">
									<span class="flex min-w-0 items-center gap-2">
										<span class="truncate text-[11px] font-bold tracking-wider text-brand uppercase">
											{typeLabel(incident.incident_type, lang)}
										</span>
										<EvidenceBadge level={incident.evidence_level} {lang} />
									</span>
									<time class="tnum shrink-0 text-xs text-muted-foreground">
										{formatDate(rawDate(incident), lang) ?? t.recent.undated}
									</time>
								</div>

								<!-- title: the hero of the card -->
								<h2
									class="mt-1.5 line-clamp-2 text-base leading-snug font-bold text-foreground transition-colors group-hover:text-brand sm:text-lg"
								>
									{incident.title ?? '—'}
								</h2>

								<!-- victim · actor -->
								<div class="mt-2 flex min-w-0 flex-wrap items-center gap-x-2.5 gap-y-1 text-sm">
									<span class="truncate font-medium text-foreground">
										{incident.victim_name ?? t.recent.unknownTarget}
									</span>
									<span class="text-muted-foreground/40" aria-hidden="true">·</span>
									<span class="truncate font-medium text-brand">
										{incident.attacker_name ?? t.recent.unknownActor}
									</span>
								</div>
							</div>

							<!-- evidence anchor + open affordance -->
							<div class="flex shrink-0 items-center gap-3.5 self-stretch pl-1">
								<div class="flex flex-col items-end justify-center">
									<span class="tnum text-lg leading-none font-semibold text-foreground">
										{incident.evidence_count}
									</span>
									<span class="mt-1 text-[10px] font-medium tracking-wide text-muted-foreground uppercase">
										{t.recent.sources}
									</span>
								</div>
								<ChevronRight
									class="hidden size-4 shrink-0 text-muted-foreground/35 transition-all duration-200 ease-out group-hover:translate-x-0.5 group-hover:text-brand sm:block"
								/>
							</div>
						</a>
					</li>
				{/each}
			</ul>
		{:else if isLoading}
			<!-- Skeleton cards: structure first, never a spinner in the content well. -->
			<ul class="space-y-3">
				{#each Array(8) as _, i (i)}
					<li class="flex animate-pulse items-center gap-4 rounded-xl border border-border bg-card px-5 py-4">
						<div class="min-w-0 flex-1">
							<div class="flex items-center justify-between gap-3">
								<div class="h-2.5 w-24 rounded bg-muted"></div>
								<div class="h-2.5 w-16 rounded bg-muted"></div>
							</div>
							<div class="mt-2.5 h-5 w-2/3 rounded bg-muted"></div>
							<div class="mt-2.5 h-3 w-2/5 rounded bg-muted"></div>
						</div>
						<div class="flex shrink-0 flex-col items-end gap-1.5">
							<div class="h-5 w-6 rounded bg-muted"></div>
							<div class="h-2 w-12 rounded bg-muted"></div>
						</div>
					</li>
				{/each}
			</ul>
		{:else}
			<div class="py-24 text-center">
				<p class="text-base font-semibold text-foreground">{td.emptyTitle}</p>
				<p class="mt-2 text-sm text-muted-foreground">{td.emptyBody}</p>
				{#if hasActiveFilters}
					<button
						type="button"
						onclick={resetFilters}
						class="mt-6 inline-flex h-10 items-center rounded-lg border border-border bg-transparent px-4 text-sm font-semibold text-foreground transition-colors outline-none hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring/30"
					>
						{td.clearFilters}
					</button>
				{/if}
			</div>
		{/if}

		{#if loadError}
			<div class="flex flex-col items-center gap-3 py-8 text-center">
				<p class="text-sm font-semibold text-brand">{loadError}</p>
				<button
					type="button"
					onclick={() => (isInfinite ? loadNextPage() : loadPage(page, true))}
					class="inline-flex h-9 items-center rounded-lg border border-border bg-transparent px-4 text-sm font-semibold transition-colors outline-none hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring/30"
				>
					{td.retry}
				</button>
			</div>
		{:else if isInfinite}
			<!-- "Show all" mode: infinite scroll -->
			<div
				bind:this={sentinel}
				class="flex min-h-16 flex-col items-center justify-center gap-3 py-8 text-center"
			>
				{#if isLoading && incidents.length > 0}
					<p class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">
						{td.loadingMore}
					</p>
				{:else if hasMore}
					<button
						type="button"
						onclick={loadNextPage}
						class="inline-flex h-9 items-center rounded-lg border border-border bg-transparent px-4 text-sm font-semibold transition-colors outline-none hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring/30"
					>
						{td.loadMore}
					</button>
				{:else if incidents.length > 0}
					<p class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">
						{td.endOfResults}
					</p>
				{/if}
			</div>
		{:else if totalPages > 1}
			<!-- Paginated mode: a windowed pager -->
			<nav class="mt-10 flex flex-wrap items-center justify-center gap-1.5" aria-label={t.common.pagination}>
				<button
					type="button"
					onclick={() => goToPage(page - 1)}
					disabled={page <= 1}
					aria-label={td.prevPage}
					class="inline-flex size-9 items-center justify-center rounded-lg border border-border text-muted-foreground transition-colors outline-none hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring/30 disabled:pointer-events-none disabled:opacity-40"
				>
					<ChevronLeft class="size-4" />
				</button>
				{#each pageItems as item, i (item === 'gap' ? `gap-${i}` : item)}
					{#if item === 'gap'}
						<span class="px-1 text-sm text-muted-foreground">…</span>
					{:else}
						<button
							type="button"
							onclick={() => goToPage(item)}
							aria-current={item === page ? 'page' : undefined}
							class={[
								'tnum inline-flex h-9 min-w-9 items-center justify-center rounded-lg border px-2 text-sm transition-colors outline-none focus-visible:ring-2 focus-visible:ring-ring/30',
								item === page
									? 'border-brand bg-brand/10 font-semibold text-brand'
									: 'border-border text-muted-foreground hover:bg-muted hover:text-foreground'
							]}
						>
							{item}
						</button>
					{/if}
				{/each}
				<button
					type="button"
					onclick={() => goToPage(page + 1)}
					disabled={page >= totalPages}
					aria-label={td.nextPage}
					class="inline-flex size-9 items-center justify-center rounded-lg border border-border text-muted-foreground transition-colors outline-none hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring/30 disabled:pointer-events-none disabled:opacity-40"
				>
					<ChevronRight class="size-4" />
				</button>
			</nav>
			<p class="tnum mt-3 text-center text-xs text-muted-foreground">
				{td.pageInfo(page, totalPages)}
			</p>
		{/if}
	</section>
</main>
