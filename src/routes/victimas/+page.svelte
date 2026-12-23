<script lang="ts">
	import { page as pageState } from '$app/state';
	import { getContext } from 'svelte';

	import EntityDirectory from '$lib/components/registry/EntityDirectory.svelte';
	import TargetCard from '$lib/components/registry/TargetCard.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { flowNameOf } from '$lib/landing/helpers';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { copy, orgTypeLabel, sectorLabel } from '$lib/i18n';
	import { buildSeoTitle, createBreadcrumbJsonLd, createItemListJsonLd, localeFor } from '$lib/seo';

	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));
	const e = $derived(t.entity);
	const seoTitle = $derived(buildSeoTitle(e.victimsMetaTitle));
	const victimsStructuredData = $derived([
		createBreadcrumbJsonLd(pageState.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: t.nav.targets, path: '/victimas' }
		]),
		createItemListJsonLd(
			pageState.url.origin,
			data.victims.slice(0, 30).map((victim) => ({
				name: victim.name ?? t.recent.unknownTarget,
				path: `/victimas/${encodeURIComponent(victim.id)}`,
				description: [victim.domain, victim.sector ? sectorLabel(victim.sector, lang) : null]
					.filter(Boolean)
					.join(' · ')
			}))
		)
	]);
</script>

<SeoHead
	title={seoTitle}
	description={e.victimsMetaDescription}
	canonicalPath="/victimas"
	locale={localeFor(lang)}
	structuredData={victimsStructuredData}
/>

<main class="bg-background pb-24 text-foreground">
	<EntityDirectory
		title={t.nav.targets}
		items={data.victims}
		searchLabel={e.searchVictims}
		searchText={(v) => [v.name, v.domain, v.sector && sectorLabel(v.sector, lang), v.industry, v.organization_type && orgTypeLabel(v.organization_type, lang)]}
		facet={{ key: 'sector', title: e.sectorFacet, of: (v) => v.sector, label: (v) => sectorLabel(v, lang), short: (v) => flowNameOf('sector', v, lang) }}
		count={e.victimsCount}
		emptyTitle={e.emptyVictims}
	>
		{#snippet card(target)}
			<TargetCard {target} />
		{/snippet}
	</EntityDirectory>
</main>
