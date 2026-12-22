<script lang="ts">
	import { page } from '$app/state';
	import { getContext, untrack } from 'svelte';
	import { ArrowLeft, Check, ChevronDown, ChevronRight, Search, User } from '@lucide/svelte';

	import AreaTrend from '$lib/components/charts/AreaTrend.svelte';
	import BarList from '$lib/components/charts/BarList.svelte';
	import ChipList from '$lib/components/ChipList.svelte';
	import EntityMark from '$lib/components/EntityMark.svelte';
	import EvidenceBadge from '$lib/components/EvidenceBadge.svelte';
	import ExpandableText from '$lib/components/ExpandableText.svelte';
	import ProfileList from '$lib/components/ProfileList.svelte';
	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';
	import RecordShareMenu from '$lib/components/RecordShareMenu.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { buildRecordSocialImagePath } from '$lib/share/recordShareContent';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { actorFormLabel, actorTypeLabel, copy, formatDate, motivationLabel, evidenceLevelLabel, technicalDescriptorLabel, typeLabel } from '$lib/i18n';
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

	type Incident = {
		id: string;
		title: string | null;
	short_description: string | null;
	incident_type: string | null;
	evidence_level: string | null;
	incident_date: string | null;
		victim_name: string | null;
		victim_sector: string | null;
		victim_country: string | null;
	};

	type AttackerRecord = {
		attacker: {
			id: string;
			name: string | null;
			aliases: string[];
			actor_type: string | null;
			actor_form: string | null;
			motivation: string | null;
			summary: string | null;
			malware_type: string | null;
			malware_family: string | null;
			variant: string | null;
			attack_vector: string | null;
			malware_types: string[];
			malware_families: string[];
			variants: string[];
			attack_vectors: string[];
			logo_path: string | null;
		};
	summary: {
		incident_count: number;
		first_incident_date: string | null;
		last_incident_date: string | null;
		confirmed_count: number;
	};
	share_stats: {
		registry_total: number;
		actor_total: number;
		rank: number | null;
	};
	incidents: Incident[];
};

	let { data }: { data: { record: AttackerRecord } } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));

	const record = $derived(data.record);
	const attacker = $derived(record.attacker);
	const summary = $derived(record.summary);
	const incidents = $derived(record.incidents);
	const uniqueIncidents = $derived.by(() => Array.from(new Map(incidents.map((incident) => [incident.id, incident])).values()));

	const descriptorLabel = (value: string | null | undefined, currentLang: typeof lang) =>
		technicalDescriptorLabel(value, currentLang) || t.incident.unknown;
	const incidentHref = (incident: Incident) => localizedPath(`/incidentes/${encodeURIComponent(incident.id)}`, lang);

	// ── Linked-incident search / filter / sort ──────────────────────────────
	// Mirrors the directory's controls so a heavily-linked actor stays browsable.
	type IncidentSort = 'date_desc' | 'date_asc' | 'title_asc' | 'target_asc';
	const INCIDENT_SORTS: IncidentSort[] = ['date_desc', 'date_asc', 'title_asc', 'target_asc'];
	// Only surface the controls once a record has enough linked incidents to warrant them.
	const INCIDENT_CONTROLS_THRESHOLD = 5;

	// Seed the controls from the URL so a filtered/sorted view is shareable and
	// survives reload; changes are mirrored back with history.replaceState below,
	// the same shallow-URL convention the incidents directory uses.
	const initialParams = untrack(() => page.url.searchParams);
	const initialSort = initialParams.get('sort');
	// Evidence levels in A–D order, for the evidence facet.
	const EVIDENCE_ORDER = ['confirmed', 'corroborated', 'claimed', 'disputed'];
	let incidentSearch = $state(initialParams.get('search') ?? '');
	let incidentTypeFilter = $state(initialParams.get('type') ?? 'all');
	let incidentEvidenceFilter = $state(initialParams.get('evidence') ?? 'all');
	let incidentSort = $state<IncidentSort>(
		INCIDENT_SORTS.includes(initialSort as IncidentSort) ? (initialSort as IncidentSort) : 'date_desc'
	);

	const incidentTypeOptions = $derived(
		[...new Set(incidents.map((i) => i.incident_type).filter((v): v is string => Boolean(v)))].sort()
	);
	const incidentEvidenceOptions = $derived(
		EVIDENCE_ORDER.filter((level) => incidents.some((i) => i.evidence_level === level))
	);

	const filteredIncidents = $derived.by(() => {
		const q = incidentSearch.trim().toLowerCase();
		return incidents
			.filter((incident) => {
				const matchesSearch =
					q.length === 0 ||
					[incident.title, incident.short_description, incident.victim_name, typeLabel(incident.incident_type, lang)]
						.filter(Boolean)
						.join(' ')
						.toLowerCase()
						.includes(q);
				const matchesType = incidentTypeFilter === 'all' || incident.incident_type === incidentTypeFilter;
				const matchesEvidence = incidentEvidenceFilter === 'all' || incident.evidence_level === incidentEvidenceFilter;
				return matchesSearch && matchesType && matchesEvidence;
			})
			.sort((l, r) => {
				if (incidentSort === 'date_asc') return (l.incident_date ?? '').localeCompare(r.incident_date ?? '');
				if (incidentSort === 'title_asc') return (l.title ?? l.id).localeCompare(r.title ?? r.id);
				if (incidentSort === 'target_asc') return (l.victim_name ?? '').localeCompare(r.victim_name ?? '');
				return (r.incident_date ?? '').localeCompare(l.incident_date ?? '');
			});
	});

	const hasIncidentFilters = $derived(
		incidentSearch.trim() !== '' || incidentTypeFilter !== 'all' || incidentEvidenceFilter !== 'all'
	);
	function resetIncidentFilters() {
		incidentSearch = '';
		incidentTypeFilter = 'all';
		incidentEvidenceFilter = 'all';
	}
	const showIncidentControls = $derived(incidents.length > INCIDENT_CONTROLS_THRESHOLD);

	// Reflect the active filters in the URL without a navigation (no load re-run,
	// no scroll jump), mirroring the directory's history.replaceState approach.
	$effect(() => {
		const params = new URLSearchParams({ lang });
		if (incidentSearch.trim()) params.set('search', incidentSearch.trim());
		if (incidentTypeFilter !== 'all') params.set('type', incidentTypeFilter);
		if (incidentEvidenceFilter !== 'all') params.set('evidence', incidentEvidenceFilter);
		if (incidentSort !== 'date_desc') params.set('sort', incidentSort);
		const query = params.toString();
		history.replaceState(history.state, '', query ? `${page.url.pathname}?${query}` : page.url.pathname);
	});

	const incidentSortKeys: { key: IncidentSort; label: () => string }[] = [
		{ key: 'date_desc', label: () => t.directory.sortOptions.date_desc },
		{ key: 'date_asc', label: () => t.directory.sortOptions.date_asc },
		{ key: 'title_asc', label: () => t.directory.sortOptions.title_asc },
		{ key: 'target_asc', label: () => t.incident.sortTargetAsc }
	];
	const incidentSortLabel = $derived(incidentSortKeys.find((s) => s.key === incidentSort)?.label() ?? '');

	let incidentTypeOpen = $state(false);
	let incidentEvidenceOpen = $state(false);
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

	const lede = $derived(
		attacker.summary ?? (attacker.actor_type ? actorTypeLabel(attacker.actor_type, lang) : null)
	);
	const malware = $derived(attacker.malware_family ?? attacker.malware_type);

	// The full known-TTP arrays, not just the first element: dedupe case-insensitively
	// and render every recorded value as a chip so nothing is hidden behind [0].
	const dedupeList = (values: string[]) => {
		const out = new Map<string, string>();
		for (const value of values) {
			const trimmed = value?.trim();
			if (!trimmed) continue;
			const key = trimmed.toLocaleLowerCase();
			if (!out.has(key)) out.set(key, trimmed);
		}
		return [...out.values()];
	};
	const malwareChips = $derived(dedupeList([...attacker.malware_families, ...attacker.malware_types]));
	const vectorChips = $derived(dedupeList(attacker.attack_vectors));
	const variantChips = $derived(dedupeList(attacker.variants));
	const profileLabels = $derived({
		malware: lang === 'es' ? 'Malware conocido' : 'Known malware',
		vectors: lang === 'es' ? 'Vectores conocidos' : 'Known attack vectors',
		variants: lang === 'es' ? 'Variantes conocidas' : 'Known variants'
	});
	const activeRange = $derived.by(() => {
		const first = yearOf(summary.first_incident_date);
		const last = yearOf(summary.last_incident_date);
		if (first && last && first !== last) return `${first}-${last}`;
		return first ?? last ?? t.recent.undated;
	});
	const rankText = $derived(
		record.share_stats.rank
			? `#${fmtNum(record.share_stats.rank)} / ${fmtNum(record.share_stats.actor_total)}`
			: null
	);
	const actorYearItems = $derived(yearlyItems(uniqueIncidents));
	const topVictimItems = $derived(
		countByLabel(incidents, (incident) => incident.victim_name ?? t.recent.unknownTarget)
	);
	// Rows for the on-page activity picture, reusing the same tallies that feed the
	// share image. The year series is continuous and starts at the actor's first
	// active year (its first recorded incident), running through the last, so the
	// timeline begins when the actor first appears; quiet years in between are zero.
	// A single active year is not a trend, so the chart only shows with two or more.
	const yearSeries = $derived.by(() => {
		if (actorYearItems.length === 0) return [];
		const counts = new Map(actorYearItems.map((item) => [Number(item.label), item.value]));
		const years = [...counts.keys()];
		const min = Math.min(...years);
		const max = Math.max(...years);
		const out: { label: string; count: number }[] = [];
		for (let year = min; year <= max; year++) out.push({ label: String(year), count: counts.get(year) ?? 0 });
		return out;
	});
	const showYearTrend = $derived(yearSeries.length >= 2);
	const topVictimRows = $derived(topVictimItems.map((item) => ({ label: item.label, count: item.value })));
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
	const seoTitle = $derived(buildSeoTitle(compactText(attacker.name, t.recent.unknownActor, 78)));
	const seoDescription = $derived(
		compactText(
			attacker.summary,
			lang === 'es'
				? `${attacker.name ?? t.recent.unknownActor} aparece en RegistroCiberVE con ${seoIncidentCount}${attacker.actor_type ? ` como ${actorTypeLabel(attacker.actor_type, lang).toLowerCase()}` : ''}.`
				: `${attacker.name ?? t.recent.unknownActor} appears in RegistroCiberVE with ${seoIncidentCount}${attacker.actor_type ? ` as ${actorTypeLabel(attacker.actor_type, lang).toLowerCase()}` : ''}.`
		)
	);
	const canonicalPath = $derived(`/atacantes/${encodeURIComponent(attacker.id)}`);
	const shareUrl = $derived(localizedUrl(canonicalPath, page.url.origin, lang));
	const shareTitle = $derived(attacker.name ?? t.recent.unknownActor);
	const shareLabels = $derived({
		incidents: t.incident.statIncidents,
		confirmed: t.incident.confirmedCount,
		rank: lang === 'es' ? 'Rango' : 'Rank',
		malware: 'Malware',
		actorForm: lang === 'es' ? 'Forma del actor' : 'Actor form',
		motivation: lang === 'es' ? 'Motivación' : 'Motivation',
		firstSeen: lang === 'es' ? 'Primer registro' : 'First seen',
		active: lang === 'es' ? 'Activo' : 'Active',
		yearly: lang === 'es' ? 'Incidentes por año' : 'Incidents by year',
		topTargets: lang === 'es' ? 'Objetivos principales' : 'Top targets'
	});
	// Malware family only earns a metric slot when it adds information: many groups
	// name their strain after themselves, so drop it when it just echoes the name.
	const shareMalware = $derived(
		malware && malware.toLocaleLowerCase() !== (attacker.name ?? '').toLocaleLowerCase()
			? malware
			: null
	);
	// Lollipop timeline points; the peak year is highlighted (latest on a tie) so the
	// eye lands on the actor's most active year. A single active year still shows, so
	// the feature zone is never half-empty.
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
		kind: lang === 'es' ? 'Actor de amenaza' : 'Threat actor',
		logo: attacker.logo_path,
		eyebrow: [
			attacker.actor_type ? actorTypeLabel(attacker.actor_type, lang) : null,
			`${shareLabels.active} ${activeRange}`
		]
			.filter(Boolean)
			.join(' · '),
		title: shareTitle,
		description: lede,
		metrics: [
			{
				label: shareLabels.incidents,
				value: `${fmtNum(summary.incident_count)} / ${fmtNum(record.share_stats.registry_total)}`,
				strong: true
			},
			{ label: shareLabels.confirmed, value: fmtNum(summary.confirmed_count) },
			{ label: shareLabels.rank, value: rankText },
			{ label: shareLabels.malware, value: shareMalware },
			{ label: shareLabels.firstSeen, value: yearOf(summary.first_incident_date) }
		].filter((metric) => metric.value != null && metric.value !== '').slice(0, 4),
		timeline: shareTimeline,
		ranked:
			topVictimItems.length > 0
				? {
						title: shareLabels.topTargets,
						items: topVictimItems.map((item, index) => ({
							label: item.label,
							value: item.value,
							highlight: index === 0
						}))
					}
				: null,
		footnote:
			lang === 'es'
				? `Perfil compilado desde ${fmtNum(summary.incident_count)} incidentes documentados y fuentes públicas.`
				: `Profile compiled from ${fmtNum(summary.incident_count)} documented incidents and public sources.`
	}));
	const socialImagePath = $derived(buildRecordSocialImagePath(shareImage));
	const socialImageAlt = $derived(
		lang === 'es'
			? `Imagen social del actor de amenaza: ${shareTitle}`
			: `Social image for threat actor: ${shareTitle}`
	);
	const attackerStructuredData = $derived.by<JsonLd[]>(() => [
		createBreadcrumbJsonLd(page.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: t.nav.actors, path: '/atacantes' },
			{ name: attacker.name ?? t.recent.unknownActor, path: canonicalPath }
		]),
		{
			'@type': 'Thing',
			'@id': `${localizedUrl(canonicalPath, page.url.origin, lang)}#entity`,
			name: attacker.name ?? t.recent.unknownActor,
			alternateName: attacker.aliases,
			description: seoDescription,
			url: localizedUrl(canonicalPath, page.url.origin, lang),
			inLanguage: schemaLanguageFor(lang)
		}
	]);
</script>

<SeoHead
	title={seoTitle}
	description={seoDescription}
	canonicalPath={canonicalPath}
	type="profile"
	image={socialImagePath}
	imageAlt={socialImageAlt}
	locale={localeFor(lang)}
	structuredData={attackerStructuredData}
/>

<svelte:window
	onkeydown={(ev) =>
		ev.key === 'Escape' &&
		((incidentTypeOpen = false), (incidentEvidenceOpen = false), (incidentSortOpen = false))}
/>

<main class="bg-background text-foreground">
	<div class="mx-auto max-w-6xl px-6 py-6 sm:py-10">
		<div class="flex items-center justify-between gap-4">
			<a
				href={localizedPath('/atacantes', lang)}
				class="group inline-flex min-w-0 items-center gap-2 text-sm font-medium text-muted-foreground transition-colors outline-none hover:text-brand focus-visible:underline"
			>
				<ArrowLeft class="size-4 shrink-0 transition-transform group-hover:-translate-x-0.5" />
				<span class="truncate">{t.incident.backActors}</span>
			</a>
			<RecordShareMenu lang={lang} title={shareTitle} text={seoDescription} url={shareUrl} image={shareImage} />
		</div>

		<header class="mt-5 sm:mt-6">
			<span
				class="inline-flex items-center gap-1.5 rounded-md bg-primary px-2.5 py-1 text-xs font-semibold tracking-wide text-primary-foreground uppercase"
			>
				{t.incident.threatActor}
			</span>

			<div class="mt-4 flex items-center gap-3 sm:gap-5">
				<EntityMark name={attacker.name} src={attacker.logo_path} size="xl" tone="brand" loading="eager" class="shrink-0" />
				<h1 class="text-balance text-[1.6rem] leading-[1.15] font-bold tracking-tight text-foreground sm:min-w-0 sm:flex-1 sm:text-4xl sm:leading-[1.08] md:text-5xl">
					{attacker.name ?? t.recent.unknownActor}
				</h1>
			</div>

			{#if lede}
				<ExpandableText
					text={lede}
					lines={6}
					moreLabel={t.incident.showMore}
					lessLabel={t.incident.showLess}
					class="mt-4 max-w-prose text-base leading-relaxed text-muted-foreground sm:mt-5 sm:text-lg"
				/>
			{/if}
		</header>

		<!-- Key figures: the actor's recorded activity at a glance, in the registry's
		     ledger voice (border-first, no decorative elevation). -->
		<dl class="mt-6 grid grid-cols-2 gap-px overflow-hidden rounded-xl border border-border bg-border sm:mt-8 sm:grid-cols-4">
			<div class="bg-card p-4 sm:p-5">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.statIncidents}</dt>
				<dd class="figure-num mt-2 text-3xl font-semibold text-foreground">{fmtNum(summary.incident_count)}</dd>
			</div>
			<div class="bg-card p-4 sm:p-5">
				<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{t.incident.confirmedCount}</dt>
				<dd class="figure-num mt-2 text-3xl font-semibold text-foreground">{fmtNum(summary.confirmed_count)}</dd>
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
		     left-to-right as a timeline, gap-filled) beside a ranked bar list of
		     most-hit targets. Both are pure-token marks: theme-aware, wine. -->
		{#if showYearTrend || topVictimRows.length > 0}
			<!-- Activity picture is supplementary context: hidden on phones to cut
			     clutter, shown from the small breakpoint up. -->
			<div class="mt-3 hidden gap-3 sm:mt-4 sm:grid sm:grid-cols-2 sm:gap-4">
				{#if showYearTrend}
					<div class="rounded-lg border border-border bg-card p-4">
						<h2 class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{shareLabels.yearly}</h2>
						<AreaTrend points={yearSeries} format={fmtNum} unit={lang === 'es' ? 'incidentes' : 'incidents'} class="mt-4" />
					</div>
				{/if}
				{#if topVictimRows.length > 0}
					<div class="rounded-lg border border-border bg-card p-4">
						<h2 class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{shareLabels.topTargets}</h2>
						<BarList rows={topVictimRows} format={fmtNum} max={5} class="mt-3" />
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
									aria-label={t.incident.filterSearchTargets}
									class="h-11 w-full rounded-lg border border-transparent bg-muted/50 pr-3.5 pl-10 text-sm text-foreground transition-colors outline-none placeholder:text-muted-foreground focus-visible:border-ring focus-visible:bg-background focus-visible:ring-2 focus-visible:ring-ring/30"
									placeholder={t.incident.filterSearchTargets}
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
												incidentEvidenceOpen = false;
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

								<!-- Evidence facet -->
								{#if incidentEvidenceOptions.length > 1}
									<div class="relative" use:clickOutside={() => (incidentEvidenceOpen = false)}>
										<button
											type="button"
											onclick={() => {
												incidentEvidenceOpen = !incidentEvidenceOpen;
												incidentTypeOpen = false;
												incidentSortOpen = false;
											}}
											aria-expanded={incidentEvidenceOpen}
											aria-haspopup="listbox"
											class={[
												'inline-flex h-9 items-center gap-1.5 rounded-lg border bg-transparent px-3 text-sm transition-colors outline-none focus-visible:ring-2 focus-visible:ring-ring/30 aria-expanded:bg-muted max-sm:w-full max-sm:justify-center',
												incidentEvidenceFilter !== 'all'
													? 'border-brand/30 text-foreground'
													: 'border-border text-muted-foreground hover:bg-muted hover:text-foreground'
											]}
										>
											<span class="shrink-0 text-muted-foreground">{t.incident.filterEvidence}:</span>
											<span class="min-w-0 flex-1 truncate font-medium {incidentEvidenceFilter !== 'all' ? 'text-brand' : 'text-foreground'}">
												{incidentEvidenceFilter === 'all' ? t.directory.anyOption : evidenceLevelLabel(incidentEvidenceFilter, lang)}
											</span>
											<ChevronDown class="size-3.5 shrink-0 opacity-60" />
										</button>

										{#if incidentEvidenceOpen}
											<div
												role="listbox"
												tabindex="-1"
												class="absolute right-0 z-40 mt-2 max-h-72 w-52 max-w-[calc(100vw-2.5rem)] origin-top-right overflow-y-auto rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg"
											>
												<button
													type="button"
													role="option"
													aria-selected={incidentEvidenceFilter === 'all'}
													onclick={() => {
														incidentEvidenceFilter = 'all';
														incidentEvidenceOpen = false;
													}}
													class={[
														'flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm transition-colors outline-none hover:bg-muted focus-visible:bg-muted',
														incidentEvidenceFilter === 'all' ? 'text-foreground' : 'text-muted-foreground'
													]}
												>
													<span class="flex-1">{t.directory.anyOption}</span>
													{#if incidentEvidenceFilter === 'all'}<Check class="size-4 text-brand" />{/if}
												</button>
												{#each incidentEvidenceOptions as opt (opt)}
													<button
														type="button"
														role="option"
														aria-selected={incidentEvidenceFilter === opt}
														onclick={() => {
															incidentEvidenceFilter = opt;
															incidentEvidenceOpen = false;
														}}
														class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
													>
														<span class="flex-1 truncate">{evidenceLevelLabel(opt, lang)}</span>
														{#if incidentEvidenceFilter === opt}<Check class="size-4 text-brand" />{/if}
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
											incidentEvidenceOpen = false;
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

										<!-- cross-reference: victim -->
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
						<User class="size-4 shrink-0" />
						<h3 class="text-xs font-bold tracking-widest uppercase">{t.incident.actorProfile}</h3>
					</div>

					<ProfileList
						max={4}
						moreLabel={t.incident.showMore}
						lessLabel={t.incident.showLess}
						rows={[
							{ label: t.incident.actorType, value: actorTypeLabel(attacker.actor_type, lang) },
							...(attacker.actor_form
								? [{ label: shareLabels.actorForm, value: actorFormLabel(attacker.actor_form, lang) }]
								: []),
							...(attacker.motivation
								? [{ label: shareLabels.motivation, value: motivationLabel(attacker.motivation, lang) }]
								: [])
						]}
					/>

					<!-- Known TTPs as chip groups: every recorded malware family/type,
					     attack vector, and variant — not just the first of each array. -->
					{#if malwareChips.length > 0}
						<div class="mt-6">
							<span class="mb-3 block text-xs font-bold tracking-widest text-muted-foreground uppercase">{profileLabels.malware}</span>
							<ChipList
								items={malwareChips.map((item) => descriptorLabel(item, lang))}
								max={5}
								chipClass="rounded-full border border-border px-3 py-1.5 text-xs font-medium text-foreground/80"
								moreLabel={t.incident.showMore}
								lessLabel={t.incident.showLess}
							/>
						</div>
					{/if}
					{#if vectorChips.length > 0}
						<div class="mt-6">
							<span class="mb-3 block text-xs font-bold tracking-widest text-muted-foreground uppercase">{profileLabels.vectors}</span>
							<ChipList
								items={vectorChips.map((item) => descriptorLabel(item, lang))}
								max={5}
								chipClass="rounded-full border border-border px-3 py-1.5 text-xs font-medium text-foreground/80"
								moreLabel={t.incident.showMore}
								lessLabel={t.incident.showLess}
							/>
						</div>
					{/if}
					{#if variantChips.length > 0}
						<div class="mt-6">
							<span class="mb-3 block text-xs font-bold tracking-widest text-muted-foreground uppercase">{profileLabels.variants}</span>
							<ChipList
								items={variantChips.map((item) => descriptorLabel(item, lang))}
								max={5}
								chipClass="rounded-full border border-border px-3 py-1.5 text-xs font-medium text-foreground/80"
								moreLabel={t.incident.showMore}
								lessLabel={t.incident.showLess}
							/>
						</div>
					{/if}
				</section>

				<section>
					<h3 class="mb-3 text-xs font-bold tracking-widest text-muted-foreground uppercase">{t.incident.aliases}</h3>
					{#if attacker.aliases.length > 0}
						<ChipList
							items={attacker.aliases}
							max={5}
							chipClass="rounded-full border border-border px-3 py-1.5 text-xs font-medium text-foreground/80"
							moreLabel={t.incident.showMore}
							lessLabel={t.incident.showLess}
						/>
					{:else}
						<p class="text-sm text-muted-foreground">{t.incident.noAliases}</p>
					{/if}
				</section>

				<RecordCorrectionDialog
					recordType="attacker"
					recordId={attacker.id}
					recordTitle={attacker.name}
					class="w-full justify-center"
				/>
			</aside>
		</div>
	</div>
</main>
