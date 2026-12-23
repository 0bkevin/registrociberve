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
	import { getContext, tick, type Snippet } from 'svelte';
	import { fade, scale } from 'svelte/transition';
	import { expoOut } from 'svelte/easing';
	import { goto } from '$app/navigation';
	import { Search, CornerDownLeft, X } from '@lucide/svelte';

	import { trapFocus } from '$lib/focus';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import EntityMark from './EntityMark.svelte';
	import InkGlyph from './registry/InkGlyph.svelte';
	import TypeGlyph from './registry/TypeGlyph.svelte';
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
		class="fixed inset-x-0 top-[max(env(safe-area-inset-top),min(12vh,7rem))] z-[101] mx-auto w-[calc(100vw-1.5rem)] max-w-[40rem]"
		transition:scale={{ duration: 200, start: 0.97, opacity: 0, easing: expoOut }}
		role="dialog"
		aria-modal="true"
		aria-label={t.search.trigger}
		{@attach trapFocus}
	>
		<div
			class="overflow-hidden rounded-2xl border border-border bg-popover shadow-2xl"
		>
			<!-- Query field -->
			<div class="flex items-center gap-3 border-b border-border px-4">
				<Search class="size-4.5 shrink-0 text-muted-foreground" />
				<input
					bind:this={inputEl}
					bind:value={query}
					onkeydown={onListKeydown}
					type="text"
					enterkeyhint="search"
					autocomplete="off"
					spellcheck="false"
					placeholder={t.search.trigger}
					aria-label={t.search.trigger}
					class="h-14 w-full bg-transparent text-base text-foreground outline-none placeholder:text-muted-foreground"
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
					class="tap -mr-1.5 inline-flex size-9 shrink-0 items-center justify-center rounded-lg text-muted-foreground outline-none transition-colors hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
					aria-label={t.search.hintClose}
				>
					<X class="size-4" />
				</button>
			</div>

			<!-- Results. One height in every state, so typing never resizes the palette. -->
			<div bind:this={listEl} class="h-[min(60svh,29rem)] overflow-y-auto overscroll-contain">
				{#if !trimmed || (loading && !hasResults)}
					<div class="flex min-h-full flex-col items-center justify-center px-6 py-6 text-center">
						<span class="flex gap-3 text-brand/70" aria-hidden="true">
							{#each ['data_leak', 'service_disruption', 'account_takeover'] as type (type)}<TypeGlyph {type} class="w-10" />{/each}
						</span>
						<p class="mt-5 text-sm text-muted-foreground">{t.search.promptHint}</p>
					</div>
				{:else if searchError && !loading}
					<div class="flex min-h-full flex-col items-center justify-center px-6 py-6 text-center">
						<p class="text-sm text-muted-foreground" role="alert">{t.search.loadError}</p>
						<button type="button" onclick={() => runSearch(query, ui.lang)} class="mt-3 rounded-md border border-border px-3 py-1.5 text-xs font-semibold hover:bg-muted">
							{t.error.retry}
						</button>
					</div>
				{:else if !hasResults && !loading}
					<div class="flex min-h-full flex-col items-center justify-center gap-1.5 px-6 py-6 text-center">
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
					{#snippet row(idx: number, href: string, title: string | null, meta: string, mark: Snippet)}
						<a
							{href}
							tabindex="-1"
							data-active={activeIndex === idx}
							onmousemove={() => (activeIndex = idx)}
							onclick={(event) => {
								if (event.metaKey || event.ctrlKey || event.shiftKey) return;
								event.preventDefault();
								go(flat[idx].href);
							}}
							class={['flex min-h-14 w-full items-center gap-3.5 rounded-[10px] px-2.5 py-2 text-left', activeIndex === idx && 'bg-muted']}
						>
							{@render mark()}
							<span class="min-w-0 flex-1">
								<span class="line-clamp-2 text-[14.5px] leading-snug font-semibold text-foreground sm:line-clamp-1">{title}</span>
								<span class="line-clamp-1 text-[13px] text-muted-foreground">{meta}</span>
							</span>
							<CornerDownLeft class={['size-4 shrink-0 text-muted-foreground max-sm:hidden', activeIndex !== idx && 'invisible']} aria-hidden="true" />
						</a>
					{/snippet}
					{#snippet group(title: string)}
						<h2 class="px-2.5 pb-1.5 text-[13px] font-medium text-muted-foreground">{title}</h2>
					{/snippet}

					<div class="space-y-4 p-2 pt-3.5">
						{#if results.incidents.length}
							<section>
								{@render group(t.search.groupIncidents)}
								{#each results.incidents as item, i (item.id)}
									{#snippet mark()}<InkGlyph type={item.incident_type} evidence={item.evidence_level} class="size-9" />{/snippet}
									{@render row(i, localizedPath(`/incidentes/${item.id}`, ui.lang), item.title, [item.victim_name || t.recent.unknownTarget, item.date && formatDate(item.date, ui.lang)].filter(Boolean).join(' · '), mark)}
								{/each}
							</section>
						{/if}
						{#if results.actors.length}
							<section>
								{@render group(t.search.groupActors)}
								{#each results.actors as item, i (item.id)}
									{#snippet mark()}<EntityMark name={item.name} src={item.logo_path} size="sm" tone="brand" class="size-9" />{/snippet}
									{@render row(actorBase + i, localizedPath(`/atacantes/${item.id}`, ui.lang), item.name, [item.actor_type && actorTypeLabel(item.actor_type, ui.lang), t.search.linkedCount(item.incident_count)].filter(Boolean).join(' · '), mark)}
								{/each}
							</section>
						{/if}
						{#if results.objectives.length}
							<section>
								{@render group(t.search.groupObjectives)}
								{#each results.objectives as item, i (item.id)}
									{#snippet mark()}<EntityMark name={item.name} src={item.logo_path} size="sm" class="size-9" />{/snippet}
									{@render row(objectiveBase + i, localizedPath(`/victimas/${item.id}`, ui.lang), item.name, [item.sector && sectorLabel(item.sector, ui.lang), t.search.linkedCount(item.incident_count)].filter(Boolean).join(' · '), mark)}
								{/each}
							</section>
						{/if}
						{#if hasResults}
							<a
								href={localizedPath(`/incidentes?search=${encodeURIComponent(trimmed)}`, ui.lang)}
								class="flex min-h-9 items-center rounded-[10px] px-2.5 text-sm font-semibold text-brand outline-none hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring"
								onclick={closeSearch}
							>
								{ui.lang === 'es' ? `Ver los incidentes que mencionan «${trimmed}»` : `See incidents that mention “${trimmed}”`}
							</a>
						{/if}
					</div>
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
