<script lang="ts">
	/**
	 * Latest documented incidents hanging directly from the vertical thread,
	 * with Actor → Target links, source count and review status.
	 */
	import { ArrowRight } from '@lucide/svelte';

	import { formatDate } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import EntityMark from '$lib/components/EntityMark.svelte';
	import type { LandingData } from '$lib/landing/types';
	import { incidentTypeName, tierOf, type EvidenceTier } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import Node from './Node.svelte';

	let { data }: { data: LandingData } = $props();
	const l = useLocale();

	const byId = $derived(new Map(data.incidents.map((it) => [it.id, it])));
	const rows = $derived(
		data.recent.slice(0, 6).map((r) => {
			const full = byId.get(r.id);
			const tier: EvidenceTier = full ? tierOf(full) : r.evidence_count > 0 ? 'sourced' : 'none';
			return { ...r, tier };
		})
	);
	let hot = $state<string | null>(null);

	const tierBadge = (t: EvidenceTier) => {
		if (t === 'official') return l.L('Comunicado oficial', 'Official statement');
		if (t === 'verified') return l.L('Revisado', 'Reviewed');
		if (t === 'sourced') return l.L('Fuentes públicas', 'Public sources');
		return null;
	};
</script>

<section class="mx-auto max-w-6xl px-5 pt-28 sm:px-6 sm:pt-36">
	<div class="inner">
		<header class="relative flex flex-wrap items-baseline justify-between gap-x-6 gap-y-3">
			<span class="anchor h-10 sm:h-12"><Node size="lg" on /></span>
			<div>
				<h2 class="text-3xl font-bold tracking-[-0.035em] text-foreground sm:text-5xl">{l.t.recent.heading}</h2>
				<p class="mt-2.5 max-w-xl text-sm leading-relaxed text-muted-foreground">
					{l.L(
						'Las últimas entradas documentadas, con su relación actor → objetivo, número de fuentes y estado de revisión.',
						'The latest documented entries, with their actor → target link, source count and review status.'
					)}
				</p>
			</div>
		</header>

		<ol class="mt-10 space-y-9 sm:mt-12">
			{#each rows as it (it.id)}
				{@const badge = tierBadge(it.tier)}
				<li class="entry relative">
					<span class="anchor h-6"><Node size="sm" on={hot === it.id} /></span>
					<time class="date tnum text-[13px] font-semibold text-muted-foreground">{formatDate(it.incident_date, l.lang) ?? l.t.recent.undated}</time>
					<a
						href={localizedPath(`/incidentes/${it.id}`, l.lang)}
						class="group block max-w-3xl outline-none focus-visible:ring-2 focus-visible:ring-ring"
						onmouseenter={() => (hot = it.id)}
						onmouseleave={() => (hot = null)}
						onfocus={() => (hot = it.id)}
						onblur={() => (hot = null)}
					>
						<span class="block text-[16px] leading-snug font-semibold text-foreground transition-colors group-hover:text-brand sm:text-lg">{it.title}</span>

						<span class="mt-2.5 flex min-w-0 flex-wrap items-center gap-x-3 gap-y-1.5 text-[13px]">
							<span class="font-medium text-brand">{incidentTypeName(it.incident_type, l.lang)}</span>
							{#if it.evidence_count > 0}
								<span class="tnum text-xs text-muted-foreground">
									· {it.evidence_count} {it.evidence_count === 1 ? l.L('fuente', 'source') : l.L('fuentes', 'sources')}
								</span>
							{/if}
							{#if badge}
								<span
									class="inline-flex items-center gap-1 rounded-full px-2 py-0.5 text-[11px] font-semibold {it.tier === 'official'
										? 'bg-brand text-primary-foreground'
										: it.tier === 'verified'
											? 'bg-brand/12 text-brand'
											: 'bg-muted text-muted-foreground'}"
								>
									{#if it.tier !== 'sourced'}<span class="size-1.5 rounded-full {it.tier === 'official' ? 'bg-primary-foreground' : 'bg-brand'}"></span>{/if}
									{badge}
								</span>
							{/if}
						</span>

						<span class="mt-2.5 flex min-w-0 flex-col gap-1.5 text-[13px] text-muted-foreground sm:flex-row sm:flex-wrap sm:items-center sm:gap-2">
							{#if it.attacker_name}
								<span class="inline-flex min-w-0 max-w-full items-center gap-1.5">
									<EntityMark name={it.attacker_name} src={it.attacker_logo_path} size="xs" tone="brand" />
									<span class="truncate font-medium text-foreground/90">{it.attacker_name}</span>
								</span>
								<svg viewBox="0 0 36 10" class="hidden h-2.5 w-8 shrink-0 overflow-visible sm:block" aria-hidden="true">
									<path d="M2,5 C11,1 25,9 34,5" fill="none" stroke="var(--brand)" stroke-width="1.2" opacity="0.55" class="transition-opacity group-hover:opacity-100" />
									<circle cx="2" cy="5" r="2" fill="var(--brand)" />
									<circle cx="34" cy="5" r="2" fill="var(--background)" stroke="var(--foreground)" stroke-width="1" />
								</svg>
							{/if}
							<span class="inline-flex min-w-0 max-w-full items-center gap-1.5">
								{#if it.attacker_name}
									<span class="shrink-0 pl-1 text-brand/70 sm:hidden" aria-hidden="true">↳</span>
								{/if}
								<EntityMark name={it.victim_name} src={it.victim_logo_path} size="xs" />
								<span class="truncate">{it.victim_name ?? l.t.recent.unknownTarget}</span>
							</span>
						</span>
					</a>
				</li>
			{/each}
		</ol>

		<div class="relative mt-16 flex min-h-12 flex-wrap items-center gap-x-8 gap-y-2">
			<span class="anchor h-12"><Node size="lg" /></span>
			<a href={localizedPath('/incidentes', l.lang)} class="group inline-flex min-h-[44px] items-center gap-2 text-[15px] font-semibold text-brand outline-none transition-transform duration-150 ease-[var(--ease-out)] active:scale-[0.98] hover:underline focus-visible:underline">
				{l.L(`Ver los ${l.fmt(data.summary.incidents)} incidentes del registro`, `See all ${l.fmt(data.summary.incidents)} incidents in the registry`)}
				<ArrowRight class="size-4 transition-transform group-hover:translate-x-0.5" />
			</a>
			<div class="flex flex-wrap items-center gap-x-6 gap-y-1 text-sm text-muted-foreground">
				<a href={localizedPath('/estadisticas', l.lang)} class="inline-flex min-h-[44px] items-center transition-colors hover:text-foreground hover:underline">{l.t.cta.statistics}</a>
				<a href={localizedPath('/acerca', l.lang)} class="inline-flex min-h-[44px] items-center transition-colors hover:text-foreground hover:underline">{l.L('Metodología', 'Methodology')}</a>
			</div>
		</div>
	</div>
</section>

<style>
	.inner {
		padding-left: var(--rail-w);
	}
	.anchor {
		position: absolute;
		top: 0;
		left: 0;
		width: 0;
	}
	.date {
		display: block;
		margin-bottom: 0.35rem;
	}
	@media (min-width: 768px) {
		.date {
			position: absolute;
			top: 0;
			line-height: 1.5rem;
			left: calc(var(--rail-x) - var(--rail-w) + 1.15rem);
			width: calc(var(--rail-w) - var(--rail-x) - 1.75rem);
			margin: 0;
			white-space: nowrap;
			overflow: hidden;
			text-overflow: ellipsis;
		}
	}
</style>
