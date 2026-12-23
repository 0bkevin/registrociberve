<script lang="ts">
	/**
	 * What every picture to share has in common, always the same landscape: at the
	 * left, the site's wine field with what the picture is about and where it comes
	 * from; at the right, the figure or the record. It is never shown; `pictureOf`
	 * draws it and fits both sides to their room.
	 */
	import type { Snippet } from 'svelte';

	import Brandmark from '$lib/components/Brandmark.svelte';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { qrOf } from './qr';

	let {
		link,
		tone,
		largest,
		aside,
		children,
		foot
	}: {
		/** To what the picture shows, for the code. */
		link: string;
		/** The ground of the right side: the paper, or the ink of an evidence level. Wine makes one field of both. */
		tone?: 'wine' | 'corroborated' | 'claimed';
		/** For a figure, in the middle of its room: how much it may grow into it. Without it the right side starts level with the left. */
		largest?: number;
		aside: Snippet;
		children: Snippet;
		foot?: Snippet;
	} = $props();
	const l = useLocale();

	const code = $derived(qrOf(link));
	const today = $derived(new Intl.DateTimeFormat(l.locale, { day: 'numeric', month: 'long', year: 'numeric' }).format(new Date()));
</script>

<article class={['card font-sans', { 'wine-field': tone === 'wine' }]} data-tone={tone} data-print lang={l.lang}>
	<div class="side wine-field">
		<p class="mark"><Brandmark class="size-6 text-brand" /><span>RegistroCiber<span class="text-brand">VE</span></span></p>
		<div class="room"><div data-fit="1">{@render aside()}</div></div>
		<div class="source">
			{#if code}<svg viewBox="0 0 {code.size} {code.size}" aria-hidden="true"><path d={code.path} fill="currentColor" fill-rule="evenodd" /></svg>{/if}
			<p><strong>{new URL(link).host}</strong><br />{today}<br />CC BY 4.0</p>
		</div>
	</div>
	<div class="main">
		<div class={['room', largest ? 'middle' : 'level']}><div data-fit={largest ?? 1}>{@render children()}</div></div>
		{@render foot?.()}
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
	/* The grounds of `RecordHero`. A disputed record stays on paper: its stripes would run under large text. */
	.card[data-tone='claimed'] {
		background: color-mix(in oklch, var(--brand) 5%, var(--background));
	}
	.card[data-tone='corroborated'] {
		background: color-mix(in oklch, var(--brand) 13%, var(--background));
	}
	.side,
	.main {
		display: flex;
		min-width: 0;
		min-height: 0;
		flex-direction: column;
		padding: 2.5rem 2.25rem;
	}
	/* One field, not two, where the right side is on wine as well. */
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
	/* Under the mark's line, as what is beside it. */
	.level {
		margin-top: 4rem;
	}
	.mark {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		font-size: 1.0625rem;
		font-weight: 700;
		letter-spacing: -0.02em;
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
	/* A picture answers to nobody: what is only there to be pressed or read under a pointer stays out. */
	.card :global([data-screen]) {
		display: none;
	}
</style>
