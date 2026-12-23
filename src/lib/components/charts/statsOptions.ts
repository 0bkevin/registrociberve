/**
 * The figures as ECharts options, drawn off screen for the shared image. The
 * page itself draws them in HTML. Colors arrive as resolved token strings.
 */
import type { EChartsOption } from 'echarts';

export type ChartTokens = {
	brand: string;
	foreground: string;
	muted: string;
	border: string;
	track: string;
	card: string;
	font: string;
};

export type ChartFilterMeta = {
	range?: { from: string; to: string };
	filters?: { param: string; values: string[] }[];
};

export type Row = { label: string; value: number; filter?: ChartFilterMeta };
/** One series of a stacked or grouped chart, with a value per category. */
export type Series = { name: string; color: string; values: number[] };

const label = (t: ChartTokens, size: number, color = t.foreground) => ({ color, fontFamily: t.font, fontSize: size });

/** Ranked bars: names on the left, the value at the end of each bar. `max` sets a whole other than the largest row. */
export function horizontalBar(rows: Row[], t: ChartTokens, fmt: (n: number) => string, max: number | 'dataMax' = 'dataMax'): EChartsOption {
	const data = [...rows].reverse(); // ECharts draws a category axis bottom-up
	return {
		grid: { left: 2, right: 60, top: 4, bottom: 2, containLabel: true },
		xAxis: { type: 'value', show: false, max },
		yAxis: {
			type: 'category',
			data: data.map((r) => r.label),
			axisLine: { show: false },
			axisTick: { show: false },
			axisLabel: { ...label(t, 15), width: 380, overflow: 'break', interval: 0 }
		},
		series: [
			{
				type: 'bar',
				data: data.map((r) => r.value),
				barWidth: '58%',
				barMaxWidth: 28,
				itemStyle: { color: t.brand, borderRadius: [0, 4, 4, 0] },
				showBackground: true,
				backgroundStyle: { color: t.track, borderRadius: [0, 4, 4, 0] },
				label: { show: true, position: 'right', ...label(t, 15), fontWeight: 700, formatter: (p) => fmt(Number(p.value)) }
			}
		]
	};
}

/** Several series over the same categories: stacked by default, side by side when `grouped`. */
export function stackedBars(
	categories: string[],
	series: Series[],
	t: ChartTokens,
	fmt: (n: number) => string,
	{ horizontal = false, grouped = false, max }: { horizontal?: boolean; grouped?: boolean; max?: number } = {}
): EChartsOption {
	const names = {
		type: 'category' as const,
		inverse: horizontal,
		data: categories,
		axisLine: { lineStyle: { color: t.border } },
		axisTick: { show: false },
		axisLabel: { ...label(t, horizontal ? 15 : 13, horizontal ? t.foreground : t.muted), ...(horizontal ? { width: 380, overflow: 'break' as const, interval: 0 } : {}) }
	};
	const values = { type: 'value' as const, max, splitLine: { lineStyle: { color: t.border } }, axisLabel: { ...label(t, 12, t.muted), formatter: fmt } };
	return {
		grid: { left: 2, right: 12, top: 40, bottom: 2, containLabel: true },
		legend: { top: 0, left: 0, icon: 'circle', itemWidth: 10, itemHeight: 10, itemGap: 22, textStyle: label(t, 14), data: series.map((s) => s.name) },
		xAxis: horizontal ? values : names,
		yAxis: horizontal ? names : values,
		series: series.map((s) => ({
			type: 'bar',
			name: s.name,
			data: s.values,
			stack: grouped ? undefined : 'all',
			barMaxWidth: grouped ? 14 : 36,
			itemStyle: { color: s.color, borderColor: t.card, borderWidth: grouped ? 0 : 1 }
		}))
	};
}

/** Shares through the years, one line per series, named at its end. */
export function shareLines(years: number[], series: Series[], t: ChartTokens): EChartsOption {
	return {
		grid: { left: 2, right: 240, top: 12, bottom: 2, containLabel: true },
		xAxis: {
			type: 'value',
			min: years[0],
			max: years[years.length - 1],
			interval: 1,
			splitLine: { show: false },
			axisLine: { lineStyle: { color: t.border } },
			axisLabel: { ...label(t, 13, t.muted), formatter: (year: number) => String(year) }
		},
		yAxis: { type: 'value', min: 0, max: 100, interval: 50, splitLine: { lineStyle: { color: t.border } }, axisLabel: { ...label(t, 12, t.muted), formatter: '{value}%' } },
		series: series.map((s) => ({
			type: 'line',
			data: s.values.map((value, i) => [years[i], value]),
			symbol: 'circle',
			symbolSize: 7,
			lineStyle: { color: s.color, width: 3 },
			itemStyle: { color: s.color },
			endLabel: { show: true, distance: 10, ...label(t, 14, s.color), formatter: `${s.name} ${s.values[s.values.length - 1]}%` },
			labelLayout: { moveOverlap: 'shiftY' }
		}))
	};
}

/** Bands between columns of nodes; each node arrives with its name and color. */
export function bandsBetween(
	nodes: { name: string; label: string; color: string }[],
	links: { source: string; target: string; value: number; color: string }[],
	t: ChartTokens
): EChartsOption {
	return {
		series: [
			{
				type: 'sankey',
				data: nodes.map((n) => ({ name: n.name, itemStyle: { color: n.color, borderWidth: 0 } })),
				links: links.map(({ color, ...link }) => ({ ...link, lineStyle: { color, opacity: 0.32, curveness: 0.5 } })),
				top: 4,
				bottom: 4,
				left: 0,
				right: 230,
				nodeWidth: 9,
				nodeGap: 9,
				// Keeps the order and the colors the page gives them.
				layoutIterations: 0,
				label: { ...label(t, 13), textBorderColor: t.card, textBorderWidth: 3, formatter: ({ name }) => nodes.find((n) => n.name === name)?.label ?? String(name) }
			}
		]
	};
}

/** A token partly dissolved into another; both already resolved to rgb(). */
export function mix(a: string, b: string, share: number) {
	const read = (color: string) => (color.match(/\d+\.?\d*/g) ?? []).slice(0, 3).map(Number);
	const [from, to] = [read(a), read(b)];
	return `rgb(${from.map((n, i) => Math.round(n + ((to[i] ?? n) - n) * share)).join(', ')})`;
}
