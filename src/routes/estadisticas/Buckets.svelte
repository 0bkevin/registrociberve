<script lang="ts">
	/** An ordered scale drawn in its own order: one column of dots per step. */
	import type { Row } from '$lib/components/charts/statsOptions';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { steadyRows } from './steady';

	let { rows, isOn, onpick }: { rows: Row[]; isOn: (row: Row) => boolean; onpick: (row: Row) => void } = $props();
	const l = useLocale();
	const steady = steadyRows<Row>((row) => JSON.stringify(row.filter ?? row.label), (row) => ({ ...row, value: 0 }));
	const list = $derived(steady(rows, isOn));
	const max = $derived(Math.max(1, ...list.full.map((r) => r.value), ...list.rows.map((r) => r.value)));
</script>

<ul class="grid gap-1.5" style="grid-template-columns: repeat({list.rows.length}, minmax(0, 1fr))">
	{#each list.rows as row (row.label)}
		<li class="min-w-0">
			<button type="button" class="step" disabled={!row.filter || (!row.value && !list.rows.some(isOn))} aria-pressed={isOn(row)} onclick={() => onpick(row)}>
				<span class="well">
					<span class="tnum text-[15px] font-bold text-foreground">{l.fmt(row.value)}</span>
					<span class="column" class:none={!row.value} style="--share: {row.value / max}" aria-hidden="true"></span>
				</span>
				<span class="mt-2 block text-[12.5px] leading-tight text-muted-foreground">{row.label}</span>
			</button>
		</li>
	{/each}
</ul>

<style>
	.step {
		display: block;
		width: 100%;
		height: 100%;
		border-radius: 10px;
		padding: 0.5rem;
		text-align: left;
		outline: none;
		transition: background-color 150ms ease;
	}
	.well {
		display: flex;
		height: 11.5rem;
		flex-direction: column;
		justify-content: flex-end;
		gap: 0.4rem;
		border-bottom: 1px solid var(--border);
		padding-bottom: 5px;
	}
	.column {
		display: block;
		width: round(down, 100%, 9px);
		height: max(9px, round(calc(var(--share) * 9rem), 9px));
		background: radial-gradient(circle closest-side, var(--brand) 78%, transparent 90%) 0 100% / 9px 9px;
	}
	.column.none {
		height: 0;
	}
	.step[aria-pressed='true'] {
		background: color-mix(in oklch, var(--brand) 11%, transparent);
	}
	.step:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.step:not(:disabled):hover {
			background: color-mix(in oklch, var(--brand) 7%, transparent);
		}
	}
</style>
