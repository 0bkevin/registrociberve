<script lang="ts">
	/**
	 * An incident as one line of a record's list: its motif in the ink of its
	 * evidence, the headline, and what the page does not say already.
	 */
	import EntityMark from '$lib/components/EntityMark.svelte';
	import { evidenceLevelLabel, evidenceLevelLetter, formatDate, typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { localizedPath } from '$lib/seo';
	import InkGlyph from './InkGlyph.svelte';
	import type { IncidentCardData } from './types';

	let {
		incident,
		omit,
		heading = 'h3',
		compact = false
	}: { incident: IncidentCardData; omit?: 'actor' | 'victim'; heading?: 'h3' | 'h4'; /** For a narrow column: the evidence goes under the title. */ compact?: boolean } = $props();
	const l = useLocale();

	const party = $derived(omit === 'victim' ? incident.actor : incident.victim);
	const more = (n: number | undefined) => (n && n > 0 ? l.L(` y ${n} más`, ` and ${n} more`) : '');
</script>

<a href={localizedPath(`/incidentes/${encodeURIComponent(incident.id)}`, l.lang)} class={['row', !compact && 'wide']}>
	<InkGlyph type={incident.type} evidence={incident.evidence} class="glyph" />
	<span class="main">
		<svelte:element this={heading} class="title" lang={incident.untranslated?.title ? 'es' : undefined}>{incident.title ?? l.L('Incidente sin título', 'Untitled incident')}</svelte:element>
		<span class="meta">
			<time class="tnum date" datetime={incident.date?.slice(0, 10)}>{formatDate(incident.date, l.lang) ?? l.t.recent.undated}</time>
			<span class="type">{typeLabel(incident.type, l.lang)}</span>
			{#if party?.name}
				<span class="party"><EntityMark name={party.name} src={party.logo} size="xs" tone={omit === 'victim' ? 'brand' : 'neutral'} class="size-[18px] rounded-[5px] text-[8px]" /><span class="truncate">{party.name}{more(party.more)}</span></span>
			{/if}
		</span>
	</span>
	<span class="proof">
		<span class="level" data-evidence={incident.evidence}><b aria-hidden="true">{evidenceLevelLetter(incident.evidence)}</b> {evidenceLevelLabel(incident.evidence, l.lang)}</span>
		{#if incident.sources != null}<span class="sources tnum">{l.t.recent.sourceCount(incident.sources)}</span>{/if}
	</span>
</a>

<style>
	.row {
		display: grid;
		grid-template-columns: 2.5rem minmax(0, 1fr);
		gap: 0 0.85rem;
		margin-inline: -0.75rem;
		border-radius: 12px;
		padding: 0.8rem 0.75rem;
		outline: none;
		transition: background-color 150ms ease;
	}
	.row :global(.glyph) {
		width: 2.5rem;
		height: 2.5rem;
		grid-row: 1 / span 2;
	}
	.title {
		display: -webkit-box;
		overflow: hidden;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 3;
		line-clamp: 3;
		font-size: 15px;
		font-weight: 600;
		line-height: 1.32;
		letter-spacing: -0.015em;
		text-wrap: pretty;
		overflow-wrap: anywhere;
		transition: color 150ms ease;
	}
	.meta,
	.proof {
		display: flex;
		min-width: 0;
		align-items: center;
		font-size: 13px;
		line-height: 1.4;
		color: var(--muted-foreground);
	}
	.meta {
		gap: 0 0.75rem;
		margin-top: 0.25rem;
	}
	.date {
		flex-shrink: 0;
	}
	.party {
		display: flex;
		min-width: 0;
		align-items: center;
		gap: 0.35rem;
	}
	.proof {
		grid-column: 2;
		gap: 0.75rem;
		margin-top: 0.15rem;
	}
	.level {
		color: var(--foreground);
	}
	.level b {
		margin-right: 0.15rem;
		color: var(--brand);
	}
	.type {
		display: none;
	}
	.row:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (min-width: 640px) {
		.wide {
			grid-template-columns: 2.75rem minmax(0, 1fr) 7.5rem;
			align-items: center;
			gap: 0 1.1rem;
			padding-block: 0.85rem;
		}
		.wide :global(.glyph) {
			width: 2.75rem;
			height: 2.75rem;
			grid-row: auto;
		}
		.title {
			-webkit-line-clamp: 2;
			line-clamp: 2;
			font-size: 1rem;
		}
		.wide .type {
			display: block;
			flex-shrink: 0;
		}
		.wide .proof {
			grid-column: 3;
			flex-direction: column;
			align-items: flex-end;
			margin: 0;
			white-space: nowrap;
		}
	}
	/* On a phone, the same row as an `IncidentCard`: the title says the rest. */
	@media (max-width: 639px) {
		.row {
			grid-template-columns: 3rem minmax(0, 1fr) auto;
			gap: 0 0.9rem;
			margin-inline: 0;
			padding: 0.7rem 0;
		}
		.row :global(.glyph) {
			width: 3rem;
			height: 3rem;
			border-radius: 12px;
			padding: 0.45rem;
		}
		.main {
			display: contents;
		}
		.meta {
			grid-column: 2;
			grid-row: 1;
			margin: 0;
			line-height: 1.35;
		}
		.proof {
			grid-column: 3;
			grid-row: 1;
			margin: 0;
			line-height: 1.35;
		}
		.title {
			display: block;
			grid-column: 2 / -1;
			grid-row: 2;
			margin-top: 0.2rem;
			font-size: 1rem;
			line-height: 1.35;
		}
		.party,
		.sources {
			display: none;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.row:hover {
			background: var(--muted);
		}
		.row:hover .title {
			color: var(--brand);
		}
	}
</style>
