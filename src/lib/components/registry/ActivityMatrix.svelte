<script lang="ts" module>
	import type { IncidentCardData } from './types';

	/** With one type in one year there is nothing to compare. */
	export const worthCharting = (incidents: IncidentCardData[]) =>
		new Set(incidents.map((i) => `${i.type} ${i.date?.slice(0, 4)}`)).size > 1;
</script>

<script lang="ts">
	/**
	 * What an entity's incidents were, and when: a lane per incident type and a
	 * column per year, one dot per incident. Lanes and years narrow the list
	 * that follows the chart.
	 */
	import { EVIDENCE_LEVELS, evidenceLevelLabel, typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import TypeGlyph from './TypeGlyph.svelte';

	let {
		incidents,
		types,
		years,
		ontype,
		onyear
	}: {
		incidents: IncidentCardData[];
		types: string[];
		years: string[];
		ontype: (type: string) => void;
		onyear: (year: string) => void;
	} = $props();
	const l = useLocale();

	const yearOf = (i: IncidentCardData) => i.date?.slice(0, 4) ?? '';
	const rank = (i: IncidentCardData) => EVIDENCE_LEVELS.findIndex((level) => level === i.evidence);
	const span = $derived.by(() => {
		const known = incidents.map((i) => Number(yearOf(i))).filter(Boolean);
		if (!known.length) return [];
		const from = Math.min(...known);
		return Array.from({ length: Math.max(...known) - from + 1 }, (_, i) => String(from + i));
	});
	const lanes = $derived.by(() => {
		const by = new Map<string, IncidentCardData[]>();
		for (const incident of incidents) by.set(incident.type ?? 'undetermined', [...(by.get(incident.type ?? 'undetermined') ?? []), incident]);
		return [...by].map(([type, items]) => ({ type, items })).sort((a, b) => b.items.length - a.items.length);
	});
	const levels = $derived(EVIDENCE_LEVELS.filter((level) => incidents.some((i) => i.evidence === level)));
	const undated = $derived(incidents.filter((i) => !yearOf(i)).length);
	const dim = (type: string, year: string) => (types.length > 0 && !types.includes(type)) || (years.length > 0 && !years.includes(year));
	const count = (n: number) => l.t.entity.incidents(n);
</script>

<div class="matrix" style="--n: {span.length}" role="group" aria-label={l.L('Incidentes por tipo y año', 'Incidents by type and year')}>
	{#each lanes as lane (lane.type)}
		<div class="lane">
			<button type="button" class="head" aria-pressed={types.includes(lane.type)} onclick={() => ontype(lane.type)}>
				<TypeGlyph type={lane.type} class="w-7 shrink-0 text-brand" />
				<span class="min-w-0 flex-1">{typeLabel(lane.type, l.lang)}</span>
				<span class="tnum font-semibold text-muted-foreground">{l.fmt(lane.items.length)}</span>
			</button>
			<div class="cells" aria-hidden="true">
				{#each span as year (year)}
					<span class="cell" class:dim={dim(lane.type, year)}>
						{#each lane.items.filter((i) => yearOf(i) === year).sort((a, b) => rank(a) - rank(b)) as incident (incident.id)}<i data-evidence={incident.evidence}></i>{/each}
					</span>
				{/each}
			</div>
		</div>
	{/each}
	<div class="lane axis">
		<span class="hidden sm:block"></span>
		<div class="cells">
			{#each span as year (year)}
				{@const n = incidents.filter((i) => yearOf(i) === year).length}
				<button type="button" class="year tnum" disabled={!n} aria-pressed={years.includes(year)} aria-label="{year}: {count(n)}" onclick={() => onyear(year)}>
					{#if span.length > 8}<span class="hidden sm:inline">’</span>{year.slice(2)}{:else}{year}{/if}
				</button>
			{/each}
		</div>
	</div>
</div>
<ul class="mt-4 flex flex-wrap gap-x-5 gap-y-1.5 text-[13px] text-muted-foreground">
	{#each levels as level (level)}<li class="flex items-center gap-1.5"><i data-evidence={level} aria-hidden="true"></i>{evidenceLevelLabel(level, l.lang)}</li>{/each}
	<li class={['ml-auto', !types.length && !years.length && 'invisible']}><a href="#incidentes" class="font-semibold text-brand outline-none hover:underline focus-visible:underline">{l.L('Ver los incidentes filtrados', 'See the filtered incidents')}</a></li>
	{#if undated}<li>{l.L(`${undated} sin fecha`, `${undated} undated`)}</li>{/if}
</ul>

<style>
	.matrix {
		--dot: 9px;
	}
	.lane {
		border-bottom: 1px solid var(--border);
		padding-block: 0.35rem 0.7rem;
	}
	.head {
		display: flex;
		width: 100%;
		min-height: 2.75rem;
		align-items: center;
		gap: 0.7rem;
		border-radius: 8px;
		padding: 0.25rem 0.5rem 0.25rem 0;
		text-align: left;
		font-size: 14px;
		font-weight: 600;
		line-height: 1.25;
		outline: none;
		transition: background-color 150ms ease;
	}
	.cells {
		display: grid;
		grid-template-columns: repeat(var(--n), minmax(0, 1fr));
		align-items: end;
	}
	.cell {
		display: flex;
		min-width: 0;
		flex-wrap: wrap-reverse;
		gap: 2px;
		align-content: flex-start;
		padding-inline: 2px;
		transition: opacity 180ms ease;
	}
	.dim {
		opacity: 0.2;
	}
	i {
		display: block;
		width: var(--dot, 9px);
		height: var(--dot, 9px);
		flex-shrink: 0;
		border-radius: 50%;
		background: color-mix(in oklch, var(--brand) 12%, transparent);
		box-shadow: inset 0 0 0 1.25px color-mix(in oklch, var(--brand) 80%, transparent);
	}
	i[data-evidence='confirmed'] {
		background: var(--brand);
		box-shadow: none;
	}
	i[data-evidence='corroborated'] {
		background: color-mix(in oklch, var(--brand) 52%, var(--background));
		box-shadow: none;
	}
	i[data-evidence='disputed'] {
		background: repeating-linear-gradient(135deg, var(--muted-foreground) 0 1.5px, transparent 1.5px 3px);
		box-shadow: inset 0 0 0 1px var(--muted-foreground);
	}
	.axis {
		border-bottom: 0;
		padding: 0;
	}
	.year {
		min-height: 2.75rem;
		border-radius: 8px;
		padding-left: 3px;
		text-align: left;
		font-size: 12px;
		font-weight: 600;
		color: var(--foreground);
		outline: none;
		transition: color 150ms ease;
	}
	.year:disabled {
		font-weight: 400;
		color: var(--muted-foreground);
	}
	[aria-pressed='true'] {
		color: var(--brand);
	}
	.year[aria-pressed='true'] {
		text-decoration: underline;
		text-decoration-thickness: 2px;
		text-underline-offset: 6px;
	}
	.head[aria-pressed='true'] {
		background: color-mix(in oklch, var(--brand) 10%, transparent);
	}
	.head:focus-visible,
	.year:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.head:hover {
			background: color-mix(in oklch, var(--brand) 7%, transparent);
		}
		.year:not(:disabled):hover {
			color: var(--brand);
		}
	}
	@media (max-width: 639px) {
		.matrix {
			--dot: 7px;
		}
	}
	@media (min-width: 640px) {
		.lane {
			display: grid;
			grid-template-columns: 15rem minmax(0, 1fr);
			align-items: end;
			gap: 1.25rem;
			padding-block: 0.5rem;
		}
		.cells {
			min-height: 2.25rem;
		}
		.axis {
			padding: 0;
		}
	}
</style>
