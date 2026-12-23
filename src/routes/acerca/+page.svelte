<script lang="ts">
	import { getContext, type Snippet } from 'svelte';
	import type { Attachment } from 'svelte/attachments';
	import { page } from '$app/state';
	import { ArrowDownToLine, ChevronDown } from '@lucide/svelte';

	import EvidenceSwatch from '$lib/components/registry/EvidenceSwatch.svelte';
	import { TYPE_ORDER } from '$lib/components/registry/glyphs';
	import PageHeader from '$lib/components/registry/PageHeader.svelte';
	import TypeGlyph from '$lib/components/registry/TypeGlyph.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { ATTACK_NOTICE, DATA_LICENSE } from '$lib/data-license';
	import { copy, EVIDENCE_LEVELS } from '$lib/i18n';
	import { buildSeoTitle, createBreadcrumbJsonLd, localeFor, localizedPath } from '$lib/seo';

	const ui = getContext<UIState>(UI_CONTEXT);
	const t = $derived(copy(ui.lang));
	const seoTitle = $derived(buildSeoTitle(t.about.metaTitle));
	const aboutStructuredData = $derived(
		createBreadcrumbJsonLd(page.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: t.about.metaTitle, path: '/acerca' }
		])
	);

	const primarySection = $derived(t.about.sections[0]);
	const remainingSections = $derived(t.about.sections.slice(1));

	// The two keys to reading any record come before the long form.
	const outline = $derived([
		...(primarySection ? [{ id: primarySection.id, title: primarySection.title }] : []),
		{ id: 'summary', title: t.about.summaryTitle },
		{ id: 'evidence-levels', title: t.about.evidenceGuideTitle },
		{ id: 'categories', title: t.about.categoryGuideTitle },
		...remainingSections.map((section) => ({ id: section.id, title: section.title })),
		{ id: 'model', title: t.about.methodologyTitle },
		{ id: 'limits', title: t.about.limitationsTitle },
		{ id: 'exports', title: t.about.exportsTitle },
		{ id: 'references', title: t.about.referencesTitle },
		{ id: 'author', title: t.about.authorTitle }
	]);

	let current = $state('');
	/** Marks the section being read in the outline. */
	const track: Attachment<HTMLElement> = (article) => {
		const sections = [...article.querySelectorAll<HTMLElement>('section[id]')];
		const update = () => {
			const line = window.innerHeight * 0.3;
			current = sections.findLast((section) => section.getBoundingClientRect().top <= line)?.id ?? sections[0]?.id ?? '';
		};
		update();
		window.addEventListener('scroll', update, { passive: true });
		return () => window.removeEventListener('scroll', update);
	};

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
			id: 'edwards-2015',
			text: 'Edwards, B., Hofmeyr, S., & Forrest, S. (2015). Hype and heavy tails: A closer look at data breaches. Workshop on the Economics of Information Security (WEIS).',
			url: 'https://www.cs.unm.edu/~forrest/publications/weis-data-breaches-15.pdf'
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
			id: 'prc-midyear',
			text: 'Privacy Rights Clearinghouse. (2026). 2026 Midyear Data Breach Report.',
			url: 'https://privacyrights.org/sites/default/files/pdfs/2026-Midyear-Data-Breach-Report.pdf'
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

{#snippet toc()}
	<ol>
		{#each outline as item (item.id)}
			<li>
				<a href="#{item.id}" class={['toc', current === item.id && 'here']} aria-current={current === item.id ? 'location' : undefined}>{item.title}</a>
			</li>
		{/each}
	</ol>
{/snippet}

{#snippet section(id: string, title: string, content: Snippet)}
	<section {id} class="scroll-mt-24">
		<h2 class="text-[1.625rem] leading-[1.1] font-bold tracking-[-0.035em] text-balance sm:text-[2rem]">{title}</h2>
		<div class="prose">{@render content()}</div>
	</section>
{/snippet}

<main class="bg-background pb-24 text-foreground">
	<PageHeader title={t.about.heading} lead={t.about.lede}>
		<p class="mt-5 text-sm text-muted-foreground">{t.about.updatedLabel}: {t.about.updatedDate}</p>
	</PageHeader>

	<div class="mx-auto mt-10 grid max-w-6xl gap-10 px-5 sm:mt-14 sm:px-6 lg:grid-cols-[17rem_minmax(0,46rem)] lg:justify-between lg:gap-16">
		<nav class="hidden lg:block" aria-label={t.about.tocTitle}>
			<div class="sticky top-24 max-h-[calc(100svh-7rem)] overflow-y-auto">{@render toc()}</div>
		</nav>
		<details class="group rounded-[14px] border border-border bg-card lg:hidden">
			<summary class="flex min-h-13 cursor-pointer list-none items-center justify-between rounded-[14px] px-4 font-semibold outline-none focus-visible:ring-2 focus-visible:ring-ring [&::-webkit-details-marker]:hidden">
				{t.about.tocTitle}
				<ChevronDown class="size-4 text-muted-foreground transition-transform duration-200 group-open:rotate-180" aria-hidden="true" />
			</summary>
			<div class="border-t border-border px-4 py-2">{@render toc()}</div>
		</details>

		<article class="min-w-0 space-y-16 sm:space-y-20" {@attach track}>
			{#if primarySection}
				{#snippet primary()}{#each primarySection.paragraphs as paragraph (paragraph)}<p>{paragraph}</p>{/each}{/snippet}
				{@render section(primarySection.id, primarySection.title, primary)}
			{/if}

			{#snippet summary()}{#each t.about.summaryParagraphs as paragraph (paragraph)}<p>{paragraph}</p>{/each}{/snippet}
			{@render section('summary', t.about.summaryTitle, summary)}

			{#snippet evidence()}
				<p>{t.about.evidenceGuideLede}</p>
				<dl class="guide">
					{#each t.about.evidenceGuideRows as row, i (row.level)}
						<div>
							<dt><EvidenceSwatch level={EVIDENCE_LEVELS[i]} class="size-12 text-lg" /><span>{row.level.replace(/^[A-D] · /, '')}</span></dt>
							<dd>{row.meaning}</dd>
						</div>
					{/each}
				</dl>
			{/snippet}
			{@render section('evidence-levels', t.about.evidenceGuideTitle, evidence)}

			{#snippet categories()}
				<p>{t.about.categoryGuideLede}</p>
				<dl class="guide">
					{#each t.about.categoryGuideRows as row, i (row.category)}
						<div>
							<dt>
								<TypeGlyph type={TYPE_ORDER[i]} class="w-12 shrink-0 text-brand" />
								<a href={localizedPath(`/incidentes?type=${TYPE_ORDER[i]}`, ui.lang)} class="underline-offset-4 outline-none hover:text-brand hover:underline focus-visible:text-brand focus-visible:underline">{row.category}</a>
							</dt>
							<dd>{row.meaning}</dd>
						</div>
					{/each}
				</dl>
			{/snippet}
			{@render section('categories', t.about.categoryGuideTitle, categories)}

			{#each remainingSections as part (part.id)}
				{#snippet paragraphs()}{#each part.paragraphs as paragraph (paragraph)}<p>{paragraph}</p>{/each}{/snippet}
				{@render section(part.id, part.title, paragraphs)}
			{/each}

			{#snippet model()}
				<p>{t.about.methodologyLede}</p>
				<dl class="guide">
					{#each t.about.methodologyRows as row (row.dimension)}
						<div>
							<dt>{row.dimension}</dt>
							<dd>
								{row.criterion}
								<span class="mt-1.5 block text-[13px]"><span class="sr-only">{t.about.methodologyColumns.references}: </span>{row.references}</span>
							</dd>
						</div>
					{/each}
				</dl>
			{/snippet}
			{@render section('model', t.about.methodologyTitle, model)}

			{#snippet limits()}
				<ul class="space-y-4">
					{#each t.about.limitations as limitation (limitation)}
						<li class="relative pl-6 before:absolute before:top-[0.65em] before:left-0 before:size-[7px] before:rounded-full before:bg-brand">{limitation}</li>
					{/each}
				</ul>
			{/snippet}
			{@render section('limits', t.about.limitationsTitle, limits)}

			{#snippet exports()}
				<p>{t.about.exportsLede}</p>
				<ul class="!mt-7 grid gap-3">
					{#each t.about.exportsItems as item (item.href)}
						<li>
							<a href={item.href} data-sveltekit-reload class="group flex items-start gap-4 rounded-[14px] border border-border bg-card p-4 outline-none transition-[border-color,box-shadow] duration-200 hover:border-brand/45 focus-visible:ring-2 focus-visible:ring-ring sm:p-5">
								<span class="flex size-11 shrink-0 items-center justify-center rounded-[11px] bg-primary text-primary-foreground"><ArrowDownToLine class="size-5 transition-transform duration-200 group-hover:translate-y-0.5" aria-hidden="true" /></span>
								<span class="min-w-0">
									<span class="flex flex-wrap items-baseline gap-x-3">
										<span class="text-[17px] font-bold tracking-[-0.02em] group-hover:text-brand">{item.label}</span>
										<span class="font-mono text-xs text-muted-foreground">{item.format}</span>
									</span>
									<span class="mt-1 block text-sm leading-relaxed text-muted-foreground [overflow-wrap:anywhere]">{item.description}</span>
								</span>
							</a>
						</li>
					{/each}
				</ul>
				<p class="!mt-7">
					{t.about.exportsLicense}
					<a href={DATA_LICENSE.url} target="_blank" rel="license noopener noreferrer" class="link">{t.about.exportsLicenseLink}</a>.
				</p>
				<p class="!text-sm text-muted-foreground">{t.about.exportsNote}</p>
				<p class="!text-sm text-muted-foreground">{t.about.exportsLicenseScope} <span lang="en">{ATTACK_NOTICE}</span></p>
			{/snippet}
			{@render section('exports', t.about.exportsTitle, exports)}

			{#snippet bibliography()}
				<ol class="space-y-4 text-[15px] leading-relaxed">
					{#each references as ref (ref.id)}
						<li id="ref-{ref.id}" class="scroll-mt-24 pl-7 [text-indent:-1.75rem]">
							{ref.text}{' '}{#if ref.retrieved}{t.about.retrievedPrefix},{' '}{t.about.retrievedFrom}{' '}{/if}<a href={ref.url} target="_blank" rel="noopener noreferrer" class="link font-normal [overflow-wrap:anywhere]">{ref.url}</a>
						</li>
					{/each}
				</ol>
			{/snippet}
			{@render section('references', t.about.referencesTitle, bibliography)}

			{#snippet author()}
				<div class="flex flex-col gap-5 sm:flex-row sm:items-center">
					<img src="/author/kevin-bravo.avif" alt={t.about.authorImageAlt} width="96" height="96" loading="lazy" decoding="async" class="size-24 rounded-full object-cover" />
					<div>
						<p class="!text-lg font-bold tracking-[-0.02em]">
							{t.about.authorCredit}
							<a href={t.about.authorWebsiteUrl} target="_blank" rel="noopener noreferrer" class="link">{t.about.authorName}</a>
						</p>
						<p class="!mt-1.5 max-w-[60ch] !text-[15px] text-muted-foreground">{t.about.authorBio}</p>
					</div>
				</div>
			{/snippet}
			{@render section('author', t.about.authorTitle, author)}
		</article>
	</div>
</main>

<style>
	.toc {
		position: relative;
		display: flex;
		min-height: 2.75rem;
		align-items: center;
		padding: 0.35rem 0 0.35rem 1.1rem;
		font-size: 14.5px;
		/* One weight in both states: a bolder current item could wrap and push the rest. */
		font-weight: 500;
		line-height: 1.3;
		color: var(--muted-foreground);
		outline: none;
		transition: color 150ms ease;
	}
	.toc::before {
		content: '';
		position: absolute;
		left: 2px;
		width: 5px;
		height: 5px;
		border-radius: 50%;
		background: color-mix(in oklch, var(--muted-foreground) 45%, transparent);
		transition:
			background-color 150ms ease,
			scale 200ms var(--ease-out);
	}
	.toc:hover,
	.toc:focus-visible,
	.here {
		color: var(--foreground);
	}
	.toc:focus-visible {
		text-decoration: underline;
		text-underline-offset: 4px;
	}
	.here::before {
		scale: 1.6;
		background: var(--brand);
	}
	.prose {
		margin-top: 1.25rem;
		max-width: 70ch;
	}
	.prose :global(p) {
		font-size: 1.0625rem;
		line-height: 1.7;
		text-wrap: pretty;
	}
	.prose :global(p + p) {
		margin-top: 1.1rem;
	}
	.prose :global(li) {
		line-height: 1.65;
	}
	.guide {
		margin-top: 0.75rem;
	}
	.guide > div {
		display: grid;
		gap: 0.6rem 2rem;
		padding-block: 1.15rem;
	}
	.guide > div + div {
		border-top: 1px solid var(--border);
	}
	.guide dt {
		display: flex;
		align-items: center;
		gap: 0.9rem;
		font-size: 1.0625rem;
		font-weight: 700;
		line-height: 1.25;
		letter-spacing: -0.02em;
	}
	.guide dd {
		font-size: 15px;
		line-height: 1.6;
		text-wrap: pretty;
		color: var(--muted-foreground);
	}
	.link {
		font-weight: 600;
		color: var(--brand);
		text-decoration: underline;
		text-decoration-color: color-mix(in oklch, var(--brand) 35%, transparent);
		text-underline-offset: 3px;
	}
	.link:hover {
		text-decoration-color: currentColor;
	}
	@media (min-width: 640px) {
		.guide > div {
			grid-template-columns: 15rem minmax(0, 1fr);
			align-items: center;
		}
	}
	@media (min-width: 1024px) {
		.toc {
			min-height: 2rem;
			font-size: 13.5px;
		}
	}
</style>
