<script lang="ts">
	/** An incident reduced to a tile: its type motif, inked by evidence level. */
	import type { ClassValue } from 'svelte/elements';

	import TypeGlyph from './TypeGlyph.svelte';

	let {
		type,
		evidence,
		class: className = 'size-9'
	}: { type: string | null; evidence: string | null; class?: ClassValue } = $props();
</script>

<span class={['tile', className]} data-evidence={evidence ?? 'claimed'}>
	<TypeGlyph {type} class="w-full" />
</span>

<style>
	.tile {
		display: inline-flex;
		flex-shrink: 0;
		align-items: center;
		justify-content: center;
		border-radius: 24%;
		padding: 5px;
		background: color-mix(in oklch, var(--brand) 8%, var(--card));
		color: color-mix(in oklch, var(--brand) 62%, var(--card));
	}
	:global(.dark) .tile {
		background: color-mix(in oklch, var(--brand) 14%, var(--card));
		color: color-mix(in oklch, var(--brand) 85%, var(--card));
	}
	.tile[data-evidence='corroborated'] {
		background: color-mix(in oklch, var(--brand) 24%, var(--card));
		color: var(--brand);
	}
	:global(.dark) .tile[data-evidence='corroborated'] {
		background: color-mix(in oklch, var(--brand) 34%, var(--card));
		color: var(--brand);
	}
	.tile[data-evidence='confirmed'],
	:global(.dark) .tile[data-evidence='confirmed'] {
		background: linear-gradient(150deg, var(--hero-glow), var(--hero-deep));
		color: var(--hero-accent);
	}
	.tile[data-evidence='disputed'],
	:global(.dark) .tile[data-evidence='disputed'] {
		background: repeating-linear-gradient(135deg, color-mix(in oklch, var(--foreground) 12%, var(--card)) 0 3px, var(--card) 3px 6px);
		color: var(--muted-foreground);
	}
</style>
