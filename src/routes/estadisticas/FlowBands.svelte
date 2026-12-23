<script lang="ts">
	/**
	 * Who attacks, whom, and how: bands as thick as their incidents. A name
	 * follows its bands and can then filter the page. Phones read it in two
	 * steps, since three columns would leave no room for the names.
	 */
	import { MediaQuery } from 'svelte/reactivity';

	import type { ChartFilterMeta } from './rows';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { Statistics } from '$lib/server/statistics';
	import { actorKind } from './figures';
	import { DIMS, FEWER, NONE, REST, flowOf, layoutFlow, type ActorView, type Dim, type FlowPath } from './flow';

	let {
		data,
		label,
		view: chosen = $bindable(''),
		height,
		use = 'page',
		onpick
	}: {
		data: Statistics;
		/** The first column chosen, "kind" or "name" of the actor. */
		view?: string;
		/** Of the three columns together. */
		height: number;
		use?: 'page' | 'expanded' | 'print';
		label: (dim: Dim, key: string, view: ActorView) => string;
		onpick: (filter: ChartFilterMeta) => void;
	} = $props();
	const l = useLocale();

	const view = $derived<ActorView>(chosen === 'name' ? 'name' : 'kind');
	const flow = $derived(flowOf(data, view, use === 'print' ? FEWER : undefined));
	const roomy = new MediaQuery('(min-width: 900px)', true);
	// A picture is always wide, whatever the screen it is made on.
	const wide = $derived(use === 'print' || roomy.current);
	const panels = $derived(
		wide
			? [{ dims: [...DIMS], height, ...layoutFlow(flow, [...DIMS], { height, gap: 6, slot: 24, node: 9 }) }]
			: ([['actor', 'sector'], ['sector', 'type']] satisfies Dim[][]).map((dims) => ({ dims, height: 520, ...layoutFlow(flow, dims, { height: 520, gap: 4, slot: 36, node: 22 }) }))
	);
	const heads = $derived({ actor: l.L('Quién', 'Who'), sector: l.L('A quién', 'To whom'), type: l.L('Qué pasó', 'What happened') });

	// ── Following a name ──
	type Picked = { dim: Dim; key: string };
	let pinned = $state<Picked | null>(null);
	let hovered = $state<Picked | null>(null);
	// Another filter or view can take the pinned name off the figure.
	const picked = $derived([hovered, pinned].find((p) => p && flow.nodes[p.dim].some((n) => n.key === p.key)) ?? null);
	const follows = (p: FlowPath) => !picked || p[picked.dim] === picked.key;
	const reached = $derived(new Set(flow.paths.filter(follows).flatMap((p) => DIMS.map((dim) => `${dim}|${p[dim]}`))));
	const same = (a: Picked | null, dim: Dim, key: string) => a?.dim === dim && a.key === key;
	/** A name as part of a sentence; those of actors keep their capitals. */
	const inline = (dim: Dim, key: string) => {
		const name = label(dim, key, view);
		return dim === 'actor' && view === 'name' ? name : name.charAt(0).toLocaleLowerCase(l.locale) + name.slice(1);
	};
	const reading = $derived.by(() => {
		if (!picked) return null;
		const { dim: own, key } = picked;
		const paths = flow.paths.filter((p) => p[own] === key);
		const top = DIMS.filter((dim) => dim !== own).flatMap((dim) => {
			const sums = new Map<string, number>();
			for (const p of paths) sums.set(p[dim], (sums.get(p[dim]) ?? 0) + p.count);
			const first = [...sums].filter(([k]) => k !== REST && k !== NONE).sort((a, b) => b[1] - a[1])[0];
			return first ? `${inline(dim, first[0])} (${l.fmt(first[1])})` : [];
		});
		return { name: label(own, key, view), count: flow.nodes[own].find((n) => n.key === key)!.count, top };
	});
	/** Until a name is followed: the largest group whose three ends are known. */
	const largest = $derived(flow.paths.filter((p) => !DIMS.some((dim) => [REST, NONE, 'unknown', 'undetermined'].includes(p[dim]))).sort((a, b) => b.count - a.count)[0]);
	const filterOf = ({ dim, key }: Picked): ChartFilterMeta | null =>
		key === REST || key === NONE ? null : { filters: [{ param: dim === 'actor' ? (view === 'kind' ? 'actor_type' : 'actor') : dim, values: [key] }] };
	const pinnedFilter = $derived(pinned && filterOf(pinned));

	/** A band keeps the color of who is behind it. */
	const toneOf = (key: string) => actorKind(data, key, view);
	const incidents = (n: number) => `${l.fmt(n)} ${n === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}`;
</script>

<div class="bar" data-screen>
	<div class="views" role="group" aria-label={l.L('Primera columna', 'First column')}>
		{#each ['kind', 'name'] as const as v (v)}
			<button type="button" class="view" aria-pressed={view === v} onclick={() => ((chosen = v), (pinned = null))}>{v === 'kind' ? l.L('Tipo de actor', 'Kind of actor') : l.L('Actores más activos', 'Most active actors')}</button>
		{/each}
	</div>
	<p class="reading" aria-live="polite">
		{#if reading}
			<strong>{reading.name}</strong>: {incidents(reading.count)}{#if reading.top.length}. {l.L('Sobre todo', 'Mostly')} {reading.top.join(l.L(/^h?i/i.test(reading.top[1] ?? '') ? ' e ' : ' y ', ' and '))}{/if}.
			{#if pinnedFilter && picked === pinned}<button type="button" class="filter" onclick={() => onpick(pinnedFilter)}>{use === 'expanded' ? l.L('Filtrar el gráfico', 'Filter the chart') : l.L('Filtrar la página', 'Filter the page')}</button>{/if}
		{:else if largest}
			{l.L('El grupo más grande', 'The largest group')}: {inline('actor', largest.actor)} {l.L('contra', 'against')} {inline('sector', largest.sector)}, {inline('type', largest.type)} ({incidents(largest.count)}).
		{/if}
	</p>
</div>

{#each panels as panel (panel.dims.join())}
	<div class="panel" class:wide={panel.dims.length === 3}>
		<div class="heads">{#each panel.dims as dim (dim)}<span>{heads[dim]}</span>{/each}</div>
		<div class="flow" style="height: {panel.height}px">
			<svg viewBox="0 0 1000 {panel.height}" preserveAspectRatio="none" aria-hidden="true">
				{#each panel.bands as band (band.key)}
					<path d={band.d} data-tone={toneOf(band.actor)} class={{ on: picked && follows(band), off: !follows(band) }} />
				{/each}
				{#each panel.dims as dim (dim)}
					{#each panel.boxes[dim] as box (box.key)}
						<rect x={box.x} y={box.y} width={wide ? 9 : 22} height={Math.max(1.5, box.h)} data-tone={dim === 'actor' ? toneOf(box.key) : 'node'} class={{ off: !reached.has(`${dim}|${box.key}`) }} />
					{/each}
				{/each}
			</svg>
			{#each panel.dims as dim, column (dim)}
				{#each panel.boxes[dim] as box (box.key)}
					<button
						type="button"
						class={['node', { off: !reached.has(`${dim}|${box.key}`), last: column === panel.dims.length - 1, middle: column === 1 && panel.dims.length === 3 }]}
						style="top: {box.center}px"
						aria-pressed={same(pinned, dim, box.key)}
						onclick={() => (pinned = same(pinned, dim, box.key) ? null : { dim, key: box.key })}
						onpointerenter={(e) => e.pointerType === 'mouse' && (hovered = { dim, key: box.key })}
						onpointerleave={() => (hovered = null)}
					>
						<span>{label(dim, box.key, view)}</span> <span class="count tnum">{l.fmt(box.count)}</span>
					</button>
				{/each}
			{/each}
		</div>
	</div>
{/each}

<style>
	.views {
		display: inline-flex;
		border-radius: 10px;
		background: var(--muted);
		padding: 3px;
	}
	.view {
		height: 1.75rem;
		border-radius: 7px;
		padding-inline: 0.75rem;
		font-size: 13px;
		font-weight: 600;
		color: var(--muted-foreground);
		outline: none;
		transition: color 150ms ease;
	}
	.view[aria-pressed='true'] {
		background: var(--background);
		color: var(--foreground);
		box-shadow: 0 1px 2px color-mix(in oklch, var(--foreground) 14%, transparent);
	}
	/* Tall enough for its longest reading, so that following a name moves nothing. */
	.reading {
		min-height: 4.2rem;
		margin-top: 1rem;
		max-width: 80ch;
		font-size: 0.875rem;
		line-height: 1.6;
		color: var(--muted-foreground);
	}
	.reading strong {
		color: var(--foreground);
	}
	.filter {
		margin-left: 0.25rem;
		border-radius: 4px;
		font-weight: 600;
		color: var(--brand);
		outline: none;
	}
	.panel {
		margin-top: 1rem;
	}
	.panel + .panel {
		margin-top: 2rem;
	}
	.heads {
		display: flex;
		justify-content: space-between;
		padding-bottom: 0.6rem;
		font-size: 0.8125rem;
		font-weight: 600;
		color: var(--muted-foreground);
	}
	.flow {
		position: relative;
	}
	svg {
		position: absolute;
		inset: 0;
		width: 100%;
		height: 100%;
	}
	[data-tone] {
		--ink: color-mix(in oklch, var(--foreground) 26%, var(--background));
	}
	[data-tone='criminal'] {
		--ink: var(--brand);
	}
	[data-tone='hacktivist'] {
		--ink: color-mix(in oklch, var(--foreground) 62%, var(--background));
	}
	[data-tone=':rest'] {
		--ink: color-mix(in oklch, var(--foreground) 42%, var(--background));
	}
	[data-tone='state_linked'],
	[data-tone='unknown'] {
		--ink: var(--chart-5);
	}
	[data-tone='node'] {
		--ink: var(--foreground);
	}
	path {
		fill: var(--ink);
		opacity: 0.3;
		transition: opacity 180ms ease;
	}
	path.on {
		opacity: 0.68;
	}
	path.off {
		opacity: 0.05;
	}
	rect {
		fill: var(--ink);
		transition: opacity 180ms ease;
	}
	rect.off {
		opacity: 0.2;
	}
	.node {
		position: absolute;
		left: 1.1rem;
		max-width: 44%;
		border-radius: 6px;
		background: color-mix(in oklch, var(--background) 78%, transparent);
		padding: 0.1rem 0.4rem;
		text-align: left;
		font-size: 12px;
		font-weight: 500;
		line-height: 1.25;
		outline: none;
		transform: translateY(-50%);
		transition: opacity 180ms ease, background-color 150ms ease, color 150ms ease;
	}
	.node.last {
		right: 1.1rem;
		left: auto;
		text-align: right;
	}
	.node.off {
		opacity: 0.45;
	}
	.node[aria-pressed='true'] {
		background: var(--foreground);
		color: var(--background);
	}
	.count {
		font-weight: 700;
	}
	.node:focus-visible,
	.view:focus-visible,
	.filter:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (min-width: 640px) {
		.reading {
			min-height: 2.8rem;
		}
	}
	@media (min-width: 900px) {
		.bar {
			display: grid;
			grid-template-columns: auto minmax(0, 1fr);
			align-items: start;
			gap: 2rem;
		}
		.reading {
			margin-top: 0.2rem;
		}
		.wide .heads span {
			flex: 1;
		}
		.wide .heads span:nth-child(2) {
			text-align: center;
		}
		.wide .heads span:nth-child(3) {
			text-align: right;
		}
		.node {
			font-size: 13px;
			white-space: nowrap;
		}
		.node.middle {
			left: calc(50% + 0.6rem);
		}
		/* A picture is narrower than the page: the longest name takes two lines. */
		:global([data-print]) .node.middle {
			max-width: 11.75rem;
			white-space: normal;
		}
		:global([data-print]) .node {
			font-size: 12px;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.node:not([aria-pressed='true']):hover {
			background: var(--muted);
		}
		.view:hover {
			color: var(--foreground);
		}
		.filter:hover {
			text-decoration: underline;
		}
	}
</style>
