<script lang="ts">
	import * as echarts from 'echarts';
	import { onMount } from 'svelte';
	import { cn } from '$lib/utils';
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

	let container: HTMLDivElement;
	let resizeObserver: ResizeObserver | undefined;

	onMount(() => {
		chart = echarts.init(container, theme, {
			renderer: 'canvas',
			...initOptions
		});

		if (autoresize) {
			resizeObserver = new ResizeObserver(() => chart?.resize());
			resizeObserver.observe(container);
		}

		return () => {
			resizeObserver?.disconnect();
			chart?.dispose();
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

<div bind:this={container} class={cn('h-80 w-full', onpointclick && 'cursor-pointer', className)} {style}></div>
