<script lang="ts" module>
	import type { FigureName } from './names';
	import type { Selection } from './selection';

	/** The figure to expand, as it was when it was asked for. */
	export type Expanded = { name: FigureName; selection: Selection; view: string };
</script>

<script lang="ts">
	/**
	 * One figure on its own, with its own filters. They start as the page's, or
	 * as those of the link that led here, and never leave this window.
	 */
	import { onDestroy, tick } from 'svelte';
	import { MediaQuery } from 'svelte/reactivity';
	import { SlidersHorizontal, X } from '@lucide/svelte';

	import EmptyState from '$lib/components/registry/EmptyState.svelte';
	import FilterChips from '$lib/components/registry/FilterChips.svelte';
	import FilterMenu from '$lib/components/registry/FilterMenu.svelte';
	import * as Dialog from '$lib/components/ui/dialog/index.js';
	import * as Drawer from '$lib/components/ui/drawer/index.js';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { Statistics } from '$lib/server/statistics';
	import DateRangeFilter from './DateRangeFilter.svelte';
	import { facetGroups, type FacetParam } from './facets';
	import { figuresOf, type Drawn } from './figures';
	import FigureView from './FigureView.svelte';
	import FilterPanel from './FilterPanel.svelte';
	import { chipsOf, countOf, EVERYTHING, isSame, listOf, paramsOf, withList } from './selection';
	import ShareFigure from './ShareFigure.svelte';
	import { holdFrames, releaseFrames } from './steady';

	let {
		start,
		page,
		open = $bindable()
	}: {
		start: Expanded;
		/** What the page has already counted, and for which filters. */
		page: { drawn: Drawn; selection: Selection };
		open: boolean;
	} = $props();
	const l = useLocale();
	const isDesktop = new MediaQuery('(min-width: 768px)');

	// svelte-ignore state_referenced_locally -- each figure expanded is a new instance
	const { name } = start;
	// svelte-ignore state_referenced_locally
	let view = $state(start.view);
	// What is asked for, and the last answer together with the filters it is for.
	// svelte-ignore state_referenced_locally
	let selection = $state.raw(start.selection);
	let shown = $state.raw<{ data: Statistics; selection: Selection } | null>(null);
	let status = $state<'ready' | 'loading' | 'failed'>('loading');
	let filtering = $state(false);
	let body = $state<HTMLElement>();
	let sheet = $state<HTMLElement | null>(null);
	let room = $state(0);
	let request: AbortController | undefined;
	let pressed: Element | null = null;

	const drawn = $derived(shown && (shown.data === page.drawn.data ? page.drawn : figuresOf(shown.data, l.lang)));
	const figure = $derived(drawn?.figures[name]);
	const title = $derived(page.drawn.figures[name].title);
	const groups = $derived(facetGroups(page.drawn.data.filterOptions, l.lang));
	const active = $derived(countOf(selection));
	const chips = $derived(chipsOf(selection, groups, l.lang).map(({ key, label, left }) => ({ key, label, remove: () => select(left) })));
	const total = $derived(shown?.data.summary.total_incidents ?? 0);

	/** The ones asked for most, at hand where there is room for them. */
	const QUICK: FacetParam[] = ['type', 'sector', 'actor_type', 'level'];
	const quick = $derived(groups.flatMap((group) => group.facets).filter((facet) => QUICK.includes(facet.param)));

	async function show(data: Statistics, of: Selection) {
		const settle = body && holdFrames(body, pressed, body);
		pressed = null;
		shown = { data, selection: of };
		status = 'ready';
		await tick();
		settle?.();
	}
	async function select(next: Selection) {
		selection = next;
		request?.abort();
		// The page has already counted these.
		if (isSame(next, page.selection)) return show(page.drawn.data, next);
		const own = (request = new AbortController());
		status = 'loading';
		try {
			const response = await fetch(`/estadisticas/datos?${paramsOf(next, l.lang)}`, { signal: own.signal });
			if (!response.ok) throw new Error(`statistics data ${response.status}`);
			const data = (await response.json()) as Statistics;
			if (!own.signal.aborted) await show(data, next);
		} catch (error) {
			if (own.signal.aborted) return;
			console.error(error);
			status = 'failed';
		}
	}
	// svelte-ignore state_referenced_locally
	select(start.selection);
	onDestroy(() => request?.abort());

	/** From the filters, Escape goes back to the figure first. */
	function escape(event: KeyboardEvent) {
		if (!filtering) return;
		event.preventDefault();
		filtering = false;
	}
	/** The window itself takes the focus, so that no control looks chosen. */
	function focusSheet(event: Event) {
		event.preventDefault();
		sheet?.focus();
	}
	const notePressed = ({ target }: MouseEvent) => (pressed = target instanceof Element ? target.closest('button') : null);

	const mainButton =
		'tap inline-flex h-9 items-center rounded-lg bg-primary px-3.5 text-sm font-semibold text-primary-foreground outline-none transition-transform active:scale-[0.98] focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-popover';
	const iconButton =
		'tap flex size-8 items-center justify-center rounded-lg text-muted-foreground outline-none transition-colors hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring';
</script>

{#snippet content(Title: typeof Dialog.Title | typeof Drawer.Title)}
	<div class="expanded @container/sheet" bind:clientHeight={room}>
		<header class="flex items-start justify-between gap-3">
			<Title class="min-w-0 pt-0.5 text-left text-lg leading-snug font-bold tracking-[-0.025em] text-balance text-foreground sm:text-xl">{title}</Title>
			<div class="-mr-1.5 flex shrink-0 items-center gap-0.5">
				{#if drawn && shown && !figure?.empty}<ShareFigure {name} {drawn} selection={shown.selection} {view} />{/if}
				<button type="button" class={iconButton} aria-label={l.t.common.close} onclick={() => (open = false)}><X class="size-4" aria-hidden="true" /></button>
			</div>
		</header>

		<div class="mt-3 flex items-center gap-2">
			<DateRangeFilter from={selection.from} to={selection.to} lang={l.lang} onchange={(from, to) => select({ ...selection, from, to })} class="min-w-0" />
			{#each quick as facet (facet.param)}
				<span class={['hidden', facet.param === 'level' ? '@[62rem]/sheet:contents' : '@[50rem]/sheet:contents']}><FilterMenu label={facet.label} options={facet.options} selected={listOf(selection, facet.param)} onchange={(values) => select(withList(selection, facet.param, values))} /></span>
			{/each}
			<button
				type="button"
				class={[
					'tap inline-flex h-9 shrink-0 items-center gap-2 rounded-lg border px-3 text-sm font-medium outline-none transition-colors duration-150 hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring',
					filtering ? 'border-foreground/40 bg-muted' : active ? 'border-brand/50 bg-brand/8' : 'border-input'
				]}
				aria-expanded={filtering}
				onclick={() => (filtering = !filtering)}
			>
				<SlidersHorizontal class="size-4" aria-hidden="true" />
				<span class="@[50rem]/sheet:hidden">{l.L('Filtros', 'Filters')}</span><span class="hidden @[50rem]/sheet:inline">{l.L('Más filtros', 'More filters')}</span>
				<span class={['tnum -mr-1 flex size-5 items-center justify-center rounded-full bg-primary text-[11px] font-semibold text-primary-foreground', !active && 'invisible']}>{active}</span>
			</button>
			<p class={['tnum ml-auto hidden shrink-0 text-sm text-muted-foreground sm:block', status !== 'ready' && 'opacity-50']} aria-live="polite">
				{#if shown}<strong class="font-semibold text-foreground">{l.fmt(total)}</strong> {total === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}{/if}
			</p>
		</div>
		<!-- One line, always there: a chip more or less never moves the figure. -->
		<div class="chips"><FilterChips {chips} onclear={() => select(EVERYTHING)} class="w-max flex-nowrap! whitespace-nowrap [&>li]:shrink-0" /></div>

		{#if filtering}
			<div class="body">
				<div class="space-y-6 pt-3 pb-6"><FilterPanel {groups} {selection} onselect={select} /></div>
				<button type="button" class={mainButton} onclick={() => (filtering = false)}>{l.L('Ver el gráfico', 'See the chart')}</button>
			</div>
		{:else}
			<!-- svelte-ignore a11y_click_events_have_key_events, a11y_no_static_element_interactions -->
			<div class={['body transition-opacity duration-200', status === 'loading' && shown && 'opacity-50']} bind:this={body} onclickcapture={notePressed} {@attach releaseFrames} aria-busy={status === 'loading'}>
				{#if status === 'failed'}
					<EmptyState title={l.L('No se pudieron cargar los datos', 'The data could not be loaded')}>
						<button type="button" class={mainButton} onclick={() => select(selection)}>{l.L('Reintentar', 'Try again')}</button>
					</EmptyState>
				{:else if drawn && shown && figure}
					{#if !total || figure.empty}
						<EmptyState title={total ? l.L('Con estos filtros no hay datos suficientes para este gráfico', 'With these filters there is not enough data for this chart') : l.L('Ningún incidente cumple estos filtros', 'No incident matches these filters')}>
							{#if active}<button type="button" class={mainButton} onclick={() => select(EVERYTHING)}>{l.L('Limpiar filtros', 'Clear filters')}</button>{/if}
						</EmptyState>
					{:else}
						<!-- The theft figure prints its finding itself. -->
						{#if name !== 'theft' && (page.drawn.figures[name].finding || figure.finding)}<p class="finding" data-frame>{figure.finding}</p>{/if}
						<FigureView {name} {drawn} selection={shown.selection} {room} bind:view onselect={select} />
						{#each [figure.note, figure.caveat] as text, i (i)}{#if text}<p class="note">{text}</p>{/if}{/each}
					{/if}
				{:else}
					<div class="mt-4 h-72 rounded-xl bg-muted motion-safe:animate-pulse"></div>
				{/if}
			</div>
		{/if}
	</div>
{/snippet}

{#if isDesktop.current}
	<Dialog.Root bind:open>
		<Dialog.Content bind:ref={sheet} class="block h-[min(94svh,max(76svh,36rem),56rem)] max-w-[min(calc(100vw-2rem),max(64vw,54rem),80rem)]! p-0" showCloseButton={false} onOpenAutoFocus={focusSheet} onEscapeKeydown={escape}>
			{@render content(Dialog.Title)}
		</Dialog.Content>
	</Dialog.Root>
{:else}
	<Drawer.Root bind:open>
		<Drawer.Content bind:ref={sheet} class="h-[94svh]! max-h-none! mt-0!" onOpenAutoFocus={focusSheet} onEscapeKeydown={escape}>
			{@render content(Drawer.Title)}
		</Drawer.Content>
	</Drawer.Root>
{/if}

<style>
	.expanded {
		display: flex;
		height: 100%;
		min-height: 0;
		flex: 1;
		flex-direction: column;
		padding: 0.75rem 1rem 0;
	}
	.chips {
		min-height: 2.75rem;
		flex-shrink: 0;
		overflow-x: auto;
		margin-inline: -1rem;
		padding: 0.5rem 1rem;
		scrollbar-width: none;
	}
	.body {
		display: flex;
		min-height: 0;
		flex-direction: column;
		flex: 1;
		overflow: hidden auto;
		overscroll-behavior: contain;
		margin-inline: -1rem;
		padding: 0.25rem 1rem 1.5rem;
	}
	/* Room for its usual reading; a longer one keeps its own while the figure is filtered. */
	.finding,
	.note {
		flex-shrink: 0;
	}
	.finding {
		min-height: 4.7rem;
		padding-top: 0.5rem;
		margin-bottom: 1.25rem;
		max-width: 96ch;
		font-size: 0.9375rem;
		line-height: 1.5;
		text-wrap: pretty;
	}
	.note {
		margin-top: 1.25rem;
		max-width: 96ch;
		font-size: 0.8125rem;
		line-height: 1.55;
		color: var(--muted-foreground);
		text-wrap: pretty;
	}
	.note + .note {
		margin-top: 0.4rem;
	}
	@media (min-width: 768px) {
		.expanded {
			padding: 1.25rem 1.75rem 0;
		}
		.chips,
		.body {
			margin-inline: -1.75rem;
			padding-inline: 1.75rem;
		}
		.finding {
			min-height: 2.9rem;
			padding-top: 0;
		}
	}
	/* On its side a phone has no room for a fixed header: all of it scrolls. */
	@media (max-height: 540px) {
		.expanded {
			display: block;
			overflow: hidden auto;
		}
		.body {
			overflow: visible;
		}
	}
</style>
