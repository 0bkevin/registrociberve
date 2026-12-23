<script lang="ts">
	import type { Snippet } from 'svelte';

	let {
		id,
		title,
		quiet = false,
		aside,
		children
	}: { id?: string; title: string; /** The first part of a record: on a phone the bar right above it says its name. */ quiet?: boolean; aside?: Snippet; children: Snippet } = $props();
</script>

<section {id} class="scroll-mt-24">
	<div class={['mb-4 flex flex-wrap items-end justify-between gap-x-6 gap-y-2 sm:mb-7', quiet && 'max-sm:sr-only']}>
		<h2 class="text-[1.375rem] leading-[1.15] font-bold tracking-[-0.035em] text-foreground sm:text-[2rem]">{title}</h2>
		{@render aside?.()}
	</div>
	{@render children()}
</section>
