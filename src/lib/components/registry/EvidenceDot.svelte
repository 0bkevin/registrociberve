<script lang="ts">
	/** One incident, or one source of ink: a dot drawn as its evidence level. */
	import type { ClassValue } from 'svelte/elements';

	let { level, class: className = 'size-2.5' }: { level: string | null | undefined; class?: ClassValue } = $props();
</script>

<i class={className} data-evidence={level ?? 'claimed'} aria-hidden="true"></i>

<style>
	i {
		display: block;
		flex-shrink: 0;
		border-radius: 50%;
		background: color-mix(in oklch, var(--brand) 12%, transparent);
		box-shadow: inset 0 0 0 1.25px color-mix(in oklch, var(--brand) 80%, transparent);
	}
	i[data-evidence='confirmed'] {
		background: var(--brand);
		box-shadow: none;
	}
	i[data-evidence='corroborated'] {
		background: color-mix(in oklch, var(--brand) 52%, var(--background));
		box-shadow: none;
	}
	i[data-evidence='disputed'] {
		background: repeating-linear-gradient(135deg, var(--muted-foreground) 0 1.5px, transparent 1.5px 3px);
		box-shadow: inset 0 0 0 1px var(--muted-foreground);
	}
</style>
