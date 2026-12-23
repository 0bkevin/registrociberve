<script lang="ts">
	/** The opening of every directory: one large title on the site's container. */
	import type { Snippet } from 'svelte';

	let {
		title,
		lead = '',
		aside,
		children
	}: { title: string; lead?: string; aside?: Snippet; children?: Snippet } = $props();
</script>

<header class="mx-auto max-w-6xl px-5 pt-10 sm:px-6 sm:pt-16">
	<div class="flex flex-wrap items-end justify-between gap-x-8 gap-y-5">
		<h1 class="title">{title}</h1>
		{#if aside}<div class="flex shrink-0 flex-wrap items-center gap-2 sm:pb-1.5">{@render aside()}</div>{/if}
	</div>
	{#if lead}<p class="mt-4 max-w-[62ch] text-[15px] leading-relaxed text-pretty text-muted-foreground sm:text-base">{lead}</p>{/if}
	{@render children?.()}
</header>

<style>
	.title {
		font-size: clamp(2.35rem, 5.4vw, 4rem);
		font-weight: 700;
		line-height: 1;
		letter-spacing: -0.045em;
		text-wrap: balance;
	}
</style>
