<script lang="ts">
	/** The rest of the organizations or actors in an incident. */
	import EntityMark from '$lib/components/EntityMark.svelte';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { localizedPath } from '$lib/seo';

	let {
		title,
		items,
		route
	}: { title: string; items: { id: string | null; name: string; note: string; logo: string | null }[]; route: '/atacantes' | '/victimas' } = $props();
	const l = useLocale();

	const MAX = 4;
	let all = $state(false);
	const folds = $derived(items.length > MAX + 1);
	const shown = $derived(all || !folds ? items : items.slice(0, MAX));
</script>

{#if items.length > 0}
	<h3 class="mt-4 text-[13px] text-muted-foreground">{title}</h3>
	<ul class="-mx-2 mt-1">
		{#each shown as item (item.id ?? item.name)}
			<li>
				<svelte:element
					this={item.id ? 'a' : 'div'}
					href={item.id ? localizedPath(`${route}/${encodeURIComponent(item.id)}`, l.lang) : undefined}
					class={['flex min-h-11 min-w-0 items-center gap-2.5 rounded-lg px-2 py-1 outline-none', item.id && 'transition-colors hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring']}
				>
					<EntityMark name={item.name} src={item.logo} size="sm" tone={route === '/atacantes' ? 'brand' : 'neutral'} />
					<span class="min-w-0 flex-1">
						<span class="line-clamp-2 text-sm leading-snug font-medium text-foreground">{item.name}</span>
						{#if item.note}<span class="block truncate text-xs text-muted-foreground">{item.note}</span>{/if}
					</span>
				</svelte:element>
			</li>
		{/each}
	</ul>
	{#if folds}
		<button type="button" class="tap mt-1 min-h-8 text-sm font-semibold text-brand outline-none hover:underline focus-visible:underline" aria-expanded={all} onclick={() => (all = !all)}>
			{all ? l.t.incident.showLess : l.L(`Ver los ${l.fmt(items.length)}`, `See all ${l.fmt(items.length)}`)}
		</button>
	{/if}
{/if}
