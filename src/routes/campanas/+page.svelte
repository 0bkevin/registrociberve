<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';
	import { ChevronRight } from '@lucide/svelte';

	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { copy, formatDate } from '$lib/i18n';
	import { buildSeoTitle, createBreadcrumbJsonLd, createItemListJsonLd, localeFor, localizedPath } from '$lib/seo';

	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));
	const c = $derived(t.campaigns);
	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));

	const campaigns = $derived(data.campaigns);

	const campaignHref = (id: string) => localizedPath(`/campanas/${encodeURIComponent(id)}`, lang);
	// One date when the campaign spans a single day, otherwise first – last.
	const dateRange = (first: string | null, last: string | null) => {
		const from = formatDate(first, lang);
		const to = formatDate(last, lang);
		if (!from && !to) return t.recent.undated;
		if (!from || !to || from === to) return from ?? to;
		return `${from} – ${to}`;
	};

	const seoTitle = $derived(buildSeoTitle(c.metaTitle));
	const structuredData = $derived([
		createBreadcrumbJsonLd(page.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: c.title, path: '/campanas' }
		]),
		createItemListJsonLd(
			page.url.origin,
			campaigns.map((campaign) => ({
				name: campaign.name,
				path: `/campanas/${encodeURIComponent(campaign.id)}`,
				description: campaign.description
			}))
		)
	]);
</script>

<SeoHead
	title={seoTitle}
	description={c.metaDescription}
	canonicalPath="/campanas"
	locale={localeFor(lang)}
	{structuredData}
/>

<main class="bg-background text-foreground">
	<section class="mx-auto max-w-5xl px-5 pt-12 pb-6 sm:px-6 sm:pt-20">
		<div class="flex flex-wrap items-end justify-between gap-x-4 gap-y-2">
			<h1 class="text-3xl font-bold tracking-tight text-balance sm:text-4xl">{c.title}</h1>
			<span
				class="tnum inline-flex shrink-0 items-center gap-2 rounded-full border border-border bg-card px-3 py-1 text-xs font-medium text-muted-foreground"
			>
				<span class="size-1.5 rounded-full bg-brand" aria-hidden="true"></span>
				{c.count(campaigns.length)}
			</span>
		</div>
		<p class="mt-4 max-w-prose text-base leading-relaxed text-muted-foreground">{c.lede}</p>

		<dl class="mt-5 flex flex-wrap items-baseline gap-x-6 gap-y-2.5">
			<div class="flex items-baseline gap-1.5">
				<dt class="order-2 text-sm text-muted-foreground">{c.statCampaigns}</dt>
				<dd class="tnum order-1 text-lg font-semibold text-foreground">{nf.format(campaigns.length)}</dd>
			</div>
			<div class="flex items-baseline gap-1.5">
				<dt class="order-2 text-sm text-muted-foreground">{c.statIncidents}</dt>
				<dd class="tnum order-1 text-lg font-semibold text-foreground">{nf.format(data.linkedIncidents)}</dd>
			</div>
		</dl>
	</section>

	<section class="mx-auto max-w-5xl px-5 py-4 sm:px-6 sm:py-6">
		{#if campaigns.length > 0}
			<ul class="space-y-3">
				{#each campaigns as campaign (campaign.id)}
					<li>
						<a
							href={campaignHref(campaign.id)}
							class="group relative flex items-center gap-4 rounded-xl border border-border bg-card px-5 py-4 outline-none transition duration-200 [transition-timing-function:cubic-bezier(0.22,1,0.36,1)] hover:-translate-y-px hover:border-brand/40 hover:shadow-[0_10px_28px_-12px] hover:shadow-brand/35 focus-visible:border-brand/40 focus-visible:ring-2 focus-visible:ring-brand"
						>
							<div class="min-w-0 flex-1">
								<span class="tnum block truncate text-[11px] font-bold tracking-wider text-brand uppercase">
									{dateRange(campaign.first_incident_date, campaign.last_incident_date)}
								</span>
								<h2
									class="mt-1.5 line-clamp-2 text-base leading-snug font-bold text-foreground transition-colors group-hover:text-brand sm:text-lg"
								>
									{campaign.name}
								</h2>
								{#if campaign.aliases.length > 0}
									<p class="mt-1 truncate text-sm text-muted-foreground">{campaign.aliases.join(' · ')}</p>
								{/if}
								<p class="mt-1.5 line-clamp-2 text-sm leading-relaxed text-muted-foreground max-sm:hidden">
									{campaign.description}
								</p>
							</div>

							<div class="flex shrink-0 items-center gap-3.5 self-stretch pl-1">
								<div class="flex flex-col items-end justify-center">
									<span class="tnum text-lg leading-none font-semibold text-foreground">{nf.format(campaign.incident_count)}</span>
									<span class="mt-1 text-[10px] font-medium tracking-wide text-muted-foreground uppercase">{t.stats.incidents}</span>
								</div>
								<ChevronRight
									class="hidden size-4 shrink-0 text-muted-foreground/35 transition-all duration-200 ease-out group-hover:translate-x-0.5 group-hover:text-brand sm:block"
								/>
							</div>
						</a>
					</li>
				{/each}
			</ul>
		{:else}
			<p class="py-24 text-center text-base font-semibold text-foreground">{c.empty}</p>
		{/if}
	</section>
</main>
