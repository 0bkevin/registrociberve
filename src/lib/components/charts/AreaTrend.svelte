<script lang="ts">
	/**
	 * A token-based area/line chart for a yearly time series (incidents per year).
	 * The caller passes a continuous, gap-filled series that starts at the entity's
	 * first active year (its first recorded attack) and runs through the last. To
	 * keep long dormant stretches from eating the width, each run of consecutive
	 * zero years is collapsed into a single compressed "gap" node, marked with a
	 * dashed break; the timeline still begins at the first attack, but the empty
	 * spans shrink. Sibling to BarList: a single inline SVG plus a token overlay,
	 * so it reads CSS tokens directly (theme-aware for free) and renders on the
	 * server; the peak is always marked, hovering any year or gap reveals its exact
	 * figure, and a screen-reader list carries the same numbers without the visual.
	 */
	type Point = { label: string; count: number };
	type Node = { type: 'year' | 'gap'; label: string; count: number };

	let {
		points,
		format = (n: number) => String(n),
		unit = '',
		class: className = ''
	}: {
		points: Point[];
		format?: (n: number) => string;
		unit?: string;
		class?: string;
	} = $props();

	const H = 40; // viewBox height in user units
	const PAD = 4; // top/bottom breathing room so the line + peak never clip

	// Collapse maximal runs of zero-count years into one gap node so a long dormant
	// stretch becomes a single compressed step instead of a flat baseline decade.
	// The gap keeps its year range for the tooltip ("2015–2023 · 0").
	const nodes = $derived.by<Node[]>(() => {
		const out: Node[] = [];
		let i = 0;
		while (i < points.length) {
			if (points[i].count > 0) {
				out.push({ type: 'year', label: points[i].label, count: points[i].count });
				i++;
			} else {
				let j = i;
				while (j < points.length && points[j].count === 0) j++;
				const from = points[i].label;
				const to = points[j - 1].label;
				out.push({ type: 'gap', label: from === to ? from : `${from}–${to}`, count: 0 });
				i = j;
			}
		}
		return out;
	});

	const peak = $derived(Math.max(1, ...nodes.map((n) => n.count)));
	const peakIndex = $derived(nodes.reduce((best, n, i) => (n.count > nodes[best].count ? i : best), 0));

	// Nodes are laid out at equal steps: an active year and a collapsed gap each
	// own one slot, so dead time never dominates. A single node draws flat.
	const coords = $derived.by(() => {
		const n = nodes.length;
		return nodes.map((node, i) => ({
			x: n > 1 ? (i / (n - 1)) * 100 : 50,
			y: H - PAD - (node.count / peak) * (H - 2 * PAD)
		}));
	});
	const linePath = $derived(
		nodes.length === 1
			? `M 0,${coords[0].y} L 100,${coords[0].y}`
			: coords.map((c, i) => `${i === 0 ? 'M' : 'L'} ${c.x},${c.y}`).join(' ')
	);
	const areaPath = $derived(
		nodes.length === 1
			? `M 0,${coords[0].y} L 100,${coords[0].y} L 100,${H} L 0,${H} Z`
			: `${coords.map((c, i) => `${i === 0 ? 'M' : 'L'} ${c.x},${c.y}`).join(' ')} L ${coords[coords.length - 1].x},${H} L ${coords[0].x},${H} Z`
	);
	const colWidth = $derived(nodes.length > 1 ? 100 / (nodes.length - 1) : 100);
</script>

{#if nodes.length > 0}
	<figure class={className}>
		<ul class="sr-only">
			{#each nodes as node (node.label)}
				<li>{node.label}: {format(node.count)}{unit ? ` ${unit}` : ''}</li>
			{/each}
		</ul>
		<div class="relative h-24">
			<svg
				class="h-full w-full overflow-visible"
				viewBox="0 0 100 {H}"
				preserveAspectRatio="none"
				aria-hidden="true"
			>
				<path d={areaPath} fill="var(--brand)" fill-opacity="0.12" />
				<path
					d={linePath}
					fill="none"
					stroke="var(--brand)"
					stroke-width="2"
					stroke-linejoin="round"
					stroke-linecap="round"
					vector-effect="non-scaling-stroke"
				/>
			</svg>

			<!-- Per-node hover layer. Year nodes reveal a solid guide + dot; gap nodes
			     keep a faint dashed break at all times. Decorative for pointer users;
			     the sr-only list above is the accessible equivalent. -->
			<div class="absolute inset-0" aria-hidden="true">
				{#each nodes as node, i (node.label)}
					{@const yp = (coords[i].y / H) * 100}
					{@const below = yp < 42}
					{@const tx = i === 0 ? '0%' : i === nodes.length - 1 ? '-100%' : '-50%'}
					<div
						class="group/pt absolute inset-y-0"
						style="left: {coords[i].x}%; width: {colWidth}%; transform: translateX(-50%);"
					>
						{#if node.type === 'gap'}
							<div
								class="absolute inset-y-0 left-1/2 -translate-x-1/2 border-l border-dashed border-border opacity-70 transition-opacity duration-150 group-hover/pt:opacity-100"
							></div>
						{:else}
							<div
								class="absolute inset-y-0 left-1/2 w-px -translate-x-1/2 bg-foreground/15 opacity-0 transition-opacity duration-150 group-hover/pt:opacity-100"
							></div>
							<span
								class="absolute left-1/2 size-2 rounded-full bg-brand opacity-0 ring-2 ring-card transition-opacity duration-150 group-hover/pt:opacity-100"
								style="top: {yp}%; transform: translate(-50%, -50%);"
							></span>
						{/if}
						<div
							class="pointer-events-none absolute left-1/2 z-10 whitespace-nowrap rounded-md border border-border bg-popover px-2 py-1 text-[11px] leading-tight text-popover-foreground opacity-0 shadow-md transition-opacity duration-150 group-hover/pt:opacity-100"
							style="top: {node.type === 'gap' ? 100 : yp}%; transform: translate({tx}, {node.type === 'gap' ? '-50%' : below ? '8px' : 'calc(-100% - 8px)'});"
						>
							<span class="tnum font-semibold text-foreground">{node.label}</span>
							<span class="tnum text-muted-foreground">· {format(node.count)}{unit ? ` ${unit}` : ''}</span>
						</div>
					</div>
				{/each}
			</div>

			<!-- Always-on peak marker + value. -->
			<div
				class="pointer-events-none absolute -translate-x-1/2 -translate-y-1/2"
				style="left: {coords[peakIndex].x}%; top: {(coords[peakIndex].y / H) * 100}%"
			>
				<span class="block size-2 rounded-full bg-brand ring-2 ring-card"></span>
			</div>
			<span
				class="tnum pointer-events-none absolute -translate-x-1/2 -translate-y-full pb-1 text-[11px] font-semibold text-foreground"
				style="left: {coords[peakIndex].x}%; top: {(coords[peakIndex].y / H) * 100}%"
			>
				{format(nodes[peakIndex].count)}
			</span>
		</div>
		<figcaption class="mt-2 flex justify-between border-t border-border pt-2 text-[11px] text-muted-foreground">
			<span class="tnum">{nodes[0].label}</span>
			{#if nodes.length > 1}
				<span class="tnum">{nodes[nodes.length - 1].label}</span>
			{/if}
		</figcaption>
	</figure>
{:else}
	<p class="py-2 text-sm text-muted-foreground">—</p>
{/if}
