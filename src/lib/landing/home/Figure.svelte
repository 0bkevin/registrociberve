<script lang="ts">
	/** A figure that rolls to its new value; retargets from wherever it is. */
	import { Tween, prefersReducedMotion } from 'svelte/motion';
	import { expoOut } from 'svelte/easing';

	let { value, format }: { value: number; format: (n: number) => string } = $props();
	// svelte-ignore state_referenced_locally
	const n = new Tween(value, { duration: 450, easing: expoOut });
	$effect(() => {
		n.set(value, prefersReducedMotion.current ? { duration: 0 } : undefined);
	});
</script>

<span class="figure-num tnum">{format(Math.round(n.current))}</span>
