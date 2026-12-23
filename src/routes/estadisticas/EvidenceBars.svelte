<script lang="ts">
	/**
	 * How well the registry's incidents are supported: what each level means,
	 * how all of them split, and how each type does. Bars share one length, so
	 * what is compared is the proportion.
	 */
	import EvidenceSwatch from '$lib/components/registry/EvidenceSwatch.svelte';
	import type { ChartFilterMeta, Row } from './rows';
	import { EVIDENCE_LEVELS, evidenceLevelDescription, evidenceLevelLabel, typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { Statistics } from '$lib/server/statistics';
	import { levelsByType, levelsText, percent } from './findings';
	import { steadyRows } from './steady';

	let {
		data,
		isOn,
		onpick
	}: { data: Statistics; isOn: (row: Row) => boolean; onpick: (filter: ChartFilterMeta) => void } = $props();
	const l = useLocale();

	const all = $derived(new Map(data.byEvidenceLevel.map((r) => [r.label, r.count])));
	const total = $derived(data.summary.total_incidents);
	const rowOf = (param: string, value: string): Row => ({ label: value, value: 0, filter: { filters: [{ param, values: [value] }] } });
	const toggle = (param: string, value: string) => onpick({ filters: [{ param, values: isOn(rowOf(param, value)) ? [] : [value] }] });

	const steady = steadyRows<ReturnType<typeof levelsByType>[number]>((row) => row.type, (row) => ({ ...row, count: 0, levels: new Map() }));
	const rows = $derived(steady(levelsByType(data), (row) => isOn(rowOf('type', row.type))).rows);
</script>

{#snippet bar(levels: Map<string, number>, count: number, tall: boolean)}
	<span class="bar" class:tall class:empty={!count} aria-hidden="true">
		{#each EVIDENCE_LEVELS as level (level)}
			{@const n = levels.get(level) ?? 0}
			{#if n}<span class="part" data-level={level} style="flex: {n} 1 0">{#if tall && n / count > 0.1}{percent(n, count)}{/if}</span>{/if}
		{/each}
	</span>
{/snippet}

<ul class="levels">
	{#each EVIDENCE_LEVELS as level (level)}
		{@const n = all.get(level) ?? 0}
		<li>
			<button type="button" aria-pressed={isOn(rowOf('level', level))} disabled={!n} onclick={() => toggle('level', level)}>
				<EvidenceSwatch {level} />
				<span class="min-w-0">
					<span class="label">{evidenceLevelLabel(level, l.lang)} <span class="tnum font-normal text-muted-foreground">{l.fmt(n)}</span></span>
					<span class="meaning">{evidenceLevelDescription(level, l.lang)}</span>
				</span>
			</button>
		</li>
	{/each}
</ul>

<div class="bars mt-8">
	{@render bar(all, total, true)}
	<ul class="types mt-6">
		{#each rows as row (row.type)}
			{@const confirmed = row.levels.get('confirmed') ?? 0}
			<li>
				<button type="button" class="type" class:zero={!row.count} aria-pressed={isOn(rowOf('type', row.type))} onclick={() => toggle('type', row.type)}>
					<span class="label">{typeLabel(row.type, l.lang)}</span>
					{@render bar(row.levels, row.count, false)}
					<span class="share tnum">{#if row.count}<strong>{percent(confirmed, row.count)}</strong> {l.L('confirmado', 'confirmed')}{/if}</span>
					<span class="sr-only">{levelsText(row.levels, EVIDENCE_LEVELS, l.lang)}</span>
				</button>
			</li>
		{/each}
	</ul>
</div>

<style>
	:global([data-fill]) > .bars,
	:global([data-fill]) > .bars > .types {
		display: flex;
		flex: 1;
		flex-direction: column;
	}
	:global([data-fill]) > .bars > .types > li {
		display: flex;
		max-height: 6rem;
		flex: 1 0 auto;
	}
	button {
		text-align: left;
		outline: none;
	}
	button:focus-visible {
		border-radius: 8px;
		box-shadow: 0 0 0 2px var(--ring);
	}
	.levels {
		display: grid;
		gap: 1.25rem 2rem;
	}
	.levels button {
		display: flex;
		width: 100%;
		align-items: flex-start;
		gap: 0.75rem;
	}
	.label {
		display: block;
		font-size: 0.9375rem;
		font-weight: 600;
		line-height: 1.3;
		transition: color 150ms ease;
	}
	.meaning {
		display: block;
		margin-top: 0.2rem;
		font-size: 0.8125rem;
		line-height: 1.45;
		color: var(--muted-foreground);
		text-wrap: pretty;
	}
	[aria-pressed='true'] .label {
		color: var(--brand);
	}
	.zero .label {
		color: var(--muted-foreground);
	}
	.bar {
		display: flex;
		height: 1rem;
		gap: 2px;
	}
	.bar.tall {
		height: 3.75rem;
	}
	.bar.empty {
		border-radius: 4px;
		background: color-mix(in oklch, var(--foreground) 5%, transparent);
	}
	.part {
		display: flex;
		min-width: 3px;
		align-items: center;
		border-radius: 3px;
		padding-left: 0;
		font-size: 1.0625rem;
		font-weight: 700;
		letter-spacing: -0.02em;
		overflow: hidden;
	}
	.tall .part {
		border-radius: 5px;
	}
	.tall .part:not(:empty) {
		padding-left: 0.4rem;
		font-size: 0.9375rem;
	}
	.part[data-level='confirmed'] {
		background: linear-gradient(150deg, var(--hero-glow), var(--hero-deep));
		color: var(--hero-foreground);
	}
	.part[data-level='corroborated'] {
		background: color-mix(in oklch, var(--brand) 50%, var(--card));
	}
	.part[data-level='claimed'] {
		border: 1px dashed color-mix(in oklch, var(--brand) 55%, transparent);
		background: color-mix(in oklch, var(--brand) 9%, var(--card));
	}
	/* On black the same tint would read as nothing at all. */
	:global(.dark) .part[data-level='claimed'] {
		background: color-mix(in oklch, var(--brand) 22%, var(--card));
	}
	.part[data-level='disputed'] {
		border: 1px solid var(--border);
		background: repeating-linear-gradient(135deg, color-mix(in oklch, var(--foreground) 20%, var(--card)) 0 3px, var(--card) 3px 6px);
	}
	.type {
		display: grid;
		width: 100%;
		grid-template-columns: minmax(0, 1fr) 7rem;
		align-items: center;
		gap: 0.45rem 1rem;
		border-top: 1px solid var(--border);
		padding-block: 0.8rem;
	}
	.type .bar {
		grid-column: 1 / -1;
		grid-row: 2;
	}
	.share {
		min-height: 1.5rem;
		font-size: 0.8125rem;
		line-height: 1.5rem;
		color: var(--muted-foreground);
		white-space: nowrap;
		text-align: right;
	}
	.share strong {
		font-size: 0.9375rem;
		color: var(--foreground);
	}
	@media (min-width: 640px) {
		.tall .part:not(:empty) {
			padding-left: 0.875rem;
			font-size: 1.0625rem;
		}
		.levels {
			grid-template-columns: repeat(2, minmax(0, 1fr));
		}
		.type {
			grid-template-columns: 15rem minmax(0, 1fr) 7.5rem;
			gap: 1.5rem;
		}
		.type .bar {
			grid-column: 2;
			grid-row: 1;
		}
	}
	@media (min-width: 1024px) {
		.levels {
			grid-template-columns: repeat(4, minmax(0, 1fr));
		}
	}
	/* In a picture the levels are the legend of the bars. */
	:global([data-print]) .meaning {
		display: none;
	}
	:global([data-print]) .levels {
		grid-template-columns: repeat(4, auto);
		justify-content: space-between;
	}
	:global([data-print]) .levels button {
		align-items: center;
		white-space: nowrap;
	}
	@media (hover: hover) and (pointer: fine) {
		button:not(:disabled):hover .label {
			color: var(--brand);
		}
	}
</style>
