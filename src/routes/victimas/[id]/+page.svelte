<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';
	import { Globe } from '@lucide/svelte';

	import EntityMark from '$lib/components/EntityMark.svelte';
	import ProfileList from '$lib/components/ProfileList.svelte';
	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';
	import RecordShareMenu from '$lib/components/RecordShareMenu.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import CounterpartList from '$lib/components/registry/CounterpartList.svelte';
	import EntityBody from '$lib/components/registry/EntityBody.svelte';
	import EntityFacts from '$lib/components/registry/EntityFacts.svelte';
	import { ListFilters } from '$lib/components/registry/filters.svelte';
	import { LINKED_FACETS, LINKED_SORTS } from '$lib/components/registry/LinkedIncidents.svelte';
	import RecordHero from '$lib/components/registry/RecordHero.svelte';
	import type { IncidentCardData } from '$lib/components/registry/types';
	import type { RecordCard } from '$lib/share/RecordShareCard.svelte';
	import SocialIcon from '$lib/components/SocialIcon.svelte';
	import { safeExternalUrl } from '$lib/security/url';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { copy, criticalityLabel, orgTypeLabel, sectorLabel, victimKindLabel } from '$lib/i18n';
	import {
		buildSeoTitle,
		compactText,
		createBreadcrumbJsonLd,
		localeFor,
		localizedUrl,
		schemaLanguageFor,
		type JsonLd,
		localizedPath
	} from '$lib/seo';

	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));

	const record = $derived(data.record);
	const victim = $derived(record.victim);
	const summary = $derived(record.summary);
	const incidents = $derived(record.incidents);
	const uniqueIncidents = $derived.by(() => Array.from(new Map(incidents.map((incident) => [incident.id, incident])).values()));
	const victimWebsiteHref = $derived(safeExternalUrl(victim.website_url));
	const victimSocialLinks = $derived(
		victim.social_links
			.map((link) => ({ ...link, href: safeExternalUrl(link.url) }))
			.filter((link): link is typeof link & { href: string } => !!link.href)
	);

	const humanize = (value: string | null | undefined) => value?.replaceAll('_', ' ') ?? t.incident.unknown;
	const filters = new ListFilters(LINKED_FACETS, LINKED_SORTS);

	const cards = $derived(
		uniqueIncidents.map(
			(i): IncidentCardData => ({
				id: i.id,
				title: i.title,
				description: i.short_description,
				type: i.incident_type,
				evidence: i.evidence_level,
				date: i.incident_date,
				sources: i.source_count,
				actor: { name: i.attacker_name, logo: i.attacker_logo_path, more: i.attacker_count - 1 }
			})
		)
	);

	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));
	const fmtNum = (value: number) => nf.format(value);
	// A one-line descriptor for the lede: the recorded sector and organization type.
	// Deduped, since some records map both to the same label (e.g. "Government").
	const descriptors = $derived(
		[
			...new Set(
				[
					victim.sector ? sectorLabel(victim.sector, lang) : null,
					victim.organization_type ? orgTypeLabel(victim.organization_type, lang) : null
				].filter(Boolean)
			)
		].join(' · ')
	);

	const employeeRange = $derived.by(() => {
		if (victim.employee_count_min && victim.employee_count_max)
			return `${fmtNum(victim.employee_count_min)}–${fmtNum(victim.employee_count_max)}`;
		if (victim.employee_count_min) return `${fmtNum(victim.employee_count_min)}+`;
		return null;
	});
	const seoIncidentCount = $derived.by(() => {
		if (lang === 'es') {
			return summary.incident_count === 1
				? '1 incidente documentado'
				: `${fmtNum(summary.incident_count)} incidentes documentados`;
		}
		return summary.incident_count === 1
			? '1 documented incident'
			: `${fmtNum(summary.incident_count)} documented incidents`;
	});
	const seoTitle = $derived(buildSeoTitle(compactText(victim.name, t.recent.unknownTarget, 78)));
	const seoDescription = $derived(
		compactText(
			lang === 'es'
				? `${victim.name ?? t.recent.unknownTarget} aparece en RegistroCiberVE con ${seoIncidentCount}${descriptors ? ` (${descriptors})` : ''}${victim.domain ? `, dominio ${victim.domain}` : ''}.`
				: `${victim.name ?? t.recent.unknownTarget} appears in RegistroCiberVE with ${seoIncidentCount}${descriptors ? ` (${descriptors})` : ''}${victim.domain ? `, domain ${victim.domain}` : ''}.`,
			lang === 'es'
				? `${victim.name ?? t.recent.unknownTarget} en RegistroCiberVE.`
				: `${victim.name ?? t.recent.unknownTarget} in RegistroCiberVE.`
		)
	);
	const canonicalPath = $derived(`/victimas/${encodeURIComponent(victim.id)}`);
	const shareUrl = $derived(localizedUrl(canonicalPath, page.url.origin, lang));
	const shareTitle = $derived(victim.name ?? t.recent.unknownTarget);
	const shareLabels = $derived({
		targetKind: lang === 'es' ? 'Tipo de objetivo' : 'Target kind',
		criticality: lang === 'es' ? 'Criticidad' : 'Criticality',
		publicService: lang === 'es' ? 'Servicio público' : 'Public service',
		actors: lang === 'es' ? 'Actores vinculados' : 'Linked actors'
	});
	// Sector and organization type are in the heading, and a field nobody has
	// established says nothing: only what is known is listed.
	const profile = $derived([
		...(victim.industry && victim.industry !== 'unknown' ? [{ label: t.incident.industry, value: humanize(victim.industry), capitalize: true }] : []),
		...(victim.victim_kind && victim.victim_kind !== 'unknown' ? [{ label: shareLabels.targetKind, value: victimKindLabel(victim.victim_kind, lang) }] : []),
		...(victim.criticality && victim.criticality !== 'unknown' ? [{ label: shareLabels.criticality, value: criticalityLabel(victim.criticality, lang) }] : []),
		...(victim.public_service != null ? [{ label: shareLabels.publicService, value: victim.public_service ? (lang === 'es' ? 'Sí' : 'Yes') : 'No' }] : []),
		...(!victimWebsiteHref && victim.domain ? [{ label: t.incident.domain, value: victim.domain, mono: true }] : []),
		...(employeeRange ? [{ label: t.incident.employees, value: employeeRange, num: true }] : [])
	]);
	const shareCounts = $derived(
		`${t.incident.statIncidents}: ${fmtNum(summary.incident_count)} / ${fmtNum(record.share_stats.registry_total)} · ${t.incident.confirmedCount}: ${fmtNum(summary.confirmed_count)}`
	);
	const shareFacts = $derived([descriptors || null, shareCounts]);
	const shareCard = $derived<RecordCard>({
		kind: 'entity',
		name: shareTitle,
		logo: victim.logo_path,
		label: [t.incident.target, ...descriptors.split(' · ').filter((d) => d && d !== orgTypeLabel('unknown', lang))].join(' · '),
		incidents: cards,
		total: record.share_stats.registry_total,
		counterparts: { title: t.nav.actors, items: data.actors, brand: true }
	});
	const victimStructuredData = $derived.by<JsonLd[]>(() => {
		const items: JsonLd[] = [
			createBreadcrumbJsonLd(page.url.origin, [
				{ name: 'RegistroCiberVE', path: '/' },
				{ name: t.nav.targets, path: '/victimas' },
				{ name: victim.name ?? t.recent.unknownTarget, path: canonicalPath }
			])
		];

		if (victim.name) {
			items.push({
				'@type': 'Organization',
				'@id': `${localizedUrl(canonicalPath, page.url.origin, lang)}#entity`,
				name: victim.name,
				url: victimWebsiteHref,
				sameAs: victimSocialLinks.map((link) => link.href),
				identifier: victim.domain ?? undefined,
				inLanguage: schemaLanguageFor(lang)
			});
		}

		return items;
	});
</script>

<SeoHead
	title={seoTitle}
	description={seoDescription}
	canonicalPath={canonicalPath}
	type="profile"
	locale={localeFor(lang)}
	structuredData={victimStructuredData}
/>

<main class="bg-background pb-24 text-foreground">
	<RecordHero tone="confirmed" back={{ href: localizedPath('/victimas', lang), label: t.incident.backTargets }}>
		{#snippet actions()}
			<RecordShareMenu {lang} title={shareTitle} text={seoDescription} url={shareUrl} facts={shareFacts} card={shareCard} />
		{/snippet}
		<div class="flex items-center gap-4 sm:gap-7">
			<EntityMark name={victim.name} src={victim.logo_path} size="2xl" loading="eager" class="max-sm:size-14 max-sm:self-start max-sm:text-base" />
			<div class="min-w-0">
				{#if descriptors}
					<p class="text-sm font-semibold text-brand">
						{#if victim.sector}<a href={localizedPath(`/victimas?sector=${victim.sector}`, lang)} class="tap rounded-sm outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring">{sectorLabel(victim.sector, lang)}</a>{descriptors.slice(sectorLabel(victim.sector, lang).length)}{:else}{descriptors}{/if}
					</p>
				{/if}
				<h1 class="mt-1 max-w-[28ch] text-[clamp(1.4rem,0.65rem+3.3vw,3.25rem)] leading-[1.06] font-bold tracking-[-0.04em] text-balance [overflow-wrap:anywhere]">
					{victim.name ?? t.recent.unknownTarget}
				</h1>
			</div>
		</div>
		{#if victimWebsiteHref || victimSocialLinks.length > 0}
			<ul class="mt-5 -ml-2 flex flex-wrap items-center gap-1 text-sm font-medium text-muted-foreground">
				{#if victimWebsiteHref}
					<li>
						<a href={victimWebsiteHref} target="_blank" rel="noopener noreferrer" class="tap inline-flex min-h-9 items-center gap-2 rounded-lg px-2 outline-none transition-colors hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring">
							<Globe class="size-4" aria-hidden="true" />{victim.domain ?? t.incident.website}
						</a>
					</li>
				{/if}
				{#each victimSocialLinks as link (link.href)}
					<li>
						<a href={link.href} target="_blank" rel="noopener noreferrer" aria-label="{link.platform}{link.handle ? `: ${link.handle}` : ''}" title={link.handle ?? link.platform} class="tap inline-flex size-9 items-center justify-center rounded-lg outline-none transition-colors hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring">
							<SocialIcon platform={link.platform} class="size-4" />
						</a>
					</li>
				{/each}
			</ul>
		{/if}
		<EntityFacts incidents={cards} counterpart={{ label: t.nav.actors, count: data.actors.length, href: '#actores' }} />
	</RecordHero>

	<EntityBody incidents={cards} {filters} omit="victim" bare={cards.length <= 1 && !profile.length}>
		{#if cards.length > 1 && data.actors.length}
			<section id="actores" class="scroll-mt-24">
				<h2 class="mb-2 text-lg font-bold tracking-[-0.025em]">{shareLabels.actors}</h2>
				<CounterpartList items={data.actors} route="/atacantes" />
			</section>
		{/if}
		{#if profile.length}
			<section>
				<h2 class="mb-1 text-lg font-bold tracking-[-0.025em]">{t.incident.targetProfile}</h2>
				<ProfileList max={5} moreLabel={t.incident.showMore} lessLabel={t.incident.showLess} rows={profile} />
			</section>
		{/if}
		{#snippet report()}
			<RecordCorrectionDialog recordType="objective" recordId={victim.id} recordTitle={victim.name} />
		{/snippet}
	</EntityBody>
</main>
