import { describe, expect, test } from 'bun:test';
import { formatNumber } from '$lib/i18n';
import { boxplot, type ChartTokens } from './statsOptions';

const tokens: ChartTokens = {
	brand: 'rgb(128, 32, 48)', foreground: 'rgb(32, 24, 24)', muted: 'rgb(96, 88, 88)',
	border: 'rgb(192, 184, 184)', track: 'rgb(240, 232, 232)', card: 'rgb(248, 240, 240)',
	popover: 'rgb(248, 240, 240)', popoverFg: 'rgb(32, 24, 24)', ramp: [], font: 'sans-serif'
};

describe('disclosure-delay chart localization', () => {
	for (const lang of ['es', 'en'] as const) {
		test(`uses ${lang} for tooltip text and numeric axes`, () => {
			const option = boxplot(['DDoS'], [[1000, 1500, 2500, 3500, 4000]], tokens, n => formatNumber(n, lang), lang);
			const tooltip = option.tooltip as { formatter: (event: unknown) => string };
			// ECharts prepends the category index to the five-number summary.
			const text = tooltip.formatter({ seriesType: 'boxplot', name: 'DDoS', value: [0, 1000, 1500, 2500, 3500, 4000] });
			expect(text).toContain(lang === 'es' ? 'mediana <b>2.500</b>' : 'median <b>2,500</b>');
			expect(text).toContain(lang === 'es' ? 'mín–máx 1.000–4.000' : 'min–max 1,000–4,000');
			const axis = option.xAxis as { axisLabel: { formatter: (value: number) => string } };
			expect(axis.axisLabel.formatter(12345)).toBe(lang === 'es' ? '12.345' : '12,345');
		});
	}
});
