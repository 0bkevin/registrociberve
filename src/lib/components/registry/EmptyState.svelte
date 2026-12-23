<script lang="ts">
	import type { Snippet } from 'svelte';
	import TypeGlyph from './TypeGlyph.svelte';

	let { title, children }: { title: string; children?: Snippet } = $props();
</script>

<div class="flex flex-col items-center rounded-2xl border border-dashed border-border px-6 py-16 text-center sm:py-20">
	<TypeGlyph type="undetermined" class="w-20 text-brand/60" />
	<p class="mt-7 text-xl font-bold tracking-[-0.025em] text-foreground">{title}</p>
	{#if children}<div class="mt-6 flex flex-wrap justify-center gap-2">{@render children()}</div>{/if}
</div>
