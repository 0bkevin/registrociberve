<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';
	import { ArrowLeft, ChevronRight, Flag } from '@lucide/svelte';

	import ChipList from '$lib/components/ChipList.svelte';
	import EvidenceBadge from '$lib/components/EvidenceBadge.svelte';
	import ExpandableText from '$lib/components/ExpandableText.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { copy, formatDate, typeLabel } from '$lib/i18n';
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
	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));

	const campaign = $derived(data.record.campaign);
	const summary = $derived(data.record.summary);
	const incidents = $derived(data.record.incidents);
	const hasUntranslatedIncidents = $derived(
		lang === 'en' && incidents.some((incident) => incident.title_untranslated || incident.description_untranslated)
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

<main class="bg-background text-foreground">
	<div class="mx-auto max-w-6xl px-6 py-6 sm:py-10">
		<a
			href={localizedPath('/campanas', lang)}
			class="group inline-flex min-w-0 items-center gap-2 text-sm font-medium text-muted-foreground transition-colors outline-none hover:text-brand focus-visible:underline"
		>
			<ArrowLeft class="size-4 shrink-0 transition-transform group-hover:-translate-x-0.5" />
			<span class="truncate">{c.back}</span>
		</a>

		<header class="mt-5 sm:mt-6">
			<span
				class="inline-flex items-center gap-1.5 rounded-md bg-primary px-2.5 py-1 text-xs font-semibold tracking-wide text-primary-foreground uppercase"
			>
				<Flag class="size-3.5" />
				{c.kicker}
			</span>
			<h1 class="mt-4 text-balance text-[1.6rem] leading-[1.15] font-bold tracking-tight text-foreground sm:text-4xl sm:leading-[1.08] md:text-5xl">
				{campaign.name}
			</h1>
			<ExpandableText
				text={campaign.description}
				lines={6}
				moreLabel={t.incident.showMore}
				lessLabel={t.incident.showLess}
				class="mt-4 max-w-prose text-base leading-relaxed text-muted-foreground sm:mt-5 sm:text-lg"
			/>
		</header>

		<dl class="mt-6 grid grid-cols-2 gap-px overflow-hidden rounded-xl border border-border bg-border sm:mt-8 sm:grid-cols-4">
			<div class="bg-card p-4 sm:p-5">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.statIncidents}</dt>
				<dd class="figure-num mt-2 text-3xl font-semibold text-foreground">{nf.format(summary.incident_count)}</dd>
			</div>
			<div class="bg-card p-4 sm:p-5">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.confirmedCount}</dt>
				<dd class="figure-num mt-2 text-3xl font-semibold text-foreground">{nf.format(summary.confirmed_count)}</dd>
			</div>
			<div class="bg-card p-4 sm:p-5">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.firstSeen}</dt>
				<dd class="tnum mt-2 text-base font-semibold text-foreground">{formatDate(summary.first_incident_date, lang) ?? t.recent.undated}</dd>
			</div>
			<div class="bg-card p-4 sm:p-5">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.latestSeen}</dt>
				<dd class="tnum mt-2 text-base font-semibold text-foreground">{formatDate(summary.last_incident_date, lang) ?? t.recent.undated}</dd>
			</div>
		</dl>

		<div class="mt-10 grid grid-cols-1 items-start gap-10 sm:mt-14 lg:grid-cols-[1fr_320px] lg:gap-16">
			<section>
				<h2 class="mb-5 text-xl font-bold text-foreground sm:mb-7 sm:text-2xl">{t.incident.linkedIncidents}</h2>
				{#if hasUntranslatedIncidents}
					<p class="mb-4 rounded-lg border border-border bg-muted/40 px-3.5 py-2.5 text-xs leading-relaxed text-muted-foreground">
						Incident titles and summaries below are shown in their original Spanish where an English translation is not yet archived.
					</p>
				{/if}
				<div class="space-y-3 sm:space-y-4">
					{#each incidents as incident (incident.id)}
						<a
							href={localizedPath(`/incidentes/${encodeURIComponent(incident.id)}`, lang)}
							class="group flex items-center gap-4 rounded-xl border border-border bg-card px-4 py-3.5 outline-none transition duration-200 [transition-timing-function:cubic-bezier(0.22,1,0.36,1)] hover:-translate-y-px hover:border-brand/40 hover:shadow-[0_10px_28px_-12px] hover:shadow-brand/35 focus-visible:border-brand/40 focus-visible:ring-2 focus-visible:ring-brand sm:px-5 sm:py-4"
						>
							<div class="min-w-0 flex-1">
								<div class="flex flex-col gap-0.5 sm:flex-row sm:items-center sm:justify-between sm:gap-3">
									<span class="flex min-w-0 items-center gap-2">
										<span class="truncate text-[11px] font-bold tracking-wider text-brand uppercase">
											{typeLabel(incident.incident_type, lang)}
										</span>
										<EvidenceBadge level={incident.evidence_level} {lang} />
									</span>
									<time class="tnum shrink-0 text-xs text-muted-foreground">
										{formatDate(incident.incident_date, lang) ?? t.recent.undated}
									</time>
								</div>
								<h3
									lang={incident.title_untranslated ? 'es' : undefined}
									class="mt-1.5 line-clamp-2 text-base leading-snug font-bold text-foreground transition-colors group-hover:text-brand sm:text-lg"
								>
									{incident.title ?? incident.id}
								</h3>
								{#if incident.short_description}
									<p
										lang={incident.description_untranslated ? 'es' : undefined}
										class="mt-1.5 line-clamp-2 text-sm leading-relaxed text-muted-foreground max-sm:hidden"
									>
										{incident.short_description}
									</p>
								{/if}
								<div class="mt-2 min-w-0 text-sm">
									<span class="block truncate font-medium text-foreground">{incident.victim_name ?? t.recent.unknownTarget}</span>
								</div>
							</div>
							<ChevronRight
								class="hidden size-4 shrink-0 self-center text-muted-foreground/35 transition-all duration-200 ease-out group-hover:translate-x-0.5 group-hover:text-brand sm:block"
							/>
						</a>
					{/each}
				</div>
			</section>

			<aside class="space-y-10 lg:sticky lg:top-24">
				<section>
					<h3 class="mb-3 text-xs font-bold tracking-widest text-muted-foreground uppercase">{t.incident.aliases}</h3>
					{#if campaign.aliases.length > 0}
						<ChipList
							items={campaign.aliases}
							max={5}
							chipClass="rounded-full border border-border px-3 py-1.5 text-xs font-medium text-foreground/80"
							moreLabel={t.incident.showMore}
							lessLabel={t.incident.showLess}
						/>
					{:else}
						<p class="text-sm text-muted-foreground">{t.incident.noAliases}</p>
					{/if}
				</section>
			</aside>
		</div>
	</div>
</main>
