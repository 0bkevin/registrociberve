<script lang="ts">
	/**
	 * About / "Acerca de" — explains what the registry counts as an *incidente* and
	 * why we chose that umbrella term over "ciberataque", with the reference
	 * bibliography in APA (7th ed.). Token-only and bilingual, built on the shared
	 * shell conventions (see DESIGN.md): borders-first, single wine accent, Inter,
	 * no hardcoded hex, no colored side-stripes.
	 */
	import { getContext } from 'svelte';
	import { page } from '$app/state';
	import { ArrowUpRight, Info, Library, ShieldCheck } from '@lucide/svelte';

	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { copy, typeLabel } from '$lib/i18n';
	import { buildSeoTitle, createBreadcrumbJsonLd, localeFor } from '$lib/seo';

	const ui = getContext<UIState>(UI_CONTEXT);
	const t = $derived(copy(ui.lang));
	const seoTitle = $derived(buildSeoTitle(t.about.metaTitle));
	const aboutStructuredData = $derived(
		createBreadcrumbJsonLd(page.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: t.about.metaTitle, path: '/acerca' }
		])
	);

	// The incident-type vocabulary the registry uses, shown as the umbrella's reach.
	// Ordered most-common-first, mirroring the record (data breaches lead, then DDoS).
	const incidentTypes = [
		'data_breach',
		'ddos',
		'ransomware',
		'defacement',
		'account_takeover',
		'phishing',
		'credential_leak',
		'malware',
		'vulnerability_exploitation',
		'supply_chain',
		'service_disruption'
	];

	const standardSourceUrls = [
		'https://www.first.org/standards/frameworks/csirts/csirt_services_framework_v2.1',
		'https://csrc.nist.gov/pubs/sp/800/61/r3/final',
		'https://github.com/enisaeu/Reference-Security-Incident-Taxonomy-Task-Force',
		'https://www.cisa.gov/news-events/news/cisa-national-cyber-incident-scoring-system-nciss',
		'https://www.nist.gov/publications/nist-cybersecurity-framework-csf-20',
		'https://www.iso.org/standard/78973.html'
	];

	// event ⊃ incident ⊃ cyberattack — the middle term is the one we document.
	const ladder = $derived([
		{ ...t.about.event, current: false },
		{ ...t.about.incident, current: true },
		{ ...t.about.attack, current: false }
	]);

	const standardRows = $derived(
		t.about.standardsItems.map((item, index) => ({
			...item,
			url: standardSourceUrls[index] ?? '#'
		}))
	);

	// Reference list (APA, 7th ed.), alphabetical by author as APA requires.
	// Author / year / title / source are never translated; only the retrieval
	// connector is localized (t.about.retrieved*). `retrieved: true` flags undated
	// online sources that may change and therefore carry an access date.
	const references = [
		{
			text: 'Agrafiotis, I., Nurse, J. R. C., Goldsmith, M., Creese, S., & Upton, D. (2018). A taxonomy of cyber-harms: Defining the impacts of cyber-attacks and understanding how they propagate. Journal of Cybersecurity, 4(1), tyy006.',
			url: 'https://doi.org/10.1093/cybsec/tyy006'
		},
		{
			text: 'Cybersecurity and Infrastructure Security Agency. (n.d.-a). CISA National Cyber Incident Scoring System (NCISS).',
			url: 'https://www.cisa.gov/news-events/news/cisa-national-cyber-incident-scoring-system-nciss',
			retrieved: true
		},
		{
			text: 'Cybersecurity and Infrastructure Security Agency. (n.d.-b). Federal Incident Notification Guidelines.',
			url: 'https://www.cisa.gov/federal-incident-notification-guidelines',
			retrieved: true
		},
		{
			text: 'European Union Agency for Cybersecurity. (n.d.). Reference Security Incident Taxonomy. GitHub.',
			url: 'https://github.com/enisaeu/Reference-Security-Incident-Taxonomy-Task-Force',
			retrieved: true
		},
		{
			text: 'Forum of Incident Response and Security Teams. (n.d.). Computer Security Incident Response Team (CSIRT) Services Framework, version 2.1.',
			url: 'https://www.first.org/standards/frameworks/csirts/csirt_services_framework_v2.1',
			retrieved: true
		},
		{
			text: 'Instituto Nacional de Ciberseguridad. (n.d.). Taxonomía. INCIBE-CERT.',
			url: 'https://www.incibe.es/incibe-cert/incidentes/taxonomia',
			retrieved: true
		},
		{
			text: 'Instituto Nacional de Ciberseguridad. (2021). Glosario de términos de ciberseguridad: Una guía de aproximación para el empresario.',
			url: 'https://www.incibe.es/sites/default/files/contenidos/guias/doc/guia_glosario_ciberseguridad_2021.pdf'
		},
		{
			text: 'International Organization for Standardization & International Electrotechnical Commission. (2023). ISO/IEC 27035-1:2023 Information technology, Information security incident management, Part 1: Principles and process.',
			url: 'https://www.iso.org/standard/78973.html'
		},
		{
			text: 'National Institute of Standards and Technology. (2024). The NIST Cybersecurity Framework (CSF) 2.0. NIST Cybersecurity White Paper 29.',
			url: 'https://doi.org/10.6028/NIST.CSWP.29'
		},
		{
			text: 'National Institute of Standards and Technology. (2025). Incident Response Recommendations and Considerations for Cybersecurity Risk Management: A CSF 2.0 Community Profile. NIST Special Publication 800-61 Revision 3.',
			url: 'https://doi.org/10.6028/NIST.SP.800-61r3'
		},
		{
			text: 'National Institute of Standards and Technology. (n.d.-a). Cyber incident. In Computer Security Resource Center glossary.',
			url: 'https://csrc.nist.gov/glossary/term/cyber_incident',
			retrieved: true
		},
		{
			text: 'National Institute of Standards and Technology. (n.d.-b). Incident. In Computer Security Resource Center glossary.',
			url: 'https://csrc.nist.gov/glossary/term/incident',
			retrieved: true
		}
	];
</script>

<SeoHead
	title={seoTitle}
	description={t.about.metaDescription}
	canonicalPath="/acerca"
	locale={localeFor(ui.lang)}
	structuredData={aboutStructuredData}
/>

<main class="bg-background text-foreground">
	<!-- Header -->
	<section class="border-b border-border">
		<div class="mx-auto max-w-3xl px-6 py-14 lg:py-20">
			<div
				class="inline-flex items-center gap-2 rounded-full border border-border bg-muted/50 px-3 py-1 text-[11px] font-semibold tracking-[0.16em] text-muted-foreground uppercase"
			>
				<Info class="size-3.5 text-brand" />
				{t.about.eyebrow}
			</div>
			<h1 class="mt-5 text-4xl font-bold tracking-tight text-balance sm:text-5xl">
				{t.about.heading}
			</h1>
			<p class="mt-5 max-w-[68ch] text-lg leading-relaxed text-muted-foreground">{t.about.lede}</p>
		</div>
	</section>

	<!-- Definition -->
	<section class="border-b border-border">
		<div class="mx-auto max-w-3xl px-6 py-14">
			<h2 class="text-xl font-semibold tracking-tight">{t.about.definitionTitle}</h2>
			<p class="mt-4 max-w-[68ch] text-base leading-relaxed text-foreground/90">
				{t.about.definitionBody}
			</p>
			<div
				class="mt-6 max-w-[68ch] rounded-lg border border-border bg-muted/40 p-5 text-base leading-relaxed text-muted-foreground"
			>
				{t.about.definitionNote}
			</div>
		</div>
	</section>

	<!-- Nested terms: event ⊃ incident ⊃ cyberattack -->
	<section class="border-b border-border">
		<div class="mx-auto max-w-5xl px-6 py-14">
			<h2 class="text-xl font-semibold tracking-tight">{t.about.ladderTitle}</h2>
			<p class="mt-3 max-w-[68ch] text-base leading-relaxed text-muted-foreground">
				{t.about.ladderLede}
			</p>
			<div class="mt-8 grid gap-4 sm:grid-cols-3">
				{#each ladder as step (step.term)}
					<div
						class={[
							'rounded-xl border p-5',
							step.current ? 'border-brand bg-accent/40' : 'border-border bg-card'
						]}
					>
						<div class="flex flex-wrap items-center gap-2">
							<span
								class={[
									'text-sm font-bold tracking-tight',
									step.current ? 'text-brand' : 'text-foreground'
								]}
							>
								{step.term}
							</span>
							{#if step.current}
								<span
									class="rounded-full bg-brand/10 px-2 py-0.5 text-[10px] font-semibold tracking-wider text-brand uppercase"
								>
									{t.about.recordBadge}
								</span>
							{/if}
						</div>
						<p class="mt-2 text-sm leading-relaxed text-muted-foreground">{step.body}</p>
					</div>
				{/each}
			</div>
		</div>
	</section>

	<!-- What the registry covers -->
	<section class="border-b border-border">
		<div class="mx-auto max-w-3xl px-6 py-14">
			<h2 class="text-xl font-semibold tracking-tight">{t.about.coversTitle}</h2>
			<p class="mt-3 max-w-[68ch] text-base leading-relaxed text-muted-foreground">
				{t.about.coversLede}
			</p>
			<ul class="mt-6 flex flex-wrap gap-2">
				{#each incidentTypes as type (type)}
					<li
						class="rounded-full border border-border bg-muted/40 px-3 py-1.5 text-sm font-medium text-foreground/90"
					>
						{typeLabel(type, ui.lang)}
					</li>
				{/each}
			</ul>
			<p class="mt-6 max-w-[68ch] text-sm leading-relaxed text-muted-foreground">
				{t.about.coversNote}
			</p>
		</div>
	</section>

	<!-- Standards and data model -->
	<section class="border-b border-border">
		<div class="mx-auto max-w-5xl px-6 py-14">
			<div class="grid gap-8 lg:grid-cols-[0.72fr_1.28fr] lg:gap-12">
				<div>
					<div class="flex items-center gap-2">
						<ShieldCheck class="size-5 text-brand" />
						<h2 class="text-xl font-semibold tracking-tight">{t.about.standardsTitle}</h2>
					</div>
					<p class="mt-4 max-w-[64ch] text-base leading-relaxed text-muted-foreground">
						{t.about.standardsLede}
					</p>
					<div class="mt-6 rounded-lg border border-border bg-muted/40 p-5">
						<p class="text-sm font-semibold text-foreground">{t.about.standardsNoteTitle}</p>
						<p class="mt-2 text-sm leading-relaxed text-muted-foreground">
							{t.about.standardsNoteBody}
						</p>
					</div>
				</div>

				<div class="overflow-hidden rounded-xl border border-border bg-card">
					{#each standardRows as standard (standard.name)}
						<article class="grid gap-4 border-b border-border p-5 last:border-b-0 sm:grid-cols-[13rem_1fr]">
							<a
								href={standard.url}
								target="_blank"
								rel="noopener noreferrer"
								class="group inline-flex max-w-max items-start gap-1.5 text-sm font-semibold text-foreground transition-colors hover:text-brand"
							>
								<span>{standard.name}</span>
								<ArrowUpRight
									class="mt-0.5 size-3.5 shrink-0 text-muted-foreground transition-colors group-hover:text-brand"
								/>
							</a>
							<div class="grid gap-3">
								<div>
									<p class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">
										{t.about.standardsUseLabel}
									</p>
									<p class="mt-1 text-sm leading-relaxed text-foreground/90">{standard.use}</p>
								</div>
								<div>
									<p class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">
										{t.about.standardsAppliedLabel}
									</p>
									<p class="mt-1 text-sm leading-relaxed text-muted-foreground">{standard.applied}</p>
								</div>
							</div>
						</article>
					{/each}
				</div>
			</div>

			<div class="mt-12 border-t border-border pt-8">
				<h3 class="text-lg font-semibold tracking-tight">{t.about.standardsDataTitle}</h3>
				<p class="mt-3 max-w-[68ch] text-base leading-relaxed text-muted-foreground">
					{t.about.standardsDataLede}
				</p>
				<dl class="mt-7 grid gap-x-10 gap-y-6 sm:grid-cols-2">
					{#each t.about.standardsDataItems as item (item.label)}
						<div>
							<dt class="text-sm font-semibold text-foreground">{item.label}</dt>
							<dd class="mt-2 text-sm leading-relaxed text-muted-foreground">{item.body}</dd>
						</div>
					{/each}
				</dl>
			</div>
		</div>
	</section>

	<!-- Why "incident" and not "cyberattack" -->
	<section class="border-b border-border">
		<div class="mx-auto max-w-3xl px-6 py-14">
			<h2 class="text-xl font-semibold tracking-tight">{t.about.whyTitle}</h2>
			<p class="mt-4 max-w-[68ch] text-base leading-relaxed text-foreground/90">{t.about.whyBody}</p>
		</div>
	</section>

	<!-- References (APA 7) -->
	<section>
		<div class="mx-auto max-w-3xl px-6 py-14 lg:py-16">
			<div class="flex items-center gap-2">
				<Library class="size-5 text-brand" />
				<h2 class="text-xl font-semibold tracking-tight">{t.about.referencesTitle}</h2>
			</div>
			<p class="mt-3 max-w-[68ch] text-sm leading-relaxed text-muted-foreground">
				{t.about.referencesLede}
			</p>
			<ul class="mt-7 space-y-4">
				{#each references as ref (ref.url)}
					<li class="max-w-[74ch] pl-7 text-sm leading-relaxed text-foreground/90 [text-indent:-1.75rem]">
						{ref.text}{' '}{#if ref.retrieved}{t.about.retrievedPrefix},{' '}{t.about.retrievedFrom}{' '}{/if}<a
							href={ref.url}
							target="_blank"
							rel="noopener noreferrer"
							class="break-words text-brand underline decoration-border underline-offset-2 transition-colors hover:decoration-brand"
						>
							{ref.url}
						</a>
					</li>
				{/each}
			</ul>
		</div>
	</section>
</main>
