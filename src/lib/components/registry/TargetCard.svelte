<script lang="ts">
	/** An organization in the directory: its mark, then what has happened to it. On a phone, a compact row. */
	import EntityMark from '$lib/components/EntityMark.svelte';
	import { evidenceLevelLabel, formatDate, orgTypeLabel, sectorLabel, typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { localizedPath } from '$lib/seo';
	import type { EntityLinks } from '$lib/server/entity-links';
	import EntityTally from './EntityTally.svelte';
	import InkGlyph from './InkGlyph.svelte';

	let {
		target
	}: {
		target: EntityLinks & { id: string; name: string | null; domain: string | null; sector: string | null; organization_type: string | null; logo_path: string | null; incident_count: number; last_incident_date: string | null };
	} = $props();
	const l = useLocale();

	const MAX = 6;
	const marks = $derived(target.marks.toReversed());
	const shown = $derived(marks.length > MAX ? marks.slice(0, MAX - 1) : marks);
	const context = $derived.by(() => {
		const sector = target.sector ? sectorLabel(target.sector, l.lang) : '';
		const kind = target.organization_type ? orgTypeLabel(target.organization_type, l.lang) : '';
		// "Government and public administration · Government" says it twice.
		return [sector, sector.startsWith(kind) ? '' : kind].filter(Boolean).join(' · ');
	});
</script>

<a href={localizedPath(`/victimas/${encodeURIComponent(target.id)}`, l.lang)} class="card">
	<span class="who">
		<span class="mark"><EntityMark name={target.name} src={target.logo_path} size="lg" /></span>
		<span class="min-w-0 flex-1">
			<h2 class="name">{target.name ?? l.t.recent.unknownTarget}</h2>
			<span class="line">{context || target.domain}</span>
		</span>
	</span>
	<EntityTally incidents={target.incident_count} latest={target.last_incident_date} />
	<span class="history">
		<span class="tiles">
			{#each shown as mark, i (i)}<InkGlyph type={mark.type} evidence={mark.evidence} class="size-9" />{/each}
			{#if marks.length > shown.length}<span class="tnum pl-1.5 text-[13px] font-semibold text-muted-foreground">+{l.fmt(marks.length - shown.length)}</span>{/if}
		</span>
		<span class="facts" class:below={marks.length > 1}>
			{#if marks.length === 1}
				<span class="block text-[13px] leading-snug font-semibold">{typeLabel(marks[0].type, l.lang)}</span>
				<span class="block text-[13px] text-muted-foreground">{evidenceLevelLabel(marks[0].evidence, l.lang)} · {formatDate(target.last_incident_date, l.lang)}</span>
			{:else}
				<span class="tnum font-semibold">{l.t.entity.incidents(target.incident_count)}</span>
				<span class="text-muted-foreground"><span class="mr-1" aria-hidden="true">·</span><span class="max-[374px]:sr-only">{l.L('Último', 'Latest')}:</span>{' '}{formatDate(target.last_incident_date, l.lang)}</span>
			{/if}
		</span>
	</span>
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
			box-shadow 240ms var(--ease-out),
			transform 160ms var(--ease-out);
	}
	.who,
	.history {
		display: contents;
	}
	.mark {
		grid-row: 1 / span 2;
		align-self: start;
	}
	.mark :global(> *) {
		width: 2.875rem;
		height: 2.875rem;
		font-size: 0.875rem;
	}
	.tiles {
		display: flex;
		grid-column: 3;
		align-items: center;
		align-self: start;
		gap: 0.25rem;
	}
	.facts {
		grid-column: 2 / -1;
		min-width: 0;
		margin-top: 0.15rem;
		font-size: 13px;
		line-height: 1.35;
	}
	.name {
		display: -webkit-box;
		overflow: hidden;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 2;
		line-clamp: 2;
		font-size: 15px;
		font-weight: 700;
		line-height: 1.25;
		letter-spacing: -0.022em;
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
	.card:focus-visible {
		border-color: var(--brand);
		box-shadow: 0 0 0 2px var(--ring);
	}
	.card:active {
		transform: scale(0.99);
	}
	@media (min-width: 640px) {
		.card {
			display: flex;
			height: 100%;
			flex-direction: column;
			align-items: stretch;
			justify-content: space-between;
			gap: 1.4rem;
			border-radius: 14px;
			padding: 1.1rem;
		}
		.who {
			display: flex;
			min-width: 0;
			align-items: flex-start;
			gap: 1rem;
		}
		.mark :global(> *) {
			width: 3.5rem;
			height: 3.5rem;
			font-size: 1rem;
		}
		.name {
			-webkit-line-clamp: 4;
			line-clamp: 4;
			font-size: 1.0625rem;
		}
		.line {
			margin-top: 0.2rem;
		}
		.facts {
			margin-top: 0;
		}
		.history {
			display: flex;
			flex-wrap: wrap;
			align-items: center;
			gap: 0.65rem 0.75rem;
		}
		.below {
			flex-basis: 100%;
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
			-webkit-line-clamp: 3;
			line-clamp: 3;
			font-size: 1rem;
			font-weight: 600;
		}
		.line {
			margin-top: 0.1rem;
		}
		.facts,
		.tiles {
			display: none;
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
