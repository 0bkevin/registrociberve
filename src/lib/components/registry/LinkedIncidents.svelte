<script lang="ts" module>
	export const LINKED_FACETS = ['type', 'evidence', 'year'] as const;
	export const LINKED_SORTS = ['date_desc', 'date_asc', 'title_asc', 'other_asc'] as const;
	export type LinkedFilters = ListFilters<(typeof LINKED_FACETS)[number], (typeof LINKED_SORTS)[number]>;
</script>

<script lang="ts">
	/**
	 * The incidents of an actor, organization or campaign. A few are shown as full
	 * cards; more become lines under their year, searchable in place.
	 */
	import { Button } from '$lib/components/ui/button/index.js';
	import { evidenceLevelLabel, EVIDENCE_LEVELS, typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import EmptyState from './EmptyState.svelte';
	import FilterChips, { type FilterChip } from './FilterChips.svelte';
	import FilterMenu from './FilterMenu.svelte';
	import FilterSheet from './FilterSheet.svelte';
	import { fold, type ListFilters } from './filters.svelte';
	import IncidentCard from './IncidentCard.svelte';
	import IncidentRow from './IncidentRow.svelte';
	import Pager from './Pager.svelte';
	import RecordSection from './RecordSection.svelte';
	import SearchField from './SearchField.svelte';
	import SelectMenu from './SelectMenu.svelte';
	import TypeTiles from './TypeTiles.svelte';
	import type { IncidentCardData } from './types';

	let { incidents, filters, omit }: { incidents: IncidentCardData[]; filters: LinkedFilters; omit?: 'actor' | 'victim' } = $props();
	const l = useLocale();

	const PER_PAGE = 15;
	/** Up to this many, each one deserves its cover. */
	const CARDS_TO = 3;
	/** Below this the list is faster to read than to filter. */
	const CONTROLS_FROM = 6;
	let top = $state<HTMLElement>();

	const other = (i: IncidentCardData) => (omit === 'victim' ? i.actor?.name : i.victim?.name) ?? '';
	const yearOf = (i: IncidentCardData) => i.date?.slice(0, 4) ?? null;
	const found = $derived.by(() => {
		const words = fold(filters.search.trim()).split(/\s+/).filter(Boolean);
		return incidents
			.filter((i) => {
				if (!filters.allows('type', i.type) || !filters.allows('evidence', i.evidence) || !filters.allows('year', yearOf(i))) return false;
				if (!words.length) return true;
				const text = fold([i.title, i.description, i.actor?.name, i.victim?.name, typeLabel(i.type, l.lang)].filter(Boolean).join(' '));
				return words.every((word) => text.includes(word));
			})
			.sort((a, b) => {
				if (filters.sort === 'title_asc') return (a.title ?? a.id).localeCompare(b.title ?? b.id, l.lang);
				if (filters.sort === 'other_asc') return other(a).localeCompare(other(b), l.lang);
				const byDate = (a.date ?? '').localeCompare(b.date ?? '');
				return filters.sort === 'date_asc' ? byDate : -byDate;
			});
	});
	const pages = $derived(Math.max(1, Math.ceil(found.length / PER_PAGE)));
	const page = $derived(Math.min(filters.page, pages));
	const visible = $derived(found.slice((page - 1) * PER_PAGE, page * PER_PAGE));
	const count = (test: (i: IncidentCardData) => boolean) => incidents.filter(test).length;
	const present = (values: (string | null | undefined)[]) => [...new Set(values.filter((v): v is string => !!v))];
	const types = $derived(
		present(incidents.map((i) => i.type))
			.map((value) => ({ value, count: count((i) => i.type === value) }))
			.sort((a, b) => b.count - a.count)
	);
	const menus = $derived([
		{
			key: 'evidence' as const,
			label: l.t.directory.facets.evidence,
			options: EVIDENCE_LEVELS.filter((value) => incidents.some((i) => i.evidence === value)).map((value) => ({ value, label: evidenceLevelLabel(value, l.lang), count: count((i) => i.evidence === value) }))
		},
		{
			key: 'year' as const,
			label: l.L('Año', 'Year'),
			options: present(incidents.map(yearOf)).sort().reverse().map((value) => ({ value, label: value, count: count((i) => yearOf(i) === value) }))
		}
	]);
	const chips = $derived<FilterChip[]>([
		...(filters.search.trim() ? [{ key: 'search', label: `“${filters.search.trim()}”`, remove: () => (filters.search = '') }] : []),
		...filters.list('type').map((value) => ({ key: `type-${value}`, label: typeLabel(value, l.lang), remove: () => filters.toggle('type', value) })),
		...menus.flatMap((menu) =>
			filters.list(menu.key).map((value) => ({
				key: `${menu.key}-${value}`,
				label: menu.options.find((o) => o.value === value)?.label ?? value,
				remove: () => filters.toggle(menu.key, value)
			}))
		)
	]);
	/** Years only head the lines when there is more than one to tell apart. */
	const byDate = $derived((filters.sort === 'date_desc' || filters.sort === 'date_asc') && new Set(incidents.map(yearOf)).size > 1);
	const groups = $derived.by(() => {
		const out: { year: string; items: IncidentCardData[] }[] = [];
		for (const incident of visible) {
			const year = byDate ? (yearOf(incident) ?? l.t.recent.undated) : '';
			if (out[out.length - 1]?.year !== year) out.push({ year, items: [] });
			out[out.length - 1].items.push(incident);
		}
		return out;
	});
</script>

<div bind:this={top} class="scroll-mt-24">
	<RecordSection id="incidentes" title={l.t.incident.linkedIncidents}>
		{#if incidents.length >= CONTROLS_FROM || filters.active}
			{#if types.length > 1}<div class="mb-4 max-sm:hidden"><TypeTiles options={types} selected={filters.list('type')} ontoggle={(v) => filters.toggle('type', v)} /></div>{/if}
			<div class="flex flex-wrap items-center gap-2">
				<SearchField bind:value={filters.search} label={omit === 'victim' ? l.t.incident.filterSearchActors : l.t.incident.filterSearchTargets} class="flex-1" />
				<FilterSheet
					groups={[
						...(types.length > 1 ? [{ key: 'type', label: l.t.directory.facets.type, options: types.map((o) => ({ ...o, label: typeLabel(o.value, l.lang) })), selected: filters.list('type'), onchange: (v: string[]) => filters.set('type', v) }] : []),
						...menus.filter((menu) => menu.options.length > 1).map((menu) => ({ ...menu, selected: filters.list(menu.key), onchange: (v: string[]) => filters.set(menu.key, v) }))
					]}
					results={l.t.directory.resultCount(found.length, found.length)}
					onclear={() => filters.clear()}
				/>
				{#each menus as menu (menu.key)}
					{#if menu.options.length > 1}
						<div class="max-sm:hidden"><FilterMenu label={menu.label} options={menu.options} selected={filters.list(menu.key)} onchange={(v) => filters.set(menu.key, v)} /></div>
					{/if}
				{/each}
			</div>
			<div class="mt-2 flex min-h-9 flex-wrap items-center gap-x-4 gap-y-2">
				<p class="tnum text-sm text-muted-foreground" aria-live="polite">{l.t.directory.resultCount(found.length, incidents.length)}</p>
				<FilterChips {chips} class="max-sm:order-last max-sm:w-full" onclear={() => filters.clear()} />
				<div class="-mr-2.5 ml-auto">
					<SelectMenu
						label={l.t.directory.sort}
						options={[
							{ key: 'date_desc', label: l.t.directory.sortOptions.date_desc },
							{ key: 'date_asc', label: l.t.directory.sortOptions.date_asc },
							{ key: 'title_asc', label: l.t.directory.sortOptions.title_asc },
							{ key: 'other_asc', label: omit === 'victim' ? l.t.incident.sortActorAsc : l.t.incident.sortTargetAsc }
						]}
						bind:value={filters.sort}
					/>
				</div>
			</div>
		{/if}

		{#if visible.length}
			{#if incidents.length <= CARDS_TO}
				<ul class="sm:space-y-3.5">
					{#each visible as incident (incident.id)}<li><IncidentCard {incident} {omit} heading="h3" /></li>{/each}
				</ul>
			{:else}
				{#each groups as group (group.year)}
					<div class="group" class:dated={!!group.year}>
						{#if group.year}<h3 class="year tnum">{group.year}</h3>{/if}
						<ul class="min-w-0">
							{#each group.items as incident (incident.id)}<li><IncidentRow {incident} {omit} heading={group.year ? 'h4' : 'h3'} /></li>{/each}
						</ul>
					</div>
				{/each}
			{/if}
			<div class="mt-10">
				<Pager
					{page}
					{pages}
					onpage={(target) => {
						filters.page = target;
						top?.scrollIntoView({ block: 'start' });
					}}
				/>
			</div>
		{:else if incidents.length}
			<EmptyState title={l.t.directory.emptyTitle}>
				<Button variant="outline" class="tap px-3.5" onclick={() => filters.clear()}>{l.t.directory.clearFilters}</Button>
			</EmptyState>
		{:else}
			<p class="text-muted-foreground">{l.t.incident.noIncidents}</p>
		{/if}
	</RecordSection>
</div>

<style>
	.group {
		padding-block: 0.6rem;
	}
	.year {
		padding-block: 0.5rem 0.25rem;
		font-size: 1.125rem;
		font-weight: 700;
		letter-spacing: -0.03em;
	}
	@media (min-width: 768px) {
		.dated {
			display: grid;
			grid-template-columns: 4rem minmax(0, 1fr);
			gap: 1.25rem;
		}
		.year {
			position: sticky;
			top: calc(var(--nav) + 1rem);
			transition: top 300ms var(--ease-out);
			align-self: start;
			padding-block: 1.35rem 0;
		}
	}
</style>
