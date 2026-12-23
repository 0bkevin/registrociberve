<script lang="ts" module>
	import type { Row } from './rows';

	export type RankRow = Row & {
		/** Incident type whose dot motif opens the row. */
		glyph?: string;
		/** Entity drawn as a mark at the start of the row. */
		mark?: { name: string; logo?: string | null };
		/** The entity's own record. */
		href?: string;
		/** Its own whole: the bar is then its share of it instead of a rank. */
		of?: number;
		/** Printed instead of the value. */
		shown?: string;
		/** How sure the amount is: rings when it is only claimed, tinted when corroborated. Solid by default. */
		ink?: 'claimed' | 'corroborated';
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
	import { percent } from './findings';
	import { firstRows, steadyRows } from './steady';

	let {
		rows,
		total = 0,
		limit = Infinity,
		isOn,
		onpick
	}: {
		rows: RankRow[];
		/** Base of the percentages; without it only counts are printed. */
		total?: number;
		/** Rows shown before asking for the rest. */
		limit?: number;
		isOn: (row: Row) => boolean;
		onpick: (row: Row) => void;
	} = $props();
	const l = useLocale();

	const steady = steadyRows<RankRow>((row) => JSON.stringify(row.filter ?? row.label), (row) => ({ ...row, value: 0, of: row.of && 0 }));
	let open = $state(false);
	const list = $derived(steady(rows, isOn));
	const max = $derived(Math.max(1, ...list.full.map((r) => r.value), ...list.rows.map((r) => r.value)));
	const visible = $derived(open || list.rows.length <= limit + 2 ? list.rows : firstRows(list.rows, limit, isOn));
	const share = (row: RankRow) => (row.of === undefined ? row.value / max : row.value / Math.max(1, row.of));
</script>

{#if rows.length}
	<ul class="rows">
		{#each visible as row (row.label)}
			<li class="flex items-center" data-frame>
				<button type="button" class="row" disabled={!row.filter} aria-pressed={row.filter ? isOn(row) : undefined} onclick={() => onpick(row)}>
					{#if row.glyph}<TypeGlyph type={row.glyph} class="w-7 shrink-0 text-brand" />{/if}
					{#if row.mark}<EntityMark name={row.mark.name} src={row.mark.logo} size="sm" />{/if}
					<span class="min-w-0 flex-1">
						<span class="flex items-baseline justify-between gap-3">
							<span class="label" class:zero={!row.value}>{row.label}</span>
							<span class="tnum shrink-0 text-[13px] font-semibold text-foreground">
								{row.shown ?? l.fmt(row.value)}{#if row.of !== undefined}<span class="font-normal text-muted-foreground">{' '}{l.L('de', 'of')} {l.fmt(row.of)}</span>{/if}{#if total || row.of !== undefined}<span class="ml-1.5 inline-block w-9 text-right font-normal text-muted-foreground">{percent(row.value, row.of ?? total)}</span>{/if}
							</span>
						</span>
						<span class="track" aria-hidden="true">
							<span class={['bar', row.ink, { none: !row.value }]} style="--share: {share(row)}"></span>
						</span>
					</span>
				</button>
				{#if row.href}
					<a data-screen href={row.href} class="open" aria-label="{l.L('Abrir el registro de', 'Open the record of')} {row.label}"><ArrowUpRight class="size-4" aria-hidden="true" /></a>
				{/if}
			</li>
		{/each}
	</ul>
	{#if !open && list.rows.length > visible.length}
		<button data-screen type="button" class="mt-2 tap min-h-8 rounded-md text-[13px] font-semibold text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring" onclick={() => (open = true)}>
			{l.L(`Ver los ${list.rows.length}`, `See all ${list.rows.length}`)}
		</button>
	{/if}
{:else}
	<p class="text-sm text-muted-foreground">{l.L('Ningún incidente de esta selección tiene este dato.', 'No incident in this selection has this information.')}</p>
{/if}

<style>
	/* The rows' own room stands out of the column, so that their text lines up with it. */
	.rows {
		margin-inline: -0.625rem;
	}
	:global([data-print]) .rows {
		margin-inline: 0;
	}
	/* Expanded, the rows share out the height and their dots are larger. */
	:global([data-fill]) > .rows {
		--dot: 10px;
		display: flex;
		flex: 1;
		flex-direction: column;
	}
	:global([data-fill]) > .rows > li {
		min-height: 2.75rem;
		max-height: 5.5rem;
		flex: 1 0 auto;
	}
	:global([data-fill]) .label {
		font-size: 15px;
	}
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
		position: relative;
		display: block;
		height: var(--dot, 7px);
		margin-top: 0.35rem;
		background: radial-gradient(circle closest-side, color-mix(in oklch, var(--foreground) 9%, transparent) 60%, transparent 74%) 0 0 / var(--dot, 7px) var(--dot, 7px);
	}
	/* A row of dots cut to length, never fewer than one. */
	.bar {
		display: block;
		width: max(var(--dot, 7px), round(down, calc(var(--share) * 100%), var(--dot, 7px)));
		height: var(--dot, 7px);
		background: radial-gradient(circle closest-side, var(--brand) 76%, transparent 88%) 0 0 / var(--dot, 7px) var(--dot, 7px);
	}
	.bar.claimed {
		background-image: radial-gradient(circle closest-side, transparent 44%, var(--brand) 58% 78%, transparent 90%);
	}
	.bar.corroborated {
		background-image: radial-gradient(circle closest-side, color-mix(in oklch, var(--brand) 52%, var(--background)) 76%, transparent 88%);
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
	:global([data-print]) .row {
		padding-inline: 0;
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
