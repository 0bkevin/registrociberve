<script lang="ts" module>
	export type DirectorySort = 'incidents_desc' | 'latest_desc' | 'name_asc';
</script>

<script lang="ts" generics="T extends EntityLinks & { id: string; name: string | null; incident_count: number; last_incident_date: string | null }">
	/**
	 * The browsing page shared by actors and organizations: search, one facet in
	 * full, filters by what their incidents were, and a paged list of them.
	 */
	import type { Snippet } from 'svelte';

	import { Button } from '$lib/components/ui/button/index.js';
	import { evidenceLevelLabel, EVIDENCE_LEVELS, typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { EntityLinks } from '$lib/server/entity-links';
	import DirectoryHero from './DirectoryHero.svelte';
	import EmptyState from './EmptyState.svelte';
	import FacetTiles from './FacetTiles.svelte';
	import FilterChips, { type FilterChip } from './FilterChips.svelte';
	import FilterMenu from './FilterMenu.svelte';
	import FilterSheet from './FilterSheet.svelte';
	import { fold, ListFilters } from './filters.svelte';
	import Pager from './Pager.svelte';
	import SearchField from './SearchField.svelte';
	import SelectMenu from './SelectMenu.svelte';

	let {
		title,
		items,
		searchLabel,
		searchText,
		facet,
		count,
		emptyTitle,
		figure,
		head,
		card
	}: {
		title: string;
		items: T[];
		searchLabel: string;
		searchText: (item: T) => (string | null | undefined)[];
		/** The property the directory is organised by: actor type, or sector. */
		facet: { key: string; title: string; of: (item: T) => string | null; label: (value: string) => string; /** For the tiles, where the full name does not fit. */ short?: (value: string) => string };
		count: (n: number) => string;
		emptyTitle: string;
		/** What the hero draws. Without it, the hero draws the facet. */
		figure?: Snippet<[T[]]>;
		/** Column headings, which make the list a table on wide screens. */
		head?: Snippet;
		card: Snippet<[T]>;
	} = $props();
	const l = useLocale();

	const PER_PAGE = 24;
	// svelte-ignore state_referenced_locally
	const filters = new ListFilters([facet.key, 'type', 'evidence', 'year'], ['incidents_desc', 'latest_desc', 'name_asc'] satisfies DirectorySort[] as [DirectorySort, ...DirectorySort[]]);
	let results = $state<HTMLElement>();

	const groupOf = (item: T) => facet.of(item) ?? 'unknown';
	/** An entity stays when a single incident of its own meets every condition. */
	const matches = (item: T, skip?: string) =>
		(skip === facet.key || filters.allows(facet.key, groupOf(item))) &&
		(!['type', 'evidence', 'year'].some((key) => filters.list(key).length) ||
			item.marks.some(
				(mark) =>
					filters.allows('type', mark.type) && filters.allows('evidence', mark.evidence) && filters.allows('year', mark.date?.slice(0, 4))
			));

	const found = $derived.by(() => {
		const words = fold(filters.search.trim()).split(/\s+/).filter(Boolean);
		if (!words.length) return items;
		return items.filter((item) => {
			const text = fold(searchText(item).filter(Boolean).join(' '));
			return words.every((word) => text.includes(word));
		});
	});
	const shown = $derived(
		found
			.filter((item) => matches(item))
			.sort((a, b) => {
				const byName = (a.name ?? '').localeCompare(b.name ?? '', l.lang);
				if (filters.sort === 'name_asc') return byName;
				if (filters.sort === 'latest_desc') return (b.last_incident_date ?? '').localeCompare(a.last_incident_date ?? '') || byName;
				return b.incident_count - a.incident_count || byName;
			})
	);
	const pages = $derived(Math.max(1, Math.ceil(shown.length / PER_PAGE)));
	const page = $derived(Math.min(filters.page, pages));
	const visible = $derived(shown.slice((page - 1) * PER_PAGE, page * PER_PAGE));

	const groups = $derived.by(() => {
		const counts = new Map(items.map((item) => [groupOf(item), 0]));
		for (const item of found) if (matches(item, facet.key)) counts.set(groupOf(item), (counts.get(groupOf(item)) ?? 0) + 1);
		const size = new Map<string, number>();
		for (const item of items) size.set(groupOf(item), (size.get(groupOf(item)) ?? 0) + 1);
		return [...counts]
			.map(([value, n]) => ({ value, label: (facet.short ?? facet.label)(value), count: n, total: size.get(value) ?? 0 }))
			.sort((a, b) => Number(a.value === 'unknown') - Number(b.value === 'unknown') || (size.get(b.value) ?? 0) - (size.get(a.value) ?? 0) || a.label.localeCompare(b.label));
	});
	const present = (pick: (mark: EntityLinks['marks'][number]) => string | null | undefined) => [
		...new Set(items.flatMap((item) => item.marks.map(pick)).filter((v): v is string => !!v))
	];
	const menus = $derived([
		{ key: 'type', label: l.t.directory.facets.type, options: present((m) => m.type).map((value) => ({ value, label: typeLabel(value, l.lang) })).sort((a, b) => a.label.localeCompare(b.label)) },
		{ key: 'evidence', label: l.L('Evidencia', 'Evidence'), options: EVIDENCE_LEVELS.map((value) => ({ value, label: evidenceLevelLabel(value, l.lang) })) },
		{ key: 'year', label: l.L('Año', 'Year'), options: present((m) => m.date?.slice(0, 4)).sort().reverse().map((value) => ({ value, label: value })) }
	]);
	const chips = $derived<FilterChip[]>([
		...(filters.search.trim() ? [{ key: 'search', label: `“${filters.search.trim()}”`, remove: () => (filters.search = '') }] : []),
		...filters.list(facet.key).map((value) => ({ key: `group-${value}`, label: facet.label(value), remove: () => filters.toggle(facet.key, value) })),
		...menus.flatMap((menu) =>
			filters.list(menu.key).map((value) => ({
				key: `${menu.key}-${value}`,
				label: menu.options.find((o) => o.value === value)?.label ?? value,
				remove: () => filters.toggle(menu.key, value)
			}))
		)
	]);

	function goTo(target: number) {
		filters.page = target;
		results?.scrollIntoView({ block: 'start' });
	}
</script>

{#snippet tiles()}
	<FacetTiles title={facet.title} options={groups} selected={filters.list(facet.key)} ontoggle={(v) => filters.toggle(facet.key, v)} />
{/snippet}

<DirectoryHero {title}>
	{#snippet search()}
		<div class="flex flex-wrap items-center gap-2">
			<SearchField bind:value={filters.search} label={searchLabel} class="flex-1 sm:basis-full" />
			<FilterSheet
				groups={[
					{ key: facet.key, label: facet.title, options: groups.map(({ value, count }) => ({ value, label: facet.label(value), count })), selected: filters.list(facet.key), onchange: (v) => filters.set(facet.key, v) },
					...menus.map((menu) => ({ ...menu, selected: filters.list(menu.key), onchange: (v: string[]) => filters.set(menu.key, v) }))
				]}
				results={count(shown.length)}
				onclear={() => filters.clear()}
			/>
			{#each menus as menu (menu.key)}
				<div class="max-sm:hidden"><FilterMenu label={menu.label} options={menu.options} selected={filters.list(menu.key)} onchange={(v) => filters.set(menu.key, v)} /></div>
			{/each}
		</div>
	{/snippet}
	{#if figure}{@render figure(shown)}{:else}{@render tiles()}{/if}
</DirectoryHero>
<!-- On a phone these are the first group of the sheet. -->
{#if figure}<div class="max-sm:hidden mx-auto max-w-6xl px-5 pt-6 sm:px-6 sm:pt-8">{@render tiles()}</div>{/if}

<section bind:this={results} class="mx-auto max-w-6xl scroll-mt-16 px-5 pt-6 sm:px-6 sm:pt-8">
	<div class="flex flex-wrap items-center justify-between gap-x-3 gap-y-3 sm:gap-x-6">
		<!-- On a phone the chips go below the controls, which stay put. -->
		<div class="flex min-h-9 min-w-0 flex-1 flex-wrap items-center gap-x-4 gap-y-2 max-sm:contents">
			<p class="tnum text-lg leading-tight font-bold tracking-[-0.02em] max-sm:min-h-[2.65rem] max-sm:min-w-0 max-sm:flex-1 max-sm:content-center" aria-live="polite">
				{count(shown.length)}
				{#if shown.length !== items.length}<span class="max-sm:block text-sm font-medium tracking-normal text-muted-foreground">{l.L('de', 'of')} {l.fmt(items.length)}</span>{/if}
			</p>
			<FilterChips {chips} class="max-sm:order-last max-sm:w-full" onclear={() => filters.clear()} />
		</div>
		<div class="-mr-2.5 ml-auto">
			<SelectMenu
				label={l.t.directory.sort}
				options={[
					{ key: 'incidents_desc', label: l.t.entity.sortMost },
					{ key: 'latest_desc', label: l.t.entity.sortLatest },
					{ key: 'name_asc', label: l.t.entity.sortName }
				]}
				bind:value={filters.sort}
			/>
		</div>
	</div>

	{#if visible.length}
		{@render head?.()}
		<ul data-sort={filters.sort} class={['mt-1 grid sm:mt-3 sm:grid-cols-2 sm:gap-3', head ? 'lg:mt-0 lg:grid-cols-1 lg:gap-0 lg:divide-y lg:divide-border' : 'sm:mt-4 lg:grid-cols-3 lg:gap-4']}>
			{#each visible as item (item.id)}<li class="min-w-0">{@render card(item)}</li>{/each}
		</ul>
		<div class="mt-10"><Pager {page} {pages} onpage={goTo} /></div>
	{:else}
		<div class="mt-8">
			<EmptyState title={emptyTitle}>
				<Button variant="outline" class="tap px-3.5" onclick={() => filters.clear()}>{l.t.directory.clearFilters}</Button>
			</EmptyState>
		</div>
	{/if}
</section>
