<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';

	import ChipList from '$lib/components/ChipList.svelte';
	import ExpandableText from '$lib/components/ExpandableText.svelte';
	import ActivityMatrix, { worthCharting } from '$lib/components/registry/ActivityMatrix.svelte';
	import CounterpartList from '$lib/components/registry/CounterpartList.svelte';
	import EntityFacts from '$lib/components/registry/EntityFacts.svelte';
	import { ListFilters } from '$lib/components/registry/filters.svelte';
	import LinkedIncidents, { LINKED_FACETS, LINKED_SORTS } from '$lib/components/registry/LinkedIncidents.svelte';
	import RecordHero from '$lib/components/registry/RecordHero.svelte';
	import RecordSection from '$lib/components/registry/RecordSection.svelte';
	import type { IncidentCardData } from '$lib/components/registry/types';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { copy } from '$lib/i18n';
	import {
		buildSeoTitle,
		compactText,
		createBreadcrumbJsonLd,
		localeFor,
		localizedPath,
		localizedUrl,
		schemaLanguageFor,
		type JsonLd
	} from '$lib/seo';

	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));
	const c = $derived(t.campaigns);

	const campaign = $derived(data.record.campaign);
	const summary = $derived(data.record.summary);
	const incidents = $derived(data.record.incidents);
	const hasUntranslatedIncidents = $derived(
		lang === 'en' && incidents.some((incident) => incident.title_untranslated || incident.description_untranslated)
	);

	const filters = new ListFilters(LINKED_FACETS, LINKED_SORTS);
	const cards = $derived(
		incidents.map(
			(i): IncidentCardData => ({
				id: i.id,
				title: i.title,
				description: i.short_description,
				untranslated: { title: i.title_untranslated, description: i.description_untranslated },
				type: i.incident_type,
				evidence: i.evidence_level,
				date: i.incident_date,
				sources: i.source_count,
				victim: { name: i.victim_name, logo: i.victim_logo_path, sector: i.victim_sector, more: i.victim_count - 1 },
				actor: { name: i.attacker_name, logo: i.attacker_logo_path, more: i.attacker_count - 1 }
			})
		)
	);

	const canonicalPath = $derived(`/campanas/${encodeURIComponent(campaign.id)}`);
	const seoTitle = $derived(buildSeoTitle(compactText(campaign.name, c.kicker, 78)));
	const seoDescription = $derived(
		compactText(campaign.description, c.detailDescription(campaign.name, summary.incident_count))
	);
	const structuredData = $derived.by<JsonLd[]>(() => [
		createBreadcrumbJsonLd(page.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: c.title, path: '/campanas' },
			{ name: campaign.name, path: canonicalPath }
		]),
		{
			'@type': 'Thing',
			'@id': `${localizedUrl(canonicalPath, page.url.origin, lang)}#entity`,
			name: campaign.name,
			alternateName: campaign.aliases,
			description: seoDescription,
			url: localizedUrl(canonicalPath, page.url.origin, lang),
			inLanguage: schemaLanguageFor(lang)
		}
	]);
</script>

<SeoHead
	title={seoTitle}
	description={seoDescription}
	{canonicalPath}
	type="article"
	locale={localeFor(lang)}
	{structuredData}
/>

<main class="bg-background pb-24 text-foreground">
	<RecordHero tone="confirmed" back={{ href: localizedPath('/campanas', lang), label: c.back }}>
		<p class="text-sm font-semibold text-brand">{c.kicker}</p>
		<h1 class="mt-2 max-w-[24ch] text-[clamp(1.35rem,0.5rem+4.5vw,3.5rem)] leading-[1.05] font-bold tracking-[-0.045em] text-balance [overflow-wrap:anywhere]">{campaign.name}</h1>
		<ExpandableText
			text={campaign.description}
			lines={6}
			moreLabel={t.incident.showMore}
			lessLabel={t.incident.showLess}
			class="mt-5 max-w-[68ch] text-base leading-relaxed text-pretty text-muted-foreground sm:text-lg"
		/>
		{#if campaign.aliases.length > 0}
			<div class="mt-6">
				<p class="mb-2.5 text-sm text-muted-foreground">{t.incident.aliases}</p>
				<ChipList items={campaign.aliases} max={6} chipClass="max-w-full rounded-full bg-muted px-3 py-1.5 text-[13px] font-medium [overflow-wrap:anywhere]" moreLabel={t.incident.showMore} lessLabel={t.incident.showLess} />
			</div>
		{/if}
		<EntityFacts incidents={cards} counterpart={{ label: t.nav.targets, count: data.targets.length }} />
	</RecordHero>

	<div class="mx-auto max-w-6xl space-y-16 px-5 pt-12 sm:space-y-20 sm:px-6 sm:pt-16">
		{#if worthCharting(cards)}
			<RecordSection title={lang === 'es' ? 'Actividad' : 'Activity'}>
				<ActivityMatrix incidents={cards} types={filters.list('type')} years={filters.list('year')} ontype={(v) => filters.toggle('type', v)} onyear={(v) => filters.toggle('year', v)} />
			</RecordSection>
		{/if}
		{#if data.actors.length || data.targets.length}
			<div class="grid gap-14 md:grid-cols-2 md:gap-16">
				{#if data.actors.length}<RecordSection title={t.nav.actors}><CounterpartList items={data.actors} route="/atacantes" /></RecordSection>{/if}
				{#if data.targets.length}<RecordSection title={t.nav.targets}><CounterpartList items={data.targets} route="/victimas" /></RecordSection>{/if}
			</div>
		{/if}
		<div>
			{#if hasUntranslatedIncidents}
				<p class="mb-6 max-w-prose text-sm leading-relaxed text-muted-foreground">
					Incident titles and summaries below are shown in their original Spanish where an English translation is not yet archived.
				</p>
			{/if}
			<LinkedIncidents incidents={cards} {filters} />
		</div>
	</div>
</main>
