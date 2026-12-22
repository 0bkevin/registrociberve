<script lang="ts">
	/**
	 * Production homepage built on the Crónica visual direction:
	 * one continuous left thread from the wine hero's dots through the dot
	 * story, totals, the turn since 2024, what is at stake, actors, repeat
	 * targets, institutional silence and the latest entries. Two full-width wine
	 * bands bring the hero's field back at the page's two main findings.
	 */
	import Navbar from '$lib/components/Navbar.svelte';
	import Footer from '$lib/components/Footer.svelte';
	import type { LandingData } from '$lib/landing/types';
	import Story from './Story.svelte';
	import Totals from './Totals.svelte';
	import Shift from './Shift.svelte';
	import Stakes from './Stakes.svelte';
	import ActorsAndTargets from './ActorsAndTargets.svelte';
	import Repeats from './Repeats.svelte';
	import Silence from './Silence.svelte';
	import Recent from './Recent.svelte';

	let { data }: { data: LandingData } = $props();
</script>

<div class="home bg-background text-foreground">
	<Navbar overHero />

	<main class="pb-24 sm:pb-32">
		<Story {data}>
			<Totals {data} />
			<Shift {data} />
			<Stakes {data} />
			<ActorsAndTargets {data} />
			<Repeats {data} />
			<Silence {data} />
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
		--pin: 0px;
	}
	:global(html[data-nav='shown']) .home {
		--pin: 3.5rem;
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
			--rail-x: 0.6rem;
			--rail-w: clamp(7.5rem, 9.5vw, 8.75rem);
		}
	}
</style>
