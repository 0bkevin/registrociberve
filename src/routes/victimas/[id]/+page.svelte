<script lang="ts">
	import { page } from '$app/state';
	import { getContext, untrack } from 'svelte';
	import { ArrowLeft, Check, ChevronDown, ChevronRight, Globe, Search } from '@lucide/svelte';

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
	import { copy, criticalityLabel, formatDate, orgTypeLabel, sectorLabel, severityLabel, typeLabel, victimKindLabel } from '$lib/i18n';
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

	// ── Linked-incident search / filter / sort ──────────────────────────────
	// Mirrors the directory's controls so a heavily-linked target stays browsable.
	type IncidentSort = 'date_desc' | 'date_asc' | 'title_asc' | 'actor_asc';
	const INCIDENT_SORTS: IncidentSort[] = ['date_desc', 'date_asc', 'title_asc', 'actor_asc'];
	// Only surface the controls once a record has enough linked incidents to warrant them.
	const INCIDENT_CONTROLS_THRESHOLD = 5;

	// Seed the controls from the URL so a filtered/sorted view is shareable and
	// survives reload; changes are mirrored back with history.replaceState below,
	// the same shallow-URL convention the incidents directory uses.
	const initialParams = untrack(() => page.url.searchParams);
	const initialSort = initialParams.get('sort');
	let incidentSearch = $state(initialParams.get('search') ?? '');
	let incidentTypeFilter = $state(initialParams.get('type') ?? 'all');
	let incidentImpactFilter = $state(initialParams.get('impact') ?? 'all');
	let incidentSort = $state<IncidentSort>(
		INCIDENT_SORTS.includes(initialSort as IncidentSort) ? (initialSort as IncidentSort) : 'date_desc'
	);

	const incidentTypeOptions = $derived(
		[...new Set(incidents.map((i) => i.incident_type).filter((v): v is string => Boolean(v)))].sort()
	);
	const incidentImpactOptions = $derived(
		[...new Set(incidents.map((i) => i.impact_level).filter((v): v is string => Boolean(v)))].sort()
	);

	const filteredIncidents = $derived.by(() => {
		const q = incidentSearch.trim().toLowerCase();
		return incidents
			.filter((incident) => {
				const matchesSearch =
					q.length === 0 ||
					[incident.title, incident.short_description, incident.attacker_name, typeLabel(incident.incident_type, lang)]
						.filter(Boolean)
						.join(' ')
						.toLowerCase()
						.includes(q);
				const matchesType = incidentTypeFilter === 'all' || incident.incident_type === incidentTypeFilter;
				const matchesImpact = incidentImpactFilter === 'all' || incident.impact_level === incidentImpactFilter;
				return matchesSearch && matchesType && matchesImpact;
			})
			.sort((l, r) => {
				if (incidentSort === 'date_asc') return (l.incident_date ?? '').localeCompare(r.incident_date ?? '');
				if (incidentSort === 'title_asc') return (l.title ?? l.id).localeCompare(r.title ?? r.id);
				if (incidentSort === 'actor_asc') return (l.attacker_name ?? '').localeCompare(r.attacker_name ?? '');
				return (r.incident_date ?? '').localeCompare(l.incident_date ?? '');
			});
	});

	const hasIncidentFilters = $derived(
		incidentSearch.trim() !== '' || incidentTypeFilter !== 'all' || incidentImpactFilter !== 'all'
	);
	function resetIncidentFilters() {
		incidentSearch = '';
		incidentTypeFilter = 'all';
		incidentImpactFilter = 'all';
	}
	const showIncidentControls = $derived(incidents.length > INCIDENT_CONTROLS_THRESHOLD);

	// Reflect the active filters in the URL without a navigation (no load re-run,
	// no scroll jump), mirroring the directory's history.replaceState approach.
	$effect(() => {
		const params = new URLSearchParams();
		if (incidentSearch.trim()) params.set('search', incidentSearch.trim());
		if (incidentTypeFilter !== 'all') params.set('type', incidentTypeFilter);
		if (incidentImpactFilter !== 'all') params.set('impact', incidentImpactFilter);
		if (incidentSort !== 'date_desc') params.set('sort', incidentSort);
		const query = params.toString();
		history.replaceState(history.state, '', query ? `${page.url.pathname}?${query}` : page.url.pathname);
	});

	const incidentSortKeys: { key: IncidentSort; label: () => string }[] = [
		{ key: 'date_desc', label: () => t.directory.sortOptions.date_desc },
		{ key: 'date_asc', label: () => t.directory.sortOptions.date_asc },
		{ key: 'title_asc', label: () => t.directory.sortOptions.title_asc },
		{ key: 'actor_asc', label: () => t.incident.sortActorAsc }
	];
	const incidentSortLabel = $derived(incidentSortKeys.find((s) => s.key === incidentSort)?.label() ?? '');

	let incidentTypeOpen = $state(false);
	let incidentImpactOpen = $state(false);
	let incidentSortOpen = $state(false);

	function clickOutside(node: HTMLElement, onOutside: () => void) {
		const handler = (ev: MouseEvent) => {
			if (!node.contains(ev.target as Node)) onOutside();
		};
		document.addEventListener('mousedown', handler, true);
		return {
			destroy() {
				document.removeEventListener('mousedown', handler, true);
			}
		};
	}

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

<svelte:window
	onkeydown={(ev) =>
		ev.key === 'Escape' &&
		((incidentTypeOpen = false), (incidentImpactOpen = false), (incidentSortOpen = false))}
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
		<dl class="mt-6 grid grid-cols-2 gap-px overflow-hidden rounded-xl border border-border bg-border sm:mt-8 sm:grid-cols-4">
			<div class="bg-card p-4 sm:p-5">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.statIncidents}</dt>
				<dd class="figure-num mt-2 text-3xl font-semibold text-foreground">{fmtNum(summary.incident_count)}</dd>
			</div>
			<div class="bg-card p-4 sm:p-5">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.highImpact}</dt>
				<dd class="figure-num mt-2 text-3xl font-semibold text-foreground">{fmtNum(summary.high_impact_count)}</dd>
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

		<!-- Activity picture: a temporal area trend for incidents by year (reads
		     left-to-right as a timeline, gap-filled) beside a ranked bar list of the
		     actors most linked to this target. Both are pure-token marks: wine. -->
		{#if showYearTrend || topActorRows.length > 0}
			<!-- Activity picture is supplementary context: hidden on phones to cut
			     clutter, shown from the small breakpoint up. -->
			<div class="mt-3 hidden gap-3 sm:mt-4 sm:grid sm:grid-cols-2 sm:gap-4">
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

		<div class="mt-10 grid grid-cols-1 items-start gap-10 sm:mt-14 lg:grid-cols-[1fr_320px] lg:gap-16">
			<div class="space-y-14">
				<section>
					<div class="mb-5 flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1 sm:mb-7">
						<h2 class="text-xl font-bold text-foreground sm:text-2xl">{t.incident.linkedIncidents}</h2>
						{#if showIncidentControls}
							<div class="flex items-baseline gap-3">
								<span class="tnum text-sm text-muted-foreground">
									{t.directory.resultCount(filteredIncidents.length, incidents.length)}
								</span>
								{#if hasIncidentFilters}
									<button
										type="button"
										onclick={resetIncidentFilters}
										class="text-sm font-medium text-brand underline-offset-4 transition-colors outline-none hover:underline focus-visible:underline"
									>
										{t.directory.clearFilters}
									</button>
								{/if}
							</div>
						{/if}
					</div>

					{#if showIncidentControls}
						<div class="mb-6 flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-center sm:gap-2">
							<!-- Search -->
							<label class="relative w-full sm:min-w-[13rem] sm:flex-1">
								<Search
									class="pointer-events-none absolute top-1/2 left-3.5 size-4 -translate-y-1/2 text-muted-foreground"
								/>
								<input
									bind:value={incidentSearch}
									type="search"
									aria-label={t.incident.filterSearchActors}
									class="h-11 w-full rounded-lg border border-transparent bg-muted/50 pr-3.5 pl-10 text-sm text-foreground transition-colors outline-none placeholder:text-muted-foreground focus-visible:border-ring focus-visible:bg-background focus-visible:ring-2 focus-visible:ring-ring/30"
									placeholder={t.incident.filterSearchActors}
								/>
							</label>

							<div class="grid grid-cols-2 gap-2 sm:contents">
								<!-- Type facet -->
								{#if incidentTypeOptions.length > 1}
									<div class="relative sm:ml-auto" use:clickOutside={() => (incidentTypeOpen = false)}>
										<button
											type="button"
											onclick={() => {
												incidentTypeOpen = !incidentTypeOpen;
												incidentImpactOpen = false;
												incidentSortOpen = false;
											}}
											aria-expanded={incidentTypeOpen}
											aria-haspopup="listbox"
											class={[
												'inline-flex h-9 items-center gap-1.5 rounded-lg border bg-transparent px-3 text-sm transition-colors outline-none focus-visible:ring-2 focus-visible:ring-ring/30 aria-expanded:bg-muted max-sm:w-full max-sm:justify-center',
												incidentTypeFilter !== 'all'
													? 'border-brand/30 text-foreground'
													: 'border-border text-muted-foreground hover:bg-muted hover:text-foreground'
											]}
										>
											<span class="shrink-0 text-muted-foreground">{t.directory.facets.type}:</span>
											<span class="min-w-0 flex-1 truncate font-medium {incidentTypeFilter !== 'all' ? 'text-brand' : 'text-foreground'}">
												{incidentTypeFilter === 'all' ? t.directory.anyOption : typeLabel(incidentTypeFilter, lang)}
											</span>
											<ChevronDown class="size-3.5 shrink-0 opacity-60" />
										</button>

										{#if incidentTypeOpen}
											<div
												role="listbox"
												tabindex="-1"
												class="absolute right-0 z-40 mt-2 max-h-72 w-56 max-w-[calc(100vw-2.5rem)] origin-top-right overflow-y-auto rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg max-sm:right-auto max-sm:left-0"
											>
												<button
													type="button"
													role="option"
													aria-selected={incidentTypeFilter === 'all'}
													onclick={() => {
														incidentTypeFilter = 'all';
														incidentTypeOpen = false;
													}}
													class={[
														'flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm transition-colors outline-none hover:bg-muted focus-visible:bg-muted',
														incidentTypeFilter === 'all' ? 'text-foreground' : 'text-muted-foreground'
													]}
												>
													<span class="flex-1">{t.directory.anyOption}</span>
													{#if incidentTypeFilter === 'all'}<Check class="size-4 text-brand" />{/if}
												</button>
												{#each incidentTypeOptions as opt (opt)}
													<button
														type="button"
														role="option"
														aria-selected={incidentTypeFilter === opt}
														onclick={() => {
															incidentTypeFilter = opt;
															incidentTypeOpen = false;
														}}
														class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
													>
														<span class="flex-1 truncate">{typeLabel(opt, lang)}</span>
														{#if incidentTypeFilter === opt}<Check class="size-4 text-brand" />{/if}
													</button>
												{/each}
											</div>
										{/if}
									</div>
								{/if}

								<!-- Impact facet -->
								{#if incidentImpactOptions.length > 1}
									<div class="relative" use:clickOutside={() => (incidentImpactOpen = false)}>
										<button
											type="button"
											onclick={() => {
												incidentImpactOpen = !incidentImpactOpen;
												incidentTypeOpen = false;
												incidentSortOpen = false;
											}}
											aria-expanded={incidentImpactOpen}
											aria-haspopup="listbox"
											class={[
												'inline-flex h-9 items-center gap-1.5 rounded-lg border bg-transparent px-3 text-sm transition-colors outline-none focus-visible:ring-2 focus-visible:ring-ring/30 aria-expanded:bg-muted max-sm:w-full max-sm:justify-center',
												incidentImpactFilter !== 'all'
													? 'border-brand/30 text-foreground'
													: 'border-border text-muted-foreground hover:bg-muted hover:text-foreground'
											]}
										>
											<span class="shrink-0 text-muted-foreground">{t.incident.filterImpact}:</span>
											<span class="min-w-0 flex-1 truncate font-medium {incidentImpactFilter !== 'all' ? 'text-brand' : 'text-foreground'}">
												{incidentImpactFilter === 'all' ? t.directory.anyOption : severityLabel(incidentImpactFilter, lang)}
											</span>
											<ChevronDown class="size-3.5 shrink-0 opacity-60" />
										</button>

										{#if incidentImpactOpen}
											<div
												role="listbox"
												tabindex="-1"
												class="absolute right-0 z-40 mt-2 max-h-72 w-52 max-w-[calc(100vw-2.5rem)] origin-top-right overflow-y-auto rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg"
											>
												<button
													type="button"
													role="option"
													aria-selected={incidentImpactFilter === 'all'}
													onclick={() => {
														incidentImpactFilter = 'all';
														incidentImpactOpen = false;
													}}
													class={[
														'flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm transition-colors outline-none hover:bg-muted focus-visible:bg-muted',
														incidentImpactFilter === 'all' ? 'text-foreground' : 'text-muted-foreground'
													]}
												>
													<span class="flex-1">{t.directory.anyOption}</span>
													{#if incidentImpactFilter === 'all'}<Check class="size-4 text-brand" />{/if}
												</button>
												{#each incidentImpactOptions as opt (opt)}
													<button
														type="button"
														role="option"
														aria-selected={incidentImpactFilter === opt}
														onclick={() => {
															incidentImpactFilter = opt;
															incidentImpactOpen = false;
														}}
														class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
													>
														<span class="flex-1 truncate">{severityLabel(opt, lang)}</span>
														{#if incidentImpactFilter === opt}<Check class="size-4 text-brand" />{/if}
													</button>
												{/each}
											</div>
										{/if}
									</div>
								{/if}

								<!-- Sort -->
								<div class="relative max-sm:col-span-2" use:clickOutside={() => (incidentSortOpen = false)}>
									<button
										type="button"
										onclick={() => {
											incidentSortOpen = !incidentSortOpen;
											incidentTypeOpen = false;
											incidentImpactOpen = false;
										}}
										aria-expanded={incidentSortOpen}
										aria-haspopup="listbox"
										class="inline-flex h-9 items-center gap-1.5 rounded-lg border border-border bg-transparent px-3 text-sm text-muted-foreground transition-colors outline-none hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring/30 aria-expanded:bg-muted aria-expanded:text-foreground max-sm:w-full max-sm:justify-center"
									>
										<span class="text-muted-foreground">{t.directory.sort}:</span>
										<span class="font-medium text-foreground">{incidentSortLabel}</span>
										<ChevronDown class="size-3.5 shrink-0 opacity-60" />
									</button>

									{#if incidentSortOpen}
										<div
											role="listbox"
											tabindex="-1"
											class="absolute right-0 z-40 mt-2 w-48 origin-top-right rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg"
										>
											{#each incidentSortKeys as s (s.key)}
												<button
													type="button"
													role="option"
													aria-selected={incidentSort === s.key}
													onclick={() => {
														incidentSort = s.key;
														incidentSortOpen = false;
													}}
													class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-2 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
												>
													<span class="flex-1">{s.label()}</span>
													{#if incidentSort === s.key}<Check class="size-4 text-brand" />{/if}
												</button>
											{/each}
										</div>
									{/if}
								</div>
							</div>
						</div>
					{/if}

					{#if incidents.length === 0}
						<p class="text-muted-foreground">{t.incident.noIncidents}</p>
					{:else if filteredIncidents.length > 0}
						<div class="space-y-3 sm:space-y-4">
							{#each filteredIncidents as incident (incident.id)}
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
						<div class="py-20 text-center sm:py-24">
							<p class="text-base font-semibold text-foreground">{t.incident.filterNoMatches}</p>
							<p class="mt-2 text-sm text-muted-foreground">{t.entity.emptyBody}</p>
							{#if hasIncidentFilters}
								<button
									type="button"
									onclick={resetIncidentFilters}
									class="mt-6 inline-flex h-10 items-center rounded-lg border border-border bg-transparent px-4 text-sm font-semibold text-foreground transition-colors outline-none hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring/30"
								>
									{t.directory.clearFilters}
								</button>
							{/if}
						</div>
					{/if}
				</section>
			</div>

			<aside class="space-y-10 lg:sticky lg:top-24">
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

				<RecordCorrectionDialog
					recordType="objective"
					recordId={victim.id}
					recordTitle={victim.name}
					class="w-full justify-center"
				/>
			</aside>
		</div>
	</div>
</main>
