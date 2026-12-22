<script lang="ts">
	import { getContext } from 'svelte';
	import { page } from '$app/state';

	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { ATTACK_NOTICE, DATA_LICENSE } from '$lib/data-license';
	import { copy } from '$lib/i18n';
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

	const sectionNumber = (index: number) => String(index + 1).padStart(2, '0');
	const primarySection = $derived(t.about.sections[0]);
	const remainingSections = $derived(t.about.sections.slice(1));

	const outline = $derived([
		...(primarySection ? [{ id: primarySection.id, title: primarySection.title }] : []),
		{ id: 'summary', title: t.about.summaryTitle },
		...remainingSections.map((section) => ({ id: section.id, title: section.title })),
		{ id: 'model', title: t.about.methodologyTitle },
		{ id: 'categories', title: t.about.categoryGuideTitle },
		{ id: 'evidence-levels', title: t.about.evidenceGuideTitle },
		{ id: 'limits', title: t.about.limitationsTitle },
		{ id: 'exports', title: t.about.exportsTitle },
		{ id: 'references', title: t.about.referencesTitle },
		{ id: 'author', title: t.about.authorTitle }
	]);

	const references = [
		{
			id: 'agrafiotis-2018',
			text: 'Agrafiotis, I., Nurse, J. R. C., Goldsmith, M., Creese, S., & Upton, D. (2018). A taxonomy of cyber-harms: Defining the impacts of cyber-attacks and understanding how they propagate. Journal of Cybersecurity, 4(1), tyy006.',
			url: 'https://doi.org/10.1093/cybsec/tyy006'
		},
		{
			id: 'cisa-nciss',
			text: 'Cybersecurity and Infrastructure Security Agency. (n.d.). CISA National Cyber Incident Scoring System (NCISS).',
			url: 'https://www.cisa.gov/news-events/news/cisa-national-cyber-incident-scoring-system-nciss',
			retrieved: true
		},
		{
			id: 'ccn-guia-nacional',
			text: 'Consejo Nacional de Ciberseguridad. (2020). Guía nacional de notificación y gestión de ciberincidentes. Instituto Nacional de Ciberseguridad (INCIBE).',
			url: 'https://www.incibe.es/sites/default/files/contenidos/guias/doc/guia_nacional_notificacion_gestion_ciberincidentes.pdf'
		},
		{
			id: 'cyberpeace-methodology',
			text: 'CyberPeace Institute. (n.d.). Data and methodology. Cyber Attacks in Times of Conflict Platform.',
			url: 'https://cyberconflicts.protect.ngo/faq/data-and-methodology'
		},
		{
			id: 'eu-nis2',
			text: 'European Parliament & Council of the European Union. (2022). Directive (EU) 2022/2555 on measures for a high common level of cybersecurity across the Union (NIS 2 Directive). Official Journal of the European Union, L 333.',
			url: 'https://eur-lex.europa.eu/eli/dir/2022/2555/oj'
		},
		{
			id: 'enisa-rsit',
			text: 'European Union Agency for Cybersecurity. (n.d.). Reference Security Incident Taxonomy. GitHub.',
			url: 'https://github.com/enisaeu/Reference-Security-Incident-Taxonomy-Task-Force',
			retrieved: true
		},
		{
			id: 'first-csirt',
			text: 'Forum of Incident Response and Security Teams. (n.d.). Computer Security Incident Response Team (CSIRT) Services Framework, version 2.1.',
			url: 'https://www.first.org/standards/frameworks/csirts/csirt_services_framework_v2.1',
			retrieved: true
		},
		{
			id: 'iso-27035',
			text: 'International Organization for Standardization & International Electrotechnical Commission. (2023). ISO/IEC 27035-1:2023 Information technology, Information security incident management, Part 1: Principles and process.',
			url: 'https://www.iso.org/standard/78973.html'
		},
		{
			id: 'mitre-attack',
			text: 'MITRE Corporation. (2026). MITRE ATT&CK Enterprise (Version 20.1).',
			url: 'https://attack.mitre.org/'
		},
		{
			id: 'nist-csf',
			text: 'Pascoe, C., Quinn, S., & Scarfone, K. (2024). The NIST Cybersecurity Framework (CSF) 2.0. National Institute of Standards and Technology.',
			url: 'https://doi.org/10.6028/NIST.CSWP.29'
		},
		{
			id: 'nist-800-61',
			text: 'Nelson, A., Rekhi, S., Souppaya, M., & Scarfone, K. (2025). Incident Response Recommendations and Considerations for Cybersecurity Risk Management: A CSF 2.0 Community Profile. National Institute of Standards and Technology.',
			url: 'https://doi.org/10.6028/NIST.SP.800-61r3'
		},
		{
			id: 'nist-cyber-incident',
			text: 'National Institute of Standards and Technology. (n.d.-a). Cyber incident. In Computer Security Resource Center glossary.',
			url: 'https://csrc.nist.gov/glossary/term/cyber_incident',
			retrieved: true
		},
		{
			id: 'nist-incident',
			text: 'National Institute of Standards and Technology. (n.d.-b). Incident. In Computer Security Resource Center glossary.',
			url: 'https://csrc.nist.gov/glossary/term/incident',
			retrieved: true
		},
		{
			id: 'oasis-stix',
			text: 'OASIS. (2021). STIX Version 2.1 (OASIS Standard).',
			url: 'https://docs.oasis-open.org/cti/stix/v2.1/os/stix-v2.1-os.html'
		},
		{
			id: 'veris',
			text: 'VERIS Community. (2025). Vocabulary for Event Recording and Incident Sharing (VERIS) (Version 1.4.0). GitHub.',
			url: 'https://github.com/vz-risk/veris'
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
	<section class="border-b border-border">
		<div class="mx-auto grid max-w-6xl gap-8 px-6 py-12 lg:grid-cols-[12rem_minmax(0,48rem)] lg:gap-14 lg:py-16">
			<div class="text-xs leading-relaxed text-muted-foreground">
				<p>
					<span>{t.about.updatedLabel}</span>
					<span aria-hidden="true"> · </span>
					<span>{t.about.updatedDate}</span>
				</p>
			</div>
			<header class="min-w-0">
				<h1 class="text-4xl leading-tight font-semibold tracking-tight text-balance sm:text-5xl">
					{t.about.heading}
				</h1>
				<p class="mt-6 max-w-[68ch] text-lg leading-relaxed text-muted-foreground">{t.about.lede}</p>
			</header>
		</div>
	</section>

	<div class="mx-auto grid min-w-0 max-w-6xl gap-8 px-6 lg:grid-cols-[12rem_minmax(0,48rem)] lg:gap-14">
		<nav class="hidden py-12 lg:block" aria-label={t.about.tocTitle}>
			<div class="sticky top-24">
				<p class="text-xs font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.about.tocTitle}</p>
				<ol class="mt-5 space-y-3">
					{#each outline as item, index (item.id)}
						<li>
							<a
								href={`#${item.id}`}
								class="group flex gap-3 text-sm leading-snug text-muted-foreground transition-colors hover:text-foreground"
							>
								<span class="font-mono text-xs text-muted-foreground/70">{sectionNumber(index)}</span>
								<span>{item.title}</span>
							</a>
						</li>
					{/each}
				</ol>
			</div>
		</nav>

		<article class="min-w-0 py-12">
			{#if primarySection}
				<section id={primarySection.id} class="scroll-mt-24 border-b border-border pb-10">
					<p class="font-mono text-xs text-brand">{sectionNumber(0)}</p>
					<h2 class="mt-2 text-2xl font-semibold tracking-tight">{primarySection.title}</h2>
					<div class="mt-5 space-y-4">
						{#each primarySection.paragraphs as paragraph}
							<p class="text-base leading-relaxed text-foreground/90">{paragraph}</p>
						{/each}
					</div>
				</section>
			{/if}

			<section id="summary" class="scroll-mt-24 border-b border-border pb-10">
				<p class="font-mono text-xs text-brand">{sectionNumber(primarySection ? 1 : 0)}</p>
				<h2 class="mt-2 text-2xl font-semibold tracking-tight">{t.about.summaryTitle}</h2>
				<div class="mt-5 space-y-4">
					{#each t.about.summaryParagraphs as paragraph}
						<p class="text-base leading-relaxed text-foreground/90">{paragraph}</p>
					{/each}
				</div>
			</section>

			{#each remainingSections as reportSection, index (reportSection.id)}
				<section id={reportSection.id} class="scroll-mt-24 border-b border-border py-10">
					<p class="font-mono text-xs text-brand">{sectionNumber(index + (primarySection ? 2 : 1))}</p>
					<h2 class="mt-2 text-2xl font-semibold tracking-tight">{reportSection.title}</h2>
					<div class="mt-5 space-y-4">
						{#each reportSection.paragraphs as paragraph}
							<p class="text-base leading-relaxed text-foreground/90">{paragraph}</p>
						{/each}
					</div>
				</section>
			{/each}

			<section id="model" class="scroll-mt-24 border-b border-border py-10">
				<p class="font-mono text-xs text-brand">{sectionNumber(t.about.sections.length + 1)}</p>
				<h2 class="mt-2 text-2xl font-semibold tracking-tight">{t.about.methodologyTitle}</h2>
				<p class="mt-5 text-base leading-relaxed text-muted-foreground">{t.about.methodologyLede}</p>

				<div class="mt-7 max-w-full overflow-x-auto border-y border-border">
					<table class="w-full min-w-[42rem] border-collapse text-sm">
						<thead>
							<tr class="border-b border-border text-left">
								<th class="w-36 py-3 pr-5 font-semibold text-foreground">
									{t.about.methodologyColumns.dimension}
								</th>
								<th class="py-3 pr-5 font-semibold text-foreground">
									{t.about.methodologyColumns.criterion}
								</th>
								<th class="w-52 py-3 font-semibold text-foreground">
									{t.about.methodologyColumns.references}
								</th>
							</tr>
						</thead>
						<tbody>
							{#each t.about.methodologyRows as row (row.dimension)}
								<tr class="border-b border-border last:border-b-0">
									<td class="py-4 pr-5 font-medium align-top text-foreground">{row.dimension}</td>
									<td class="py-4 pr-5 leading-relaxed align-top text-muted-foreground">{row.criterion}</td>
									<td class="py-4 leading-relaxed align-top text-muted-foreground">{row.references}</td>
								</tr>
							{/each}
						</tbody>
					</table>
				</div>
			</section>

			<section id="categories" class="scroll-mt-24 border-b border-border py-10">
				<p class="font-mono text-xs text-brand">{sectionNumber(t.about.sections.length + 2)}</p>
				<h2 class="mt-2 text-2xl font-semibold tracking-tight">{t.about.categoryGuideTitle}</h2>
				<p class="mt-5 text-base leading-relaxed text-muted-foreground">{t.about.categoryGuideLede}</p>

				<div class="mt-7 max-w-full overflow-x-auto border-y border-border">
					<table class="w-full min-w-[40rem] border-collapse text-sm">
						<thead>
							<tr class="border-b border-border text-left">
								<th class="w-52 py-3 pr-5 font-semibold text-foreground">
									{ui.lang === 'es' ? 'Tipo' : 'Type'}
								</th>
								<th class="py-3 font-semibold text-foreground">
									{ui.lang === 'es' ? 'Qué significa' : 'Meaning'}
								</th>
							</tr>
						</thead>
						<tbody>
							{#each t.about.categoryGuideRows as row (row.category)}
								<tr class="border-b border-border last:border-b-0">
									<td class="py-4 pr-5 font-medium align-top text-foreground">{row.category}</td>
									<td class="py-4 leading-relaxed align-top text-muted-foreground">{row.meaning}</td>
								</tr>
							{/each}
						</tbody>
					</table>
				</div>
			</section>

			<section id="evidence-levels" class="scroll-mt-24 border-b border-border py-10">
				<p class="font-mono text-xs text-brand">{sectionNumber(t.about.sections.length + 3)}</p>
				<h2 class="mt-2 text-2xl font-semibold tracking-tight">{t.about.evidenceGuideTitle}</h2>
				<p class="mt-5 text-base leading-relaxed text-muted-foreground">{t.about.evidenceGuideLede}</p>

				<div class="mt-7 max-w-full overflow-x-auto border-y border-border">
					<table class="w-full min-w-[40rem] border-collapse text-sm">
						<thead>
							<tr class="border-b border-border text-left">
								<th class="w-52 py-3 pr-5 font-semibold text-foreground">
									{ui.lang === 'es' ? 'Nivel' : 'Level'}
								</th>
								<th class="py-3 font-semibold text-foreground">
									{ui.lang === 'es' ? 'Qué significa' : 'Meaning'}
								</th>
							</tr>
						</thead>
						<tbody>
							{#each t.about.evidenceGuideRows as row (row.level)}
								<tr class="border-b border-border last:border-b-0">
									<td class="py-4 pr-5 font-medium align-top text-foreground">{row.level}</td>
									<td class="py-4 leading-relaxed align-top text-muted-foreground">{row.meaning}</td>
								</tr>
							{/each}
						</tbody>
					</table>
				</div>
			</section>

			<section id="limits" class="scroll-mt-24 border-b border-border py-10">
				<p class="font-mono text-xs text-brand">{sectionNumber(t.about.sections.length + 4)}</p>
				<h2 class="mt-2 text-2xl font-semibold tracking-tight">{t.about.limitationsTitle}</h2>
				<ul class="mt-5 space-y-3">
					{#each t.about.limitations as limitation}
						<li class="flex gap-3 text-base leading-relaxed text-foreground/90">
							<span class="mt-3 h-px w-5 shrink-0 bg-border" aria-hidden="true"></span>
							<span>{limitation}</span>
						</li>
					{/each}
				</ul>
			</section>

			<section id="exports" class="scroll-mt-24 pt-10">
				<p class="font-mono text-xs text-brand">{sectionNumber(t.about.sections.length + 5)}</p>
				<h2 class="mt-2 text-2xl font-semibold tracking-tight">{t.about.exportsTitle}</h2>
				<p class="mt-5 text-sm leading-relaxed text-muted-foreground">{t.about.exportsLede}</p>
				<ul class="mt-6 space-y-3">
					{#each t.about.exportsItems as item (item.href)}
						<li class="rounded-lg border border-border bg-card p-4">
							<div class="flex flex-wrap items-baseline justify-between gap-2">
								<a
									href={item.href}
									class="text-sm font-semibold text-brand underline decoration-border underline-offset-2 transition-colors hover:decoration-brand"
								>
									{item.label}
								</a>
								<span class="font-mono text-xs text-muted-foreground">{item.format}</span>
							</div>
							<p class="mt-1.5 text-sm leading-relaxed text-muted-foreground">{item.description}</p>
						</li>
					{/each}
				</ul>
				<p class="mt-6 text-sm leading-relaxed text-foreground/90">
					{t.about.exportsLicense}
					<a
						href={DATA_LICENSE.url}
						target="_blank"
						rel="license noopener noreferrer"
						class="font-semibold text-brand underline decoration-border underline-offset-2 transition-colors hover:decoration-brand"
						>{t.about.exportsLicenseLink}</a
					>.
				</p>
				<p class="mt-4 text-xs leading-relaxed text-muted-foreground">{t.about.exportsNote}</p>
				<p class="mt-2 text-xs leading-relaxed text-muted-foreground">
					{t.about.exportsLicenseScope}
					<span lang="en">{ATTACK_NOTICE}</span>
				</p>
			</section>

			<section id="references" class="scroll-mt-24 pt-10">
				<p class="font-mono text-xs text-brand">{sectionNumber(t.about.sections.length + 6)}</p>
				<h2 class="mt-2 text-2xl font-semibold tracking-tight">{t.about.referencesTitle}</h2>
				<p class="mt-5 text-sm leading-relaxed text-muted-foreground">{t.about.referencesLede}</p>
				<ol class="mt-7 space-y-4">
					{#each references as ref (ref.id)}
						<li id={`ref-${ref.id}`} class="pl-7 text-sm leading-relaxed text-foreground/90 [text-indent:-1.75rem]">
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
				</ol>
			</section>

			<section id="author" class="mt-10 scroll-mt-24 border-t border-border pt-10">
				<p class="font-mono text-xs text-brand">{sectionNumber(t.about.sections.length + 7)}</p>
				<h2 class="mt-2 text-2xl font-semibold tracking-tight">{t.about.authorTitle}</h2>
				<div class="mt-6 flex flex-col gap-5 sm:flex-row sm:items-center">
					<img
						src="/author/kevin-bravo.avif"
						alt={t.about.authorImageAlt}
						width="96"
						height="96"
						loading="lazy"
						decoding="async"
						class="size-24 rounded-full border border-border object-cover"
					/>
					<div>
						<p class="text-base font-semibold text-foreground">
							<span>{t.about.authorCredit} </span>
							<a
								href={t.about.authorWebsiteUrl}
								target="_blank"
								rel="noopener noreferrer"
								class="text-brand underline decoration-border underline-offset-2 transition-colors hover:decoration-brand"
							>
								{t.about.authorName}
							</a>
						</p>
						<p class="mt-2 max-w-[60ch] text-sm leading-relaxed text-muted-foreground">{t.about.authorBio}</p>
					</div>
				</div>
			</section>
		</article>
	</div>
</main>
