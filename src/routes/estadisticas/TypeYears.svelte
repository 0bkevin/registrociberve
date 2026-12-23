<script lang="ts">
	/**
	 * Every incident type through the years: one circle per year, its area
	 * proportional to the incidents, on one scale for the whole grid. The row's
	 * name filters by the type, a circle by the type and the year.
	 */
	import TypeGlyph from '$lib/components/registry/TypeGlyph.svelte';
	import type { ChartFilterMeta, Row } from '$lib/components/charts/statsOptions';
	import { typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { Statistics } from '$lib/server/statistics';
	import { percent, tally } from './findings';
	import { steadyRows } from './steady';

	let {
		data,
		isOn,
		onpick
	}: { data: Statistics; isOn: (row: Row) => boolean; onpick: (filter: ChartFilterMeta) => void } = $props();
	const l = useLocale();

	type TypeRow = { type: string; count: number; years: Map<string, number> };

	/** What each name means, for whoever meets it here for the first time. */
	const meaning = (type: string) =>
		({
			data_leak: l.L('Alguien publica o vende datos de la organización.', 'Someone publishes or sells the organization’s data.'),
			service_disruption: l.L('Un sitio o servicio deja de funcionar.', 'A site or service stops working.'),
			ransomware: l.L('Bloquean o roban información y exigen un pago.', 'Information is locked or stolen for a ransom.'),
			defacement: l.L('Cambian el contenido de una página.', 'The content of a page is changed.'),
			account_takeover: l.L('Otra persona toma el control de una cuenta.', 'Someone else takes control of an account.'),
			intrusion: l.L('Entran a un sistema sin permiso.', 'Someone enters a system without permission.'),
			fraud: l.L('Se hacen pasar por la organización para engañar.', 'Someone poses as the organization to deceive.'),
			undetermined: l.L('Las fuentes no permiten saberlo.', 'The sources do not say enough to tell.')
		})[type] ?? '';

	const rowOf = (type: string): Row => ({ label: type, value: 0, filter: { filters: [{ param: 'type', values: [type] }] } });
	const steady = steadyRows<TypeRow>((row) => row.type, (row) => ({ ...row, count: 0, years: new Map() }));
	const list = $derived(
		steady(
			data.byAttackType.map(({ label, count }) => ({
				type: label,
				count,
				years: tally(
					data.incidents.filter((i) => i.type === label),
					(i) => i.date?.slice(0, 4)
				)
			})),
			(row) => isOn(rowOf(row.type))
		)
	);
	const years = $derived.by(() => {
		const all = [...list.full, ...list.rows].flatMap((row) => [...row.years.keys()].map(Number));
		if (!all.length) return [];
		const first = Math.min(...all);
		return Array.from({ length: Math.max(...all) - first + 1 }, (_, i) => String(first + i));
	});
	const max = $derived(Math.max(1, ...[...list.full, ...list.rows].flatMap((row) => [...row.years.values()])));

	let focus = $state<{ type: string; year: string; n: number } | null>(null);
	const incidents = (n: number) => `${l.fmt(n)} ${n === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}`;
</script>

<p class="reading">
	{#if focus}
		<span class="font-semibold text-foreground">{typeLabel(focus.type, l.lang)}, {focus.year}:</span> {incidents(focus.n)}
	{:else}
		{l.L('Un círculo por año. Cuanto más grande, más incidentes.', 'One circle per year. The larger it is, the more incidents.')}
	{/if}
</p>
<div class="grid-years" data-frame style="--n: {years.length}">
	<div class="axis" aria-hidden="true">
		{#each years as year, i (year)}<span class={{ sparse: (years.length - 1 - i) % 3 !== 0 }}><span class="short">{year.slice(2)}</span><span class="full">{year}</span></span>{/each}
	</div>
	{#each list.rows as row (row.type)}
		{@const on = isOn(rowOf(row.type))}
		<div class="row" class:on class:zero={!row.count}>
			<button type="button" class="name" aria-pressed={on} onclick={() => onpick({ filters: [{ param: 'type', values: on ? [] : [row.type] }] })}>
				<TypeGlyph type={row.type} class="w-8 shrink-0 text-brand" />
				<span class="min-w-0">
					<span class="label">{typeLabel(row.type, l.lang)}</span>
					<span class="meaning">{meaning(row.type)}</span>
				</span>
				<span class="sr-only">{[...row.years].map(([year, n]) => `${year}: ${n}`).join(', ')}</span>
			</button>
			<div class="years" aria-hidden="true">
				{#each years as year (year)}
					{@const n = row.years.get(year) ?? 0}
					<span class="cell">
						{#if n}
							<button
								type="button"
								tabindex="-1"
								style="--d: {Math.sqrt(n / max)}"
								onclick={() => onpick({ range: { from: `${year}-01-01`, to: `${year}-12-31` }, filters: [{ param: 'type', values: [row.type] }] })}
								onpointerenter={() => (focus = { type: row.type, year, n })}
								onpointerleave={() => (focus = null)}
							>
								<i></i>{#if n / max > 0.2}<b>{l.fmt(n)}</b>{/if}
							</button>
						{/if}
					</span>
				{/each}
			</div>
			<p class="total tnum"><strong>{l.fmt(row.count)}</strong><span>{percent(row.count, data.summary.total_incidents)}</span></p>
		</div>
	{/each}
</div>

<style>
	.reading {
		min-height: 1.4rem;
		margin-bottom: 1rem;
		font-size: 0.875rem;
		line-height: 1.4;
		color: var(--muted-foreground);
	}
	.axis,
	.years {
		display: grid;
		grid-template-columns: repeat(var(--n), minmax(0, 1fr));
	}
	.axis {
		padding-bottom: 0.35rem;
		text-align: center;
		font-size: 11px;
		font-variant-numeric: tabular-nums;
		color: var(--muted-foreground);
	}
	.full {
		display: none;
	}
	.row {
		display: grid;
		grid-template-columns: minmax(0, 1fr) 5.5rem;
		align-items: center;
		gap: 0.25rem 1rem;
		border-top: 1px solid var(--border);
		padding-block: 0.875rem 0.75rem;
	}
	.name {
		display: flex;
		min-width: 0;
		align-items: center;
		gap: 0.75rem;
		border-radius: 8px;
		text-align: left;
		outline: none;
	}
	.name:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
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
		margin-top: 0.15rem;
		font-size: 0.8125rem;
		line-height: 1.4;
		color: var(--muted-foreground);
	}
	.on .label {
		color: var(--brand);
	}
	.zero .label,
	.zero strong {
		color: var(--muted-foreground);
	}
	.years {
		grid-column: 1 / -1;
		grid-row: 2;
	}
	.cell {
		display: grid;
		height: 1.75rem;
		place-items: center;
	}
	.cell button {
		position: relative;
		display: grid;
		width: 100%;
		height: 100%;
		place-items: center;
	}
	i {
		grid-area: 1 / 1;
		width: max(4px, calc(var(--d) * min(100%, 2.75rem)));
		aspect-ratio: 1;
		border-radius: 50%;
		background: var(--brand);
	}
	b {
		display: none;
		grid-area: 1 / 1;
		z-index: 1;
		font-size: 12px;
		font-variant-numeric: tabular-nums;
		color: var(--background);
	}
	.total {
		text-align: right;
		font-size: 0.875rem;
	}
	.total strong {
		font-size: 1.0625rem;
	}
	.total span {
		display: inline-block;
		width: 3rem;
		color: var(--muted-foreground);
	}
	@media (max-width: 639px) {
		.sparse {
			visibility: hidden;
		}
	}
	@media (min-width: 640px) {
		.short {
			display: none;
		}
		.full {
			display: inline;
		}
		.cell {
			height: 2.75rem;
		}
		b {
			display: block;
		}
	}
	@media (min-width: 1024px) {
		.row {
			grid-template-columns: 19rem minmax(0, 1fr) 5.5rem;
			gap: 1.5rem;
			padding-block: 0.625rem;
		}
		.years {
			grid-column: 2;
			grid-row: 1;
		}
		.axis {
			margin-inline: 20.5rem 7rem;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.name:hover .label {
			color: var(--brand);
		}
		.cell button:hover i {
			background: color-mix(in oklch, var(--brand) 78%, var(--foreground));
		}
	}
</style>
