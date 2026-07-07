/**
 * Unified ECharts option builders for the statistics page. One visual language
 * across every chart: monochrome vinotinto + a tinted neutral ramp (DESIGN.md),
 * Inter, hairline axes, no gridline clutter, a token-styled tooltip. Colors are
 * passed in as resolved CSS-token strings so charts follow the live theme.
 */
import type { EChartsOption } from 'echarts';

export type ChartTokens = {
	brand: string;
	foreground: string;
	muted: string;
	border: string;
	track: string;
	card: string;
	popover: string;
	popoverFg: string;
	ramp: string[];
	font: string;
};

export type ChartFilterMeta = {
	range?: { from: string; to: string };
	filters?: { param: string; values: string[] }[];
};

export type ChartDataPoint<T> = {
	name?: string;
	value: T;
	filter?: ChartFilterMeta;
};

export type ThemeRiverPoint = [string, number, string];

export type Row = { label: string; value: number; filter?: ChartFilterMeta };
export type SparklineTooltip = {
	labels?: string[];
	metricLabel?: string;
	fmt?: (n: number) => string;
	filters?: ChartFilterMeta[];
};

const tooltip = (t: ChartTokens, trigger: 'item' | 'axis' = 'item') => ({
	trigger,
	confine: true,
	backgroundColor: t.popover,
	borderColor: t.border,
	borderWidth: 1,
	padding: [6, 10] as [number, number],
	textStyle: { color: t.popoverFg, fontFamily: t.font, fontSize: 12 },
	extraCssText: 'border-radius:8px;box-shadow:0 8px 24px oklch(0 0 0 / 0.14);'
});

/** Horizontal bars: the workhorse for rankings. Value labels sit at the bar end. */
export function horizontalBar(
	rows: Row[],
	t: ChartTokens,
	fmt: (n: number) => string = (n) => String(n)
): EChartsOption {
	const data = [...rows].reverse(); // ECharts category axis renders bottom-up
	return {
		animationDuration: 500,
		grid: { left: 2, right: 44, top: 4, bottom: 2, containLabel: true },
		tooltip: {
			...tooltip(t, 'axis'),
			// Foreground-tinted wash: --muted is too close to the page background
			// to read as a hover band in either theme.
			axisPointer: { type: 'shadow', shadowStyle: { color: t.foreground, opacity: 0.08 } },
			formatter: (p: unknown) => {
				const arr = p as { name: string; value: number }[];
				const it = arr[0];
				return `${it.name}<br/><b>${fmt(it.value)}</b>`;
			}
		},
		xAxis: { type: 'value', show: false, max: 'dataMax' },
		yAxis: {
			type: 'category',
			data: data.map((r) => r.label),
			axisLine: { show: false },
			axisTick: { show: false },
			axisLabel: { color: t.foreground, fontFamily: t.font, fontSize: 13, width: 150, overflow: 'truncate' }
		},
		series: [
			{
				type: 'bar',
				cursor: 'pointer',
				data: data.map((r) => ({ value: r.value, filter: r.filter })),
				barWidth: '60%',
				// Thin marks even when the canvas is tall and rows are few (the
				// expanded modal): never let a bar grow into a slab.
				barMaxWidth: 36,
				itemStyle: { color: t.brand, borderRadius: [0, 4, 4, 0] },
				// Explicit lift toward the ink: the hovered bar darkens on light,
				// brightens on dark, instead of relying on zrender's default lift.
				emphasis: { itemStyle: { color: mix(toRgb(t.brand), toRgb(t.foreground), 0.16) } },
				showBackground: true,
				backgroundStyle: { color: t.track, borderRadius: [0, 4, 4, 0] },
				label: {
					show: true,
					position: 'right',
					color: t.muted,
					fontFamily: t.font,
					fontSize: 12,
					fontWeight: 600,
					// eslint-disable-next-line @typescript-eslint/no-explicit-any
					formatter: (p: any) => fmt(p.value)
				}
			}
		]
	};
}

/** Donut: for a categorical composition (org type, actor type, severity). */
export function donut(
	rows: Row[],
	t: ChartTokens,
	fmt: (n: number) => string = (n) => String(n)
): EChartsOption {
	return {
		animationDuration: 600,
		tooltip: {
			...tooltip(t, 'item'),
			formatter: (p: unknown) => {
				const it = p as { name: string; value: number; percent: number };
				return `${it.name}<br/><b>${fmt(it.value)}</b> · ${it.percent}%`;
			}
		},
		legend: {
			type: 'scroll',
			bottom: 0,
			icon: 'circle',
			itemWidth: 8,
			itemHeight: 8,
			textStyle: { color: t.muted, fontFamily: t.font, fontSize: 12 }
		},
		series: [
			{
				type: 'pie',
				cursor: 'pointer',
				radius: ['56%', '82%'],
				center: ['50%', '44%'],
				avoidLabelOverlap: true,
				label: { show: false },
				labelLine: { show: false },
				itemStyle: { borderColor: t.card, borderWidth: 2 },
				data: rows.map((r, i) => ({
					name: r.label,
					value: r.value,
					filter: r.filter,
					itemStyle: { color: t.ramp[i % t.ramp.length] }
				}))
			}
		]
	};
}

/** Area line: the activity-over-time stream. */
export function area(
	points: { label: string; value: number; filter?: ChartFilterMeta }[],
	t: ChartTokens,
	fmt: (n: number) => string = (n) => String(n)
): EChartsOption {
	return {
		animationDuration: 700,
		grid: { left: 2, right: 10, top: 16, bottom: 2, containLabel: true },
		tooltip: {
			...tooltip(t, 'axis'),
			axisPointer: { type: 'line', lineStyle: { color: t.brand, type: 'dashed', opacity: 0.5 } },
			formatter: (p: unknown) => {
				const arr = p as { name: string; value: number }[];
				const it = arr[0];
				return `${it.name}<br/><b>${fmt(it.value)}</b>`;
			}
		},
		xAxis: {
			type: 'category',
			data: points.map((p) => p.label),
			boundaryGap: false,
			axisLine: { lineStyle: { color: t.border } },
			axisTick: { show: false },
			axisLabel: { color: t.muted, fontFamily: t.font, fontSize: 11, interval: 'auto', hideOverlap: true }
		},
		yAxis: {
			type: 'value',
			splitLine: { lineStyle: { color: t.track } },
			axisLabel: { color: t.muted, fontFamily: t.font, fontSize: 11 }
		},
		series: [
			{
				type: 'line',
				cursor: 'pointer',
				data: points.map((p) => ({ value: p.value, filter: p.filter })),
				smooth: false,
				symbol: 'circle',
				symbolSize: 6,
				showSymbol: false,
				lineStyle: { color: t.brand, width: 2 },
				itemStyle: { color: t.brand },
				areaStyle: { color: t.brand, opacity: 0.14 }
			}
		]
	};
}

/**
 * ThemeRiver (streamgraph): category composition over time. Bands are coloured
 * from the brand ramp (no rainbow), so it stays inside the monochrome system.
 * `points` are [date 'YYYY-MM-DD', value, category] triples.
 */
export function themeRiver(
	points: ThemeRiverPoint[],
	categories: string[],
	t: ChartTokens,
	fmt: (n: number) => string = (n) => String(n)
): EChartsOption {
	return {
		animationDuration: 700,
		color: categories.map((_, i) => t.ramp[i % t.ramp.length]),
		tooltip: {
			...tooltip(t, 'axis'),
			axisPointer: { type: 'line', lineStyle: { color: t.border, opacity: 0.8 } },
			// eslint-disable-next-line @typescript-eslint/no-explicit-any
			formatter: (p: any) => {
				const arr = (Array.isArray(p) ? p : [p]).filter((it) => it.value?.[1] > 0);
				if (!arr.length) return '';
				const date = String(arr[0].value[0]).slice(0, 7);
				const rows = arr
					.sort((a, b) => b.value[1] - a.value[1])
					.map((it) => `${it.marker}${it.value[2]} <b>${fmt(it.value[1])}</b>`)
					.join('<br/>');
				return `${date}<br/>${rows}`;
			}
		},
		legend: {
			data: categories,
			// Scroll instead of wrapping: a wrapped second legend row collides
			// with the time-axis labels on narrow viewports.
			type: 'scroll',
			bottom: 0,
			icon: 'circle',
			itemWidth: 8,
			itemHeight: 8,
			textStyle: { color: t.muted, fontFamily: t.font, fontSize: 12 },
			pageIconColor: t.foreground,
			pageIconInactiveColor: t.border,
			pageTextStyle: { color: t.muted, fontFamily: t.font, fontSize: 11 }
		},
		singleAxis: {
			type: 'time',
			top: 8,
			bottom: 42,
			axisLine: { lineStyle: { color: t.border } },
			axisTick: { show: false },
			splitLine: { show: false },
			axisLabel: { color: t.muted, fontFamily: t.font, fontSize: 11, hideOverlap: true }
		},
		series: [
			{
				type: 'themeRiver',
				cursor: 'pointer',
				data: points,
				label: { show: false },
				emphasis: { itemStyle: { shadowBlur: 0, shadowColor: 'transparent' } }
			}
		]
	};
}

/**
 * Sankey: multi-stage flow (actor type → sector → incident type). Nodes carry
 * their own brand-ramp colour per stage; links inherit a faint wine tint.
 */
export function sankey(
	nodes: { name: string; displayName?: string; itemStyle?: { color: string }; filter?: ChartFilterMeta }[],
	links: {
		source: string;
		target: string;
		value: number;
		filter?: ChartFilterMeta;
		sourceLabel?: string;
		targetLabel?: string;
	}[],
	t: ChartTokens,
	fmt: (n: number) => string = (n) => String(n)
): EChartsOption {
	return {
		animationDuration: 600,
		tooltip: {
			...tooltip(t, 'item'),
			// eslint-disable-next-line @typescript-eslint/no-explicit-any
			formatter: (p: any) =>
				p.dataType === 'edge'
					? `${p.data.sourceLabel ?? p.data.source} → ${p.data.targetLabel ?? p.data.target}<br/><b>${fmt(p.data.value)}</b>`
					: `${p.data.displayName ?? p.name}`
		},
		series: [
			{
				type: 'sankey',
				data: nodes,
				links,
				top: 6,
				bottom: 6,
				left: 4,
				right: 10,
				nodeWidth: 10,
				nodeGap: 10,
				cursor: 'pointer',
				emphasis: { focus: 'adjacency' },
				lineStyle: { color: 'source', opacity: 0.32, curveness: 0.5 },
				label: {
					color: t.foreground,
					fontFamily: t.font,
					fontSize: 11,
					// Labels sit on top of flow ribbons; a card-tone outline keeps
					// them legible whatever tint runs underneath.
					textBorderColor: t.card,
					textBorderWidth: 2,
					// eslint-disable-next-line @typescript-eslint/no-explicit-any
					formatter: (p: any) => p.data.displayName ?? p.name
				},
				itemStyle: { color: t.brand, borderWidth: 0 }
			}
		]
	};
}

/**
 * Boxplot: distribution per category (e.g. reporting delay by incident type).
 * Vertical, monochrome: hollow wine boxes, neutral whiskers. `data` items are
 * the 5-number summary [min, Q1, median, Q3, max], aligned to `categories`.
 */
export function boxplot(
	categories: string[],
	data: (number[] | ChartDataPoint<number[]>)[],
	t: ChartTokens,
	fmt: (n: number) => string = (n) => String(n)
): EChartsOption {
	return {
		animationDuration: 500,
		grid: { left: 2, right: 10, top: 12, bottom: 64, containLabel: true },
		tooltip: {
			...tooltip(t, 'item'),
			// eslint-disable-next-line @typescript-eslint/no-explicit-any
			formatter: (p: any) => {
				if (p.seriesType !== 'boxplot') return '';
				const v = (p.value as number[]).slice(-5);
				return `${p.name}<br/>mediana <b>${fmt(v[2])}</b><br/>Q1–Q3 ${fmt(v[1])}–${fmt(v[3])}<br/>mín–máx ${fmt(v[0])}–${fmt(v[4])}`;
			}
		},
		xAxis: {
			type: 'category',
			data: categories,
			axisLine: { lineStyle: { color: t.border } },
			axisTick: { show: false },
			axisLabel: { color: t.muted, fontFamily: t.font, fontSize: 11, interval: 0, rotate: 30 }
		},
		yAxis: {
			type: 'value',
			splitLine: { lineStyle: { color: t.track } },
			axisLabel: { color: t.muted, fontFamily: t.font, fontSize: 11 }
		},
		series: [
			{
				type: 'boxplot',
				cursor: 'pointer',
				data,
				itemStyle: { color: t.card, borderColor: t.brand, borderWidth: 1.5 },
				emphasis: { itemStyle: { borderColor: t.brand, borderWidth: 2 } }
			}
		]
	};
}

/** Sparkline: a compact KPI trend line. Axes stay hidden, but hover reveals the month value. */
export function sparkline(values: number[], t: ChartTokens, tip: SparklineTooltip = {}): EChartsOption {
	const labels = tip.labels?.length === values.length ? tip.labels : values.map((_, i) => String(i + 1));
	const fmt = tip.fmt ?? ((n: number) => String(n));
	return {
		animation: false,
		grid: { left: 1, right: 1, top: 3, bottom: 1 },
		tooltip: {
			...tooltip(t, 'axis'),
			appendToBody: true,
			confine: false,
			padding: [7, 10],
			axisPointer: { type: 'line', lineStyle: { color: t.brand, opacity: 0.5 } },
			extraCssText:
				'border-radius:8px;box-shadow:0 8px 24px oklch(0 0 0 / 0.14);min-width:190px;max-width:260px;white-space:nowrap;pointer-events:none;',
			// eslint-disable-next-line @typescript-eslint/no-explicit-any
			position: (point: number[], _params: unknown, _dom: unknown, _rect: unknown, size: any) => {
				const gap = 12;
				const [x, y] = point;
				const [contentW] = size.contentSize as [number, number];
				const [viewW, viewH] = size.viewSize as [number, number];
				const left = x + gap + contentW <= viewW ? x + gap : Math.max(0, x - contentW - gap);
				return [left, viewH + gap];
			},
			// eslint-disable-next-line @typescript-eslint/no-explicit-any
			formatter: (p: any) => {
				const item = Array.isArray(p) ? p[0] : p;
				const label = tip.metricLabel ? `${tip.metricLabel} · ${item.name}` : item.name;
				return `<span style="display:flex;align-items:baseline;justify-content:space-between;gap:16px;"><span style="overflow:hidden;text-overflow:ellipsis;">${label}</span><b>${fmt(Number(item.value ?? 0))}</b></span>`;
			}
		},
		xAxis: { type: 'category', show: false, boundaryGap: false, data: labels },
		yAxis: { type: 'value', show: false, min: 0 },
		series: [
			{
				type: 'line',
				cursor: 'pointer',
				data: values.map((value, i) => ({ value, filter: tip.filters?.[i] })),
				smooth: false,
				symbol: 'circle',
				symbolSize: 5,
				showSymbol: false,
				lineStyle: { color: t.brand, width: 1.5 },
				itemStyle: { color: t.brand },
				areaStyle: { color: t.brand, opacity: 0.1 }
			}
		]
	};
}

// Parse 'rgb(r,g,b)' / 'rgba(r,g,b,a)' into [r,g,b].
function toRgb(str: string): [number, number, number] {
	const m = str.match(/\d+\.?\d*/g);
	if (!m || m.length < 3) return [128, 128, 128];
	return [Number(m[0]), Number(m[1]), Number(m[2])];
}
function mix(a: [number, number, number], b: [number, number, number], p: number) {
	const r = Math.round(a[0] + (b[0] - a[0]) * p);
	const g = Math.round(a[1] + (b[1] - a[1]) * p);
	const bl = Math.round(a[2] + (b[2] - a[2]) * p);
	return `rgb(${r}, ${g}, ${bl})`;
}

/** Heatmap: a relationship matrix (sector × type …). Cells coloured by intensity. */
export function heatmap(
	xLabels: string[],
	yLabels: string[],
	cells: { x: number; y: number; value: number }[],
	max: number,
	t: ChartTokens
): EChartsOption {
	const track = toRgb(t.track);
	const brand = toRgb(t.brand);
	return {
		animationDuration: 500,
		grid: { left: 2, right: 8, top: 6, bottom: 2, containLabel: true },
		tooltip: {
			...tooltip(t, 'item'),
			formatter: (p: unknown) => {
				const it = p as { value: [number, number, number] };
				return `${xLabels[it.value[0]]} · ${yLabels[it.value[1]]}<br/><b>${it.value[2]}</b>`;
			}
		},
		xAxis: {
			type: 'category',
			data: xLabels,
			splitArea: { show: false },
			axisLine: { show: false },
			axisTick: { show: false },
			axisLabel: { color: t.muted, fontFamily: t.font, fontSize: 11, interval: 0, rotate: 30 }
		},
		yAxis: {
			type: 'category',
			data: yLabels,
			splitArea: { show: false },
			axisLine: { show: false },
			axisTick: { show: false },
			axisLabel: { color: t.foreground, fontFamily: t.font, fontSize: 12, width: 130, overflow: 'truncate' }
		},
		visualMap: {
			type: 'continuous',
			min: 0,
			max: max || 1,
			show: false,
			inRange: { color: [mix(track, brand, 0.06), t.brand] }
		},
		series: [
			{
				type: 'heatmap',
				cursor: 'pointer',
				data: cells.map((c) => [c.x, c.y, c.value]),
				label: { show: false },
				itemStyle: { borderColor: t.card, borderWidth: 3, borderRadius: 4 }
			}
		]
	};
}
