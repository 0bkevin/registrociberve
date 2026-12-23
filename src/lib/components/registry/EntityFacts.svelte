<script lang="ts">
	/** The four things to know about an entity's record, at the foot of its hero. */
	import { EVIDENCE_LEVELS, evidenceLevelLabel, formatDate } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { IncidentCardData } from './types';

	let { incidents, counterpart }: { incidents: IncidentCardData[]; counterpart?: { label: string; count: number } } = $props();
	const l = useLocale();

	const dates = $derived(incidents.map((i) => i.date).filter((d): d is string => !!d).sort());
	const levels = $derived(
		EVIDENCE_LEVELS.map((level) => ({ level, n: incidents.filter((i) => i.evidence === level).length })).filter(({ n }) => n > 0)
	);
</script>

<dl class="facts">
	<div>
		<dt>{l.t.incident.statIncidents}</dt>
		<dd class="big figure-num">{l.fmt(incidents.length)}</dd>
	</div>
	{#if counterpart?.count}
		<div>
			<dt>{counterpart.label}</dt>
			<dd class="big figure-num">{l.fmt(counterpart.count)}</dd>
		</div>
	{/if}
	<div class="wide">
		<dt>{l.t.directory.facets.evidence}</dt>
		<dd class="tnum mt-2 flex flex-wrap gap-x-4 gap-y-1">
			{#each levels as { level, n } (level)}<span class="whitespace-nowrap">{evidenceLevelLabel(level, l.lang)} <strong>{l.fmt(n)}</strong></span>{/each}
		</dd>
	</div>
	<div class="wide">
		<dt>{dates.length > 1 ? l.L('Del primero al último', 'First to latest') : l.L('Fecha', 'Date')}</dt>
		<dd class="tnum mt-2 font-semibold">
			{#if !dates.length}{l.t.recent.undated}{:else}<span class="whitespace-nowrap">{formatDate(dates[0], l.lang)}</span>{#if dates.length > 1 && dates[0] !== dates[dates.length - 1]}{' – '}<span class="whitespace-nowrap">{formatDate(dates[dates.length - 1], l.lang)}</span>{/if}{/if}
		</dd>
	</div>
</dl>

<style>
	.facts {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 1.4rem 2.5rem;
		margin-top: 2rem;
		border-top: 1px solid var(--border);
		padding-top: 1.4rem;
	}
	.wide {
		grid-column: 1 / -1;
	}
	dt {
		font-size: 13px;
		color: var(--muted-foreground);
	}
	.big {
		margin-top: 0.35rem;
		font-size: 2.25rem;
		font-weight: 700;
		line-height: 1;
	}
	@media (min-width: 768px) {
		.facts {
			display: flex;
			flex-wrap: wrap;
			gap: 1.25rem 3.5rem;
			margin-top: 2.75rem;
			padding-top: 1.6rem;
		}
	}
</style>
