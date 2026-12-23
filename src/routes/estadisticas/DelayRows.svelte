<script lang="ts" module>
	import type { ChartFilterMeta } from '$lib/components/charts/statsOptions';

	export type DelayRow = { type: string; label: string; days: number[]; median: number; max: number; filter: ChartFilterMeta };
</script>

<script lang="ts">
	/**
	 * How long each incident type took to become public. Nearly everything is
	 * disclosed the same day, so the split into steps says more than quartiles.
	 */
	import TypeGlyph from '$lib/components/registry/TypeGlyph.svelte';
	import type { Row } from '$lib/components/charts/statsOptions';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { steadyRows } from './steady';

	let { rows, isOn, onpick }: { rows: DelayRow[]; isOn: (row: Row) => boolean; onpick: (row: Row) => void } = $props();
	const l = useLocale();

	const STEPS = [
		{ key: 'same', test: (d: number) => d <= 0 },
		{ key: 'week', test: (d: number) => d >= 1 && d <= 7 },
		{ key: 'month', test: (d: number) => d >= 8 && d <= 30 },
		{ key: 'later', test: (d: number) => d >= 31 }
	];
	const names = $derived([l.L('Mismo día', 'Same day'), l.L('1–7 días', '1–7 days'), l.L('8–30 días', '8–30 days'), l.L('31+ días', '31+ days')]);
	const days = (n: number) => (n === 1 ? l.L('1 día', '1 day') : l.L(`${l.fmt(n)} días`, `${l.fmt(n)} days`));
	const steady = steadyRows<DelayRow>((row) => row.type, (row) => ({ ...row, days: [], median: 0, max: 0 }));
	const asRow = (row: DelayRow): Row => ({ label: row.label, value: row.days.length, filter: row.filter });
</script>

<ul class="mb-4 flex flex-wrap gap-x-4 gap-y-1.5 text-[13px] text-muted-foreground" aria-hidden="true">
	{#each STEPS as step, i (step.key)}<li class="flex items-center gap-1.5"><span class="size-3 rounded-[3px]" data-step={step.key}></span>{names[i]}</li>{/each}
</ul>
<ul class="-mx-2.5">
	{#each steady(rows, (row) => isOn(asRow(row))).rows as row (row.type)}
		{@const counts = STEPS.map((step) => row.days.filter(step.test).length)}
		<li>
			<button
				type="button"
				class="row"
				aria-pressed={isOn(asRow(row))}
				aria-label="{row.label}. {counts.map((n, i) => `${names[i]}: ${n}`).join(', ')}{row.days.length ? `. ${l.L('Mediana', 'Median')}: ${days(row.median)}. ${l.L('Máximo', 'Longest')}: ${days(row.max)}` : ''}"
				onclick={() => onpick(asRow(row))}
			>
				<TypeGlyph type={row.type} class="w-7 shrink-0 text-brand" />
				<span class="name">{row.label}</span>
				<span class="bar">
					{#each counts as n, i (i)}{#if n}<span class="tnum" data-step={STEPS[i].key} style="flex: {n} 1 0">{#if n / row.days.length > 0.09}{l.fmt(n)}{/if}</span>{/if}{/each}
				</span>
				<span class="tnum longest">{#if row.days.length}{l.L('máx.', 'max')} {days(row.max)}{/if}</span>
			</button>
		</li>
	{/each}
</ul>

<style>
	.row {
		display: grid;
		width: 100%;
		min-height: 3rem;
		grid-template-columns: 1.75rem minmax(0, 1fr) auto;
		align-items: center;
		gap: 0.35rem 0.75rem;
		border-radius: 8px;
		padding: 0.5rem 0.625rem;
		text-align: left;
		outline: none;
		transition: background-color 150ms ease;
	}
	.name {
		font-size: 14px;
		font-weight: 500;
		line-height: 1.3;
		color: var(--foreground);
	}
	.bar {
		display: flex;
		height: 1.5rem;
		grid-column: 1 / -1;
		grid-row: 2;
		gap: 2px;
	}
	.bar span {
		display: flex;
		min-width: 4px;
		align-items: center;
		overflow: hidden;
		border-radius: 4px;
		padding-inline: 0;
		font-size: 12px;
		font-weight: 600;
		text-indent: 0.5rem;
	}
	.longest {
		font-size: 13px;
		color: var(--muted-foreground);
	}
	[data-step='same'] {
		background: color-mix(in oklch, var(--brand) 15%, var(--card));
		color: var(--foreground);
	}
	[data-step='week'] {
		background: color-mix(in oklch, var(--brand) 42%, var(--card));
		color: var(--foreground);
	}
	[data-step='month'] {
		background: color-mix(in oklch, var(--brand) 72%, var(--card));
		color: var(--card);
	}
	[data-step='later'] {
		background: var(--foreground);
		color: var(--background);
	}
	.row[aria-pressed='true'] {
		background: color-mix(in oklch, var(--brand) 11%, transparent);
	}
	.row:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.row:hover {
			background: color-mix(in oklch, var(--brand) 7%, transparent);
		}
	}
	@media (min-width: 768px) {
		.row {
			grid-template-columns: 1.75rem 15rem minmax(0, 1fr) 7rem;
		}
		.bar {
			grid-column: auto;
			grid-row: auto;
		}
		.longest {
			text-align: right;
		}
	}
</style>
