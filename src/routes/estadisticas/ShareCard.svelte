<script lang="ts">
	/**
	 * The figure as a picture to share, always the same landscape: on the left,
	 * the site's wine field with what it says and where it comes from; on the
	 * right, the same figure the page draws. It is never shown; `rasterize`
	 * draws it and fits both sides to their room.
	 */
	import Brandmark from '$lib/components/Brandmark.svelte';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { facetGroups } from './facets';
	import type { Drawn } from './figures';
	import FigureView from './FigureView.svelte';
	import type { FigureName } from './names';
	import { qrOf } from './qr';
	import { chipsOf, EVERYTHING, isSame, periodOf, type Selection } from './selection';

	let {
		name,
		drawn,
		selection,
		view,
		site,
		link
	}: {
		name: FigureName;
		drawn: Drawn;
		selection: Selection;
		view: string;
		/** Where to find it, as someone would type it. */
		site: string;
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
	const code = $derived(qrOf(link));
	const today = $derived(new Intl.DateTimeFormat(l.locale, { day: 'numeric', month: 'long', year: 'numeric' }).format(new Date()));
</script>

<!-- These figures are drawn on wine themselves, so the field goes on under them. -->
<article class={['card font-sans', { 'wine-field': name === 'activity' || name === 'theft' }]} data-print lang={l.lang}>
	<div class="side wine-field">
		<p class="mark"><Brandmark class="size-6 text-brand" /><span>RegistroCiber<span class="text-brand">VE</span></span></p>
		<div class="room">
			<div data-fit="1">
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
			</div>
		</div>
		<div class="source">
			{#if code}<svg viewBox="0 0 {code.size} {code.size}" aria-hidden="true"><path d={code.path} fill="currentColor" fill-rule="evenodd" /></svg>{/if}
			<p><strong>{site}</strong><br />{today}<br />CC BY 4.0</p>
		</div>
	</div>
	<div class="main">
		<div class="room middle">
			<div data-fit={largest}><FigureView {name} {drawn} {selection} {view} use="print" onselect={() => {}} /></div>
		</div>
		{#if notes}<p class="notes">{notes}</p>{/if}
	</div>
</article>

<style>
	.card {
		display: grid;
		width: 100%;
		height: 100%;
		grid-template-columns: 23rem minmax(0, 1fr);
		background-color: var(--background);
		/* What a page gets from its root, which a picture does not have. */
		line-height: 1.5;
		color: var(--foreground);
	}
	.side,
	.main {
		display: flex;
		min-width: 0;
		min-height: 0;
		flex-direction: column;
		padding: 2.5rem 2.25rem;
	}
	/* One field, not two, where the figure is on wine as well. */
	.card:global(.wine-field) .side {
		background: none;
	}
	.room {
		min-height: 0;
		flex: 1;
	}
	.middle {
		display: flex;
		flex-direction: column;
		justify-content: center;
	}
	.mark {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		font-size: 1.0625rem;
		font-weight: 700;
		letter-spacing: -0.02em;
	}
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
	.source {
		display: flex;
		align-items: flex-end;
		gap: 1rem;
		padding-top: 1.5rem;
		font-size: 0.8125rem;
		line-height: 1.5;
		color: var(--muted-foreground);
	}
	.source strong {
		font-weight: 600;
		color: var(--foreground);
	}
	/* Straight on the field, in the ink that stands out from it. */
	.source svg {
		width: 7.5rem;
		height: 7.5rem;
		flex-shrink: 0;
		color: var(--foreground);
	}
	.notes {
		padding-top: 1.25rem;
		font-size: 0.8125rem;
		line-height: 1.5;
		color: var(--muted-foreground);
		text-wrap: pretty;
	}
	/* A picture answers to nobody: what is only there to be pressed or read under a pointer stays out. */
	.card :global([data-screen]) {
		display: none;
	}
</style>
