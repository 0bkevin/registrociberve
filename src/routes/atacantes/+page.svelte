<script lang="ts">
	import { page as pageState } from '$app/state';
	import { getContext } from 'svelte';
	import { Check, ChevronDown, ChevronLeft, ChevronRight, Search } from '@lucide/svelte';

	import EntityMark from '$lib/components/EntityMark.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { actorTypeLabel, copy, formatDate, technicalDescriptorLabel } from '$lib/i18n';
	import { buildSeoTitle, createBreadcrumbJsonLd, createItemListJsonLd, localeFor } from '$lib/seo';

	type Attacker = {
		id: string;
		name: string | null;
		aliases: string[];
		actor_type: string | null;
		summary: string | null;
		malware_type: string | null;
		malware_family: string | null;
		variant: string | null;
		attack_vector: string | null;
		incident_count: number;
		first_incident_date: string | null;
		last_incident_date: string | null;
		latest_incident_slug: string | null;
		latest_incident_source_key: string | null;
		latest_incident_title: string | null;
		logo_path: string | null;
	};

	type AttackersPageData = {
		attackers: Attacker[];
		summary: { total: number; actor_types: number; linked_incidents: number; with_aliases: number };
	};

	let { data }: { data: AttackersPageData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));
	const e = $derived(t.entity);
	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));
	const fmt = $derived((n: number) => nf.format(n));
	const seoTitle = $derived(buildSeoTitle(e.actorsMetaTitle));
	const attackersStructuredData = $derived([
		createBreadcrumbJsonLd(pageState.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: t.nav.actors, path: '/atacantes' }
		]),
		createItemListJsonLd(
			pageState.url.origin,
			data.attackers.slice(0, 30).map((attacker) => ({
				name: attacker.name ?? t.recent.unknownActor,
				path: `/atacantes/${encodeURIComponent(attacker.id)}`,
				description: attacker.summary ?? actorTypeLabel(attacker.actor_type, lang)
			}))
		)
	]);

	type Sort = 'incidents_desc' | 'latest_desc' | 'name_asc';

	let search = $state('');
	let typeFilter = $state('all');
	let sortBy = $state<Sort>('incidents_desc');

	const attackerHref = (a: Attacker) => `/atacantes/${encodeURIComponent(a.id)}`;
	const aliasLine = (a: Attacker, currentLang: typeof lang) => {
		const parts: string[] = [];
		if (a.aliases.length)
			parts.push(a.aliases.slice(0, 2).join(', ') + (a.aliases.length > 2 ? ` +${a.aliases.length - 2}` : ''));
		const tech = technicalDescriptorLabel(a.malware_family ?? a.attack_vector, currentLang);
		if (tech) parts.push(tech);
		return parts;
	};
	const barWidth = (count: number, peak: number) => `${peak > 0 ? (count / peak) * 100 : 0}%`;

	const summaryMetrics = $derived([
		{ label: e.statsRecords, value: data.summary.total },
		{ label: e.statsActorTypes, value: data.summary.actor_types },
		{ label: e.statsIncidentRelationships, value: data.summary.linked_incidents },
		{ label: e.statsWithAliases, value: data.summary.with_aliases }
	]);

	const actorTypeRows = $derived.by(() => {
		const counts = new Map<string, number>();
		for (const attacker of data.attackers) {
			if (!attacker.actor_type) continue;
			counts.set(attacker.actor_type, (counts.get(attacker.actor_type) ?? 0) + 1);
		}

		return [...counts.entries()]
			.map(([key, count]) => ({ key, label: actorTypeLabel(key, lang), count }))
			.sort((left, right) => right.count - left.count || left.label.localeCompare(right.label))
			.slice(0, 6);
	});
	const actorTypePeak = $derived(Math.max(1, ...actorTypeRows.map((row) => row.count)));

	const topActorRows = $derived(
		data.attackers
			.filter((attacker) => attacker.incident_count > 0)
			.slice()
			.sort(
				(left, right) =>
					right.incident_count - left.incident_count || (left.name ?? '').localeCompare(right.name ?? '')
			)
			.slice(0, 6)
			.map((attacker) => ({
				key: attacker.id,
				label: attacker.name ?? t.recent.unknownActor,
				count: attacker.incident_count,
				href: attackerHref(attacker),
				logo_path: attacker.logo_path
			}))
	);
	const topActorPeak = $derived(Math.max(1, ...topActorRows.map((row) => row.count)));

	const typeOptions = $derived(
		[...new Set(data.attackers.map((a) => a.actor_type).filter((v): v is string => Boolean(v)))].sort()
	);

	const filtered = $derived.by(() => {
		const q = search.trim().toLowerCase();
		return data.attackers
			.filter((a) => {
				const matchesSearch =
					q.length === 0 ||
					[a.name, ...a.aliases, a.actor_type, a.summary, a.malware_family, a.attack_vector]
						.filter(Boolean)
						.join(' ')
						.toLowerCase()
						.includes(q);
				const matchesType = typeFilter === 'all' || a.actor_type === typeFilter;
				return matchesSearch && matchesType;
			})
			.sort((l, r) => {
				if (sortBy === 'name_asc') return (l.name ?? '').localeCompare(r.name ?? '');
				if (sortBy === 'latest_desc')
					return (r.last_incident_date ?? '').localeCompare(l.last_incident_date ?? '');
				return r.incident_count - l.incident_count || (l.name ?? '').localeCompare(r.name ?? '');
			});
	});

	const hasActiveFilters = $derived(search.trim() !== '' || typeFilter !== 'all');
	function resetFilters() {
		search = '';
		typeFilter = 'all';
	}
	function selectTypeFilter(key: string) {
		typeFilter = typeFilter === key ? 'all' : key;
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

	let typeOpen = $state(false);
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
	description={e.actorsMetaDescription}
	canonicalPath="/atacantes"
	locale={localeFor(lang)}
	structuredData={attackersStructuredData}
/>

<svelte:window
	onkeydown={(ev) =>
		ev.key === 'Escape' && ((typeOpen = false), (sortOpen = false), (showOpen = false))}
/>

<main class="bg-background text-foreground">
	<!-- ── Header + controls ───────────────────────────────────────────────── -->
	<section>
		<div class="mx-auto max-w-5xl px-6 pt-14 pb-6 sm:pt-20">
			<div class="flex flex-wrap items-end justify-between gap-x-4 gap-y-2">
				<h1 class="text-3xl font-bold tracking-tight text-balance sm:text-4xl">
					{t.nav.actors}
				</h1>
				<span
					class="tnum inline-flex shrink-0 items-center gap-2 rounded-full border border-border bg-card px-3 py-1 text-xs font-medium text-muted-foreground"
				>
					<span class="size-1.5 rounded-full bg-brand" aria-hidden="true"></span>
					{e.actorsCount(filtered.length)}
				</span>
			</div>

			<dl
				class="mt-5 grid overflow-hidden rounded-xl border border-border bg-muted/20 divide-y divide-border sm:grid-cols-4 sm:divide-x sm:divide-y-0"
			>
				{#each summaryMetrics as metric (metric.label)}
					<div class="px-4 py-3">
						<dt class="text-xs font-medium text-muted-foreground">{metric.label}</dt>
						<dd class="tnum mt-1 text-lg font-bold text-foreground">{fmt(metric.value)}</dd>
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
						placeholder={e.searchActors}
					/>
				</label>

				<!-- Filter controls -->
				<div class="flex flex-wrap items-center gap-2 sm:contents">
					<!-- Type facet -->
					<div class="relative sm:ml-auto" use:clickOutside={() => (typeOpen = false)}>
						<button
							type="button"
							onclick={() => {
								typeOpen = !typeOpen;
								sortOpen = false;
								showOpen = false;
							}}
							aria-expanded={typeOpen}
							aria-haspopup="listbox"
							class={[
								'inline-flex h-9 items-center gap-1.5 rounded-lg border bg-transparent px-3 text-sm transition-colors outline-none focus-visible:ring-2 focus-visible:ring-ring/30 aria-expanded:bg-muted',
								typeFilter !== 'all'
									? 'border-brand/30 text-foreground'
									: 'border-border text-muted-foreground hover:bg-muted hover:text-foreground'
							]}
						>
							<span class="text-muted-foreground">{e.actorTypeFacet}:</span>
							<span class="font-medium {typeFilter !== 'all' ? 'text-brand' : 'text-foreground'}">
								{typeFilter === 'all' ? t.directory.anyOption : actorTypeLabel(typeFilter, lang)}
							</span>
							<ChevronDown class="size-3.5 opacity-60" />
						</button>
	
						{#if typeOpen}
							<div
								role="listbox"
								tabindex="-1"
								class="absolute right-0 z-40 mt-2 max-h-72 w-56 origin-top-right overflow-y-auto rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg"
							>
								<button
									type="button"
									role="option"
									aria-selected={typeFilter === 'all'}
									onclick={() => {
										typeFilter = 'all';
										typeOpen = false;
									}}
									class={[
										'flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm transition-colors outline-none hover:bg-muted focus-visible:bg-muted',
										typeFilter === 'all' ? 'text-foreground' : 'text-muted-foreground'
									]}
								>
									<span class="flex-1">{t.directory.anyOption}</span>
									{#if typeFilter === 'all'}<Check class="size-4 text-brand" />{/if}
								</button>
								{#each typeOptions as opt (opt)}
									<button
										type="button"
										role="option"
										aria-selected={typeFilter === opt}
										onclick={() => {
											typeFilter = opt;
											typeOpen = false;
										}}
										class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
									>
										<span class="flex-1 truncate">{actorTypeLabel(opt, lang)}</span>
										{#if typeFilter === opt}<Check class="size-4 text-brand" />{/if}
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
								typeOpen = false;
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
								typeOpen = false;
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

			<div class="mt-6 grid gap-4 lg:grid-cols-2">
				<section class="rounded-xl border border-border bg-card/40 p-4">
					<h2 class="text-sm font-bold text-foreground">{e.chartActorTypes}</h2>
					<div class="mt-4 space-y-2.5">
						{#each actorTypeRows as row (row.key)}
							<button
								type="button"
								onclick={() => selectTypeFilter(row.key)}
								aria-pressed={typeFilter === row.key}
								class={[
									'block w-full rounded-lg px-2.5 py-2 text-left transition-colors outline-none focus-visible:ring-2 focus-visible:ring-ring/30',
									typeFilter === row.key ? 'bg-brand/10 text-brand' : 'hover:bg-muted/60'
								]}
							>
								<span class="flex min-w-0 items-center justify-between gap-3 text-xs">
									<span class="truncate font-semibold text-foreground">{row.label}</span>
									<span class="tnum shrink-0 text-muted-foreground">{fmt(row.count)}</span>
								</span>
								<span
									class="mt-2 block h-1.5 overflow-hidden rounded-full bg-muted"
									aria-hidden="true"
								>
									<span
										class="block h-full rounded-full bg-brand/70"
										style:width={barWidth(row.count, actorTypePeak)}
									></span>
								</span>
							</button>
						{/each}
					</div>
				</section>

				<section class="rounded-xl border border-border bg-card/40 p-4">
					<h2 class="text-sm font-bold text-foreground">{e.chartTopActors}</h2>
					<div class="mt-4 space-y-2.5">
						{#each topActorRows as row (row.key)}
							<a
								href={row.href}
								class="block rounded-lg px-2.5 py-2 transition-colors outline-none hover:bg-muted/60 focus-visible:ring-2 focus-visible:ring-ring/30"
							>
								<span class="flex min-w-0 items-center justify-between gap-3 text-xs">
									<span class="flex min-w-0 items-center gap-2">
										<EntityMark name={row.label} src={row.logo_path} size="xs" tone="brand" />
										<span class="truncate font-semibold text-foreground">{row.label}</span>
									</span>
									<span class="tnum shrink-0 text-muted-foreground">{fmt(row.count)}</span>
								</span>
								<span
									class="mt-2 block h-1.5 overflow-hidden rounded-full bg-muted"
									aria-hidden="true"
								>
									<span
										class="block h-full rounded-full bg-brand/60"
										style:width={barWidth(row.count, topActorPeak)}
									></span>
								</span>
							</a>
						{/each}
					</div>
				</section>
			</div>
		</div>
	</section>

	<!-- ── Results ─────────────────────────────────────────────────────────── -->
	<section class="mx-auto max-w-5xl px-6 py-4 sm:py-6">
		{#if filtered.length > 0}
			<ul class="space-y-3">
				{#each visible as a (a.id)}
					<li>
						<a
							href={attackerHref(a)}
							class="group flex gap-4 rounded-xl border border-border p-5 outline-none transition-colors hover:border-brand/30 hover:bg-muted/30 focus-visible:border-brand/40 focus-visible:ring-2 focus-visible:ring-brand"
						>
							<EntityMark name={a.name} src={a.logo_path} size="md" tone="brand" />
							<div class="min-w-0 flex-1">
								<!-- kicker: actor type + last seen -->
								<div class="flex items-center justify-between gap-3">
									<span class="truncate text-[11px] font-bold tracking-wider text-brand uppercase">
										{a.actor_type ? actorTypeLabel(a.actor_type, lang) : e.untyped}
									</span>
									<time class="tnum shrink-0 text-xs text-muted-foreground">
										{formatDate(a.last_incident_date, lang) ?? t.recent.undated}
									</time>
								</div>

								<!-- name: the hero of the card -->
								<h2
									class="mt-1.5 line-clamp-2 text-base leading-snug font-bold text-foreground transition-colors group-hover:text-brand sm:text-lg"
								>
									{a.name ?? t.recent.unknownActor}
								</h2>

								<!-- aliases · technique · incident count -->
								<div class="mt-2 flex min-w-0 flex-wrap items-center gap-x-2.5 gap-y-1 text-sm text-muted-foreground">
									{#each aliasLine(a, lang) as part, i (i)}
										{#if i > 0}<span class="text-muted-foreground/40" aria-hidden="true">·</span>{/if}
										<span class="truncate">{part}</span>
									{/each}
									{#if aliasLine(a, lang).length}<span class="text-muted-foreground/40" aria-hidden="true">·</span>{/if}
									<span class="tnum shrink-0">{e.incidents(a.incident_count)}</span>
								</div>
							</div>
						</a>
					</li>
				{/each}
			</ul>
		{:else}
			<div class="py-24 text-center">
				<p class="text-base font-semibold text-foreground">{e.emptyActors}</p>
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
					aria-label="Pagination"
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
