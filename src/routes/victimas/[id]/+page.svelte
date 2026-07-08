<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';
	import { ArrowLeft, ChevronRight, Globe } from '@lucide/svelte';

	import AreaTrend from '$lib/components/charts/AreaTrend.svelte';
	import BarList from '$lib/components/charts/BarList.svelte';
	import EntityMark from '$lib/components/EntityMark.svelte';
	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';
	import RecordShareMenu from '$lib/components/RecordShareMenu.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import SocialIcon from '$lib/components/SocialIcon.svelte';
	import { buildRecordSocialImagePath } from '$lib/share/recordShareContent';
	import { safeExternalUrl } from '$lib/security/url';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { copy, criticalityLabel, formatDate, orgTypeLabel, sectorLabel, typeLabel, victimKindLabel } from '$lib/i18n';
	import {
		buildSeoTitle,
		compactText,
		createBreadcrumbJsonLd,
		localeFor,
		localizedUrl,
		schemaLanguageFor,
		type JsonLd
	} from '$lib/seo';

	type Incident = {
		id: string;
		title: string | null;
	short_description: string | null;
	incident_type: string | null;
	impact_level: string | null;
	incident_date: string | null;
		attacker_name: string | null;
		attacker_type: string | null;
	};

	type VictimRecord = {
		victim: {
			id: string;
			name: string | null;
			website_url: string | null;
			domain: string | null;
			sector: string | null;
			industry: string | null;
			organization_type: string | null;
			victim_kind: string | null;
			criticality: string | null;
			public_service: boolean | null;
			country: string | null;
			country_code: string | null;
			state: string | null;
			city: string | null;
			employee_count_min: number | null;
			employee_count_max: number | null;
			social_links: { platform: string; url: string; handle?: string }[];
			logo_path: string | null;
		};
	summary: {
		incident_count: number;
		first_incident_date: string | null;
		last_incident_date: string | null;
		high_impact_count: number;
	};
	share_stats: {
		registry_total: number;
		victim_total: number;
		rank: number | null;
	};
	incidents: Incident[];
};

	let { data }: { data: { record: VictimRecord } } = $props();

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
	const incidentHref = (incident: Incident) => `/incidentes/${encodeURIComponent(incident.id)}`;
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
			return `${victim.employee_count_min}–${victim.employee_count_max}`;
		if (victim.employee_count_min) return `${victim.employee_count_min}+`;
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
	// Rows for the on-page activity picture, reusing the same tallies that feed the
	// share image. The year series is continuous and starts at the target's first
	// active year (its first recorded incident), running through the last, so the
	// timeline begins when the target first appears; quiet years in between are zero.
	// A single active year is not a trend, so the chart only shows with two or more.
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
	const showYearTrend = $derived(yearSeries.length >= 2);
	const topActorRows = $derived(topActorItems.map((item) => ({ label: item.label, count: item.value })));
	const seoTitle = $derived(buildSeoTitle(compactText(victim.name, t.recent.unknownTarget, 78)));
	const seoDescription = $derived(
		compactText(
			`${victim.name ?? t.recent.unknownTarget} appears in ${summary.incident_count} ${summary.incident_count === 1 ? 'documented incident' : 'documented incidents'} in RegistroCiberVE${descriptors ? ` (${descriptors})` : ''}${victim.domain ? `, domain ${victim.domain}` : ''}.`,
			`${victim.name ?? t.recent.unknownTarget} target profile in RegistroCiberVE.`
		)
	);
	const canonicalPath = $derived(`/victimas/${encodeURIComponent(victim.id)}`);
	const shareUrl = $derived(localizedUrl(canonicalPath, page.url.origin, lang));
	const shareTitle = $derived(victim.name ?? t.recent.unknownTarget);
	const shareLabels = $derived({
		incidents: t.incident.statIncidents,
		highImpact: t.incident.highImpact,
		rank: lang === 'es' ? 'Rango' : 'Rank',
		targetKind: lang === 'es' ? 'Tipo de objetivo' : 'Target kind',
		criticality: lang === 'es' ? 'Criticidad' : 'Criticality',
		publicService: lang === 'es' ? 'Servicio publico' : 'Public service',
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
			{ label: shareLabels.highImpact, value: fmtNum(summary.high_impact_count) },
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

<main class="bg-background text-foreground">
	<div class="mx-auto max-w-6xl px-6 py-10">
		<div class="flex items-center justify-between gap-4">
			<a
				href="/victimas"
				class="group inline-flex min-w-0 items-center gap-2 text-sm font-medium text-muted-foreground transition-colors outline-none hover:text-brand focus-visible:underline"
			>
				<ArrowLeft class="size-4 shrink-0 transition-transform group-hover:-translate-x-0.5" />
				<span class="truncate">{t.incident.backTargets}</span>
			</a>
			<RecordShareMenu lang={lang} title={shareTitle} text={seoDescription} url={shareUrl} image={shareImage} />
		</div>

		<header class="mt-6">
			<span
				class="inline-flex items-center gap-1.5 rounded-md bg-primary px-2.5 py-1 text-xs font-semibold tracking-wide text-primary-foreground uppercase"
			>
				{t.incident.target}
			</span>

			<div class="mt-4 flex flex-col gap-3 sm:flex-row sm:items-center sm:gap-5">
				<EntityMark name={victim.name} src={victim.logo_path} size="2xl" loading="eager" class="shrink-0" />
				<h1 class="text-balance text-3xl leading-[1.08] font-bold tracking-tight text-foreground sm:min-w-0 sm:flex-1 sm:text-4xl md:text-5xl">
					{victim.name ?? t.recent.unknownTarget}
				</h1>
			</div>

			{#if descriptors || victim.domain}
				<p class="mt-5 flex flex-wrap items-center gap-x-3 gap-y-1 text-lg text-muted-foreground">
					{#if descriptors}<span>{descriptors}</span>{/if}
					{#if descriptors && victim.domain}<span class="text-muted-foreground/40" aria-hidden="true">·</span>{/if}
					{#if victim.domain}<span class="font-mono text-base">{victim.domain}</span>{/if}
				</p>
			{/if}
		</header>

		<!-- Key figures: the target's recorded activity at a glance, in the registry's
		     ledger voice (border-first, no decorative elevation). -->
		<dl class="mt-8 grid grid-cols-2 gap-3 sm:grid-cols-4 sm:gap-4">
			<div class="rounded-lg border border-border bg-card p-4">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.statIncidents}</dt>
				<dd class="figure-num mt-2 text-3xl font-semibold text-foreground">{fmtNum(summary.incident_count)}</dd>
			</div>
			<div class="rounded-lg border border-border bg-card p-4">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.highImpact}</dt>
				<dd class="figure-num mt-2 text-3xl font-semibold text-foreground">{fmtNum(summary.high_impact_count)}</dd>
			</div>
			<div class="rounded-lg border border-border bg-card p-4">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.firstSeen}</dt>
				<dd class="tnum mt-2 text-base font-semibold text-foreground">{formatDate(summary.first_incident_date, lang) ?? t.recent.undated}</dd>
			</div>
			<div class="rounded-lg border border-border bg-card p-4">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.latestSeen}</dt>
				<dd class="tnum mt-2 text-base font-semibold text-foreground">{formatDate(summary.last_incident_date, lang) ?? t.recent.undated}</dd>
			</div>
		</dl>

		<!-- Activity picture: a temporal area trend for incidents by year (reads
		     left-to-right as a timeline, gap-filled) beside a ranked bar list of the
		     actors most linked to this target. Both are pure-token marks: wine. -->
		{#if showYearTrend || topActorRows.length > 0}
			<div class="mt-3 grid gap-3 sm:mt-4 sm:grid-cols-2 sm:gap-4">
				{#if showYearTrend}
					<div class="rounded-lg border border-border bg-card p-4">
						<h2 class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{shareLabels.yearly}</h2>
						<AreaTrend points={yearSeries} format={fmtNum} unit={lang === 'es' ? 'incidentes' : 'incidents'} class="mt-4" />
					</div>
				{/if}
				{#if topActorRows.length > 0}
					<div class="rounded-lg border border-border bg-card p-4">
						<h2 class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{shareLabels.actors}</h2>
						<BarList rows={topActorRows} format={fmtNum} max={5} class="mt-3" />
					</div>
				{/if}
			</div>
		{/if}

		<div class="mt-14 grid grid-cols-1 items-start gap-12 lg:grid-cols-[1fr_320px] lg:gap-16">
			<div class="space-y-14">
				<section>
					<h2 class="mb-5 text-xl font-bold text-foreground sm:mb-7 sm:text-2xl">{t.incident.linkedIncidents}</h2>

					{#if incidents.length > 0}
						<div class="space-y-3 sm:space-y-4">
							{#each incidents as incident (incident.id)}
								<a
									href={incidentHref(incident)}
									class="group flex items-center gap-4 rounded-xl border border-border bg-card px-4 py-3.5 outline-none transition duration-200 [transition-timing-function:cubic-bezier(0.22,1,0.36,1)] hover:-translate-y-px hover:border-brand/40 hover:shadow-[0_10px_28px_-12px] hover:shadow-brand/35 focus-visible:border-brand/40 focus-visible:ring-2 focus-visible:ring-brand sm:px-5 sm:py-4"
								>
									<div class="min-w-0 flex-1">
										<!-- kicker: type + date -->
										<div class="flex flex-col gap-0.5 sm:flex-row sm:items-center sm:justify-between sm:gap-3">
											<span class="truncate text-[11px] font-bold tracking-wider text-brand uppercase">
												{typeLabel(incident.incident_type, lang)}
											</span>
											<time class="tnum shrink-0 text-xs text-muted-foreground">
												{formatDate(incident.incident_date, lang) ?? t.recent.undated}
											</time>
										</div>

										<!-- title: the hero of the card -->
										<h3
											class="mt-1.5 line-clamp-2 text-base leading-snug font-bold text-foreground transition-colors group-hover:text-brand sm:text-lg"
										>
											{incident.title ?? incident.id}
										</h3>

										{#if incident.short_description}
											<p class="mt-1.5 line-clamp-2 text-sm leading-relaxed text-muted-foreground max-sm:hidden">
												{incident.short_description}
											</p>
										{/if}

										<!-- cross-reference: actor -->
										<div class="mt-2 min-w-0 text-sm">
											<span class="block truncate font-medium text-brand">{incident.attacker_name ?? t.recent.unknownActor}</span>
										</div>
									</div>

									<ChevronRight
										class="hidden size-4 shrink-0 self-center text-muted-foreground/35 transition-all duration-200 ease-out group-hover:translate-x-0.5 group-hover:text-brand sm:block"
									/>
								</a>
							{/each}
						</div>
					{:else}
						<p class="text-muted-foreground">{t.incident.noIncidents}</p>
					{/if}
				</section>
			</div>

			<aside class="space-y-10 lg:sticky lg:top-24">
				<RecordCorrectionDialog
					recordType="objective"
					recordId={victim.id}
					recordTitle={victim.name}
					class="w-full justify-center"
				/>

				<section>
					<div class="mb-4 flex items-center gap-2 text-muted-foreground">
						<Globe class="size-4 shrink-0" />
						<h3 class="text-xs font-bold tracking-widest uppercase">{t.incident.targetProfile}</h3>
					</div>

					{#if victimWebsiteHref || victimSocialLinks.length > 0}
						<div class="mb-6 flex flex-wrap gap-2">
							{#if victimWebsiteHref}
								<a
									href={victimWebsiteHref}
									target="_blank"
									rel="noopener noreferrer"
									aria-label={t.incident.website}
									title={t.incident.website}
									class="inline-flex size-9 items-center justify-center rounded-lg border border-border text-muted-foreground transition-colors outline-none hover:border-brand/40 hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
								>
									<Globe class="size-4" />
								</a>
							{/if}
							{#each victimSocialLinks as link (link.href)}
								<a
									href={link.href}
									target="_blank"
									rel="noopener noreferrer"
									aria-label={link.handle ?? link.platform}
									title={link.handle ?? link.platform}
									class="inline-flex size-9 items-center justify-center rounded-lg border border-border text-muted-foreground transition-colors outline-none hover:border-brand/40 hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
								>
									<SocialIcon platform={link.platform} class="size-4" />
								</a>
							{/each}
						</div>
					{/if}

					<dl class="space-y-4 text-sm">
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{t.incident.domain}</dt>
							<dd class="font-mono text-base font-bold text-foreground">{victim.domain ?? t.incident.noDomain}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{t.incident.sector}</dt>
							<dd class="text-base font-bold text-foreground">{sectorLabel(victim.sector, lang)}</dd>
						</div>
						{#if victim.industry}
							<div class="flex flex-col gap-1 border-b border-border pb-3">
								<dt class="font-medium text-muted-foreground">{t.incident.industry}</dt>
								<dd class="text-base font-bold text-foreground capitalize">{humanize(victim.industry)}</dd>
							</div>
						{/if}
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{t.incident.orgType}</dt>
							<dd class="text-base font-bold text-foreground">{orgTypeLabel(victim.organization_type, lang)}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{shareLabels.targetKind}</dt>
							<dd class="text-base font-bold text-foreground">{victimKindLabel(victim.victim_kind, lang)}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{shareLabels.criticality}</dt>
							<dd class="text-base font-bold text-foreground">{criticalityLabel(victim.criticality, lang)}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{shareLabels.publicService}</dt>
							<dd class="text-base font-bold text-foreground">{victim.public_service ? (lang === 'es' ? 'Si' : 'Yes') : 'No'}</dd>
						</div>
						{#if employeeRange}
							<div class="flex flex-col gap-1 border-b border-border pb-3">
								<dt class="font-medium text-muted-foreground">{t.incident.employees}</dt>
								<dd class="tnum text-base font-bold text-foreground">{employeeRange}</dd>
							</div>
						{/if}
					</dl>
				</section>
			</aside>
		</div>
	</div>
</main>
