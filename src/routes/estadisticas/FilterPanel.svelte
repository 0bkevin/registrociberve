<script lang="ts">
	/** Every filter in one place; each change applies at once. */
	import FilterMenu from '$lib/components/registry/FilterMenu.svelte';
	import type { FacetGroup } from './facets';
	import { listOf, withList, type Selection } from './selection';

	let { groups, selection, onselect }: { groups: FacetGroup[]; selection: Selection; onselect: (selection: Selection) => void } = $props();
</script>

{#each groups as group (group.title)}
	<section>
		<h3 class="mb-2.5 text-sm font-semibold text-foreground">{group.title}</h3>
		<div class="flex flex-wrap gap-2">
			{#each group.facets as facet (facet.param)}
				<FilterMenu size="sm" label={facet.label} options={facet.options} selected={listOf(selection, facet.param)} onchange={(values) => onselect(withList(selection, facet.param, values))} />
			{/each}
		</div>
	</section>
{/each}
