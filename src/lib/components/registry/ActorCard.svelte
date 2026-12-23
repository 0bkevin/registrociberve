<script lang="ts">
	/** An actor in the directory, recognised by the shape of its record. */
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
			<span class="min-w-0">
				<span class="tnum block text-[15px] font-bold tracking-[-0.02em]">{l.t.entity.incidents(actor.incident_count)}</span>
				<span class="block text-[13px] text-muted-foreground">{l.L('Último', 'Latest')}: {formatDate(actor.last_incident_date, l.lang)}</span>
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
		display: flex;
		height: 100%;
		flex-direction: column;
		overflow: hidden;
		border: 1px solid var(--border);
		border-radius: 14px;
		background: var(--card);
		outline: none;
		transition:
			border-color 180ms ease,
			box-shadow 240ms var(--ease-out),
			transform 160ms var(--ease-out);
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
		padding: 0 1.1rem 1.1rem;
	}
	.mark {
		display: block;
		width: fit-content;
		margin-top: -1.75rem;
		border-radius: 11px;
		background: var(--card);
		box-shadow: 0 0 0 4px var(--card);
	}
	.name {
		margin-top: 0.8rem;
		font-size: 1.25rem;
		font-weight: 700;
		line-height: 1.2;
		letter-spacing: -0.03em;
		overflow-wrap: anywhere;
		transition: color 150ms ease;
	}
	.line {
		display: block;
		overflow: hidden;
		margin-top: 0.2rem;
		font-size: 13.5px;
		text-overflow: ellipsis;
		white-space: nowrap;
		color: var(--muted-foreground);
	}
	.foot {
		display: flex;
		align-items: flex-end;
		justify-content: space-between;
		gap: 0.75rem;
		margin-top: auto;
		padding-top: 1.1rem;
	}
	.stack {
		display: inline-flex;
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
