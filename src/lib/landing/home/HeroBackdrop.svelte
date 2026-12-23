<script lang="ts">
	/** The wine field's material: two slow glows, a vignette and fine grain. */
	import type { Snippet } from 'svelte';
	let { children }: { children?: Snippet } = $props();
</script>

<div class="pointer-events-none absolute inset-0 -z-10" aria-hidden="true">
	<div
		class="hero-drift-a absolute -top-1/4 -right-1/6 h-[54rem] w-[54rem] rounded-full opacity-60 blur-3xl"
		style="background: radial-gradient(circle, var(--hero-glow), transparent 62%)"
	></div>
	<div
		class="hero-drift-b absolute -bottom-1/3 left-0 h-[44rem] w-[44rem] rounded-full opacity-40 blur-3xl"
		style="background: radial-gradient(circle, var(--hero-deep), transparent 66%)"
	></div>
	{@render children?.()}
	<div class="hero-vignette absolute inset-0"></div>
	<div class="hero-grain absolute inset-0"></div>
</div>
