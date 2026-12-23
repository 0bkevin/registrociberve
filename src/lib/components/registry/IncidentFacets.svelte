<script lang="ts">
	/**
	 * The registry at a glance, and its visual filters: incidents per year, the
	 * eight types by their motif, and the evidence scale in the same ink the
	 * record covers use, so it doubles as their legend.
	 */
	import type { IncidentFacetCounts } from '$lib/server/incidents';
	import { EVIDENCE_LEVELS, evidenceLevelLabel, typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import EvidenceSwatch from './EvidenceSwatch.svelte';
	import TypeGlyph from './TypeGlyph.svelte';
	import YearDots from './YearDots.svelte';

	let {
		totals,
		counts,
		types,
		selected,
		ontoggle
	}: {
		/** Records per year before any filter. */
		totals: IncidentFacetCounts['year'];
		counts: IncidentFacetCounts;
		/** Every type in the registry, so a tile never disappears while filtering. */
		types: string[];
		selected: Record<'type' | 'evidence' | 'year', string[]>;
		ontoggle: (facet: 'type' | 'evidence' | 'year', value: string) => void;
	} = $props();
	const l = useLocale();

	const countOf = (rows: { value: string; count: number }[], value: string) =>
		rows.find((r) => r.value === value)?.count ?? 0;
</script>

<div class="facets">
	<div class="flex min-w-0 flex-col gap-7">
	<section class="min-w-0" aria-labelledby="facet-year">
		<div class="flex items-baseline justify-between gap-3">
			<h2 id="facet-year" class="text-sm font-semibold text-foreground">{l.L('Por año', 'By year')}</h2>
			<p class="flex items-center gap-1.5 text-xs text-muted-foreground"><span class="size-[7px] rounded-full bg-brand" aria-hidden="true"></span>{l.L('1 punto = 1 incidente', '1 dot = 1 incident')}</p>
		</div>
		<div class="mt-5">
			<YearDots {totals} counts={counts.year} selected={selected.year} unit={[l.L('incidente', 'incident'), l.L('incidentes', 'incidents')]} ontoggle={(y) => ontoggle('year', y)} />
		</div>
	</section>

		<section aria-labelledby="facet-evidence">
			<h2 id="facet-evidence" class="text-sm font-semibold text-foreground">{l.L('Por nivel de evidencia', 'By evidence level')}</h2>
			<ul class="levels">
				{#each EVIDENCE_LEVELS as level (level)}
					{@const on = selected.evidence.includes(level)}
					<li>
						<button type="button" class="level" class:off={selected.evidence.length > 0 && !on} aria-pressed={on} onclick={() => ontoggle('evidence', level)}>
							<EvidenceSwatch {level} />
							<span class="min-w-0">
								<span class="label">{evidenceLevelLabel(level, l.lang)}</span>
								<span class="tnum text-xs text-muted-foreground">{l.fmt(countOf(counts.evidence, level))}</span>
							</span>
						</button>
					</li>
				{/each}
			</ul>
		</section>
	</div>

		<section class="min-w-0" aria-labelledby="facet-type">
			<h2 id="facet-type" class="text-sm font-semibold text-foreground">{l.L('Por tipo', 'By type')}</h2>
			<ul class="types">
				{#each types as type (type)}
					{@const on = selected.type.includes(type)}
					{@const n = countOf(counts.type, type)}
					<li>
						<button type="button" class="type" class:off={selected.type.length > 0 && !on} aria-pressed={on} onclick={() => ontoggle('type', type)}>
							<TypeGlyph {type} class="w-9 shrink-0" />
							<span class="min-w-0">
								<span class="label">{typeLabel(type, l.lang)}</span>
								<span class="tnum text-xs text-muted-foreground">{l.fmt(n)}</span>
							</span>
						</button>
					</li>
				{/each}
			</ul>
		</section>

</div>

<style>
	.facets {
		display: grid;
		gap: 2rem;
	}
	.types,
	.levels {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 0.35rem;
		margin-top: 0.75rem;
	}
	.type,
	.level {
		display: flex;
		width: 100%;
		height: 100%;
		min-height: 3.5rem;
		align-items: center;
		gap: 0.75rem;
		border: 1px solid transparent;
		border-radius: 10px;
		padding: 0.5rem 0.6rem;
		text-align: left;
		color: var(--brand);
		background: color-mix(in oklch, var(--brand) 5%, transparent);
		outline: none;
		transition:
			opacity 160ms ease,
			background-color 160ms ease,
			border-color 160ms ease,
			transform 160ms var(--ease-out);
	}
	.label {
		display: block;
		font-size: 13px;
		font-weight: 600;
		line-height: 1.25;
		color: var(--foreground);
	}
	.off {
		opacity: 0.62;
	}
	[aria-pressed='true'] {
		border-color: var(--brand);
		background: color-mix(in oklch, var(--brand) 13%, transparent);
	}
	.type:active,
	.level:active {
		transform: scale(0.98);
	}
	.type:focus-visible,
	.level:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.type:hover,
		.level:hover {
			opacity: 1;
			background: color-mix(in oklch, var(--brand) 13%, transparent);
		}
	}
	/* Phones: one swipeable row each, so the list stays within reach. */
	@media (max-width: 639px) {
		.types,
		.levels {
			display: flex;
			gap: 0.4rem;
			margin-inline: -1.25rem;
			padding: 3px 1.25rem;
			overflow-x: auto;
			scroll-snap-type: x proximity;
			scroll-padding-inline: 1.25rem;
			scrollbar-width: none;
		}
		.types li {
			width: 11.25rem;
			flex-shrink: 0;
			scroll-snap-align: start;
		}
		.levels li {
			flex-shrink: 0;
			scroll-snap-align: start;
		}
	}
	@media (min-width: 640px) {
		.levels {
			grid-template-columns: repeat(4, minmax(0, 1fr));
		}
	}
	@media (min-width: 640px) and (max-width: 1023px) {
		.types {
			grid-template-columns: repeat(4, minmax(0, 1fr));
		}
	}
	@media (min-width: 1024px) {
		.types {
			grid-auto-rows: 1fr;
			height: calc(100% - 2rem);
		}
		.facets {
			grid-template-columns: minmax(0, 1fr) 24.5rem;
			gap: 3.5rem;
		}
	}
</style>
