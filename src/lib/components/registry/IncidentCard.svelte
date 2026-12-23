<script lang="ts">
	/**
	 * An incident as a record card: a printed cover with the type motif and the
	 * date, then the headline, and at the foot who it is attributed to, whom it
	 * reached and how many sources support it.
	 *
	 * Ink follows evidence: confirmed covers are solid wine, corroborated ones
	 * tinted, claims only outlined, disputed ones hatched. The badge always says
	 * it in words. `omit` drops the side the page is already about.
	 *
	 * On a phone it is a plain row, the same one `IncidentRow` draws there: motif,
	 * date, level and headline. The title already names the type, the target and
	 * the actor, so nothing is said twice.
	 */

	import EntityMark from '$lib/components/EntityMark.svelte';
	import EvidenceBadge from '$lib/components/EvidenceBadge.svelte';
	import { sectorLabel, typeLabel } from '$lib/i18n';
	import { ymd } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { localizedPath } from '$lib/seo';
	import TypeGlyph from './TypeGlyph.svelte';
	import type { IncidentCardData } from './types';

	let {
		incident,
		omit,
		heading = 'h2'
	}: { incident: IncidentCardData; omit?: 'actor' | 'victim'; heading?: 'h2' | 'h3' } = $props();
	const l = useLocale();

	const MAX_DOTS = 8;
	const day = $derived.by(() => {
		const parts = ymd(incident.date);
		if (!parts) return null;
		const [y, m, d] = parts;
		const month = new Intl.DateTimeFormat(l.locale, { month: 'short', timeZone: 'UTC' })
			.format(new Date(Date.UTC(y, m - 1, d)))
			.replace('.', '');
		return { d, month, y };
	});
	const sources = $derived(incident.sources ?? 0);
	const claimed = $derived(incident.evidence !== 'confirmed' && incident.evidence !== 'corroborated');
	const more = (n: number | undefined) => (n && n > 0 ? l.L(` y ${n} más`, ` and ${n} more`) : '');
</script>

<a href={localizedPath(`/incidentes/${encodeURIComponent(incident.id)}`, l.lang)} class="card" data-evidence={incident.evidence ?? 'claimed'}>
	<span class="cover">
		<time class="date tnum" datetime={incident.date?.slice(0, 10)}>
			{#if day}
				<span class="day figure-num">{day.d}</span>
				<span class="month">{day.month} <span class="y">{day.y}</span></span>
			{:else}
				<span class="month">{l.t.recent.undated}</span>
			{/if}
		</time>
		<TypeGlyph type={incident.type} outline={claimed} class="motif" />
	</span>

	<span class="body">
		<span class="head">
			<span class="type">{typeLabel(incident.type, l.lang)}</span>
			<span class="level"><EvidenceBadge level={incident.evidence} lang={l.lang} /></span>
		</span>
		<svelte:element this={heading} class="title" lang={incident.untranslated?.title ? 'es' : undefined}>{incident.title ?? l.L('Incidente sin título', 'Untitled incident')}</svelte:element>
		{#if incident.description}
			<span class="summary" lang={incident.untranslated?.description ? 'es' : undefined}>{incident.description}</span>
		{/if}

		<span class="foot">
			{#if omit !== 'actor'}
				<span class="party" class:unknown={!incident.actor?.name}>
					{#if incident.actor?.name}
						<EntityMark name={incident.actor.name} src={incident.actor.logo} size="sm" tone="brand" />
					{:else}
						<span class="nobody" aria-hidden="true"></span>
					{/if}
					<span class="min-w-0">
						<span class="role">{incident.actor?.name ? l.L('Atribuido a', 'Attributed to') : l.L('Atribución', 'Attribution')}</span>
						<span class="name">{incident.actor?.name ? incident.actor.name + more(incident.actor.more) : l.L('Sin actor identificado', 'No identified actor')}</span>
					</span>
				</span>
			{/if}
			{#if !omit}<span class="thread" class:open={!incident.actor?.name} aria-hidden="true"></span>{/if}
			{#if omit !== 'victim'}
				<span class="party" class:second={!omit}>
					<EntityMark name={incident.victim?.name} src={incident.victim?.logo} size="sm" />
					<span class="min-w-0">
						<span class="role">{incident.victim?.sector ? sectorLabel(incident.victim.sector, l.lang) : l.t.recent.target}</span>
						<span class="name">{incident.victim?.name ? incident.victim.name + more(incident.victim.more) : l.t.recent.unknownTarget}</span>
					</span>
				</span>
			{/if}
			{#if incident.sources != null}
				<span class="sources">
					<span class="dots" aria-hidden="true">
						{#each { length: Math.min(sources, MAX_DOTS) }, i (i)}<i></i>{/each}
					</span>
					<span class="tnum">{l.fmt(sources)} {sources === 1 ? l.L('fuente', 'source') : l.L('fuentes', 'sources')}</span>
				</span>
			{/if}
		</span>
	</span>
</a>

<style>
	.card {
		--ink: var(--brand);
		--paper: color-mix(in oklch, var(--brand) 8%, var(--card));
		position: relative;
		display: grid;
		overflow: hidden;
		grid-template-columns: 4.25rem minmax(0, 1fr);
		border: 1px solid var(--border);
		border-radius: 12px;
		background: var(--card);
		outline: none;
		transition:
			border-color 180ms ease,
			box-shadow 240ms var(--ease-out),
			transform 160ms var(--ease-out);
	}
	.card[data-evidence='corroborated'] {
		--paper: color-mix(in oklch, var(--brand) 20%, var(--card));
	}
	.card[data-evidence='confirmed'] {
		--ink: var(--hero-accent);
		--paper: linear-gradient(150deg, var(--hero-glow), var(--hero) 45%, var(--hero-deep));
	}
	.card[data-evidence='disputed'] {
		--ink: var(--muted-foreground);
		--paper: repeating-linear-gradient(135deg, color-mix(in oklch, var(--foreground) 7%, var(--card)) 0 6px, var(--card) 6px 12px);
	}

	:global(.dark) .card[data-evidence='claimed'] {
		--paper: color-mix(in oklch, var(--brand) 13%, var(--card));
	}
	:global(.dark) .card[data-evidence='corroborated'] {
		--paper: color-mix(in oklch, var(--brand) 30%, var(--card));
	}

	.cover {
		position: relative;
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: space-between;
		gap: 0.5rem;
		overflow: hidden;
		padding: 0.7rem 0.4rem 0.75rem;
		background: var(--paper);
		color: var(--ink);
	}
	.date {
		position: relative;
		text-align: center;
		color: var(--foreground);
	}
	.day {
		display: block;
		font-size: 1.5rem;
		font-weight: 750;
		letter-spacing: -0.05em;
	}
	.month {
		display: block;
		margin-top: 0.15rem;
		font-size: 11px;
		font-weight: 600;
		white-space: nowrap;
		color: color-mix(in oklch, var(--foreground) 45%, var(--muted-foreground));
	}
	[data-evidence='confirmed'] .date {
		color: var(--hero-foreground);
	}
	[data-evidence='confirmed'] .month {
		color: var(--hero-muted);
	}
	.cover :global(.motif) {
		width: 2.1rem;
		flex-shrink: 0;
		transition: transform 420ms var(--ease-out);
	}

	.body {
		display: grid;
		min-width: 0;
		grid-template-columns: auto minmax(0, 1fr) auto;
		grid-template-rows: auto 1fr auto;
		align-items: center;
		column-gap: 0.55rem;
		padding: 0.65rem 0.75rem 0.7rem;
	}
	.head,
	.foot {
		display: contents;
	}
	.type {
		grid-column: 1 / span 2;
		grid-row: 1;
		font-size: 12.5px;
		font-weight: 600;
		line-height: 1.3;
		color: var(--brand);
	}
	.level {
		display: flex;
		grid-column: 1;
		grid-row: 3;
	}
	.title {
		display: -webkit-box;
		grid-column: 1 / -1;
		align-self: start;
		overflow: hidden;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 3;
		line-clamp: 3;
		margin-block: 0.25rem 0.5rem;
		font-size: 15px;
		font-weight: 650;
		line-height: 1.3;
		letter-spacing: -0.015em;
		text-wrap: pretty;
		color: var(--foreground);
		transition: color 150ms ease;
	}
	.summary {
		display: none;
		margin-top: 0.55rem;
		max-width: 72ch;
		font-size: 14px;
		line-height: 1.55;
		color: var(--muted-foreground);
	}
	.party {
		display: flex;
		min-width: 0;
		align-items: center;
		gap: 0.4rem;
	}
	.role,
	.name {
		display: block;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.role {
		font-size: 11.5px;
		line-height: 1.35;
		color: var(--muted-foreground);
	}
	.name {
		font-size: 12.5px;
		font-weight: 600;
		line-height: 1.35;
		color: var(--foreground);
	}
	.nobody {
		width: 2rem;
		height: 2rem;
		flex-shrink: 0;
		border: 1px dashed color-mix(in oklch, var(--muted-foreground) 55%, transparent);
		border-radius: 8px;
	}
	/* The thread between the two parties. Dashed when nobody is identified. */
	.thread {
		display: none;
	}
	.sources {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		grid-column: 3;
		grid-row: 1;
		font-size: 12px;
		font-weight: 500;
		white-space: nowrap;
		color: var(--muted-foreground);
	}
	.dots {
		display: inline-flex;
		gap: 3px;
	}
	.dots i {
		width: 7px;
		height: 7px;
		border-radius: 50%;
		background: var(--brand);
	}
	.card:focus-visible {
		border-color: var(--brand);
		box-shadow: 0 0 0 2px var(--ring);
	}
	.card:active {
		transform: scale(0.995);
	}

	@media (max-width: 767px) {
		.dots {
			display: none;
		}
	}
	@media (max-width: 639px) {
		.second,
		.unknown {
			display: none;
		}
		.party {
			grid-column: 2 / -1;
			grid-row: 3;
		}
		.party > :global(:first-child) {
			width: 1.25rem;
			height: 1.25rem;
			border-radius: 5px;
			padding: 0;
			font-size: 8px;
			letter-spacing: 0;
		}
		.party > :global(:first-child > span) {
			overflow: visible;
			padding: 0;
		}
		.role {
			position: absolute;
			width: 1px;
			height: 1px;
			clip-path: inset(50%);
		}
	}
	@media (min-width: 640px) {
		.summary {
			display: -webkit-box;
			overflow: hidden;
			-webkit-box-orient: vertical;
			-webkit-line-clamp: 2;
			line-clamp: 2;
		}
	}
	@media (min-width: 640px) {
		.card {
			grid-template-columns: clamp(7.75rem, 20vw, 9.5rem) minmax(0, 1fr);
			border-radius: 14px;
		}
		.cover {
			align-items: flex-start;
			gap: 0.7rem;
			padding: 1rem 1.15rem;
		}
		.date {
			text-align: left;
		}
		.day {
			font-size: 2.35rem;
		}
		.month {
			margin-top: 0.35rem;
			font-size: 13px;
		}
		.cover :global(.motif) {
			width: 4rem;
		}
		.body {
			display: flex;
			flex-direction: column;
			align-items: stretch;
			padding: 1.15rem 1.4rem 1.2rem;
		}
		.head {
			display: flex;
			align-items: center;
			justify-content: space-between;
			gap: 0.75rem;
		}
		.type {
			font-size: 13px;
		}
		.title {
			display: block;
			margin-block: 0.5rem 0;
			max-width: 46ch;
			font-size: 1.4rem;
			line-height: 1.22;
			letter-spacing: -0.03em;
		}
		.foot {
			display: flex;
			align-items: center;
			gap: 0.9rem;
			margin-top: auto;
			padding-top: 1.1rem;
		}
		.party {
			flex: 0 1 auto;
			gap: 0.65rem;
		}
		.party:first-child:not(:last-child) {
			max-width: 40%;
			flex-shrink: 0;
		}
		.name {
			font-size: 13.5px;
		}
		.thread {
			position: relative;
			display: block;
			height: 1px;
			min-width: 1.75rem;
			max-width: 5rem;
			flex: 1 0 1.75rem;
			background: color-mix(in oklch, var(--brand) 60%, transparent);
		}
		.thread::before,
		.thread::after {
			content: '';
			position: absolute;
			top: -3px;
			width: 7px;
			height: 7px;
			border-radius: 50%;
			background: var(--brand);
		}
		.thread::before {
			left: 0;
		}
		.thread::after {
			right: 0;
			border: 1.5px solid var(--brand);
			background: var(--card);
			transition: background-color 180ms ease;
		}
		.thread.open {
			background: repeating-linear-gradient(to right, color-mix(in oklch, var(--muted-foreground) 60%, transparent) 0 3px, transparent 3px 6px);
		}
		.thread.open::before {
			display: none;
		}
		.sources {
			margin-left: auto;
			padding-left: 0.75rem;
			font-size: 12.5px;
		}
	}
	/* Date and motif side by side: the card is only as tall as what it says. */
	@media (min-width: 1024px) {
		.card {
			grid-template-columns: 11.25rem minmax(0, 1fr);
		}
		.cover {
			flex-direction: row;
			align-items: center;
		}
	}
	@media (max-width: 639px) {
		.card {
			grid-template-columns: 3rem minmax(0, 1fr) auto;
			column-gap: 0.9rem;
			overflow: visible;
			border: 0;
			padding-block: 0.7rem;
			background: none;
		}
		.cover,
		.body {
			display: contents;
			overflow: visible;
		}
		.cover :global(.motif) {
			width: 3rem;
			grid-row: 1 / span 2;
			align-self: start;
			border-radius: 12px;
			padding: 0.45rem;
			background: var(--paper);
		}
		.date {
			display: flex;
			grid-column: 2;
			gap: 0.25rem;
			font-size: 13px;
			line-height: 1.35;
		}
		.day,
		.month,
		[data-evidence='confirmed'] .month {
			margin: 0;
			font-size: inherit;
			font-weight: 500;
			line-height: inherit;
			letter-spacing: 0;
			color: var(--muted-foreground);
		}
		.level {
			grid-column: 3;
			grid-row: 1;
		}
		.level :global(> span) {
			border: 0;
			padding: 0;
			background: none;
			font-size: 13px;
			line-height: 1.35;
			color: var(--foreground);
		}
		.level :global(> span > :first-child) {
			color: var(--brand);
		}
		.title {
			display: block;
			grid-column: 2 / -1;
			grid-row: 2;
			margin-block: 0.2rem 0;
			font-size: 1rem;
			line-height: 1.35;
		}
		.type {
			position: absolute;
			width: 1px;
			height: 1px;
			overflow: hidden;
			clip-path: inset(50%);
		}
		.foot {
			display: none;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.card:hover {
			border-color: color-mix(in oklch, var(--brand) 45%, var(--border));
			box-shadow: 0 18px 40px -26px color-mix(in oklch, var(--brand) 60%, transparent);
		}
		.card:hover .title {
			color: var(--brand);
		}
		.card:hover :global(.motif) {
			transform: scale(1.07);
		}
		.card:hover .thread::after {
			background: var(--brand);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.card,
		.cover :global(.motif) {
			transition: none;
		}
		.card:hover :global(.motif),
		.card:active {
			transform: none;
		}
	}
</style>
