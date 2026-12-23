<script lang="ts">
	import { page as pageState } from '$app/state';
	import { getContext } from 'svelte';

	import { ArrowRight } from '@lucide/svelte';

	import ActorCard from '$lib/components/registry/ActorCard.svelte';
	import ActorSkyline from '$lib/components/registry/ActorSkyline.svelte';
	import EntityDirectory from '$lib/components/registry/EntityDirectory.svelte';
	import YearAxis from '$lib/components/registry/YearAxis.svelte';
	import { textLink } from '$lib/landing/helpers';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { actorTypeLabel, copy } from '$lib/i18n';
	import { buildSeoTitle, createBreadcrumbJsonLd, createItemListJsonLd, localeFor, localizedPath } from '$lib/seo';

	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));
	const e = $derived(t.entity);
	/** One axis for every actor, or their activity could not be compared. */
	const years = $derived.by(() => {
		const known = data.attackers.flatMap((actor) => actor.marks.map((mark) => Number(mark.date?.slice(0, 4)))).filter(Boolean);
		const from = Math.min(...known);
		return known.length ? Array.from({ length: Math.max(...known) - from + 1 }, (_, i) => from + i) : [];
	});
	const seoTitle = $derived(buildSeoTitle(e.actorsMetaTitle));
	const attackersStructuredData = $derived([
		createBreadcrumbJsonLd(pageState.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: t.nav.actors, path: '/atacantes' }
		]),
		createItemListJsonLd(
			pageState.url.origin,
			data.attackers.slice(0, 30).map((attacker) => ({
				name: attacker.name ?? t.recent.unknownActor,
				path: `/atacantes/${encodeURIComponent(attacker.id)}`,
				description: attacker.summary ?? actorTypeLabel(attacker.actor_type, lang)
			}))
		)
	]);
</script>

<SeoHead
	title={seoTitle}
	description={e.actorsMetaDescription}
	canonicalPath="/atacantes"
	locale={localeFor(lang)}
	structuredData={attackersStructuredData}
/>

<main class="bg-background pb-24 text-foreground">
	<EntityDirectory
		title={t.nav.actors}
		items={data.attackers}
		searchLabel={e.searchActors}
		searchText={(a) => [a.name, ...a.aliases, actorTypeLabel(a.actor_type, lang), a.summary, a.malware_family, a.attack_vector]}
		facet={{ key: 'kind', title: e.actorTypeFacet, of: (a) => a.actor_type, label: (v) => actorTypeLabel(v, lang) }}
		count={e.actorsCount}
		emptyTitle={e.emptyActors}
	>
		{#snippet aside()}
			<a href={localizedPath('/campanas', lang)} class={textLink}>
				{t.campaigns.title}
				<ArrowRight class="size-4 transition-transform duration-150 group-hover:translate-x-0.5" aria-hidden="true" />
			</a>
		{/snippet}
		{#snippet figure(shown)}
			<ActorSkyline actors={data.attackers} {shown} />
		{/snippet}
		{#snippet head()}
			<div class="sticky top-(--nav) z-10 transition-[top] duration-300 ease-[var(--ease-out)] motion-reduce:transition-none hidden h-9 grid-cols-[2.75rem_13rem_minmax(0,1fr)_9.5rem_7.25rem] items-center gap-x-4 border-b border-border bg-background lg:grid">
				<span class="col-span-2"></span>
				<YearAxis {years} />
			</div>
		{/snippet}
		{#snippet card(actor)}
			<ActorCard {actor} {years} />
		{/snippet}
	</EntityDirectory>
</main>
