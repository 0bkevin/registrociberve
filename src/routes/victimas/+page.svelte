<script lang="ts">
	import { page as pageState } from '$app/state';
	import { getContext } from 'svelte';
	import { Check, ChevronDown, ChevronLeft, ChevronRight, Search } from '@lucide/svelte';

	import EntityMark from '$lib/components/EntityMark.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { copy, formatDate, orgTypeLabel, sectorLabel } from '$lib/i18n';
	import { buildSeoTitle, createBreadcrumbJsonLd, createItemListJsonLd, localeFor, localizedPath } from '$lib/seo';

	type Victim = {
		id: string;
		name: string | null;
		website_url: string | null;
		domain: string | null;
		sector: string | null;
		industry: string | null;
		organization_type: string | null;
		country: string | null;
		incident_count: number;
		first_incident_date: string | null;
		last_incident_date: string | null;
		latest_incident_id: string | null;
		latest_incident_title: string | null;
		logo_path: string | null;
	};

	type VictimsPageData = {
		victims: Victim[];
		summary: { total: number; sectors: number; countries: number; linked_incidents: number };
	};

	let { data }: { data: VictimsPageData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));
	const e = $derived(t.entity);
	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));
	const fmt = $derived((n: number) => nf.format(n));
	const seoTitle = $derived(buildSeoTitle(e.victimsMetaTitle));
	const victimsStructuredData = $derived([
		createBreadcrumbJsonLd(pageState.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: t.nav.targets, path: '/victimas' }
		]),
		createItemListJsonLd(
			pageState.url.origin,
			data.victims.slice(0, 30).map((victim) => ({
				name: victim.name ?? t.recent.unknownTarget,
				path: `/victimas/${encodeURIComponent(victim.id)}`,
				description: [victim.domain, victim.sector ? sectorLabel(victim.sector, lang) : null]
					.filter(Boolean)
					.join(' · ')
			}))
		)
	]);

	type Sort = 'incidents_desc' | 'latest_desc' | 'name_asc';

	let search = $state('');
	let sectorFilter = $state('all');
	let sortBy = $state<Sort>('incidents_desc');

	const victimHref = (v: Victim) => localizedPath(`/victimas/${encodeURIComponent(v.id)}`, lang);
	const metaLine = (v: Victim) => {
		const parts: string[] = [];
		if (v.domain) parts.push(v.domain);
		if (v.organization_type) parts.push(orgTypeLabel(v.organization_type, lang));
		return parts;
	};

	const summaryMetrics = $derived([
		{ label: e.statsRecords, value: data.summary.total },
		{ label: e.statsSectors, value: data.summary.sectors },
		{ label: e.statsIncidentRelationships, value: data.summary.linked_incidents }
	]);

	const sectorOptions = $derived(
		[...new Set(data.victims.map((v) => v.sector).filter((value): value is string => Boolean(value)))].sort()
	);

	const filtered = $derived.by(() => {
		const q = search.trim().toLowerCase();
		return data.victims
			.filter((v) => {
				const matchesSearch =
					q.length === 0 ||
					[v.name, v.domain, v.sector, v.industry, v.organization_type, v.country]
						.filter(Boolean)
						.join(' ')
						.toLowerCase()
						.includes(q);
				const matchesSector = sectorFilter === 'all' || v.sector === sectorFilter;
				return matchesSearch && matchesSector;
			})
			.sort((l, r) => {
				if (sortBy === 'name_asc') return (l.name ?? '').localeCompare(r.name ?? '');
				if (sortBy === 'latest_desc')
					return (r.last_incident_date ?? '').localeCompare(l.last_incident_date ?? '');
				return r.incident_count - l.incident_count || (l.name ?? '').localeCompare(r.name ?? '');
			});
	});

	const hasActiveFilters = $derived(search.trim() !== '' || sectorFilter !== 'all');
	function resetFilters() {
		search = '';
		sectorFilter = 'all';
	}

	// ── Pagination: mirrors the incidents directory (Show + pager + infinite) ──
	type PerPage = '15' | '30' | '60' | 'all';
	const perPageOptions: PerPage[] = ['15', '30', '60', 'all'];
	const INFINITE_CHUNK = 30;

	let perPage = $state<PerPage>('15');
	let page = $state(1);
	let infiniteCount = $state(INFINITE_CHUNK);
	let showOpen = $state(false);
	let sentinel = $state<HTMLDivElement>();

	const isInfinite = $derived(perPage === 'all');
	const totalPages = $derived(
		isInfinite ? 1 : Math.max(1, Math.ceil(filtered.length / Number(perPage)))
	);
	const visible = $derived.by(() => {
		if (isInfinite) return filtered.slice(0, infiniteCount);
		const size = Number(perPage);
		return filtered.slice((page - 1) * size, page * size);
	});
	const hasMore = $derived(isInfinite && infiniteCount < filtered.length);

	// A windowed page list (with gaps): 1 … current-1 current current+1 … N.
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

	function goToPage(target: number) {
		const clamped = Math.min(totalPages, Math.max(1, target));
		if (clamped === page) return;
		page = clamped;
		window.scrollTo({ top: 0, behavior: 'smooth' });
	}
	function revealMore() {
		infiniteCount = Math.min(filtered.length, infiniteCount + INFINITE_CHUNK);
	}

	// Reset to the first page whenever the result set or page size changes.
	$effect(() => {
		void filtered;
		void perPage;
		page = 1;
		infiniteCount = INFINITE_CHUNK;
	});

	// Infinite scroll (only in "all" mode): reveal the next chunk near the end.
	$effect(() => {
		if (!isInfinite || !sentinel) return;
		const observer = new IntersectionObserver(
			(entries) => {
				if (entries.some((entry) => entry.isIntersecting)) revealMore();
			},
			{ rootMargin: '720px 0px' }
		);
		observer.observe(sentinel);
		return () => observer.disconnect();
	});

	// ── Menus ───────────────────────────────────────────────────────────────
	const sortKeys: { key: Sort; label: () => string }[] = [
		{ key: 'incidents_desc', label: () => e.sortMost },
		{ key: 'latest_desc', label: () => e.sortLatest },
		{ key: 'name_asc', label: () => e.sortName }
	];
	const sortLabel = $derived(sortKeys.find((s) => s.key === sortBy)?.label() ?? '');

	let sectorOpen = $state(false);
	let sortOpen = $state(false);

	function clickOutside(node: HTMLElement, onOutside: () => void) {
		const handler = (ev: MouseEvent) => {
			if (!node.contains(ev.target as Node)) onOutside();
		};
		document.addEventListener('mousedown', handler, true);
		return {
			destroy() {
				document.removeEventListener('mousedown', handler, true);
			}
		};
	}
</script>

<SeoHead
	title={seoTitle}
	description={e.victimsMetaDescription}
	canonicalPath="/victimas"
	locale={localeFor(lang)}
	structuredData={victimsStructuredData}
/>

<svelte:window
	onkeydown={(ev) =>
		ev.key === 'Escape' && ((sectorOpen = false), (sortOpen = false), (showOpen = false))}
/>

<main class="bg-background text-foreground">
	<!-- ── Header + controls ───────────────────────────────────────────────── -->
	<section>
		<div class="mx-auto max-w-5xl px-5 pt-12 pb-6 sm:px-6 sm:pt-20">
			<div class="flex flex-wrap items-end justify-between gap-x-4 gap-y-2">
				<h1 class="text-3xl font-bold tracking-tight text-balance sm:text-4xl">
					{t.nav.targets}
				</h1>
				<span
					class="tnum inline-flex shrink-0 items-center gap-2 rounded-full border border-border bg-card px-3 py-1 text-xs font-medium text-muted-foreground"
				>
					<span class="size-1.5 rounded-full bg-brand" aria-hidden="true"></span>
					{e.victimsCount(filtered.length)}
				</span>
			</div>

			<dl class="mt-5 flex flex-wrap items-baseline gap-x-6 gap-y-2.5">
				{#each summaryMetrics as metric (metric.label)}
					<div class="flex items-baseline gap-1.5">
						<dt class="order-2 text-sm text-muted-foreground">{metric.label}</dt>
						<dd class="tnum order-1 text-lg font-semibold text-foreground">{fmt(metric.value)}</dd>
					</div>
				{/each}
			</dl>

			<div class="mt-6 flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-center sm:gap-2">
				<!-- Search -->
				<label class="relative w-full sm:min-w-[14rem] sm:flex-1">
					<Search
						class="pointer-events-none absolute top-1/2 left-3.5 size-4 -translate-y-1/2 text-muted-foreground"
					/>
					<input
						bind:value={search}
						type="search"
						class="h-11 w-full rounded-lg border border-transparent bg-muted/50 pr-3.5 pl-10 text-sm text-foreground transition-colors outline-none placeholder:text-muted-foreground focus-visible:border-ring focus-visible:bg-background focus-visible:ring-2 focus-visible:ring-ring/30"
						placeholder={e.searchVictims}
						aria-label={e.searchVictims}
					/>
				</label>

				<!-- Filter controls -->
				<div class="flex flex-wrap items-center gap-2 sm:contents">
					<!-- Sector facet -->
					<div class="relative sm:ml-auto" use:clickOutside={() => (sectorOpen = false)}>
						<button
							type="button"
							onclick={() => {
								sectorOpen = !sectorOpen;
								sortOpen = false;
								showOpen = false;
							}}
							aria-expanded={sectorOpen}
							aria-haspopup="listbox"
							class={[
								'inline-flex h-9 items-center gap-1.5 rounded-lg border bg-transparent px-3 text-sm transition-colors outline-none focus-visible:ring-2 focus-visible:ring-ring/30 aria-expanded:bg-muted',
								sectorFilter !== 'all'
									? 'border-brand/30 text-foreground'
									: 'border-border text-muted-foreground hover:bg-muted hover:text-foreground'
							]}
						>
							<span class="text-muted-foreground">{e.sectorFacet}:</span>
							<span class="font-medium {sectorFilter !== 'all' ? 'text-brand' : 'text-foreground'}">
								{sectorFilter === 'all' ? t.directory.anyOption : sectorLabel(sectorFilter, lang)}
							</span>
							<ChevronDown class="size-3.5 opacity-60" />
						</button>
	
						{#if sectorOpen}
							<div
								role="listbox"
								tabindex="-1"
								class="absolute right-0 z-40 mt-2 max-h-72 w-56 origin-top-right overflow-y-auto rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg"
							>
								<button
									type="button"
									role="option"
									aria-selected={sectorFilter === 'all'}
									onclick={() => {
										sectorFilter = 'all';
										sectorOpen = false;
									}}
									class={[
										'flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm transition-colors outline-none hover:bg-muted focus-visible:bg-muted',
										sectorFilter === 'all' ? 'text-foreground' : 'text-muted-foreground'
									]}
								>
									<span class="flex-1">{t.directory.anyOption}</span>
									{#if sectorFilter === 'all'}<Check class="size-4 text-brand" />{/if}
								</button>
								{#each sectorOptions as opt (opt)}
									<button
										type="button"
										role="option"
										aria-selected={sectorFilter === opt}
										onclick={() => {
											sectorFilter = opt;
											sectorOpen = false;
										}}
										class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
									>
										<span class="flex-1 truncate">{sectorLabel(opt, lang)}</span>
										{#if sectorFilter === opt}<Check class="size-4 text-brand" />{/if}
									</button>
								{/each}
							</div>
						{/if}
					</div>
	
					<!-- Show (page size) -->
					<div class="relative" use:clickOutside={() => (showOpen = false)}>
						<button
							type="button"
							onclick={() => {
								showOpen = !showOpen;
								sectorOpen = false;
								sortOpen = false;
							}}
							aria-expanded={showOpen}
							aria-haspopup="listbox"
							class="inline-flex h-9 items-center gap-1.5 rounded-lg border border-border bg-transparent px-3 text-sm text-muted-foreground transition-colors outline-none hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring/30 aria-expanded:bg-muted aria-expanded:text-foreground"
						>
							<span class="hidden sm:inline">{t.directory.show}:</span>
							<span class="font-medium text-foreground">
								{perPage === 'all' ? t.directory.showAll : perPage}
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
										<span class="flex-1">{opt === 'all' ? t.directory.showAll : opt}</span>
										{#if perPage === opt}<Check class="size-4 text-brand" />{/if}
									</button>
								{/each}
							</div>
						{/if}
					</div>
	
					<!-- Sort -->
					<div class="relative" use:clickOutside={() => (sortOpen = false)}>
						<button
							type="button"
							onclick={() => {
								sortOpen = !sortOpen;
								sectorOpen = false;
								showOpen = false;
							}}
							aria-expanded={sortOpen}
							aria-haspopup="listbox"
							class="inline-flex h-9 items-center gap-1.5 rounded-lg border border-border bg-transparent px-3 text-sm text-muted-foreground transition-colors outline-none hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring/30 aria-expanded:bg-muted aria-expanded:text-foreground"
						>
							<span class="hidden sm:inline">{t.directory.sort}:</span>
							<span class="font-medium text-foreground">{sortLabel}</span>
							<ChevronDown class="size-3.5 opacity-60" />
						</button>
	
						{#if sortOpen}
							<div
								role="listbox"
								tabindex="-1"
								class="absolute right-0 z-40 mt-2 w-48 origin-top-right rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg"
							>
								{#each sortKeys as s (s.key)}
									<button
										type="button"
										role="option"
										aria-selected={sortBy === s.key}
										onclick={() => {
											sortBy = s.key;
											sortOpen = false;
										}}
										class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-2 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
									>
										<span class="flex-1">{s.label()}</span>
										{#if sortBy === s.key}<Check class="size-4 text-brand" />{/if}
									</button>
								{/each}
							</div>
						{/if}
					</div>
				</div>
			</div>
		</div>
	</section>

	<!-- ── Results ─────────────────────────────────────────────────────────── -->
	<section class="mx-auto max-w-5xl px-5 py-4 sm:px-6 sm:py-6">
		{#if filtered.length > 0}
			<ul class="space-y-3">
				{#each visible as v (v.id)}
					<li>
						<a
							href={victimHref(v)}
							class="group relative flex items-center gap-4 rounded-xl border border-border bg-card px-5 py-4 outline-none transition duration-200 [transition-timing-function:cubic-bezier(0.22,1,0.36,1)] hover:-translate-y-px hover:border-brand/40 hover:shadow-[0_10px_28px_-12px] hover:shadow-brand/35 focus-visible:border-brand/40 focus-visible:ring-2 focus-visible:ring-brand"
						>
							<EntityMark name={v.name} src={v.logo_path} size="lg" />
							<div class="min-w-0 flex-1">
								<!-- kicker: sector + last seen -->
								<div class="flex flex-col gap-0.5 sm:flex-row sm:items-center sm:justify-between sm:gap-3">
									<span class="truncate text-[11px] font-bold tracking-wider text-brand uppercase">
										{v.sector ? sectorLabel(v.sector, lang) : e.noSector}
									</span>
									<time class="tnum shrink-0 text-xs text-muted-foreground">
										{formatDate(v.last_incident_date, lang) ?? t.recent.undated}
									</time>
								</div>

								<!-- name: the hero of the card -->
								<h2
									class="mt-1.5 line-clamp-2 text-base leading-snug font-bold text-foreground transition-colors group-hover:text-brand sm:text-lg"
								>
									{v.name ?? t.recent.unknownTarget}
								</h2>

								{#if metaLine(v).length}
									<!-- domain · org type -->
									<div class="mt-2 flex min-w-0 flex-wrap items-center gap-x-2.5 gap-y-1 text-sm text-muted-foreground">
										{#each metaLine(v) as part, i (i)}
											{#if i > 0}<span class="text-muted-foreground/40" aria-hidden="true">·</span>{/if}
											<span class="truncate">{part}</span>
										{/each}
									</div>
								{/if}
							</div>

							<!-- incident anchor + open affordance -->
							<div class="flex shrink-0 items-center gap-3.5 self-stretch pl-1">
								<div class="flex flex-col items-end justify-center">
									<span class="tnum text-lg leading-none font-semibold text-foreground">
										{v.incident_count}
									</span>
									<span class="mt-1 text-[10px] font-medium tracking-wide text-muted-foreground uppercase">
										{t.stats.incidents}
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
		{:else}
			<div class="py-24 text-center">
				<p class="text-base font-semibold text-foreground">{e.emptyVictims}</p>
				<p class="mt-2 text-sm text-muted-foreground">{e.emptyBody}</p>
				{#if hasActiveFilters}
					<button
						type="button"
						onclick={resetFilters}
						class="mt-6 inline-flex h-10 items-center rounded-lg border border-border bg-transparent px-4 text-sm font-semibold text-foreground transition-colors outline-none hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring/30"
					>
						{t.directory.clearFilters}
					</button>
				{/if}
			</div>
		{/if}

		{#if filtered.length > 0}
			{#if isInfinite}
				<div
					bind:this={sentinel}
					class="flex min-h-16 flex-col items-center justify-center gap-3 py-8 text-center"
				>
					{#if hasMore}
						<button
							type="button"
							onclick={revealMore}
							class="inline-flex h-9 items-center rounded-lg border border-border bg-transparent px-4 text-sm font-semibold transition-colors outline-none hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring/30"
						>
							{t.directory.loadMore}
						</button>
					{:else}
						<p class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">
							{t.directory.endOfResults}
						</p>
					{/if}
				</div>
			{:else if totalPages > 1}
				<nav
					class="mt-10 flex flex-wrap items-center justify-center gap-1.5"
					aria-label={t.common.pagination}
				>
					<button
						type="button"
						onclick={() => goToPage(page - 1)}
						disabled={page <= 1}
						aria-label={t.directory.prevPage}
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
						aria-label={t.directory.nextPage}
						class="inline-flex size-9 items-center justify-center rounded-lg border border-border text-muted-foreground transition-colors outline-none hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring/30 disabled:pointer-events-none disabled:opacity-40"
					>
						<ChevronRight class="size-4" />
					</button>
				</nav>
				<p class="tnum mt-3 text-center text-xs text-muted-foreground">
					{t.directory.pageInfo(page, totalPages)}
				</p>
			{/if}
		{/if}
	</section>
</main>
