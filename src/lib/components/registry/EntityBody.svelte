<script lang="ts">
	/** Under an entity's hero: its incidents, and beside them who else is in them and what is known of it. */
	import type { Snippet } from 'svelte';

	import LinkedIncidents, { type LinkedFilters } from './LinkedIncidents.svelte';
	import type { IncidentCardData } from './types';

	let {
		incidents,
		filters,
		omit,
		bare = false,
		report,
		children
	}: { /** Nothing to put beside the incidents. */ bare?: boolean; incidents: IncidentCardData[]; filters: LinkedFilters; omit: 'actor' | 'victim'; report: Snippet; children: Snippet } = $props();
</script>

<div class={['body mx-auto max-w-6xl px-5 pt-10 sm:px-6 sm:pt-14', bare && 'bare']}>
	<div class="min-w-0"><LinkedIncidents {incidents} {filters} {omit} /></div>
	<aside class="aside">
		{@render children()}
		<div>{@render report()}</div>
	</aside>
</div>

<style>
	.body {
		display: grid;
		gap: 3.5rem;
	}
	.aside {
		display: grid;
		min-width: 0;
		align-content: start;
		gap: 2.5rem;
	}
	@media (min-width: 640px) and (max-width: 1023px) {
		.aside {
			grid-template-columns: repeat(2, minmax(0, 1fr));
			gap: 2.5rem 3rem;
		}
	}
	.bare {
		gap: 1.5rem;
	}
	@media (min-width: 1024px) {
		.body:not(.bare) {
			grid-template-columns: minmax(0, 1fr) 17.5rem;
			gap: 4rem;
		}
		/* Lines up with the first control or card, past the list's own title. */
		.aside {
			padding-top: 0.35rem;
		}
	}
</style>
