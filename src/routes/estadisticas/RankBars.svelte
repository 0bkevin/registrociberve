<script lang="ts" module>
	import type { Row } from '$lib/components/charts/statsOptions';

	export type RankRow = Row & {
		/** Incident type whose dot motif opens the row. */
		glyph?: string;
		/** Entity drawn as a mark at the start of the row. */
		mark?: { name: string; logo?: string | null };
		/** The entity's own record. */
		href?: string;
	};
</script>

<script lang="ts">
	/**
	 * A ranking whose rows filter the page. Labels are printed whole above
	 * their bar, so long names never lose their end.
	 */
	import { ArrowUpRight } from '@lucide/svelte';

	import EntityMark from '$lib/components/EntityMark.svelte';
	import TypeGlyph from '$lib/components/registry/TypeGlyph.svelte';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { firstRows, steadyRows } from './steady';

	let {
		rows,
		total = 0,
		limit = Infinity,
		wide = false,
		isOn,
		onpick,
		onmore
	}: {
		rows: RankRow[];
		/** Base of the percentages; without it only counts are printed. */
		total?: number;
		limit?: number;
		/** Two columns where there is room. */
		wide?: boolean;
		isOn: (row: Row) => boolean;
		onpick: (row: Row) => void;
		onmore?: () => void;
	} = $props();
	const l = useLocale();

	const steady = steadyRows<RankRow>((row) => JSON.stringify(row.filter ?? row.label), (row) => ({ ...row, value: 0 }));
	const list = $derived(steady(rows, isOn));
	const max = $derived(Math.max(1, ...list.full.map((r) => r.value), ...list.rows.map((r) => r.value)));
	const visible = $derived(list.rows.length <= limit + 2 ? list.rows : firstRows(list.rows, limit, isOn));
	const share = (n: number) => {
		const p = (n / total) * 100;
		return p > 0 && p < 1 ? '<1%' : `${Math.round(p)}%`;
	};
</script>

{#if rows.length}
	<ul class={['-mx-2.5', wide && 'lg:grid lg:grid-cols-2 lg:gap-x-10']}>
		{#each visible as row (row.label)}
			<li class="flex items-center">
				<button type="button" class="row" disabled={!row.filter} aria-pressed={row.filter ? isOn(row) : undefined} onclick={() => onpick(row)}>
					{#if row.glyph}<TypeGlyph type={row.glyph} class="w-7 shrink-0 text-brand" />{/if}
					{#if row.mark}<EntityMark name={row.mark.name} src={row.mark.logo} size="sm" />{/if}
					<span class="min-w-0 flex-1">
						<span class="flex items-baseline justify-between gap-3">
							<span class="label" class:zero={!row.value}>{row.label}</span>
							<span class="tnum shrink-0 text-[13px] font-semibold text-foreground">{l.fmt(row.value)}{#if total}<span class="ml-1.5 inline-block w-9 text-right font-normal text-muted-foreground">{share(row.value)}</span>{/if}</span>
						</span>
						<span class="track" aria-hidden="true"><span class="bar" class:none={!row.value} style="--share: {row.value / max}"></span></span>
					</span>
				</button>
				{#if row.href}
					<a href={row.href} class="open" aria-label="{l.L('Abrir el registro de', 'Open the record of')} {row.label}"><ArrowUpRight class="size-4" aria-hidden="true" /></a>
				{/if}
			</li>
		{/each}
	</ul>
	{#if onmore && list.rows.length > visible.length}
		<button type="button" class="mt-2 tap min-h-8 rounded-md text-[13px] font-semibold text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring" onclick={onmore}>
			{l.L(`Ver los ${list.rows.length}`, `See all ${list.rows.length}`)}
		</button>
	{/if}
{:else}
	<p class="text-sm text-muted-foreground">{l.L('Ningún incidente de esta selección tiene este dato.', 'No incident in this selection has this information.')}</p>
{/if}

<style>
	.row {
		display: flex;
		min-width: 0;
		min-height: 2.75rem;
		flex: 1;
		align-items: center;
		gap: 0.75rem;
		border-radius: 8px;
		padding: 0.45rem 0.625rem 0.55rem;
		text-align: left;
		outline: none;
		transition: background-color 150ms ease;
	}
	.label {
		min-width: 0;
		overflow-wrap: anywhere;
		font-size: 14px;
		font-weight: 500;
		line-height: 1.3;
		color: var(--foreground);
	}
	.track {
		display: block;
		height: 7px;
		margin-top: 0.35rem;
		background: radial-gradient(circle closest-side, color-mix(in oklch, var(--foreground) 9%, transparent) 60%, transparent 74%) 0 0 / 7px 7px;
	}
	/* A row of dots cut to length, never fewer than one. */
	.bar {
		display: block;
		width: max(7px, round(down, calc(var(--share) * 100%), 7px));
		height: 7px;
		background: radial-gradient(circle closest-side, var(--brand) 76%, transparent 88%) 0 0 / 7px 7px;
	}
	.bar.none {
		width: 0;
	}
	.label.zero {
		color: var(--muted-foreground);
	}
	.row[aria-pressed='true'] {
		background: color-mix(in oklch, var(--brand) 11%, transparent);
	}
	.row[aria-pressed='true'] .label {
		color: var(--brand);
	}
	.open {
		display: flex;
		width: 2.25rem;
		height: 2.75rem;
		flex-shrink: 0;
		align-items: center;
		justify-content: center;
		border-radius: 8px;
		color: var(--muted-foreground);
		outline: none;
		transition: color 150ms ease;
	}
	.row:focus-visible,
	.open:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.row:not(:disabled):hover {
			background: color-mix(in oklch, var(--brand) 7%, transparent);
		}
		.open:hover {
			color: var(--brand);
		}
	}
	@media (pointer: coarse) {
		.open {
			width: 2.75rem;
		}
	}
</style>
