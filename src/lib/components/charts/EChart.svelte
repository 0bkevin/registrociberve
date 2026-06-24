<script lang="ts">
	import * as echarts from 'echarts';
	import { onMount } from 'svelte';
	import { cn } from '$lib/utils';
	import type { ECharts, EChartsInitOpts, EChartsOption, SetOptionOpts } from 'echarts';

	type Props = {
		option: EChartsOption;
		theme?: string | object | null;
		initOptions?: EChartsInitOpts;
		setOptionOptions?: SetOptionOpts;
		autoresize?: boolean;
		class?: string;
		style?: string;
		chart?: ECharts;
	};

	let {
		option,
		theme = null,
		initOptions,
		setOptionOptions,
		autoresize = true,
		class: className = '',
		style = '',
		chart = $bindable()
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
</script>

<div bind:this={container} class={cn('h-80 w-full', className)} {style}></div>
