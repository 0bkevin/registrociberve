<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';
	import { Globe } from '@lucide/svelte';

	import EntityMark from '$lib/components/EntityMark.svelte';
	import ProfileList from '$lib/components/ProfileList.svelte';
	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';
	import RecordShareMenu from '$lib/components/RecordShareMenu.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import ActivityMatrix, { worthCharting } from '$lib/components/registry/ActivityMatrix.svelte';
	import CounterpartList from '$lib/components/registry/CounterpartList.svelte';
	import EntityFacts from '$lib/components/registry/EntityFacts.svelte';
	import { ListFilters } from '$lib/components/registry/filters.svelte';
	import LinkedIncidents, { LINKED_FACETS, LINKED_SORTS } from '$lib/components/registry/LinkedIncidents.svelte';
	import RecordHero from '$lib/components/registry/RecordHero.svelte';
	import RecordSection from '$lib/components/registry/RecordSection.svelte';
	import type { IncidentCardData } from '$lib/components/registry/types';
	import SocialIcon from '$lib/components/SocialIcon.svelte';
	import { buildRecordSocialImagePath } from '$lib/share/recordShareContent';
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

	type Incident = PageData['record']['incidents'][number];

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
	const yearOf = (date: string | null | undefined) => date?.slice(0, 4) ?? null;
	function countByLabel<T>(items: T[], getLabel: (item: T) => string | null | undefined, limit = 5) {
		const counts = new Map<string, { label: string; value: number }>();
		for (const item of items) {
			const label = getLabel(item)?.trim();
			if (!label) continue;
			const key = label.toLocaleLowerCase();
			const current = counts.get(key);
			counts.set(key, { label: current?.label ?? label, value: (current?.value ?? 0) + 1 });
		}
		return [...counts.values()].sort((a, b) => b.value - a.value || a.label.localeCompare(b.label)).slice(0, limit);
	}
	function yearlyItems(items: Incident[]) {
		return countByLabel(items, (incident) => yearOf(incident.incident_date), 16).sort(
			(a, b) => Number(a.label) - Number(b.label)
		);
	}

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
	const activeRange = $derived.by(() => {
		const first = yearOf(summary.first_incident_date);
		const last = yearOf(summary.last_incident_date);
		if (first && last && first !== last) return `${first}-${last}`;
		return first ?? last ?? t.recent.undated;
	});
	const rankText = $derived(
		record.share_stats.rank
			? `#${fmtNum(record.share_stats.rank)} / ${fmtNum(record.share_stats.victim_total)}`
			: null
	);
	const victimYearItems = $derived(yearlyItems(uniqueIncidents));
	const topActorItems = $derived(
		countByLabel(incidents, (incident) => incident.attacker_name ?? t.recent.unknownActor)
	);
	// The yearly series of the share image. The year series is continuous and starts at the target's first
	// active year (its first recorded incident), running through the last, so the
	// timeline begins when the target first appears; quiet years in between are zero.
	const yearSeries = $derived.by(() => {
		if (victimYearItems.length === 0) return [];
		const counts = new Map(victimYearItems.map((item) => [Number(item.label), item.value]));
		const years = [...counts.keys()];
		const min = Math.min(...years);
		const max = Math.max(...years);
		const out: { label: string; count: number }[] = [];
		for (let year = min; year <= max; year++) out.push({ label: String(year), count: counts.get(year) ?? 0 });
		return out;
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
		incidents: t.incident.statIncidents,
		confirmed: t.incident.confirmedCount,
		rank: lang === 'es' ? 'Rango' : 'Rank',
		targetKind: lang === 'es' ? 'Tipo de objetivo' : 'Target kind',
		criticality: lang === 'es' ? 'Criticidad' : 'Criticality',
		publicService: lang === 'es' ? 'Servicio público' : 'Public service',
		active: lang === 'es' ? 'Activo' : 'Active',
		employees: lang === 'es' ? 'Empleados' : 'Employees',
		yearly: lang === 'es' ? 'Incidentes por año' : 'Incidents by year',
		actors: lang === 'es' ? 'Actores vinculados' : 'Linked actors'
	});
	// Lollipop timeline points; the peak year is highlighted (latest on a tie). A
	// single active year still shows, so the feature zone is never half-empty.
	const shareTimeline = $derived.by(() => {
		if (yearSeries.length === 0) return null;
		let peak = -1;
		let peakVal = -1;
		yearSeries.forEach((point, index) => {
			if (point.count >= peakVal) {
				peakVal = point.count;
				peak = index;
			}
		});
		return {
			title: shareLabels.yearly,
			points: yearSeries.map((point, index) => ({
				year: point.label,
				value: point.count,
				highlight: index === peak && peakVal > 0
			}))
		};
	});
	const shareImage = $derived.by(() => ({
		lang,
		kind: lang === 'es' ? 'Objetivo' : 'Target',
		logo: victim.logo_path,
		eyebrow: descriptors || (victim.organization_type ? orgTypeLabel(victim.organization_type, lang) : null),
		title: shareTitle,
		description: [victim.domain, victim.country].filter(Boolean).join(' · ') || null,
		metrics: [
			{
				label: shareLabels.incidents,
				value: `${fmtNum(summary.incident_count)} / ${fmtNum(record.share_stats.registry_total)}`,
				strong: true
			},
			{ label: shareLabels.confirmed, value: fmtNum(summary.confirmed_count) },
			{ label: shareLabels.rank, value: rankText },
			{ label: shareLabels.active, value: activeRange },
			{ label: shareLabels.employees, value: employeeRange }
		].filter((metric) => metric.value != null && metric.value !== '').slice(0, 4),
		timeline: shareTimeline,
		ranked:
			topActorItems.length > 0
				? {
						title: shareLabels.actors,
						items: topActorItems.map((item, index) => ({
							label: item.label,
							value: item.value,
							highlight: index === 0
						}))
					}
				: null,
		footnote:
			lang === 'es'
				? `Actividad registrada: ${activeRange}. Abre la ficha para ver contexto y casos vinculados.`
				: `Recorded activity: ${activeRange}. Open the record for context and linked cases.`
	}));
	const socialImagePath = $derived(buildRecordSocialImagePath(shareImage));
	const socialImageAlt = $derived(
		lang === 'es'
			? `Imagen social del objetivo: ${shareTitle}`
			: `Social image for target: ${shareTitle}`
	);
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
	image={socialImagePath}
	imageAlt={socialImageAlt}
	locale={localeFor(lang)}
	structuredData={victimStructuredData}
/>

<main class="bg-background pb-24 text-foreground">
	<RecordHero tone="confirmed" back={{ href: localizedPath('/victimas', lang), label: t.incident.backTargets }}>
		{#snippet actions()}
			<RecordShareMenu {lang} title={shareTitle} text={seoDescription} url={shareUrl} image={shareImage} />
		{/snippet}
		<div class="flex flex-col gap-5 sm:flex-row sm:items-center sm:gap-7">
			<EntityMark name={victim.name} src={victim.logo_path} size="2xl" loading="eager" />
			<div class="min-w-0">
				{#if descriptors}<p class="text-sm font-semibold text-brand">{descriptors}</p>{/if}
				<h1 class="mt-1.5 max-w-[26ch] text-[clamp(1.65rem,0.9rem+3.5vw,3.25rem)] leading-[1.06] font-bold tracking-[-0.04em] text-balance [overflow-wrap:anywhere]">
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
		<EntityFacts incidents={cards} counterpart={{ label: t.nav.actors, count: data.actors.length }} />
	</RecordHero>

	<div class="mx-auto max-w-6xl space-y-16 px-5 pt-12 sm:space-y-20 sm:px-6 sm:pt-16">
		<div class="grid grid-cols-1 items-start gap-14 lg:grid-cols-[minmax(0,1fr)_20rem] lg:gap-16">
			<div class="min-w-0 space-y-14 sm:space-y-16">
				{#if cards.length > 1}
					{#if worthCharting(cards)}<RecordSection title={lang === 'es' ? 'Actividad' : 'Activity'}>
						<ActivityMatrix incidents={cards} types={filters.list('type')} years={filters.list('year')} ontype={(v) => filters.toggle('type', v)} onyear={(v) => filters.toggle('year', v)} />
					</RecordSection>{/if}
					{#if data.actors.length}
						<RecordSection title={shareLabels.actors}>
							<CounterpartList items={data.actors} route="/atacantes" />
						</RecordSection>
					{/if}
				{:else}
					<LinkedIncidents incidents={cards} {filters} omit="victim" />
				{/if}
			</div>

			<aside class="space-y-9">
				<section class="rounded-[14px] border border-border bg-card p-5">
					<h2 class="mb-2 text-lg font-bold tracking-[-0.025em]">{t.incident.targetProfile}</h2>
					<ProfileList
						max={6}
						moreLabel={t.incident.showMore}
						lessLabel={t.incident.showLess}
						rows={[
							{ label: t.incident.sector, value: sectorLabel(victim.sector, lang) },
							...(victim.industry ? [{ label: t.incident.industry, value: humanize(victim.industry), capitalize: true }] : []),
							{ label: t.incident.orgType, value: orgTypeLabel(victim.organization_type, lang) },
							{ label: shareLabels.targetKind, value: victimKindLabel(victim.victim_kind, lang) },
							{ label: shareLabels.criticality, value: criticalityLabel(victim.criticality, lang) },
							{ label: shareLabels.publicService, value: victim.public_service == null ? t.incident.unknown : victim.public_service ? (lang === 'es' ? 'Sí' : 'Yes') : 'No' },
							...(victimWebsiteHref && victim.domain ? [] : [{ label: t.incident.domain, value: victim.domain ?? t.incident.noDomain, mono: !!victim.domain }]),
							...(employeeRange ? [{ label: t.incident.employees, value: employeeRange, num: true }] : [])
						]}
					/>
				</section>
				<RecordCorrectionDialog recordType="objective" recordId={victim.id} recordTitle={victim.name} class="w-full justify-center" />
			</aside>
		</div>

		{#if cards.length > 1}<LinkedIncidents incidents={cards} {filters} omit="victim" />{/if}
	</div>
</main>
