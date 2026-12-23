<script lang="ts">
	/** Who else appears in an entity's incidents, most frequent first. */
	import EntityMark from '$lib/components/EntityMark.svelte';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { localizedPath } from '$lib/seo';
	import type { Counterpart } from '$lib/server/entity-links';

	let { items, route, max = 6 }: { items: Counterpart[]; route: '/atacantes' | '/victimas'; max?: number } = $props();
	const l = useLocale();
	let expanded = $state(false);
	const folds = $derived(items.length > max + 1);
	const shown = $derived(expanded || !folds ? items : items.slice(0, max));
</script>

<ol class="space-y-0.5">
	{#each shown as item (item.id)}
		<li>
			<a
				href={localizedPath(`${route}/${encodeURIComponent(item.id)}`, l.lang)}
				class="group -mx-2 flex min-h-12 items-center gap-3 rounded-[10px] px-2 py-1.5 outline-none transition-colors duration-150 hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring"
			>
				<EntityMark name={item.name} src={item.logo} size="sm" tone={route === '/atacantes' ? 'brand' : 'neutral'} />
				<span class="min-w-0 flex-1 text-[14.5px] leading-snug font-medium text-pretty group-hover:text-brand">{item.name}</span>
				<span class="tnum text-sm font-semibold text-muted-foreground"><span class="sr-only">{l.t.entity.incidents(item.count)}</span><span aria-hidden="true">{l.fmt(item.count)}</span></span>
			</a>
		</li>
	{/each}
</ol>
{#if folds}
	<button type="button" class="tap mt-1 min-h-8 text-sm font-semibold text-brand outline-none hover:underline focus-visible:underline" aria-expanded={expanded} onclick={() => (expanded = !expanded)}>
		{expanded ? l.t.incident.showLess : l.L(`Ver los ${l.fmt(items.length)}`, `See all ${l.fmt(items.length)}`)}
	</button>
{/if}
