<script lang="ts">
	/** An actor in the directory, recognised by the shape of its record. On a phone, a compact row. */
	import EntityMark from '$lib/components/EntityMark.svelte';
	import { actorTypeLabel, formatDate } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { localizedPath } from '$lib/seo';
	import type { EntityLinks } from '$lib/server/entity-links';
	import IncidentField from './IncidentField.svelte';

	let {
		actor
	}: {
		actor: EntityLinks & { id: string; name: string | null; aliases: string[]; actor_type: string | null; logo_path: string | null; incident_count: number; last_incident_date: string | null };
	} = $props();
	const l = useLocale();
	const targets = $derived(actor.counterparts.slice(0, 4));
</script>

<a href={localizedPath(`/atacantes/${encodeURIComponent(actor.id)}`, l.lang)} class="card">
	<span class="cover">
		<IncidentField marks={actor.marks} />
	</span>
	<span class="body">
		<span class="mark"><EntityMark name={actor.name} src={actor.logo_path} size="lg" tone="brand" /></span>
		<h2 class="name">{actor.name ?? l.t.recent.unknownActor}</h2>
		<span class="line">{actorTypeLabel(actor.actor_type, l.lang)}{#if actor.aliases.length}{' · '}{actor.aliases.slice(0, 2).join(', ')}{/if}</span>
		<span class="foot">
			<span class="facts">
				<span class="tnum text-[13px] font-semibold sm:block sm:text-[15px] sm:font-bold sm:tracking-[-0.02em]">{l.t.entity.incidents(actor.incident_count)}</span>
				<span class="text-[13px] text-muted-foreground sm:block"><span class="mr-1 sm:hidden" aria-hidden="true">·</span><span class="max-[374px]:sr-only">{l.L('Último', 'Latest')}:</span>{' '}{formatDate(actor.last_incident_date, l.lang)}</span>
			</span>
			{#if targets.length}
				<span class="stack">
					<span class="sr-only">{l.L('Objetivos', 'Targets')}: {targets.map((target) => target.name).join(', ')}</span>
					{#each targets as target (target.id)}
						<EntityMark name={target.name} src={target.logo} size="sm" class="stacked" />
					{/each}
					{#if actor.counterpartTotal > targets.length}<span class="tnum pl-1.5 text-[13px] font-semibold text-muted-foreground">+{l.fmt(actor.counterpartTotal - targets.length)}</span>{/if}
				</span>
			{/if}
		</span>
	</span>
</a>

<style>
	.card {
		display: block;
		overflow: hidden;
		border: 1px solid var(--border);
		border-radius: 12px;
		background: var(--card);
		outline: none;
		transition:
			border-color 180ms ease,
			box-shadow 240ms var(--ease-out),
			transform 160ms var(--ease-out);
	}
	.cover {
		display: none;
	}
	.body {
		display: grid;
		grid-template-columns: auto minmax(0, 1fr) auto;
		align-items: center;
		column-gap: 0.75rem;
		padding: 0.7rem 0.75rem;
	}
	.mark {
		grid-row: 1 / span 3;
	}
	.mark :global(> *) {
		width: 2.875rem;
		height: 2.875rem;
		font-size: 0.875rem;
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
		grid-column: 2;
		overflow: hidden;
		font-size: 13px;
		text-overflow: ellipsis;
		white-space: nowrap;
		color: var(--muted-foreground);
	}
	.foot {
		display: contents;
	}
	.facts {
		grid-column: 2 / -1;
		min-width: 0;
		margin-top: 0.15rem;
		font-size: 13px;
		line-height: 1.35;
	}
	.stack {
		display: inline-flex;
		grid-column: 3;
		grid-row: 1 / span 2;
		flex-shrink: 0;
		align-items: center;
	}
	.stack :global(.stacked) {
		box-shadow: 0 0 0 2px var(--card);
	}
	.stack :global(.stacked + .stacked) {
		margin-left: -0.5rem;
	}
	.card:focus-visible {
		border-color: var(--brand);
		box-shadow: 0 0 0 2px var(--ring);
	}
	.card:active {
		transform: scale(0.99);
	}
	@media (max-width: 639px) {
		/* Three marks are enough beside the name; the total is in the record. */
		.stack :global(.stacked) {
			width: 1.625rem;
			height: 1.625rem;
			font-size: 9px;
		}
		.stack > :global(:nth-child(n + 5)) {
			display: none;
		}
	}
	@media (min-width: 640px) {
		.card {
			display: flex;
			height: 100%;
			flex-direction: column;
			border-radius: 14px;
		}
		.cover {
			display: block;
			overflow: hidden;
			padding: 1.1rem 1.1rem 2.35rem;
			background: color-mix(in oklch, var(--brand) 8%, var(--card));
		}
		:global(.dark) .cover {
			background: color-mix(in oklch, var(--brand) 13%, var(--card));
		}
		.body {
			display: flex;
			flex: 1;
			flex-direction: column;
			align-items: stretch;
			padding: 0 1.1rem 1.1rem;
		}
		.mark {
			width: fit-content;
			margin-top: -1.75rem;
			border-radius: 11px;
			background: var(--card);
			box-shadow: 0 0 0 4px var(--card);
		}
		.mark :global(> *) {
			width: 3.5rem;
			height: 3.5rem;
			font-size: 1rem;
		}
		.name {
			margin-top: 0.8rem;
			font-size: 1.25rem;
			line-height: 1.2;
			letter-spacing: -0.03em;
		}
		.line {
			margin-top: 0.2rem;
			font-size: 13.5px;
		}
		.facts {
			margin-top: 0;
			line-height: 1.5;
		}
		.foot {
			display: flex;
			align-items: flex-end;
			justify-content: space-between;
			gap: 0.75rem;
			margin-top: auto;
			padding-top: 1.1rem;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.card:hover {
			border-color: color-mix(in oklch, var(--brand) 45%, var(--border));
			box-shadow: 0 18px 40px -26px color-mix(in oklch, var(--brand) 60%, transparent);
		}
		.card:hover .name {
			color: var(--brand);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.card {
			transition: none;
		}
		.card:active {
			transform: none;
		}
	}
</style>
