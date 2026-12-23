<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';

	import EntityMark from '$lib/components/EntityMark.svelte';
	import InkGlyph from '$lib/components/registry/InkGlyph.svelte';
	import PageHeader from '$lib/components/registry/PageHeader.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { copy, formatDate } from '$lib/i18n';
	import { otherNames } from '$lib/utils';
	import { buildSeoTitle, createBreadcrumbJsonLd, createItemListJsonLd, localeFor, localizedPath } from '$lib/seo';

	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));
	const c = $derived(t.campaigns);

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

<main class="bg-background pb-24 text-foreground">
	<PageHeader title={c.title} lead={c.lede} />

	<section class="mx-auto max-w-6xl px-5 pt-10 sm:px-6 sm:pt-14">
		{#if campaigns.length > 0}
			<p class="tnum flex flex-wrap items-baseline gap-x-2 text-lg font-bold tracking-[-0.02em]">
				{c.count(campaigns.length)}
				<span class="text-sm font-medium tracking-normal text-muted-foreground">{t.entity.incidents(data.linkedIncidents)}</span>
			</p>
			<ul>
				{#each campaigns as campaign (campaign.id)}
					{@const aliases = otherNames(campaign.name, campaign.aliases)}
					<li>
						<a href={campaignHref(campaign.id)} class="campaign">
							<span class="min-w-0">
								<span class="tnum block text-sm font-medium text-muted-foreground">{dateRange(campaign.first_incident_date, campaign.last_incident_date)}</span>
								<h2 class="name">{campaign.name}</h2>
								{#if aliases.length > 0}<span class="mt-1.5 hidden text-sm text-muted-foreground [overflow-wrap:anywhere] sm:block">{aliases.join(' · ')}</span>{/if}
								<span class="description">{campaign.description}</span>
							</span>
							<span class="record">
								<!-- One tile per incident: its type, inked by evidence. -->
								<span class="tiles">
									{#each campaign.marks as mark, i (i)}<InkGlyph type={mark.type} evidence={mark.evidence} class="size-7 rounded-[7px] p-1! sm:size-12 sm:p-[5px]!" />{/each}
								</span>
								<span class="flex flex-wrap items-center gap-x-3 gap-y-1.5 text-[13px] sm:mt-3.5 sm:gap-x-4 sm:gap-y-2 sm:text-sm">
									<span class="tnum font-semibold">{t.entity.incidents(campaign.incident_count)}</span>
									{#each campaign.counterparts.slice(0, 2) as actor (actor.id)}
										<span class="flex min-w-0 items-center gap-2 text-muted-foreground max-sm:hidden"><EntityMark name={actor.name} src={actor.logo} size="xs" tone="brand" /><span class="truncate">{actor.name}</span></span>
									{/each}
									{#if campaign.counterpartTotal > 2}<span class="tnum text-muted-foreground max-sm:hidden">+{campaign.counterpartTotal - 2}</span>{/if}
								</span>
							</span>
						</a>
					</li>
				{/each}
			</ul>
		{:else}
			<p class="py-24 text-center text-base font-semibold text-foreground">{c.empty}</p>
		{/if}
	</section>
</main>

<style>
	li + li {
		border-top: 1px solid var(--border);
	}
	.campaign {
		display: grid;
		gap: 0.85rem;
		border-radius: 14px;
		padding-block: 1.15rem;
		outline: none;
	}
	.name {
		margin-top: 0.4rem;
		font-size: clamp(1.125rem, 0.75rem + 1.7vw, 2.1rem);
		font-weight: 700;
		line-height: 1.18;
		letter-spacing: -0.038em;
		text-wrap: balance;
		overflow-wrap: anywhere;
		transition: color 150ms ease;
	}
	.description {
		display: -webkit-box;
		overflow: hidden;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 2;
		line-clamp: 2;
		margin-top: 0.4rem;
		max-width: 62ch;
		font-size: 14px;
		line-height: 1.5;
		text-wrap: pretty;
		color: var(--muted-foreground);
	}
	.record {
		display: flex;
		min-width: 0;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.6rem 0.85rem;
	}
	.tiles {
		display: flex;
		flex-wrap: wrap;
		gap: 5px;
	}
	.campaign:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.campaign:hover .name {
			color: var(--brand);
		}
	}
	/* On a phone the space between them is enough. */
	@media (max-width: 639px) {
		li + li {
			border: 0;
		}
	}
	@media (min-width: 640px) {
		.campaign {
			gap: 1.5rem;
			padding-block: 2rem;
		}
		.record {
			display: block;
		}
		.name {
			font-size: clamp(1.4rem, 1rem + 1.7vw, 2.1rem);
			line-height: 1.12;
		}
		.description {
			-webkit-line-clamp: 3;
			line-clamp: 3;
			margin-top: 0.9rem;
			font-size: 15px;
			line-height: 1.6;
		}
	}
	@media (min-width: 900px) {
		.campaign {
			grid-template-columns: minmax(0, 1fr) 23rem;
			gap: 4rem;
			padding-block: 2.75rem;
		}
	}
</style>
