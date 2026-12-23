<script lang="ts">
	/**
	 * An actor in the directory. On a wide screen it is a line of a table whose
	 * years all of them share, so their activity can be compared; on a tablet a
	 * compact card, and on a phone a row with its name and its count.
	 */
	import EntityMark from '$lib/components/EntityMark.svelte';
	import { actorTypeLabel, formatDate } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { localizedPath } from '$lib/seo';
	import type { EntityLinks } from '$lib/server/entity-links';
	import EntityTally from './EntityTally.svelte';
	import YearAxis from './YearAxis.svelte';

	let {
		actor,
		years
	}: {
		years: number[];
		actor: EntityLinks & { id: string; name: string | null; aliases: string[]; actor_type: string | null; logo_path: string | null; incident_count: number; last_incident_date: string | null };
	} = $props();
	const l = useLocale();
	const targets = $derived(actor.counterparts.slice(0, 3));
</script>

<a href={localizedPath(`/atacantes/${encodeURIComponent(actor.id)}`, l.lang)} class="card">
	<span class="mark"><EntityMark name={actor.name} src={actor.logo_path} size="lg" tone="brand" /></span>
	<span class="who">
		<h2 class="name">{actor.name ?? l.t.recent.unknownActor}</h2>
		<span class="line">{actorTypeLabel(actor.actor_type, l.lang)}{#if actor.aliases.length}<span class="max-sm:hidden">{' · '}{actor.aliases.slice(0, 2).join(', ')}</span>{/if}</span>
	</span>
	<EntityTally incidents={actor.incident_count} latest={actor.last_incident_date} />
	<span class="years"><YearAxis {years} marks={actor.marks} /></span>
	<span class="facts">
		<span class="tnum count">{l.t.entity.incidents(actor.incident_count)}</span>
		<span class="latest"><span class="sep" aria-hidden="true">·</span><span class="max-[374px]:sr-only">{l.L('Último', 'Latest')}:</span>{' '}{formatDate(actor.last_incident_date, l.lang)}</span>
	</span>
	{#if targets.length}
		<span class="stack">
			<span class="sr-only">{l.L('Objetivos', 'Targets')}: {targets.map((target) => target.name).join(', ')}</span>
			{#each targets as target (target.id)}
				<EntityMark name={target.name} src={target.logo} size="sm" class="logo" />
			{/each}
			{#if actor.counterpartTotal > targets.length}<span class="tnum more">+{l.fmt(actor.counterpartTotal - targets.length)}</span>{/if}
		</span>
	{/if}
</a>

<style>
	.card {
		display: grid;
		grid-template-columns: auto minmax(0, 1fr) auto;
		align-items: center;
		column-gap: 0.75rem;
		border: 1px solid var(--border);
		border-radius: 12px;
		padding: 0.7rem 0.75rem;
		background: var(--card);
		outline: none;
		transition:
			border-color 180ms ease,
			background-color 150ms ease;
	}
	.mark {
		grid-row: 1 / span 2;
	}
	.mark :global(> *) {
		width: 2.875rem;
		height: 2.875rem;
		font-size: 0.875rem;
	}
	.who {
		min-width: 0;
	}
	.name {
		font-size: 15px;
		font-weight: 700;
		line-height: 1.25;
		letter-spacing: -0.02em;
		overflow-wrap: anywhere;
		transition: color 150ms ease;
	}
	.line {
		display: block;
		overflow: hidden;
		font-size: 13px;
		text-overflow: ellipsis;
		white-space: nowrap;
		color: var(--muted-foreground);
	}
	.years {
		display: none;
	}
	.facts {
		grid-column: 2 / -1;
		min-width: 0;
		margin-top: 0.15rem;
		font-size: 13px;
		line-height: 1.35;
	}
	.count {
		font-weight: 600;
	}
	.latest,
	.more {
		color: var(--muted-foreground);
	}
	.sep {
		margin-inline: 0.25rem;
	}
	.stack {
		display: inline-flex;
		grid-column: 3;
		grid-row: 1;
		flex-shrink: 0;
		align-items: center;
		gap: 0.25rem;
	}
	.stack :global(.logo) {
		width: 1.5rem;
		height: 1.5rem;
		border-radius: 6px;
		padding: 0;
		font-size: 8.5px;
		letter-spacing: 0;
	}
	.more {
		display: none;
		padding-left: 0.2rem;
		font-size: 13px;
		font-weight: 600;
	}
	.card:focus-visible {
		border-color: var(--brand);
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (min-width: 1024px) {
		.card {
			grid-template-columns: 2.75rem 13rem minmax(0, 1fr) 9.5rem 7.25rem;
			min-height: 4.25rem;
			column-gap: 1rem;
			border: 0;
			border-radius: 0;
			padding: 0;
			background: none;
		}
		.mark {
			grid-row: auto;
		}
		.mark :global(> *) {
			width: 2.75rem;
			height: 2.75rem;
		}
		.years {
			display: grid;
			align-self: stretch;
		}
		.facts {
			grid-column: auto;
			margin: 0;
			text-align: right;
		}
		.count,
		.latest {
			display: block;
			white-space: nowrap;
		}
		.count {
			font-size: 14px;
		}
		.sep {
			display: none;
		}
		.stack {
			grid-column: auto;
			grid-row: auto;
		}
		.more {
			display: inline;
		}
	}
	/* On a phone, a plain row: who, what, and how many times. */
	@media (max-width: 639px) {
		.card {
			column-gap: 0.9rem;
			border: 0;
			padding: 0.65rem 0;
			background: none;
		}
		.mark {
			grid-row: 1;
			align-self: center;
		}
		.name {
			font-size: 1rem;
			font-weight: 600;
		}
		.line {
			margin-top: 0.1rem;
		}
		.facts,
		.stack {
			display: none;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.card:hover {
			border-color: color-mix(in oklch, var(--brand) 45%, var(--border));
		}
		.card:hover .name {
			color: var(--brand);
		}
	}
	@media (hover: hover) and (pointer: fine) and (min-width: 1024px) {
		.card:hover {
			background: var(--muted);
		}
	}
</style>
