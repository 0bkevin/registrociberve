<script lang="ts">
	import { getContext } from 'svelte';
	import { ArrowUpRight, Check, ChevronDown, Search } from '@lucide/svelte';

	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { actorTypeLabel, copy, formatDate } from '$lib/i18n';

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

	type Sort = 'incidents_desc' | 'latest_desc' | 'name_asc';

	let search = $state('');
	let typeFilter = $state('all');
	let sortBy = $state<Sort>('incidents_desc');

	const humanize = (value: string | null | undefined) => value?.replaceAll('_', ' ') ?? '';
	const attackerHref = (a: Attacker) => `/attackers/${encodeURIComponent(a.id)}`;
	const aliasLine = (a: Attacker) => {
		const parts: string[] = [];
		if (a.aliases.length)
			parts.push(a.aliases.slice(0, 2).join(', ') + (a.aliases.length > 2 ? ` +${a.aliases.length - 2}` : ''));
		const tech = humanize(a.malware_family ?? a.attack_vector);
		if (tech) parts.push(tech);
		return parts;
	};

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

<svelte:head>
	<title>{e.actorsMetaTitle} | RegistroCiberVE</title>
	<meta name="description" content={e.actorsMetaDescription} />
</svelte:head>

<svelte:window onkeydown={(ev) => ev.key === 'Escape' && ((typeOpen = false), (sortOpen = false))} />

<main class="bg-background text-foreground">
	<!-- ── Header + controls ───────────────────────────────────────────────── -->
	<section class="border-b border-border">
		<div class="mx-auto max-w-5xl px-6 pt-14 pb-6 sm:pt-20">
			<div class="flex flex-wrap items-end justify-between gap-x-4 gap-y-1">
				<h1 class="text-3xl font-semibold tracking-tight text-balance sm:text-4xl">
					{t.nav.actors}
				</h1>
				<span
					class="tnum inline-flex shrink-0 items-center rounded-full bg-muted px-3 py-1 text-xs font-medium text-muted-foreground"
				>
					{e.actorsCount(filtered.length)}
				</span>
			</div>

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
						placeholder={e.searchActors}
					/>
				</label>

				<!-- Type facet -->
				<div class="relative ml-auto" use:clickOutside={() => (typeOpen = false)}>
					<button
						type="button"
						onclick={() => {
							typeOpen = !typeOpen;
							sortOpen = false;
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

				<!-- Sort -->
				<div class="relative" use:clickOutside={() => (sortOpen = false)}>
					<button
						type="button"
						onclick={() => {
							sortOpen = !sortOpen;
							typeOpen = false;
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
	</section>

	<!-- ── Results ─────────────────────────────────────────────────────────── -->
	<section class="mx-auto max-w-5xl px-6 py-4 sm:py-6">
		{#if filtered.length > 0}
			<ul class="divide-y divide-border border-b border-border">
				{#each filtered as a (a.id)}
					<li>
						<a
							href={attackerHref(a)}
							class="group flex items-start gap-4 rounded-lg px-3 py-5 outline-none transition-colors hover:bg-muted/40 focus-visible:bg-muted focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-brand sm:gap-5"
						>
							<!-- last seen, quiet column on desktop -->
							<time
								class="tnum hidden w-24 shrink-0 pt-0.5 text-xs font-medium text-muted-foreground sm:block"
							>
								{formatDate(a.last_incident_date, lang) ?? t.recent.undated}
							</time>

							<!-- the entry: type overline, name, then aliases / technique -->
							<div class="min-w-0 flex-1">
								<div class="flex flex-wrap items-center gap-x-2 text-[11px] font-semibold tracking-wider uppercase">
									<span class="inline-flex items-center gap-1.5 text-brand">
										<span class="size-1.5 rounded-full bg-brand" aria-hidden="true"></span>
										{a.actor_type ? actorTypeLabel(a.actor_type, lang) : e.untyped}
									</span>
								</div>
								<h2
									class="mt-2 line-clamp-1 text-[15px] leading-snug font-semibold text-foreground transition-colors group-hover:text-brand sm:text-base"
								>
									{a.name ?? t.recent.unknownActor}
								</h2>
								{#if aliasLine(a).length}
									<div class="mt-2 flex min-w-0 flex-wrap items-center gap-x-2 text-xs text-muted-foreground">
										{#each aliasLine(a) as part, i (i)}
											{#if i > 0}<span class="text-muted-foreground/40" aria-hidden="true">·</span>{/if}
											<span class="truncate capitalize">{part}</span>
										{/each}
									</div>
								{/if}
							</div>

							<!-- incident count + reveal arrow, desktop only -->
							<div class="hidden shrink-0 items-center gap-2 pt-0.5 sm:flex">
								<span class="tnum text-[11px] text-muted-foreground">{e.incidents(a.incident_count)}</span>
								<ArrowUpRight
									class="size-4 -translate-x-1 text-muted-foreground opacity-0 transition-all duration-200 group-hover:translate-x-0 group-hover:opacity-100"
								/>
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
	</section>
</main>
