<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';
	import { ArrowLeft, ChevronRight, User } from '@lucide/svelte';

	import AreaTrend from '$lib/components/charts/AreaTrend.svelte';
	import BarList from '$lib/components/charts/BarList.svelte';
	import EntityMark from '$lib/components/EntityMark.svelte';
	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';
	import RecordShareMenu from '$lib/components/RecordShareMenu.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { buildRecordSocialImagePath } from '$lib/share/recordShareContent';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { actorFormLabel, actorTypeLabel, copy, formatDate, motivationLabel, technicalDescriptorLabel, typeLabel } from '$lib/i18n';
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
		high_impact_count: number;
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
	const seoTitle = $derived(buildSeoTitle(compactText(attacker.name, t.recent.unknownActor, 78)));
	const seoDescription = $derived(
		compactText(
			attacker.summary,
			`${attacker.name ?? t.recent.unknownActor} appears in ${summary.incident_count} ${summary.incident_count === 1 ? 'documented incident' : 'documented incidents'} in RegistroCiberVE${attacker.actor_type ? ` as ${actorTypeLabel(attacker.actor_type, lang)}` : ''}.`
		)
	);
	const canonicalPath = $derived(`/atacantes/${encodeURIComponent(attacker.id)}`);
	const shareUrl = $derived(localizedUrl(canonicalPath, page.url.origin, lang));
	const shareTitle = $derived(attacker.name ?? t.recent.unknownActor);
	const shareLabels = $derived({
		incidents: t.incident.statIncidents,
		highImpact: t.incident.highImpact,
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
			{ label: shareLabels.highImpact, value: fmtNum(summary.high_impact_count) },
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
				? `Perfil compilado desde ${fmtNum(summary.incident_count)} incidentes documentados y fuentes publicas.`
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

<main class="bg-background text-foreground">
	<div class="mx-auto max-w-6xl px-6 py-10">
		<div class="flex items-center justify-between gap-4">
			<a
				href="/atacantes"
				class="group inline-flex min-w-0 items-center gap-2 text-sm font-medium text-muted-foreground transition-colors outline-none hover:text-brand focus-visible:underline"
			>
				<ArrowLeft class="size-4 shrink-0 transition-transform group-hover:-translate-x-0.5" />
				<span class="truncate">{t.incident.backActors}</span>
			</a>
			<RecordShareMenu lang={lang} title={shareTitle} text={seoDescription} url={shareUrl} image={shareImage} />
		</div>

		<header class="mt-6">
			<span
				class="inline-flex items-center gap-1.5 rounded-md bg-primary px-2.5 py-1 text-xs font-semibold tracking-wide text-primary-foreground uppercase"
			>
				{t.incident.threatActor}
			</span>

			<div class="mt-4 flex flex-col gap-3 sm:flex-row sm:items-center sm:gap-5">
				<EntityMark name={attacker.name} src={attacker.logo_path} size="2xl" tone="brand" loading="eager" class="shrink-0" />
				<h1 class="text-balance text-3xl leading-[1.08] font-bold tracking-tight text-foreground sm:min-w-0 sm:flex-1 sm:text-4xl md:text-5xl">
					{attacker.name ?? t.recent.unknownActor}
				</h1>
			</div>

			{#if lede}
				<p class="mt-5 max-w-prose text-lg leading-relaxed text-muted-foreground">{lede}</p>
			{/if}
		</header>

		<!-- Key figures: the actor's recorded activity at a glance, in the registry's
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
		     left-to-right as a timeline, gap-filled) beside a ranked bar list of
		     most-hit targets. Both are pure-token marks: theme-aware, wine. -->
		{#if showYearTrend || topVictimRows.length > 0}
			<div class="mt-3 grid gap-3 sm:mt-4 sm:grid-cols-2 sm:gap-4">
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
						<p class="text-muted-foreground">{t.incident.noIncidents}</p>
					{/if}
				</section>
			</div>

			<aside class="space-y-10 lg:sticky lg:top-24">
				<RecordCorrectionDialog
					recordType="attacker"
					recordId={attacker.id}
					recordTitle={attacker.name}
					class="w-full justify-center"
				/>

				<section>
					<div class="mb-4 flex items-center gap-2 text-muted-foreground">
						<User class="size-4 shrink-0" />
						<h3 class="text-xs font-bold tracking-widest uppercase">{t.incident.actorProfile}</h3>
					</div>

					<dl class="space-y-4 text-sm">
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{t.incident.actorType}</dt>
							<dd class="text-base font-bold text-foreground">{actorTypeLabel(attacker.actor_type, lang)}</dd>
						</div>
						{#if attacker.actor_form}
							<div class="flex flex-col gap-1 border-b border-border pb-3">
								<dt class="font-medium text-muted-foreground">{shareLabels.actorForm}</dt>
								<dd class="text-base font-bold text-foreground">{actorFormLabel(attacker.actor_form, lang)}</dd>
							</div>
						{/if}
						{#if attacker.motivation}
							<div class="flex flex-col gap-1 border-b border-border pb-3">
								<dt class="font-medium text-muted-foreground">{shareLabels.motivation}</dt>
								<dd class="text-base font-bold text-foreground">{motivationLabel(attacker.motivation, lang)}</dd>
							</div>
						{/if}
					</dl>

					<!-- Known TTPs as chip groups: every recorded malware family/type,
					     attack vector, and variant — not just the first of each array. -->
					{#if malwareChips.length > 0}
						<div class="mt-6">
							<span class="mb-3 block text-xs font-bold tracking-widest text-muted-foreground uppercase">{profileLabels.malware}</span>
							<div class="flex flex-wrap gap-2">
								{#each malwareChips as item (item)}
									<span class="rounded-full border border-border px-3 py-1.5 text-xs font-medium text-foreground/80">{descriptorLabel(item, lang)}</span>
								{/each}
							</div>
						</div>
					{/if}
					{#if vectorChips.length > 0}
						<div class="mt-6">
							<span class="mb-3 block text-xs font-bold tracking-widest text-muted-foreground uppercase">{profileLabels.vectors}</span>
							<div class="flex flex-wrap gap-2">
								{#each vectorChips as item (item)}
									<span class="rounded-full border border-border px-3 py-1.5 text-xs font-medium text-foreground/80">{descriptorLabel(item, lang)}</span>
								{/each}
							</div>
						</div>
					{/if}
					{#if variantChips.length > 0}
						<div class="mt-6">
							<span class="mb-3 block text-xs font-bold tracking-widest text-muted-foreground uppercase">{profileLabels.variants}</span>
							<div class="flex flex-wrap gap-2">
								{#each variantChips as item (item)}
									<span class="rounded-full border border-border px-3 py-1.5 text-xs font-medium text-foreground/80">{descriptorLabel(item, lang)}</span>
								{/each}
							</div>
						</div>
					{/if}
				</section>

				<section>
					<h3 class="mb-3 text-xs font-bold tracking-widest text-muted-foreground uppercase">{t.incident.aliases}</h3>
					{#if attacker.aliases.length > 0}
						<div class="flex flex-wrap gap-2">
							{#each attacker.aliases as alias (alias)}
								<span class="rounded-full border border-border px-3 py-1.5 text-xs font-medium text-foreground/80">{alias}</span>
							{/each}
						</div>
					{:else}
						<p class="text-sm text-muted-foreground">{t.incident.noAliases}</p>
					{/if}
				</section>
			</aside>
		</div>
	</div>
</main>
