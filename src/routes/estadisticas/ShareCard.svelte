<script lang="ts">
	/** A figure as a picture to share: what it says beside the same figure the page draws. */
	import { useLocale } from '$lib/landing/locale.svelte';
	import ShareFrame from '$lib/share/ShareFrame.svelte';
	import { facetGroups } from './facets';
	import type { Drawn } from './figures';
	import FigureView from './FigureView.svelte';
	import type { FigureName } from './names';
	import { chipsOf, EVERYTHING, isSame, periodOf, type Selection } from './selection';

	let {
		name,
		drawn,
		selection,
		view,
		link
	}: {
		name: FigureName;
		drawn: Drawn;
		selection: Selection;
		view: string;
		/** To this very figure with its filters, for the code. */
		link: string;
	} = $props();
	const l = useLocale();

	const figure = $derived(drawn.figures[name]);
	const total = $derived(drawn.data.summary.total_incidents);
	const chips = $derived(chipsOf({ ...selection, from: '', to: '' }, facetGroups(drawn.data.filterOptions, l.lang), l.lang));
	const CHIPS = 5;
	/** A figure of a few rows grows into its room, less when it is made of many columns. */
	const largest = $derived(['types', 'sectors', 'evidenceLevels'].includes(name) ? 1.1 : ['victims', 'actors'].includes(name) ? 1.2 : 1.4);
	const notes = $derived([figure.note, figure.caveat].filter(Boolean).join(' '));
</script>

<!-- These figures are drawn on wine themselves, so the field goes on under them. -->
<ShareFrame {link} {largest} tone={name === 'activity' || name === 'theft' ? 'wine' : undefined}>
	{#snippet aside()}
		<h1>{figure.title}</h1>
		{#if figure.finding}<p class="finding">{figure.finding}</p>{/if}
		<!-- Only for a part of the registry: the whole of it needs no saying. -->
		{#if !isSame(selection, EVERYTHING)}
			<p class="scope tnum">
				{#if selection.from || selection.to}{periodOf(selection, l.lang)}<br />{/if}{l.fmt(total)} {total === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}
			</p>
		{/if}
		{#if chips.length}
			<ul class="chips">
				{#each chips.slice(0, CHIPS) as chip (chip.key)}<li>{chip.label}</li>{/each}
				{#if chips.length > CHIPS}<li>+{chips.length - CHIPS}</li>{/if}
			</ul>
		{/if}
	{/snippet}
	<FigureView {name} {drawn} {selection} {view} use="print" onselect={() => {}} />
	{#snippet foot()}{#if notes}<p class="notes">{notes}</p>{/if}{/snippet}
</ShareFrame>

<style>
	h1 {
		padding-top: 2.75rem;
		font-size: 2.25rem;
		font-weight: 700;
		line-height: 1.08;
		letter-spacing: -0.04em;
		text-wrap: balance;
	}
	.finding {
		margin-top: 1.1rem;
		font-size: 1.125rem;
		line-height: 1.45;
		color: color-mix(in oklch, var(--foreground) 90%, transparent);
		text-wrap: pretty;
	}
	.scope {
		margin-top: 1.1rem;
		font-size: 0.9375rem;
		color: var(--muted-foreground);
	}
	.chips {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
		margin-top: 0.75rem;
	}
	.chips li {
		border-radius: 0.85rem;
		background: oklch(1 0 0 / 0.13);
		padding: 0.25rem 0.7rem;
		font-size: 0.8125rem;
		font-weight: 500;
	}
	.notes {
		padding-top: 1.25rem;
		font-size: 0.8125rem;
		line-height: 1.5;
		color: var(--muted-foreground);
		text-wrap: pretty;
	}
</style>
