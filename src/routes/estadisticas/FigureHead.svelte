<script lang="ts">
	/** A figure's title, its caveat when it has one, and its actions. */
	import type { Snippet } from 'svelte';

	let { title, note = '', actions, children }: { title: string; note?: string; actions?: Snippet; children?: Snippet } = $props();
</script>

<div class="flex items-start justify-between gap-3">
	<div class="min-w-0">
		<h3 class="text-[17px] leading-snug font-bold tracking-[-0.02em] text-balance text-foreground">{title}</h3>
		{#if note}<p class="mt-1.5 max-w-[78ch] text-[13px] leading-relaxed text-pretty text-muted-foreground">{note}</p>{/if}
		{@render children?.()}
	</div>
	{#if actions}<div class="-mt-1.5 -mr-2 flex shrink-0 items-center">{@render actions()}</div>{/if}
</div>
