<script lang="ts">
	/**
	 * The registry command palette: one global search surface, opened from the
	 * navbar trigger or the ⌘K / Ctrl+K / "/" shortcuts (mounted once in the root
	 * layout). Results fan out into three clearly-distinguished groups, each with
	 * its own icon, label, and destination: incidents, threat actors, and
	 * objectives (affected organizations). Fully keyboard-driven, token-only, and
	 * bilingual. A modal is justified here: a focused, transient search context
	 * that should float over any surface without disturbing the page beneath.
	 */
	import { getContext, tick } from 'svelte';
	import { fade, scale } from 'svelte/transition';
	import { expoOut } from 'svelte/easing';
	import { goto } from '$app/navigation';
	import { Search, ShieldAlert, Crosshair, Building2, CornerDownLeft, X } from '@lucide/svelte';

	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { actorTypeLabel, copy, formatDate, sectorLabel } from '$lib/i18n';
	import { searchModal, closeSearch } from '$lib/search.svelte';
	import { localizedPath } from '$lib/seo';
	import type { SearchResults } from '$lib/server/search';

	const ui = getContext<UIState>(UI_CONTEXT);
	const t = $derived(copy(ui.lang));

	let query = $state('');
	let results = $state<SearchResults>({ incidents: [], actors: [], objectives: [] });
	let loading = $state(false);
	let searchError = $state(false);
	let activeIndex = $state(0);
	let inputEl = $state<HTMLInputElement | null>(null);
	let listEl = $state<HTMLDivElement | null>(null);

	let debounce: ReturnType<typeof setTimeout>;
	let requestId = 0;

	// A flat, ordered view of every result across the three groups. Keyboard
	// navigation walks this single list; each group's render offset is derived
	// from the lengths above it, so highlight and arrow keys stay in lockstep.
	const flat = $derived([
		...results.incidents.map((r) => ({ kind: 'incident' as const, href: `/incidentes/${r.id}` })),
		...results.actors.map((r) => ({ kind: 'actor' as const, href: `/atacantes/${r.id}` })),
		...results.objectives.map((r) => ({ kind: 'objective' as const, href: `/victimas/${r.id}` }))
	]);
	const actorBase = $derived(results.incidents.length);
	const objectiveBase = $derived(results.incidents.length + results.actors.length);
	const hasResults = $derived(flat.length > 0);
	const trimmed = $derived(query.trim());

	function runSearch(value: string, lang = ui.lang) {
		clearTimeout(debounce);
		const id = ++requestId;
		searchError = false;
		const q = value.trim();
		if (!q) {
			results = { incidents: [], actors: [], objectives: [] };
			loading = false;
			return;
		}
		loading = true;
		debounce = setTimeout(async () => {
			try {
				const params = new URLSearchParams({ q, lang });
				const res = await fetch(`/api/search?${params}`);
				if (!res.ok) throw new Error(`Search request failed: ${res.status}`);
				const data: SearchResults = await res.json();
				if (id !== requestId) return; // a newer keystroke already superseded this
				results = data;
				activeIndex = 0;
			} catch (e) {
				console.error(e);
				if (id === requestId) searchError = true;
			} finally {
				if (id === requestId) loading = false;
			}
		}, 180);
	}

	function go(href: string) {
		closeSearch();
		goto(localizedPath(href, ui.lang));
	}

	function onListKeydown(e: KeyboardEvent) {
		if (e.key === 'ArrowDown') {
			e.preventDefault();
			if (hasResults) activeIndex = (activeIndex + 1) % flat.length;
		} else if (e.key === 'ArrowUp') {
			e.preventDefault();
			if (hasResults) activeIndex = (activeIndex - 1 + flat.length) % flat.length;
		} else if (e.key === 'Enter') {
			e.preventDefault();
			if (hasResults) go(flat[activeIndex].href);
			else if (trimmed) go(`/incidentes?search=${encodeURIComponent(trimmed)}`);
		}
	}

	// Reset to a clean slate every time the palette opens, and focus the field.
	$effect(() => {
		if (searchModal.open) {
			query = '';
			results = { incidents: [], actors: [], objectives: [] };
			loading = false;
			activeIndex = 0;
			tick().then(() => inputEl?.focus());
		}
	});

	$effect(() => {
		if (!searchModal.open) {
			clearTimeout(debounce);
			requestId++;
			return;
		}
		runSearch(query, ui.lang);
	});

	// Lock the page behind the overlay while it's open.
	$effect(() => {
		if (!searchModal.open) return;
		const prev = document.body.style.overflow;
		document.body.style.overflow = 'hidden';
		return () => (document.body.style.overflow = prev);
	});

	// Keep the highlighted row in view as the selection moves.
	$effect(() => {
		void activeIndex;
		if (!searchModal.open) return;
		listEl?.querySelector<HTMLElement>('[data-active="true"]')?.scrollIntoView({ block: 'nearest' });
	});

	// Global shortcuts: ⌘K / Ctrl+K toggles, "/" opens (unless already typing),
	// Escape closes. Bound once for the whole app from the layout-level mount.
	function onWindowKeydown(e: KeyboardEvent) {
		if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k') {
			e.preventDefault();
			searchModal.open ? closeSearch() : (searchModal.open = true);
			return;
		}
		if (searchModal.open && e.key === 'Escape') {
			e.preventDefault();
			closeSearch();
			return;
		}
		if (e.key === '/' && !searchModal.open) {
			const el = e.target as HTMLElement | null;
			const typing =
				el &&
				(el.tagName === 'INPUT' ||
					el.tagName === 'TEXTAREA' ||
					el.isContentEditable);
			if (!typing) {
				e.preventDefault();
				searchModal.open = true;
			}
		}
	}
</script>

<svelte:window onkeydown={onWindowKeydown} />

{#if searchModal.open}
	<div
		class="fixed inset-0 z-[100] bg-foreground/35 backdrop-blur-sm"
		transition:fade={{ duration: 150 }}
		onclick={closeSearch}
		onkeydown={(e) => e.key === 'Escape' && closeSearch()}
		role="presentation"
	></div>

	<div
		class="fixed inset-x-0 top-[12vh] z-[101] mx-auto w-[92vw] max-w-xl"
		transition:scale={{ duration: 200, start: 0.97, opacity: 0, easing: expoOut }}
		role="dialog"
		aria-modal="true"
		aria-label={t.search.trigger}
	>
		<div
			class="overflow-hidden rounded-xl border border-border bg-popover shadow-2xl"
		>
			<!-- Query field -->
			<div class="flex items-center gap-3 border-b border-border px-4">
				<Search class="size-4.5 shrink-0 text-muted-foreground" />
				<input
					bind:this={inputEl}
					bind:value={query}
					onkeydown={onListKeydown}
					type="text"
					autocomplete="off"
					spellcheck="false"
					placeholder={t.search.placeholder}
					aria-label={t.search.trigger}
					class="h-13 w-full bg-transparent text-[15px] text-foreground outline-none placeholder:text-muted-foreground/70"
				/>
				{#if loading}
					<span class="sr-only" role="status">{t.search.searching}</span>
					<div
						class="size-4 shrink-0 animate-spin rounded-full border-2 border-brand border-t-transparent"
						aria-hidden="true"
					></div>
				{/if}
				<button
					type="button"
					onclick={closeSearch}
					class="hidden shrink-0 rounded-md p-1 text-muted-foreground transition-colors hover:bg-muted hover:text-foreground sm:inline-flex"
					aria-label={t.search.hintClose}
				>
					<X class="size-4" />
				</button>
			</div>

			<!-- Results -->
			<div bind:this={listEl} class="max-h-[min(60vh,28rem)] overflow-y-auto overscroll-contain">
				{#if !trimmed}
					<div class="px-6 py-10 text-center">
						<p class="text-[13px] text-muted-foreground">{t.search.promptHint}</p>
					</div>
				{:else if searchError && !loading}
					<div class="px-6 py-10 text-center">
						<p class="text-sm text-muted-foreground" role="alert">{t.search.loadError}</p>
						<button type="button" onclick={() => runSearch(query, ui.lang)} class="mt-3 rounded-md border border-border px-3 py-1.5 text-xs font-semibold hover:bg-muted">
							{t.error.retry}
						</button>
					</div>
				{:else if !hasResults && !loading}
					<div class="flex flex-col items-center gap-1.5 px-6 py-12 text-center">
						<p class="text-sm font-medium text-foreground">{t.search.noResults(trimmed)}</p>
						<p class="text-xs text-muted-foreground">{t.search.noResultsHint}</p>
						<button
							type="button"
							onclick={() => go(`/incidentes?search=${encodeURIComponent(trimmed)}`)}
							class="mt-2 rounded-md border border-border px-3 py-1.5 text-xs font-semibold text-foreground transition-colors hover:bg-muted"
						>
							{t.search.viewAll}
						</button>
					</div>
				{:else}
					<!-- Incidents -->
					{#if results.incidents.length}
						<section class="px-2 pt-2.5">
							<header class="flex items-center gap-1.5 px-2 pb-1.5 text-[11px] font-semibold tracking-wide text-muted-foreground uppercase">
								<ShieldAlert class="size-3.5 text-brand" />
								{t.search.groupIncidents}
							</header>
							{#each results.incidents as item, i (item.id)}
								{@const idx = i}
								<button
									type="button"
									data-active={activeIndex === idx}
									onmousemove={() => (activeIndex = idx)}
									onclick={() => go(`/incidentes/${item.id}`)}
									class={[
										'flex w-full items-center gap-3 rounded-lg px-2 py-2 text-left transition-colors',
										activeIndex === idx ? 'bg-muted' : 'hover:bg-muted/60'
									]}
								>
									<span class="flex size-8 shrink-0 items-center justify-center rounded-md bg-brand/10 text-brand">
										<ShieldAlert class="size-4" />
									</span>
									<span class="min-w-0 flex-1">
										<span class="line-clamp-1 text-[13px] font-semibold text-foreground">{item.title}</span>
										<span class="line-clamp-1 text-[11px] text-muted-foreground">
											{item.victim_name || t.recent.unknownTarget}
											{#if item.date}<span class="tnum"> · {formatDate(item.date, ui.lang)}</span>{/if}
										</span>
									</span>
									{#if activeIndex === idx}
										<CornerDownLeft class="size-3.5 shrink-0 text-muted-foreground" />
									{/if}
								</button>
							{/each}
						</section>
					{/if}

					<!-- Threat actors -->
					{#if results.actors.length}
						<section class="px-2 pt-2.5">
							<header class="flex items-center gap-1.5 px-2 pb-1.5 text-[11px] font-semibold tracking-wide text-muted-foreground uppercase">
								<Crosshair class="size-3.5 text-brand" />
								{t.search.groupActors}
							</header>
							{#each results.actors as item, i (item.id)}
								{@const idx = actorBase + i}
								<button
									type="button"
									data-active={activeIndex === idx}
									onmousemove={() => (activeIndex = idx)}
									onclick={() => go(`/atacantes/${item.id}`)}
									class={[
										'flex w-full items-center gap-3 rounded-lg px-2 py-2 text-left transition-colors',
										activeIndex === idx ? 'bg-muted' : 'hover:bg-muted/60'
									]}
								>
									<span class="flex size-8 shrink-0 items-center justify-center rounded-md border border-border text-muted-foreground">
										<Crosshair class="size-4" />
									</span>
									<span class="min-w-0 flex-1">
										<span class="line-clamp-1 text-[13px] font-semibold text-foreground">{item.name}</span>
										<span class="line-clamp-1 text-[11px] text-muted-foreground">
											{#if item.actor_type}{actorTypeLabel(item.actor_type, ui.lang)} · {/if}{t.search.linkedCount(item.incident_count)}
										</span>
									</span>
									{#if activeIndex === idx}
										<CornerDownLeft class="size-3.5 shrink-0 text-muted-foreground" />
									{/if}
								</button>
							{/each}
						</section>
					{/if}

					<!-- Objectives -->
					{#if results.objectives.length}
						<section class="px-2 pt-2.5 pb-2">
							<header class="flex items-center gap-1.5 px-2 pb-1.5 text-[11px] font-semibold tracking-wide text-muted-foreground uppercase">
								<Building2 class="size-3.5 text-brand" />
								{t.search.groupObjectives}
							</header>
							{#each results.objectives as item, i (item.id)}
								{@const idx = objectiveBase + i}
								<button
									type="button"
									data-active={activeIndex === idx}
									onmousemove={() => (activeIndex = idx)}
									onclick={() => go(`/victimas/${item.id}`)}
									class={[
										'flex w-full items-center gap-3 rounded-lg px-2 py-2 text-left transition-colors',
										activeIndex === idx ? 'bg-muted' : 'hover:bg-muted/60'
									]}
								>
									<span class="flex size-8 shrink-0 items-center justify-center rounded-md border border-border text-muted-foreground">
										<Building2 class="size-4" />
									</span>
									<span class="min-w-0 flex-1">
										<span class="line-clamp-1 text-[13px] font-semibold text-foreground">{item.name}</span>
										<span class="line-clamp-1 text-[11px] text-muted-foreground">
											{#if item.sector}{sectorLabel(item.sector, ui.lang)} · {/if}{t.search.linkedCount(item.incident_count)}
										</span>
									</span>
									{#if activeIndex === idx}
										<CornerDownLeft class="size-3.5 shrink-0 text-muted-foreground" />
									{/if}
								</button>
							{/each}
						</section>
					{/if}
				{/if}
			</div>

			<!-- Footer hints: keyboard affordances, desktop only (no keys on touch) -->
			<div class="hidden items-center gap-4 border-t border-border bg-muted/30 px-4 py-2 text-[11px] text-muted-foreground sm:flex">
				<span class="flex items-center gap-1.5">
					<kbd class="rounded border border-border bg-background px-1 py-0.5 font-sans text-[10px]">↑</kbd>
					<kbd class="rounded border border-border bg-background px-1 py-0.5 font-sans text-[10px]">↓</kbd>
					{t.search.hintNavigate}
				</span>
				<span class="flex items-center gap-1.5">
					<kbd class="rounded border border-border bg-background px-1 py-0.5 font-sans text-[10px]">↵</kbd>
					{t.search.hintOpen}
				</span>
				<span class="ml-auto flex items-center gap-1.5">
					<kbd class="rounded border border-border bg-background px-1 py-0.5 font-sans text-[10px]">esc</kbd>
					{t.search.hintClose}
				</span>
			</div>
		</div>
	</div>
{/if}
