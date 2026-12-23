/** Draws a figure off screen, at the shared card's own size, so a phone and a desktop share the same image. */
import type { EChartsOption } from 'echarts';

import type { ChartTokens } from '$lib/components/charts/statsOptions';
import type { Lang } from '$lib/ui';

/** The live theme's tokens as plain rgb(): ECharts cannot parse oklch(). */
export function readTokens(): ChartTokens {
	const style = getComputedStyle(document.documentElement);
	const ctx = document.createElement('canvas').getContext('2d', { willReadFrequently: true });
	const read = (name: string) => {
		const raw = style.getPropertyValue(name).trim();
		if (!ctx) return raw;
		ctx.clearRect(0, 0, 1, 1);
		ctx.fillStyle = raw;
		ctx.fillRect(0, 0, 1, 1);
		const [r, g, b, a] = ctx.getImageData(0, 0, 1, 1).data;
		return a === 255 ? `rgb(${r}, ${g}, ${b})` : `rgba(${r}, ${g}, ${b}, ${(a / 255).toFixed(3)})`;
	};
	return {
		brand: read('--brand'),
		foreground: read('--foreground'),
		muted: read('--muted-foreground'),
		border: read('--border'),
		track: read('--muted'),
		card: read('--card'),
		font: "'Inter Variable', sans-serif"
	};
}

/** ECharts weighs more than the rest of the page, so it loads only when an image is asked for. */
export async function drawFigure(option: EChartsOption, lang: Lang) {
	const [echarts, spanish] = await Promise.all([import('echarts'), import('echarts/lib/i18n/langES.js')]);
	const chart = echarts.init(document.createElement('div'), null, { width: 1104, height: 370, locale: lang === 'es' ? spanish.default : 'EN' });
	try {
		chart.setOption({ ...option, animation: false });
		return chart.getDataURL({ pixelRatio: 2 });
	} finally {
		chart.dispose();
	}
}
