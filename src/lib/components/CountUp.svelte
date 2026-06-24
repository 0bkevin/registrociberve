<script lang="ts">
	/**
	 * A figure that tallies up from zero on first client paint, for the hero
	 * ledger: the registry counting itself, in keeping with "a record that keeps
	 * growing". Tabular figures (`.tnum` on the parent) keep the digits from
	 * reflowing as they climb.
	 *
	 * SSR, no-JS and reduced-motion all render the final value immediately, so the
	 * real number is never withheld. The brief reset-to-zero on mount is hidden
	 * under the hero's entrance fade, so the count never appears to run backwards.
	 */
	import { onMount, untrack } from 'svelte';

	let {
		value,
		format = (n: number) => String(n),
		duration = 1100,
		class: className = ''
	}: {
		value: number;
		format?: (n: number) => string;
		duration?: number;
		class?: string;
	} = $props();

	// Initial value matches SSR (the final figure), so hydration agrees and a
	// JS-less visitor still reads the true count. The figure is fixed for the
	// page's life, so we snapshot it rather than track it.
	let display = $state(untrack(() => value));

	onMount(() => {
		const target = untrack(() => value);
		if (matchMedia('(prefers-reduced-motion: reduce)').matches || target <= 0) return;

		// ease-out-expo: a fast tally that decelerates onto the exact figure.
		const ease = (t: number) => (t >= 1 ? 1 : 1 - Math.pow(2, -10 * t));
		let raf = 0;
		let start = 0;

		const tick = (now: number) => {
			start ||= now;
			const t = Math.min(1, (now - start) / duration);
			display = Math.round(target * ease(t));
			if (t < 1) raf = requestAnimationFrame(tick);
		};

		display = 0;
		raf = requestAnimationFrame(tick);
		return () => cancelAnimationFrame(raf);
	});
</script>

<span class={className}>{format(display)}</span>
