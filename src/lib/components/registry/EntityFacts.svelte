<script lang="ts">
	/**
	 * The foot of an entity's hero: how much, how sure and when. The levels name
	 * the ink of the footprint beside them. A single incident needs none of it:
	 * its own card says the same.
	 */
	import { EVIDENCE_LEVELS, evidenceLevelLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import EvidenceDot from './EvidenceDot.svelte';
	import Footprint, { hasShape } from './Footprint.svelte';
	import type { IncidentCardData } from './types';

	let { incidents, counterpart }: { incidents: IncidentCardData[]; counterpart?: { label: string; count: number; href?: string } } = $props();
	const l = useLocale();

	const levels = $derived(
		EVIDENCE_LEVELS.map((level) => ({ level, n: incidents.filter((i) => i.evidence === level).length })).filter(({ n }) => n > 0)
	);
	const drawn = $derived(hasShape(incidents));
</script>

{#if incidents.length > 1}
	<div class="foot" class:drawn>
		<dl class="facts">
			<div>
				<dt>{l.t.incident.statIncidents}</dt>
				<dd class="big figure-num">{l.fmt(incidents.length)}</dd>
			</div>
			{#if counterpart?.count}
				<div>
					<dt>{counterpart.label}</dt>
					<dd class="big figure-num">
						{#if counterpart.href}<a href={counterpart.href} class="rounded-md outline-none transition-colors hover:text-brand focus-visible:ring-2 focus-visible:ring-ring">{l.fmt(counterpart.count)}</a>{:else}{l.fmt(counterpart.count)}{/if}
					</dd>
				</div>
			{/if}
			<div class="levels">
				<dt class="sr-only">{l.t.directory.facets.evidence}</dt>
				{#each levels as { level, n } (level)}
					<dd class="tnum"><EvidenceDot {level} class="size-[11px]" />{evidenceLevelLabel(level, l.lang)} <strong>{l.fmt(n)}</strong></dd>
				{/each}
			</div>
		</dl>
		{#if drawn}<Footprint {incidents} />{/if}
	</div>
{/if}

<style>
	.foot {
		display: grid;
		gap: 1.25rem;
		margin-top: 1.25rem;
	}
	.facts {
		display: flex;
		flex-wrap: wrap;
		align-content: start;
		gap: 0.75rem 2.25rem;
	}
	dt {
		font-size: 13px;
		color: var(--muted-foreground);
	}
	.big {
		margin-top: 0.25rem;
		font-size: 2.125rem;
		font-weight: 700;
	}
	.levels {
		display: flex;
		flex-basis: 100%;
		flex-wrap: wrap;
		gap: 0.3rem 1.1rem;
	}
	.levels dd {
		display: flex;
		align-items: center;
		gap: 0.45rem;
		font-size: 14px;
		white-space: nowrap;
	}
	@media (min-width: 768px) {
		.foot {
			gap: 1.75rem;
			margin-top: 2.75rem;
		}
		.facts {
			row-gap: 1rem;
		}
		.drawn {
			grid-template-columns: 15rem minmax(0, 1fr);
			align-items: end;
			gap: 3.5rem;
		}
		.big {
			font-size: 3.5rem;
		}
		.drawn .levels {
			flex-direction: column;
		}
	}
</style>
