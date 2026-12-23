<script lang="ts" module>
	export type SheetGroup = {
		/** `type` and `evidence` draw each option's motif or letter beside its name. */
		key: string;
		label: string;
		options: { value: string; label: string; count?: number }[];
		selected: string[];
		onchange: (values: string[]) => void;
	};
</script>

<script lang="ts">
	/**
	 * Every filter of a list behind one button, for phones: there they would take
	 * more room than the first results. Each change applies at once.
	 */
	import { Search, SlidersHorizontal } from '@lucide/svelte';

	import * as Drawer from '$lib/components/ui/drawer/index.js';
	import { useLocale } from '$lib/landing/locale.svelte';
	import EvidenceSwatch from './EvidenceSwatch.svelte';
	import { fold } from './filters.svelte';
	import TypeGlyph from './TypeGlyph.svelte';

	let {
		groups,
		results,
		onclear
	}: {
		groups: SheetGroup[];
		/** What the list holds now, as in "129 incidents". */
		results: string;
		onclear: () => void;
	} = $props();
	const l = useLocale();

	/** Above this many options a group is searched, not read. */
	const LONG = 18;
	const SHOWN = 8;
	let open = $state(false);
	let queries = $state<Record<string, string>>({});

	const active = $derived(groups.reduce((n, group) => n + group.selected.length, 0));
	const optionsOf = ({ key, options, selected }: SheetGroup) => {
		if (options.length <= LONG) return options;
		const query = fold((queries[key] ?? '').trim());
		const found = options.filter((o) => !selected.includes(o.value) && fold(o.label).includes(query));
		return [...options.filter((o) => selected.includes(o.value)), ...found.slice(0, SHOWN)];
	};
	const toggle = ({ selected, onchange }: SheetGroup, value: string) =>
		onchange(selected.includes(value) ? selected.filter((v) => v !== value) : [...selected, value]);
</script>

<button
	type="button"
	class={['tap inline-flex h-9 shrink-0 items-center gap-2 rounded-lg border px-3 text-sm font-medium outline-none focus-visible:ring-2 focus-visible:ring-ring sm:hidden', active ? 'border-brand/50 bg-brand/8' : 'border-input']}
	aria-haspopup="dialog"
	aria-label={active ? l.L(`Filtros, ${active} activos`, `Filters, ${active} active`) : undefined}
	onclick={() => (open = true)}
>
	<!-- The count takes the icon's place, so the button never changes width. -->
	<span class="flex size-[18px] items-center justify-center" aria-hidden="true">
		{#if active}<span class="tnum flex size-full items-center justify-center rounded-full bg-primary text-[11px] font-semibold text-primary-foreground">{active}</span>{:else}<SlidersHorizontal class="size-4" />{/if}
	</span>
	{l.L('Filtros', 'Filters')}
</button>

<Drawer.Root bind:open onOpenChange={(now) => !now && (queries = {})}>
	<Drawer.Content>
		<Drawer.Header class="text-left!"><Drawer.Title class="text-xl font-bold tracking-[-0.025em]">{l.L('Filtros', 'Filters')}</Drawer.Title></Drawer.Header>
		<div class="min-h-0 space-y-6 overflow-y-auto overscroll-contain px-4 pb-6">
			{#each groups as group (group.key)}
				<section role="group" aria-label={group.label}>
					<h3 class="mb-2.5 text-sm font-semibold">{group.label}</h3>
					{#if group.options.length > LONG}
						<label class="relative mb-2.5 block">
							<Search class="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground" aria-hidden="true" />
							<input
								type="search"
								bind:value={() => queries[group.key] ?? '', (value) => (queries[group.key] = value)}
								class="h-9 w-full rounded-lg bg-muted/70 pr-3 pl-9 text-base outline-none placeholder:text-muted-foreground focus-visible:ring-2 focus-visible:ring-ring/50"
								placeholder={l.L('Buscar', 'Search')}
								aria-label="{l.L('Buscar en', 'Search in')} {group.label.toLowerCase()}"
							/>
						</label>
					{/if}
					<div class="flex flex-wrap gap-2">
						{#each optionsOf(group) as option (option.value)}
							{@const on = group.selected.includes(option.value)}
							<button type="button" class="option tap" aria-pressed={on} onclick={() => toggle(group, option.value)}>
								{#if group.key === 'type'}<TypeGlyph type={option.value} class="w-5 shrink-0 text-brand" />{:else if group.key === 'evidence'}<EvidenceSwatch level={option.value} class="size-5 text-[11px]" />{/if}
								<span class="truncate">{option.label}</span>
								{#if option.count != null}<span class="tnum font-normal text-muted-foreground">{l.fmt(option.count)}</span>{/if}
							</button>
						{:else}
							<p class="text-sm text-muted-foreground">{l.L('Nada coincide con la búsqueda', 'Nothing matches the search')}</p>
						{/each}
					</div>
				</section>
			{/each}
		</div>
		<div class="flex items-center justify-between gap-3 border-t border-border px-4 pt-3 pb-[max(0.75rem,env(safe-area-inset-bottom))]">
			<button type="button" class="tap h-9 rounded-lg px-2 text-sm font-semibold text-brand outline-none focus-visible:ring-2 focus-visible:ring-ring disabled:invisible" disabled={!active} onclick={onclear}>{l.t.directory.clearFilters}</button>
			<button type="button" class="tap h-9 rounded-lg bg-primary px-3.5 text-sm font-semibold text-primary-foreground outline-none transition-transform active:scale-[0.98] focus-visible:ring-2 focus-visible:ring-ring" aria-live="polite" onclick={() => (open = false)}>{l.L('Ver', 'See')} {results}</button>
		</div>
	</Drawer.Content>
</Drawer.Root>

<style>
	.option {
		display: inline-flex;
		height: 2.25rem;
		max-width: 100%;
		align-items: center;
		gap: 0.5rem;
		border-radius: 10px;
		padding-inline: 0.7rem;
		font-size: 14px;
		font-weight: 500;
		box-shadow: inset 0 0 0 1px var(--border);
		outline: none;
		transition:
			background-color 160ms ease,
			box-shadow 160ms ease;
	}
	.option[aria-pressed='true'] {
		background: color-mix(in oklch, var(--brand) 14%, transparent);
		box-shadow: inset 0 0 0 1px var(--brand);
	}
	.option:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
</style>
