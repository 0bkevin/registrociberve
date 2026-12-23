<script lang="ts">
	import * as echarts from 'echarts';
	import spanishLocale from 'echarts/lib/i18n/langES.js';
	import { cn } from '$lib/utils';
	import type { Lang } from '$lib/ui';
	import type { ECharts, EChartsInitOpts, EChartsOption, SetOptionOpts } from 'echarts';

	export type EChartClickEvent = {
		data?: unknown;
		dataIndex?: number;
		dataType?: string;
		name?: string;
		seriesIndex?: number;
		seriesType?: string;
		value?: unknown;
	};

	type Props = {
		option: EChartsOption;
		lang: Lang;
		/** What the canvas shows, for readers who cannot see it. */
		label?: string;
		theme?: string | object | null;
		initOptions?: EChartsInitOpts;
		setOptionOptions?: SetOptionOpts;
		autoresize?: boolean;
		class?: string;
		style?: string;
		chart?: ECharts;
		pointFilters?: unknown[];
		onpointclick?: (event: EChartClickEvent) => void;
	};

	let {
		option,
		lang,
		label,
		theme = null,
		initOptions,
		setOptionOptions,
		autoresize = true,
		class: className = '',
		style = '',
		chart = $bindable(),
		pointFilters,
		onpointclick
	}: Props = $props();

	let container = $state<HTMLDivElement>();

	$effect(() => {
		if (!container) return;
		// ECharts reads its locale at initialization, including time-axis labels.
		// Recreate the instance when the selected language changes.
		const instance = echarts.init(container, theme, {
			renderer: 'canvas',
			...initOptions,
			locale: lang === 'es' ? spanishLocale : 'EN'
		});
		chart = instance;

		let resizeObserver: ResizeObserver | undefined;
		if (autoresize) {
			resizeObserver = new ResizeObserver(() => instance.resize());
			resizeObserver.observe(container);
		}

		return () => {
			resizeObserver?.disconnect();
			instance.dispose();
			chart = undefined;
		};
	});

	$effect(() => {
		chart?.setOption(option, setOptionOptions);
	});

	$effect(() => {
		if (!chart || !onpointclick) return;
		const handler = (event: EChartClickEvent) => {
			const filter = typeof event.dataIndex === 'number' ? pointFilters?.[event.dataIndex] : undefined;
			onpointclick(filter ? { ...event, data: { filter } } : event);
		};
		chart.on('click', handler);
		return () => chart?.off('click', handler);
	});
</script>

<div bind:this={container} role={label ? 'img' : undefined} aria-label={label} class={cn('h-80 w-full', onpointclick && 'cursor-pointer', className)} {style}></div>
