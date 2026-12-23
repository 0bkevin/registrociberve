<script lang="ts">
	/** An evidence level's letter on its own ink, the key to every cover. */
	import type { ClassValue } from 'svelte/elements';

	import { evidenceLevelLetter } from '$lib/i18n';

	let { level, class: className = 'size-[2.1rem] text-[13px]' }: { level: string; class?: ClassValue } = $props();
</script>

<span class={['swatch', className]} data-level={level} aria-hidden="true">{evidenceLevelLetter(level)}</span>

<style>
	.swatch {
		display: flex;
		flex-shrink: 0;
		align-items: center;
		justify-content: center;
		border: 1px solid color-mix(in oklch, var(--brand) 35%, transparent);
		border-radius: 24%;
		font-weight: 700;
		color: var(--brand);
	}
	.swatch[data-level='confirmed'] {
		border-color: transparent;
		background: linear-gradient(150deg, var(--hero-glow), var(--hero-deep));
		color: var(--hero-foreground);
	}
	/* On the wine itself the ink turns around, or it would vanish. */
	:global(.wine-field) .swatch[data-level='confirmed'] {
		background: var(--primary);
		color: var(--primary-foreground);
	}
	.swatch[data-level='corroborated'] {
		border-color: transparent;
		background: color-mix(in oklch, var(--brand) 26%, var(--card));
		color: var(--foreground);
	}
	.swatch[data-level='claimed'] {
		border-style: dashed;
	}
	.swatch[data-level='disputed'] {
		border-color: var(--border);
		background: repeating-linear-gradient(135deg, color-mix(in oklch, var(--foreground) 12%, var(--card)) 0 4px, var(--card) 4px 8px);
		color: var(--foreground);
	}
</style>
