<script lang="ts" module>
	export const LINKED_FACETS = ['type', 'evidence', 'year'] as const;
	export const LINKED_SORTS = ['date_desc', 'date_asc', 'title_asc', 'other_asc'] as const;
	export type LinkedFilters = ListFilters<(typeof LINKED_FACETS)[number], (typeof LINKED_SORTS)[number]>;
</script>

<script lang="ts">
	/** The incidents of an actor, organization or campaign, searchable in place. */
	import { Button } from '$lib/components/ui/button/index.js';
	import { evidenceLevelLabel, EVIDENCE_LEVELS, typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import EmptyState from './EmptyState.svelte';
	import FilterChips, { type FilterChip } from './FilterChips.svelte';
	import FilterMenu from './FilterMenu.svelte';
	import { fold, type ListFilters } from './filters.svelte';
	import IncidentCard from './IncidentCard.svelte';
	import Pager from './Pager.svelte';
	import RecordSection from './RecordSection.svelte';
	import SearchField from './SearchField.svelte';
	import SelectMenu from './SelectMenu.svelte';
	import type { IncidentCardData } from './types';

	let { incidents, filters, omit }: { incidents: IncidentCardData[]; filters: LinkedFilters; omit?: 'actor' | 'victim' } = $props();
	const l = useLocale();

	const PER_PAGE = 12;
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
	const menus = $derived([
		{
			key: 'type' as const,
			label: l.t.directory.facets.type,
			options: present(incidents.map((i) => i.type)).map((value) => ({ value, label: typeLabel(value, l.lang), count: count((i) => i.type === value) }))
		},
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
		...menus.flatMap((menu) =>
			filters.list(menu.key).map((value) => ({
				key: `${menu.key}-${value}`,
				label: menu.options.find((o) => o.value === value)?.label ?? value,
				remove: () => filters.toggle(menu.key, value)
			}))
		)
	]);
</script>

<div bind:this={top} class="scroll-mt-24">
	<RecordSection id="incidentes" title={l.t.incident.linkedIncidents}>
		{#snippet aside()}
			{#if incidents.length >= CONTROLS_FROM || filters.active}
				<p class="tnum pb-1 text-sm text-muted-foreground" aria-live="polite">{l.t.directory.resultCount(found.length, incidents.length)}</p>
			{/if}
		{/snippet}
		{#if incidents.length >= CONTROLS_FROM || filters.active}
			<div class="mb-4 flex flex-col gap-2 lg:flex-row lg:items-center">
				<SearchField bind:value={filters.search} label={omit === 'victim' ? l.t.incident.filterSearchActors : l.t.incident.filterSearchTargets} class="lg:flex-1" />
				<div class="flex flex-wrap items-center gap-2">
					{#each menus as menu (menu.key)}
						{#if menu.options.length > 1 || filters.list(menu.key).length}
							<FilterMenu label={menu.label} options={menu.options} selected={filters.list(menu.key)} onchange={(v) => filters.set(menu.key, v)} />
						{/if}
					{/each}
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
			{#if chips.length}<div class="mb-5"><FilterChips {chips} onclear={() => filters.clear()} /></div>{/if}
		{/if}

		{#if visible.length}
			<ul class="space-y-3.5">
				{#each visible as incident (incident.id)}<li><IncidentCard {incident} {omit} heading="h3" /></li>{/each}
			</ul>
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
			<EmptyState title={l.t.directory.emptyTitle} body={l.t.directory.emptyBody}>
				<Button variant="outline" class="tap px-3.5" onclick={() => filters.clear()}>{l.t.directory.clearFilters}</Button>
			</EmptyState>
		{:else}
			<p class="text-muted-foreground">{l.t.incident.noIncidents}</p>
		{/if}
	</RecordSection>
</div>
