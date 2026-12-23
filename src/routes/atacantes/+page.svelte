<script lang="ts">
	import { page as pageState } from '$app/state';
	import { getContext } from 'svelte';

	import { ArrowRight } from '@lucide/svelte';

	import ActorCard from '$lib/components/registry/ActorCard.svelte';
	import EntityDirectory from '$lib/components/registry/EntityDirectory.svelte';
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
		{#snippet card(actor)}
			<ActorCard {actor} />
		{/snippet}
	</EntityDirectory>
</main>
