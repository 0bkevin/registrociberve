<script lang="ts">
	/**
	 * The landing's signature data instrument: a bespoke SVG area stream of the
	 * registry accreting month by month. Monochrome wine over neutrals (per the
	 * design system), with year ticks, a peak marker, and a hover readout. The
	 * draw-in is enhancement only and collapses under prefers-reduced-motion; the
	 * container reserves its height so first paint never shifts the page.
	 */
	import { onMount } from 'svelte';

	import { monthLabel } from '$lib/i18n';
	import type { Lang } from '$lib/ui';

	type Point = { year: number; month: number; count: number };

	let {
		series,
		lang,
		ariaLabel,
		height = 240,
		class: className = ''
	}: {
		series: Point[];
		lang: Lang;
		ariaLabel: string;
		height?: number;
		class?: string;
	} = $props();

	const PAD = { top: 22, right: 16, bottom: 26, left: 16 };
	const innerH = $derived(height - PAD.top - PAD.bottom);

	let container: HTMLDivElement;
	let width = $state(0);
	let shown = $state(false);
	let hover = $state<number | null>(null);

	// Domain: if a single month is a wild outlier (e.g. a one-off bulk dump), clip
	// it against the top of the axis and label its true value, so the ordinary
	// monthly cadence below it stays legible instead of being flattened to nothing.
	const counts = $derived(series.map((d) => d.count));
	const rawMax = $derived(Math.max(1, ...counts));
	const secondMax = $derived([...counts].sort((a, b) => b - a).find((v) => v < rawMax) ?? rawMax);
	const domainMax = $derived(
		rawMax > 2.5 * secondMax && secondMax > 0 ? Math.max(secondMax * 1.25, 1) : rawMax
	);
	const innerW = $derived(Math.max(0, width - PAD.left - PAD.right));
	const baseY = $derived(PAD.top + innerH);

	const pts = $derived(
		series.map((d, i) => ({
			...d,
			x: PAD.left + (series.length <= 1 ? innerW / 2 : (i / (series.length - 1)) * innerW),
			y: PAD.top + innerH - (Math.min(d.count, domainMax) / domainMax) * innerH,
			clipped: d.count > domainMax
		}))
	);

	const linePath = $derived(
		pts.map((p, i) => `${i ? 'L' : 'M'}${p.x.toFixed(2)} ${p.y.toFixed(2)}`).join(' ')
	);
	const areaPath = $derived(
		pts.length
			? `${linePath} L${pts[pts.length - 1].x.toFixed(2)} ${baseY.toFixed(2)} L${pts[0].x.toFixed(
					2
				)} ${baseY.toFixed(2)} Z`
			: ''
	);

	const peakIdx = $derived(
		series.length ? series.reduce((best, d, i) => (d.count > series[best].count ? i : best), 0) : 0
	);

	const yearTicks = $derived.by(() => {
		const seen = new Set<number>();
		const ticks: { x: number; year: number }[] = [];
		for (const p of pts) {
			if (!seen.has(p.year)) {
				seen.add(p.year);
				ticks.push({ x: p.x, year: p.year });
			}
		}
		return ticks;
	});

	const active = $derived(hover != null && pts[hover] ? pts[hover] : null);
	const tipLeft = $derived(active ? Math.min(width - 52, Math.max(52, active.x)) : 0);

	function onMove(e: PointerEvent) {
		if (!series.length || innerW <= 0) return;
		const rect = container.getBoundingClientRect();
		const rel = e.clientX - rect.left - PAD.left;
		const i = Math.round((rel / innerW) * (series.length - 1));
		hover = Math.min(series.length - 1, Math.max(0, i));
	}

	onMount(() => {
		const io = new IntersectionObserver(
			(entries) => {
				if (entries[0]?.isIntersecting) {
					shown = true;
					io.disconnect();
				}
			},
			{ threshold: 0.2 }
		);
		if (container) io.observe(container);
		return () => io.disconnect();
	});
</script>

<figure class={className} role="img" aria-label={ariaLabel}>
	<!-- The pointer readout is a progressive enhancement; the series is already
	     described by the figure's role/aria-label and the peak caption below. -->
	<!-- svelte-ignore a11y_no_static_element_interactions -->
	<div
		bind:this={container}
		bind:clientWidth={width}
		class="relative"
		style="height: {height}px"
		onpointermove={onMove}
		onpointerleave={() => (hover = null)}
	>
		{#if width > 0 && pts.length}
			<svg
				{width}
				{height}
				viewBox="0 0 {width} {height}"
				class="block"
				xmlns="http://www.w3.org/2000/svg"
			>
				<defs>
					<linearGradient id="record-fill" x1="0" y1="0" x2="0" y2="1">
						<stop offset="0%" stop-color="var(--brand)" stop-opacity="0.28" />
						<stop offset="100%" stop-color="var(--brand)" stop-opacity="0.02" />
					</linearGradient>
				</defs>

				<line
					x1={PAD.left}
					y1={baseY}
					x2={width - PAD.right}
					y2={baseY}
					stroke="var(--border)"
					stroke-width="1"
				/>

				<path d={areaPath} fill="url(#record-fill)" class="area" class:shown />

				<path
					d={linePath}
					fill="none"
					stroke="var(--brand)"
					stroke-width="2"
					stroke-linejoin="round"
					stroke-linecap="round"
					pathLength="1"
					class="line"
					class:shown
				/>

				{#if pts[peakIdx]}
					<circle cx={pts[peakIdx].x} cy={pts[peakIdx].y} r="3.5" fill="var(--brand)" />
				{/if}

				<!-- The live edge: the most recent month, marked as the record's
				     growing front. A soft halo and a solid dot; static, so it reads as
				     a position, not an alarm. -->
				{#if pts.length}
					{@const now = pts[pts.length - 1]}
					<circle cx={now.x} cy={now.y} r="7" fill="var(--brand)" opacity="0.16" class="nowhalo" class:shown />
					<circle cx={now.x} cy={now.y} r="3.25" fill="var(--brand)" class="nowdot" class:shown />
				{/if}

				{#each pts as p (p.year * 12 + p.month)}
					{#if p.clipped}
						<text x={p.x} y={PAD.top - 7} text-anchor="middle" class="outlier tnum">{p.count}</text>
					{/if}
				{/each}

				{#if active}
					<line
						x1={active.x}
						y1={PAD.top - 4}
						x2={active.x}
						y2={baseY}
						stroke="var(--brand)"
						stroke-width="1"
						stroke-dasharray="3 3"
						opacity="0.5"
					/>
					<circle
						cx={active.x}
						cy={active.y}
						r="4"
						fill="var(--background)"
						stroke="var(--brand)"
						stroke-width="2"
					/>
				{/if}

				{#each yearTicks as tick (tick.year)}
					<text x={tick.x} y={height - 7} text-anchor="middle" class="tick tnum">{tick.year}</text>
				{/each}
			</svg>

			{#if active}
				<div class="readout tnum" style="left: {tipLeft}px; top: {Math.max(0, active.y)}px">
					<span class="font-semibold text-foreground">{active.count}</span>
					<span class="text-muted-foreground">{monthLabel(active.year, active.month, lang)}</span>
				</div>
			{/if}
		{/if}
	</div>
</figure>

<style>
	.tick {
		fill: var(--muted-foreground);
		font-size: 11px;
	}

	.outlier {
		fill: var(--brand);
		font-size: 11px;
		font-weight: 600;
	}

	.area {
		opacity: 0;
		transition: opacity 900ms ease-out;
	}
	.area.shown {
		opacity: 1;
	}

	.line {
		stroke-dasharray: 1;
		stroke-dashoffset: 1;
	}
	.line.shown {
		stroke-dashoffset: 0;
		transition: stroke-dashoffset 1100ms cubic-bezier(0.22, 1, 0.36, 1);
	}

	/* The live-edge marker arrives once the line has drawn to it. */
	.nowhalo,
	.nowdot {
		opacity: 0;
		transition: opacity 500ms ease-out 950ms;
	}
	.nowhalo.shown {
		opacity: 0.16;
	}
	.nowdot.shown {
		opacity: 1;
	}

	.readout {
		position: absolute;
		transform: translate(-50%, calc(-100% - 12px));
		pointer-events: none;
		display: flex;
		align-items: baseline;
		gap: 0.4rem;
		white-space: nowrap;
		border: 1px solid var(--border);
		background: var(--popover);
		border-radius: calc(var(--radius) * 0.8);
		padding: 0.2rem 0.5rem;
		font-size: 0.8rem;
		box-shadow: 0 6px 20px oklch(0 0 0 / 0.14);
	}

	@media (prefers-reduced-motion: reduce) {
		.area {
			opacity: 1;
			transition: none;
		}
		.line {
			stroke-dashoffset: 0;
			transition: none;
		}
		.nowhalo {
			opacity: 0.16;
			transition: none;
		}
		.nowdot {
			opacity: 1;
			transition: none;
		}
	}
</style>
