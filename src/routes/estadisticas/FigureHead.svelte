<script lang="ts">
	/** A figure's title, what it says, how to read it when that needs telling, and its actions. */
	import type { Snippet } from 'svelte';

	let { title, finding = '', note = '', actions }: { title: string; finding?: string; note?: string; actions?: Snippet } = $props();
</script>

<div class="flex items-start justify-between gap-3">
	<div class="min-w-0">
		<h3 class="text-[17px] leading-snug font-bold tracking-[-0.02em] text-balance text-foreground">{title}</h3>
		{#if finding}<p class="mt-1.5 max-w-[68ch] text-[15px] leading-normal text-pretty text-foreground/85">{finding}</p>{/if}
		{#if note}<p class="mt-1.5 max-w-[78ch] text-[13px] leading-relaxed text-pretty text-muted-foreground">{note}</p>{/if}
	</div>
	{#if actions}<div class="-mt-1.5 -mr-2 flex shrink-0 items-center">{@render actions()}</div>{/if}
</div>
