<script lang="ts">
	import type { Snippet } from 'svelte';

	let { id, title, aside, children }: { id?: string; title: string; aside?: Snippet; children: Snippet } = $props();
</script>

<section {id} class="scroll-mt-24">
	<div class="mb-6 flex flex-wrap items-end justify-between gap-x-6 gap-y-2 sm:mb-7">
		<h2 class="text-[1.625rem] leading-[1.1] font-bold tracking-[-0.035em] text-foreground sm:text-[2rem]">{title}</h2>
		{@render aside?.()}
	</div>
	{@render children()}
</section>
