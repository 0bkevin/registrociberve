<script lang="ts">
	/** An organization in the directory: its mark, then what has happened to it. */
	import EntityMark from '$lib/components/EntityMark.svelte';
	import { evidenceLevelLabel, formatDate, orgTypeLabel, sectorLabel, typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { localizedPath } from '$lib/seo';
	import type { EntityLinks } from '$lib/server/entity-links';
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
	const context = $derived(
		[...new Set([target.sector && sectorLabel(target.sector, l.lang), target.organization_type && orgTypeLabel(target.organization_type, l.lang)])].filter(Boolean).join(' · ')
	);
</script>

<a href={localizedPath(`/victimas/${encodeURIComponent(target.id)}`, l.lang)} class="card">
	<span class="flex min-w-0 items-start gap-4">
		<EntityMark name={target.name} src={target.logo_path} size="lg" />
		<span class="min-w-0 flex-1">
			<h2 class="name">{target.name ?? l.t.recent.unknownTarget}</h2>
			<span class="line">{context || target.domain}</span>
		</span>
	</span>
	<span class="history">
		<span class="flex items-center gap-1">
			{#each shown as mark, i (i)}<InkGlyph type={mark.type} evidence={mark.evidence} class="size-9" />{/each}
			{#if marks.length > shown.length}<span class="tnum pl-1.5 text-[13px] font-semibold text-muted-foreground">+{l.fmt(marks.length - shown.length)}</span>{/if}
		</span>
		<span class="min-w-0">
			{#if marks.length === 1}
				<span class="block text-[13px] leading-snug font-semibold">{typeLabel(marks[0].type, l.lang)}</span>
				<span class="block text-[13px] text-muted-foreground">{evidenceLevelLabel(marks[0].evidence, l.lang)} · {formatDate(target.last_incident_date, l.lang)}</span>
			{:else}
				<span class="tnum block text-[13px] leading-snug font-semibold">{l.t.entity.incidents(target.incident_count)}</span>
				<span class="block text-[13px] text-muted-foreground">{l.L('Último', 'Latest')}: {formatDate(target.last_incident_date, l.lang)}</span>
			{/if}
		</span>
	</span>
</a>

<style>
	.card {
		display: flex;
		height: 100%;
		flex-direction: column;
		justify-content: space-between;
		gap: 1.4rem;
		border: 1px solid var(--border);
		border-radius: 14px;
		padding: 1.1rem;
		background: var(--card);
		outline: none;
		transition:
			border-color 180ms ease,
			box-shadow 240ms var(--ease-out),
			transform 160ms var(--ease-out);
	}
	.name {
		display: -webkit-box;
		overflow: hidden;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 4;
		line-clamp: 4;
		font-size: 1.0625rem;
		font-weight: 700;
		line-height: 1.25;
		letter-spacing: -0.022em;
		overflow-wrap: anywhere;
		transition: color 150ms ease;
	}
	.line {
		display: block;
		overflow: hidden;
		margin-top: 0.2rem;
		font-size: 13px;
		text-overflow: ellipsis;
		white-space: nowrap;
		color: var(--muted-foreground);
	}
	.history {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.6rem 0.75rem;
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
