<script lang="ts" module>
	import type { Row } from './rows';

	export type TimelineRow = Row & {
		logo?: string | null;
		/** The entity's own record. */
		href?: string;
		/** Incidents by month, "2024-08". */
		months: Map<string, number>;
	};
</script>

<script lang="ts">
	/**
	 * When each actor or target appears: a line from its first incident to its
	 * last one, with a circle per quarter, on one time axis. Its name filters.
	 */
	import { ArrowUpRight } from '@lucide/svelte';

	import EntityMark from '$lib/components/EntityMark.svelte';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { firstRows, steadyRows } from './steady';

	let {
		rows,
		limit,
		isOn,
		onpick
	}: {
		rows: TimelineRow[];
		/** Rows shown before asking for the rest. */
		limit: number;
		isOn: (row: Row) => boolean;
		onpick: (row: Row) => void;
	} = $props();
	const l = useLocale();

	const steady = steadyRows<TimelineRow>((row) => row.label, (row) => ({ ...row, value: 0, months: new Map() }));
	let open = $state(false);
	const list = $derived(steady(rows, isOn));
	const visible = $derived(open || list.rows.length <= limit + 2 ? list.rows : firstRows(list.rows, limit, isOn));
	const all = $derived([...list.full, ...list.rows]);
	/** Incidents by quarter, placed at its middle: months would lie on top of each other. */
	const quarters = (row: TimelineRow) => {
		const out = new Map<string, { at: string; n: number }>();
		for (const [month, n] of row.months) {
			const at = `${month.slice(0, 4)}-${String(Math.floor((Number(month.slice(5, 7)) - 1) / 3) * 3 + 2).padStart(2, '0')}`;
			out.set(at, { at, n: (out.get(at)?.n ?? 0) + n });
		}
		return [...out.values()].sort((a, b) => a.at.localeCompare(b.at));
	};
	// A floor, so that a single incident stays small where nobody has many.
	const max = $derived(Math.max(9, ...all.flatMap((row) => quarters(row).map(({ n }) => n))));
	// Whole years, so the axis reads the same in every figure.
	const years = $derived.by(() => {
		const known = all.flatMap((row) => [...row.months.keys()].map((m) => Number(m.slice(0, 4))));
		if (!known.length) return [];
		const first = Math.min(...known);
		return Array.from({ length: Math.max(...known) - first + 1 }, (_, i) => first + i);
	});
	const x = (month: string) => ((Number(month.slice(0, 4)) - years[0] + (Number(month.slice(5, 7)) - 0.5) / 12) / years.length) * 100;
	const short = $derived(new Intl.DateTimeFormat(l.locale, { month: 'short', year: 'numeric', timeZone: 'UTC' }));
	const name = (month: string) => short.format(new Date(`${month}-01T00:00:00Z`));
	const span = (row: TimelineRow) => {
		const known = [...row.months.keys()].sort();
		return known.length ? { from: known[0], to: known[known.length - 1] } : null;
	};
</script>

<div class="times" style="--n: {years.length}">
	<div class="axis" aria-hidden="true">
		{#each years as year, i (year)}<span class={{ sparse: (years.length - 1 - i) % 3 !== 0 }}><span class="sm:hidden">{String(year).slice(2)}</span><span class="hidden sm:inline">{year}</span></span>{/each}
	</div>
	<ul>
		{#each visible as row (row.label)}
			{@const own = span(row)}
			{@const dots = quarters(row)}
			<li>
				<button type="button" class="row" aria-pressed={isOn(row)} onclick={() => onpick(row)}>
					<EntityMark name={row.label} src={row.logo} size="sm" />
					<span class="name" class:zero={!row.value}>{row.label}</span>
					<span class="value tnum">{l.fmt(row.value)}</span>
					<span class="track" aria-hidden="true">
						{#if dots.length > 1}<i class="line" style="left: {x(dots[0].at)}%; right: {100 - x(dots[dots.length - 1].at)}%"></i>{/if}
						{#each dots as { at, n } (at)}<i class="dot" style="left: {x(at)}%; --d: {Math.sqrt(n / max)}"></i>{/each}
					</span>
					<span class="sr-only">{own ? (own.from === own.to ? name(own.from) : `${name(own.from)} – ${name(own.to)}`) : ''}</span>
				</button>
				{#if row.href}
					<a data-screen href={row.href} class="open" aria-label="{l.L('Abrir el registro de', 'Open the record of')} {row.label}"><ArrowUpRight class="size-4" aria-hidden="true" /></a>
				{:else}
					<!-- Its room, so that every track lines up with the years. -->
					<span data-screen class="open"></span>
				{/if}
			</li>
		{/each}
	</ul>
</div>
{#if !open && list.rows.length > visible.length}
	<button data-screen type="button" class="mt-3 tap min-h-8 rounded-md text-[13px] font-semibold text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring" onclick={() => (open = true)}>
		{l.L(`Ver los ${list.rows.length}`, `See all ${list.rows.length}`)}
	</button>
{/if}

<style>
	:global([data-fill]) > .times,
	:global([data-fill]) > .times > ul {
		display: flex;
		flex: 1;
		flex-direction: column;
	}
	:global([data-fill]) > .times > ul > li {
		max-height: 6rem;
		flex: 1 0 auto;
	}
	.axis {
		display: grid;
		grid-template-columns: repeat(var(--n), minmax(0, 1fr));
		margin-right: 2.25rem;
		padding-bottom: 0.35rem;
		text-align: center;
		font-size: 11px;
		font-variant-numeric: tabular-nums;
		color: var(--muted-foreground);
	}
	li {
		display: flex;
		align-items: center;
		border-top: 1px solid var(--border);
	}
	.row {
		display: grid;
		min-width: 0;
		flex: 1;
		grid-template-columns: auto minmax(0, 1fr) auto;
		align-items: center;
		gap: 0.35rem 0.75rem;
		padding-block: 0.625rem;
		text-align: left;
		outline: none;
	}
	.name {
		font-size: 14px;
		font-weight: 500;
		line-height: 1.3;
		overflow-wrap: anywhere;
		transition: color 150ms ease;
	}
	.name.zero {
		color: var(--muted-foreground);
	}
	.row[aria-pressed='true'] .name {
		color: var(--brand);
	}
	.value {
		font-size: 0.9375rem;
		font-weight: 600;
	}
	.track {
		position: relative;
		grid-column: 1 / -1;
		height: 1.75rem;
		/* A faint line opens each year. */
		background: repeating-linear-gradient(90deg, color-mix(in oklch, var(--border) 70%, transparent) 0 1px, transparent 1px calc(100% / var(--n)));
	}
	.line {
		position: absolute;
		top: calc(50% - 1px);
		height: 2px;
		border-radius: 1px;
		background: color-mix(in oklch, var(--brand) 38%, var(--background));
	}
	.dot {
		position: absolute;
		top: 50%;
		width: max(7px, calc(var(--d) * 1.75rem));
		aspect-ratio: 1;
		border: 1px solid var(--background);
		border-radius: 50%;
		background: var(--brand);
		transform: translate(-50%, -50%);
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
		border-radius: 8px;
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (max-width: 639px) {
		.sparse {
			visibility: hidden;
		}
	}
	@media (min-width: 1024px) {
		.axis {
			margin: 0 5rem 0 21.25rem;
		}
		.row {
			grid-template-columns: auto 17.75rem minmax(0, 1fr) 2rem;
			gap: 0.75rem;
			padding-block: 0.4rem;
		}
		.name {
			margin-right: 0.5rem;
		}
		.track {
			grid-column: 3;
			grid-row: 1;
			height: 2.25rem;
		}
		.dot {
			width: max(7px, calc(var(--d) * 2.125rem));
		}
		.value {
			grid-column: 4;
			grid-row: 1;
			text-align: right;
		}
		/* Without the links, and with room for every other year. */
		:global([data-print]) .axis {
			margin: 0 2.75rem 0 17.5rem;
		}
		:global([data-print]) .row {
			grid-template-columns: auto 14rem minmax(0, 1fr) 2rem;
		}
		:global([data-print]) .axis > :nth-last-child(even) {
			visibility: hidden;
		}
	}
	@media (min-width: 1024px) and (max-width: 1199px) {
		.axis > :nth-last-child(even) {
			visibility: hidden;
		}
	}
	/* In its own window, narrower than the page. */
	@container sheet (max-width: 64rem) {
		.axis > :nth-last-child(even) {
			visibility: hidden;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.row:hover .name,
		.open:hover {
			color: var(--brand);
		}
	}
</style>
