<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';

	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import type { LandingData } from '$lib/landing/types';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import HomePage from '$lib/landing/home/HomePage.svelte';
	import {
		buildSeoTitle,
		createOrganizationJsonLd,
		createRegistryDatasetJsonLd,
		createWebsiteJsonLd,
		localeFor
	} from '$lib/seo';

	let { data }: { data: LandingData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);

	const seoTitle = $derived(
		buildSeoTitle(
			lang === 'es'
				? 'RegistroCiberVE | Incidentes de ciberseguridad en Venezuela'
				: 'RegistroCiberVE | Cybersecurity incidents in Venezuela'
		)
	);
	const seoDescription = $derived(
		lang === 'es'
			? 'Consulta incidentes de ciberseguridad que afectan a Venezuela, con fechas, actores, objetivos y fuentes para revisar cada caso.'
			: 'Explore cybersecurity incidents affecting Venezuela, with dates, actors, targets, and sources for each case.'
	);
	const homeStructuredData = $derived([
		createOrganizationJsonLd(page.url.origin),
		createWebsiteJsonLd(page.url.origin, seoDescription, lang),
		createRegistryDatasetJsonLd(page.url.origin, seoDescription, lang)
	]);
</script>

<SeoHead
	title={seoTitle}
	description={seoDescription}
	canonicalPath="/"
	locale={localeFor(lang)}
	structuredData={homeStructuredData}
/>

<HomePage {data} />
