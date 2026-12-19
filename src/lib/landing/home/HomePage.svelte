<script lang="ts">
	/**
	 * Production homepage built on the Crónica visual direction:
	 * One continuous left thread from the wine hero's dot spine through the
	 * interactive 360-dot story, record totals, 2024 → 2025–2026 shift & stakes,
	 * actors & repeat victimization, transparency gap, and latest entries.
	 */
	import Navbar from '$lib/components/Navbar.svelte';
	import Footer from '$lib/components/Footer.svelte';
	import type { LandingData } from '$lib/landing/types';
	import Story from './Story.svelte';
	import Totals from './Totals.svelte';
	import ShiftAndStakes from './ShiftAndStakes.svelte';
	import ActorsAndTargets from './ActorsAndTargets.svelte';
	import Transparency from './Transparency.svelte';
	import Recent from './Recent.svelte';

	let { data }: { data: LandingData } = $props();
</script>

<div class="home bg-background text-foreground">
	<Navbar overHero />

	<main class="pb-24 sm:pb-32">
		<Story {data}>
			<Totals {data} />
			<ShiftAndStakes {data} />
			<ActorsAndTargets {data} />
			<Transparency {data} />
			<Recent {data} />
		</Story>
	</main>

	<Footer />
</div>

<style>
	.home {
		--top: 5.5rem;
		--bottom: 2rem;
		--px: 1.25rem;
		--rail-x: 0.45rem;
		--rail-w: 1.75rem;
	}
	@media (min-width: 640px) {
		.home {
			--px: 1.5rem;
		}
	}
	@media (min-width: 768px) {
		.home {
			--top: 6rem;
			--bottom: 2.5rem;
			--len: calc(100svh - var(--top) - var(--bottom));
			--fs: calc(var(--len) * 0.2185);
			--thick: calc(var(--fs) * 0.86);
			--gap-h: clamp(2rem, 5vw, 5.5rem);
			--rail-x: calc(var(--thick) / 2);
			--rail-w: calc(var(--thick) + var(--gap-h));
		}
	}
</style>
