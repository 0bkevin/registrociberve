<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';
	import {
		Activity,
		ArrowLeft,
		CalendarDays,
		Clock,
		ExternalLink,
		Globe,
		Info,
		ShieldAlert,
		User
	} from '@lucide/svelte';

	import EntityMark from '$lib/components/EntityMark.svelte';
	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';
	import RecordShareMenu from '$lib/components/RecordShareMenu.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import SocialIcon from '$lib/components/SocialIcon.svelte';
	import { buildRecordSocialImagePath } from '$lib/share/recordShareContent';
	import * as Tooltip from '$lib/components/ui/tooltip';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import {
		actorFormLabel,
		actorTypeLabel,
		attributionBasisLabel,
		copy,
		criticalityLabel,
		formatDate,
		incidentVectorLabel,
		motivationLabel,
		orgTypeLabel,
		sectorLabel,
		severityLabel,
		typeLabel,
		victimKindLabel
	} from '$lib/i18n';
	import {
		buildSeoTitle,
		compactText,
		createBreadcrumbJsonLd,
		localeFor,
		localizedUrl,
		schemaLanguageFor,
		type JsonLd
	} from '$lib/seo';

	type RecordData = {
		record: {
			incident: {
				id: string;
				title: string | null;
				short_description: string | null;
				detailed_description: string | null;
				incident_type: string | null;
				impact_level: string | null;
			};
			victim: {
				id: string | null;
				name: string | null;
				website_url: string | null;
				domain: string | null;
				sector: string | null;
				industry: string | null;
				organization_type: string | null;
				victim_kind: string | null;
				criticality: string | null;
				public_service: boolean | null;
				incident_victim_role: string | null;
				country: string | null;
				social_links: { platform: string; url: string; handle?: string }[];
				logo_path: string | null;
			};
			attacker: {
				id: string | null;
				name: string | null;
				aliases: string[];
				actor_type: string | null;
				actor_form: string | null;
				motivation: string | null;
				attribution_confidence: string | null;
				attribution_basis: string | null;
				summary: string | null;
				attack_vector: string | null;
				malware_family: string | null;
				logo_path: string | null;
			};
			timeline: {
				best_estimated_incident_date: string | null;
				best_estimated_incident_date_confidence: string | null;
				first_public_report_date: string | null;
				actor_claim_date: string | null;
				events: {
					date: string | null;
					type: string | null;
					description: string | null;
				}[];
			};
			impact: {
				victim_risk_level: string | null;
				impact_summary: string | null;
				affected_systems: string[];
				compromised_information: string[];
				data_formats: string[];
				leaked_record_count: number | null;
				affected_people_count: number | null;
			};
			sources: {
				url: string | null;
				title: string | null;
				publisher_site: string | null;
				published_at: string | null;
				published_at_raw: string | null;
				source_type: string | null;
				evidence_role: string | null;
				certainty: string | null;
			}[];
			verification: {
				best_source_url: string | null;
				missing_evidence: string[];
				ambiguities_conflicts: string[];
				review_notes: string[];
				review_recommendation: string | null;
			};
			share_stats: {
				registry_total: number;
				same_type_count: number;
				same_year_count: number | null;
				actor_incident_count: number | null;
				actor_high_impact_count: number | null;
				victim_incident_count: number | null;
				victim_high_impact_count: number | null;
				yearly_counts: { label: string; value: number; highlight: boolean }[];
			};
		};
	};

	let { data }: { data: RecordData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));

	const record = $derived(data.record);

	// Free-text enum values with no dedicated translation map (event types,
	// evidence roles, impact descriptors): source data, humanized in place.
	const humanize = (value: string | null | undefined) => value?.replaceAll('_', ' ') ?? t.incident.unknown;

	const incidentDate = $derived(
		record.timeline.best_estimated_incident_date ??
			record.timeline.actor_claim_date ??
			record.timeline.first_public_report_date ??
			null
	);
	const incidentDateLabel = $derived(formatDate(incidentDate, lang) ?? incidentDate ?? t.recent.undated);

	const impactDetails = $derived([
		...record.impact.compromised_information,
		...record.impact.affected_systems,
		...record.impact.data_formats
	]);

	// Names link through to the actor's / target's own page when we have the id.
	const victimHref = $derived(
		record.victim.id ? `/victimas/${encodeURIComponent(record.victim.id)}` : null
	);
	const attackerHref = $derived(
		record.attacker.id ? `/atacantes/${encodeURIComponent(record.attacker.id)}` : null
	);

	// The header lede already carries the description. The Overview only earns its
	// place when the detailed text adds something beyond that summary (or there is
	// a verification note), so the same paragraph never appears twice.
	const detailedDescription = $derived(
		record.incident.detailed_description &&
			record.incident.detailed_description !== record.incident.short_description
			? record.incident.detailed_description
			: null
	);
	const hasVerificationNote = $derived(
		!!record.verification.review_recommendation || record.verification.missing_evidence.length > 0
	);
	const hasOverview = $derived(!!detailedDescription || hasVerificationNote);

	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));
	const fmtNum = (value: number) => nf.format(value);

	// The impact section opens when there is any figure, summary, or descriptor.
	const hasImpact = $derived(
		impactDetails.length > 0 ||
			!!record.impact.impact_summary ||
			record.impact.leaked_record_count != null ||
			record.impact.affected_people_count != null
	);
	const sourceCount = $derived(record.sources.filter((source) => source.url).length);
	const seoTitle = $derived(buildSeoTitle(compactText(record.incident.title, 'Incident record', 78)));
	const seoDescription = $derived(
		compactText(
			record.incident.short_description,
			`${record.incident.title ?? 'Incident record'} affecting ${record.victim.name ?? 'a Venezuelan target'}${record.attacker.name ? ` and linked to ${record.attacker.name}` : ''}. Includes timeline, impact, and ${sourceCount} evidence ${sourceCount === 1 ? 'source' : 'sources'}.`
		)
	);
	const canonicalPath = $derived(`/incidentes/${encodeURIComponent(record.incident.id)}`);
	const shareUrl = $derived(localizedUrl(canonicalPath, page.url.origin, lang));
	const shareTitle = $derived(record.incident.title ?? 'Untitled incident');
	const shareLabels = $derived({
		target: t.incident.target,
		actor: t.incident.threatActor,
		type: lang === 'es' ? 'Tipo' : 'Type',
		sources: lang === 'es' ? 'Fuentes' : 'Sources',
		recordsExposed: lang === 'es' ? 'Registros expuestos' : 'Records exposed',
		peopleAffected: lang === 'es' ? 'Personas afectadas' : 'People affected',
		documentedImpact: lang === 'es' ? 'Impacto documentado' : 'Documented impact'
	});
	const detailLabels = $derived({
		targetKind: lang === 'es' ? 'Tipo de objetivo' : 'Target kind',
		criticality: lang === 'es' ? 'Criticidad' : 'Criticality',
		publicService: lang === 'es' ? 'Servicio publico' : 'Public service',
		actorForm: lang === 'es' ? 'Forma del actor' : 'Actor form',
		motivation: lang === 'es' ? 'Motivación' : 'Motivation',
		attributionBasis: lang === 'es' ? 'Base de atribución' : 'Attribution basis',
		attributionConfidence: lang === 'es' ? 'Confianza de atribución' : 'Attribution confidence'
	});
	// The single documented figure that defines this incident: leaked records, then
	// affected people, then the claim itself. Not registry-wide stats, this record.
	const shareHighlight = $derived.by(() => {
		const type = typeLabel(record.incident.incident_type, lang);
		const same = record.share_stats.same_type_count;
		const context =
			same > 1
				? lang === 'es'
					? `1 de ${fmtNum(same)} registros de ${type.toLowerCase()}`
					: `1 of ${fmtNum(same)} ${type.toLowerCase()} records`
				: null;
		const descriptors = impactDetails.map(humanize).filter(Boolean).slice(0, 4).join(' · ') || null;
		const figureNote = record.impact.impact_summary ?? descriptors;

		if (record.impact.leaked_record_count != null) {
			return { variant: 'figure' as const, label: shareLabels.recordsExposed, value: fmtNum(record.impact.leaked_record_count), note: figureNote, context };
		}
		if (record.impact.affected_people_count != null) {
			return { variant: 'figure' as const, label: shareLabels.peopleAffected, value: fmtNum(record.impact.affected_people_count), note: figureNote, context };
		}
		// No documented figure: set the impact statement instead of repeating the type.
		const statement = record.impact.impact_summary ?? descriptors;
		if (statement) {
			return { variant: 'statement' as const, label: shareLabels.documentedImpact, note: statement, context };
		}
		return null;
	});
	const shareImage = $derived.by(() => ({
		kind: lang === 'es' ? 'Incidente' : 'Incident',
		eyebrow: `${typeLabel(record.incident.incident_type, lang)} · ${incidentDateLabel}`,
		title: shareTitle,
		description: record.incident.short_description,
		metrics: [
			{ label: shareLabels.target, value: record.victim.name ?? t.recent.unknownTarget, strong: true, logo: record.victim.logo_path },
			{ label: shareLabels.actor, value: record.attacker.name ?? t.recent.unknownActor, logo: record.attacker.logo_path },
			{ label: shareLabels.type, value: typeLabel(record.incident.incident_type, lang) },
			{ label: shareLabels.sources, value: fmtNum(sourceCount) }
		],
		highlight: shareHighlight,
		footnote:
			lang === 'es'
				? `Compilado desde ${t.recent.sourceCount(sourceCount)}. Registro de ${fmtNum(record.share_stats.registry_total)} incidentes documentados.`
				: `Compiled from ${t.recent.sourceCount(sourceCount)}. Registry of ${fmtNum(record.share_stats.registry_total)} documented incidents.`
	}));
	const socialImagePath = $derived(buildRecordSocialImagePath(shareImage));
	const socialImageAlt = $derived(
		lang === 'es'
			? `Imagen social del incidente: ${shareTitle}`
			: `Social image for incident: ${shareTitle}`
	);
	const incidentStructuredData = $derived.by<JsonLd[]>(() => {
		const about: JsonLd[] = [
			{ '@type': 'Thing', name: typeLabel(record.incident.incident_type, lang) }
		];
		if (record.victim.name) about.push({ '@type': 'Organization', name: record.victim.name });
		if (record.attacker.name) about.push({ '@type': 'Thing', name: record.attacker.name });

		return [
			createBreadcrumbJsonLd(page.url.origin, [
				{ name: 'RegistroCiberVE', path: '/' },
				{ name: t.directory.metaTitle, path: '/incidentes' },
				{ name: record.incident.title ?? 'Incident record', path: canonicalPath }
			]),
			{
				'@type': 'Article',
				mainEntityOfPage: { '@id': `${localizedUrl(canonicalPath, page.url.origin, lang)}#webpage` },
				headline: record.incident.title ?? 'Incident record',
				description: seoDescription,
				url: localizedUrl(canonicalPath, page.url.origin, lang),
				inLanguage: schemaLanguageFor(lang),
				datePublished: incidentDate ?? undefined,
				publisher: { '@id': `${page.url.origin}/#organization` },
				about,
				citation: record.sources.map((source) => source.url).filter(Boolean)
			}
		];
	});
</script>

<SeoHead
	title={seoTitle}
	description={seoDescription}
	canonicalPath={canonicalPath}
	type="article"
	image={socialImagePath}
	imageAlt={socialImageAlt}
	locale={localeFor(lang)}
	structuredData={incidentStructuredData}
/>

<main class="bg-background text-foreground">
	<div class="mx-auto max-w-6xl px-6 py-10">
		<div class="flex items-center justify-between gap-4">
			<a
				href="/incidentes"
				class="group inline-flex min-w-0 items-center gap-2 text-sm font-medium text-muted-foreground transition-colors outline-none hover:text-brand focus-visible:underline"
			>
				<ArrowLeft class="size-4 shrink-0 transition-transform group-hover:-translate-x-0.5" />
				<span class="truncate">{t.incident.back}</span>
			</a>
			<RecordShareMenu lang={lang} title={shareTitle} text={seoDescription} url={shareUrl} image={shareImage} />
		</div>

		<!-- Full-width header: the title and lede run edge to edge across the page. -->
		<header class="mt-6">
			<div class="flex flex-wrap items-center gap-2">
				<span
					class="inline-flex items-center gap-1.5 rounded-md bg-primary px-2.5 py-1 text-xs font-semibold tracking-wide text-primary-foreground uppercase"
				>
					<ShieldAlert class="size-3.5" />
					{typeLabel(record.incident.incident_type, lang)}
				</span>
				<span
					class="inline-flex items-center gap-1.5 rounded-md border border-border bg-muted px-2.5 py-1 text-xs font-semibold tracking-wide text-muted-foreground uppercase"
				>
					<Clock class="size-3.5" />
					<time class="tnum">{incidentDateLabel}</time>
				</span>
			</div>

			<h1 class="mt-4 text-balance text-3xl leading-[1.08] font-bold tracking-tight text-foreground sm:text-4xl md:text-5xl">
				{record.incident.title ?? 'Untitled incident'}
			</h1>

			<p class="mt-5 text-lg leading-relaxed text-muted-foreground sm:text-xl">
				{record.incident.short_description ?? t.incident.noShortDescription}
			</p>
		</header>

		<!-- Key facts: a full-width row of cards (the before-version style). The
		     target and actor names link through to their own pages and reveal the
		     full name in a tooltip when truncated. -->
		<Tooltip.Provider delayDuration={150}>
			<dl class="mt-8 grid grid-cols-2 gap-4 sm:grid-cols-3">
				<div class="min-w-0 rounded-xl border border-border bg-card p-5 shadow-sm">
					<dt class="flex items-center gap-1.5 text-[10px] font-bold tracking-widest text-muted-foreground uppercase">
						<Globe class="size-3.5 shrink-0" />
						{t.incident.target}
					</dt>
					<dd class="mt-2 min-w-0">
						<div class="flex min-w-0 items-center gap-3">
							<EntityMark name={record.victim.name} src={record.victim.logo_path} size="sm" />
							<Tooltip.Root>
								<Tooltip.Trigger>
									{#snippet child({ props })}
										{#if victimHref}
											<a
												href={victimHref}
												{...props}
												class="block max-w-full truncate text-lg font-bold text-foreground outline-none transition-colors hover:text-brand focus-visible:underline"
											>
												{record.victim.name ?? t.recent.unknownTarget}
											</a>
										{:else}
											<span {...props} class="block max-w-full truncate text-lg font-bold text-foreground">
												{record.victim.name ?? t.recent.unknownTarget}
											</span>
										{/if}
									{/snippet}
								</Tooltip.Trigger>
								<Tooltip.Content>{record.victim.name ?? t.recent.unknownTarget}</Tooltip.Content>
							</Tooltip.Root>
						</div>
					</dd>
					<p class="mt-0.5 truncate text-xs text-muted-foreground">{sectorLabel(record.victim.sector, lang)}</p>
				</div>

				<div class="min-w-0 rounded-xl border border-border bg-card p-5 shadow-sm">
					<dt class="flex items-center gap-1.5 text-[10px] font-bold tracking-widest text-muted-foreground uppercase">
						<User class="size-3.5 shrink-0" />
						{t.incident.threatActor}
					</dt>
					<dd class="mt-2 min-w-0">
						<div class="flex min-w-0 items-center gap-3">
							<EntityMark name={record.attacker.name} src={record.attacker.logo_path} size="sm" tone="brand" />
							<Tooltip.Root>
								<Tooltip.Trigger>
									{#snippet child({ props })}
										{#if attackerHref}
											<a
												href={attackerHref}
												{...props}
												class="block max-w-full truncate text-lg font-bold text-brand outline-none transition-opacity hover:opacity-80 focus-visible:underline"
											>
												{record.attacker.name ?? t.recent.unknownActor}
											</a>
										{:else}
											<span {...props} class="block max-w-full truncate text-lg font-bold text-brand">
												{record.attacker.name ?? t.recent.unknownActor}
											</span>
										{/if}
									{/snippet}
								</Tooltip.Trigger>
								<Tooltip.Content>{record.attacker.name ?? t.recent.unknownActor}</Tooltip.Content>
							</Tooltip.Root>
						</div>
					</dd>
					<p class="mt-0.5 truncate text-xs text-muted-foreground">{actorTypeLabel(record.attacker.actor_type, lang)}</p>
				</div>

				<div class="min-w-0 rounded-xl border border-border bg-card p-5 shadow-sm">
					<dt class="flex items-center gap-1.5 text-[10px] font-bold tracking-widest text-muted-foreground uppercase">
						<Activity class="size-3.5 shrink-0" />
						{t.incident.knownImpact}
					</dt>
					<dd class="mt-2 text-lg font-bold text-foreground">{severityLabel(record.impact.victim_risk_level, lang)}</dd>
					{#if record.incident.impact_level}
						<p class="mt-0.5 text-xs text-muted-foreground">{severityLabel(record.incident.impact_level, lang)}</p>
					{/if}
				</div>
			</dl>
		</Tooltip.Provider>

		<div class="mt-14 grid grid-cols-1 items-start gap-12 lg:grid-cols-[1fr_320px] lg:gap-16">
			<div class="space-y-14">
				{#if hasOverview}
					<section>
						<h2 class="mb-5 text-2xl font-bold text-foreground">{t.incident.overview}</h2>

						{#if detailedDescription}
							<p class="max-w-prose text-lg leading-relaxed text-foreground/85">{detailedDescription}</p>
						{/if}

						{#if hasVerificationNote}
							<!-- Verification note: a bordered inset on a faint fill (no side-stripe). -->
							<div class="flex gap-4 rounded-xl border border-border bg-muted/50 p-5 {detailedDescription ? 'mt-6' : ''}">
								<Info class="mt-0.5 size-5 shrink-0 text-brand" />
								<div>
									<h3 class="mb-1 text-sm font-bold tracking-wide text-brand uppercase">
										{t.incident.verificationNote}
									</h3>
									<p class="text-base leading-relaxed text-foreground/80">
										{record.verification.review_recommendation ?? record.verification.missing_evidence[0]}
									</p>
								</div>
							</div>
						{/if}
					</section>
				{/if}

				{#if hasImpact}
					<section>
						<h2 class="mb-5 text-2xl font-bold text-foreground">{t.incident.impactDetails}</h2>

						{#if record.impact.leaked_record_count != null || record.impact.affected_people_count != null}
							<!-- Headline figures as inline editorial facts: the number leads, the
							     label trails as quiet running text. No boxed hero metric. -->
							<div class="mb-6 flex flex-wrap items-baseline gap-x-10 gap-y-3">
								{#if record.impact.leaked_record_count != null}
									<p class="flex items-baseline gap-2.5">
										<span class="tnum text-3xl font-bold tracking-tight text-foreground sm:text-4xl">
											{fmtNum(record.impact.leaked_record_count)}
										</span>
										<span class="text-sm text-muted-foreground">{t.incident.exposedRecords}</span>
									</p>
								{/if}
								{#if record.impact.affected_people_count != null}
									<p class="flex items-baseline gap-2.5">
										<span class="tnum text-3xl font-bold tracking-tight text-foreground sm:text-4xl">
											{fmtNum(record.impact.affected_people_count)}
										</span>
										<span class="text-sm text-muted-foreground">{t.incident.affectedPeople}</span>
									</p>
								{/if}
							</div>
						{/if}

						{#if record.impact.impact_summary}
							<p class="mb-5 max-w-prose text-lg leading-relaxed text-foreground/80">{record.impact.impact_summary}</p>
						{/if}
						{#if impactDetails.length > 0}
							<div class="flex flex-wrap gap-2">
								{#each impactDetails as detail (detail)}
									<span class="rounded-md border border-border bg-muted/50 px-3 py-1.5 text-sm font-medium text-muted-foreground capitalize">
										{humanize(detail)}
									</span>
								{/each}
							</div>
						{/if}
					</section>
				{/if}

				<section>
					<h2 class="mb-7 text-2xl font-bold text-foreground">{t.incident.timeline}</h2>

					{#if record.timeline.events.length > 0}
						<div class="relative space-y-6 pl-8">
							<span class="absolute top-3 bottom-3 left-[15px] w-px bg-border" aria-hidden="true"></span>

							{#each record.timeline.events as event, i (event.description ?? `${event.date}-${i}`)}
								<div class="group relative">
									<span
										class="absolute top-6 -left-[24px] z-10 size-3.5 rounded-full ring-4 ring-background {i === 0
											? 'bg-brand'
											: 'bg-border'}"
										aria-hidden="true"
									></span>

									<div class="rounded-xl border border-border bg-card p-5 shadow-sm transition hover:border-brand/40 hover:shadow-md">
										<div class="mb-3 flex flex-wrap items-center gap-3">
											<time class="tnum text-base font-bold text-foreground">
												{formatDate(event.date, lang) ?? event.date ?? t.recent.undated}
											</time>
											{#if event.type}
												<span class="rounded-md border border-border bg-muted px-2.5 py-1 text-[10px] font-bold tracking-wider text-muted-foreground uppercase">
													{humanize(event.type)}
												</span>
											{/if}
										</div>
										<p class="text-base leading-relaxed text-foreground/80">{event.description ?? t.incident.noDescription}</p>
									</div>
								</div>
							{/each}
						</div>
					{:else}
						<p class="text-muted-foreground">{t.incident.noTimeline}</p>
					{/if}
				</section>

				<section>
					<div class="mb-7 flex items-center justify-between gap-4">
						<h2 class="text-2xl font-bold text-foreground">{t.incident.evidence}</h2>
						<span class="tnum shrink-0 text-sm font-semibold text-muted-foreground">
							{t.recent.sourceCount(record.sources.length)}
						</span>
					</div>

					{#if record.sources.length > 0}
						<div class="space-y-4">
							{#each record.sources as source, index (source.url ?? `${source.title}-${index}`)}
								<a
									href={source.url ?? '#'}
									target={source.url ? '_blank' : undefined}
									rel="noreferrer"
									class="group flex flex-col justify-between gap-4 rounded-xl border border-border bg-card p-5 shadow-sm transition outline-none hover:border-brand/40 hover:shadow-md focus-visible:ring-2 focus-visible:ring-brand sm:flex-row sm:items-center"
								>
									<div class="min-w-0 flex-1">
										<h3 class="mb-2 flex items-center gap-2 text-base leading-snug font-bold text-foreground transition-colors group-hover:text-brand">
											{source.title ?? source.url ?? 'Untitled source'}
											{#if source.url}
												<ExternalLink class="size-4 shrink-0 text-muted-foreground transition-colors group-hover:text-brand" />
											{/if}
										</h3>

										<div class="flex flex-wrap items-center gap-x-4 gap-y-2 text-sm text-muted-foreground">
											<span class="inline-flex items-center gap-1.5">
												<Globe class="size-3.5 opacity-70" />
												<span class="font-medium">{source.publisher_site ?? t.incident.unknown}</span>
											</span>
											{#if source.published_at || source.published_at_raw}
												<span class="tnum inline-flex items-center gap-1.5">
													<CalendarDays class="size-3.5 opacity-70" />
													{formatDate(source.published_at, lang) ?? source.published_at ?? source.published_at_raw}
												</span>
											{/if}
										</div>
									</div>

									<div class="flex items-center gap-2 sm:flex-col sm:items-end">
										<span class="rounded-md bg-muted px-2.5 py-1 text-[10px] font-bold tracking-wider text-muted-foreground uppercase">
											{humanize(source.evidence_role)}
										</span>
										<span class="rounded-md border border-border px-2.5 py-1 text-[10px] font-bold tracking-wider text-muted-foreground uppercase">
											{humanize(source.source_type)}
										</span>
									</div>
								</a>
							{/each}
						</div>
					{:else}
						<p class="text-muted-foreground">{t.incident.noSources}</p>
					{/if}
				</section>
			</div>

			<aside class="space-y-10 lg:sticky lg:top-24">
				<RecordCorrectionDialog
					recordType="incident"
					recordId={record.incident.id}
					recordTitle={record.incident.title}
					class="w-full justify-center"
				/>

				<section>
					<div class="mb-4 flex items-center gap-2 text-muted-foreground">
						<Globe class="size-4 shrink-0" />
						<h3 class="text-xs font-bold tracking-widest uppercase">{t.incident.targetProfile}</h3>
					</div>

					<div class="flex min-w-0 items-start gap-3">
						<EntityMark name={record.victim.name} src={record.victim.logo_path} size="lg" />
						<div class="min-w-0 flex-1">
							{#if victimHref}
								<a href={victimHref} class="mb-1 block text-xl font-bold text-foreground outline-none transition-colors hover:text-brand focus-visible:underline">
									{record.victim.name ?? t.recent.unknownTarget}
								</a>
							{:else}
								<p class="mb-1 text-xl font-bold text-foreground">{record.victim.name ?? t.recent.unknownTarget}</p>
							{/if}
							<p class="truncate font-mono text-sm text-muted-foreground">{record.victim.domain ?? t.incident.noDomain}</p>
						</div>
					</div>

					{#if record.victim.website_url || record.victim.social_links.length > 0}
						<!-- The target's web presence: an icon-only website link beside the
						     organization's social accounts, when recorded. -->
						<div class="mt-4 flex flex-wrap gap-2">
							{#if record.victim.website_url}
								<a
									href={record.victim.website_url}
									target="_blank"
									rel="noreferrer"
									aria-label={t.incident.website}
									title={t.incident.website}
									class="inline-flex size-9 items-center justify-center rounded-lg border border-border text-muted-foreground transition-colors outline-none hover:border-brand/40 hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
								>
									<Globe class="size-4" />
								</a>
							{/if}
							{#each record.victim.social_links as link (link.url)}
								<a
									href={link.url}
									target="_blank"
									rel="noreferrer"
									aria-label={link.handle ?? link.platform}
									title={link.handle ?? link.platform}
									class="inline-flex size-9 items-center justify-center rounded-lg border border-border text-muted-foreground transition-colors outline-none hover:border-brand/40 hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
								>
									<SocialIcon platform={link.platform} class="size-4" />
								</a>
							{/each}
						</div>
					{/if}

					<dl class="mt-6 space-y-4 text-sm">
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{t.incident.location}</dt>
							<dd class="text-base font-bold text-foreground">{record.victim.country ?? t.incident.unknown}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{t.incident.sector}</dt>
							<dd class="text-base font-bold text-foreground">{sectorLabel(record.victim.sector, lang)}</dd>
						</div>
						{#if record.victim.industry}
							<div class="flex flex-col gap-1 border-b border-border pb-3">
								<dt class="font-medium text-muted-foreground">{t.incident.industry}</dt>
								<dd class="text-base font-bold text-foreground capitalize">{humanize(record.victim.industry)}</dd>
							</div>
						{/if}
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{t.incident.orgType}</dt>
							<dd class="text-base font-bold text-foreground">{orgTypeLabel(record.victim.organization_type, lang)}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{detailLabels.targetKind}</dt>
							<dd class="text-base font-bold text-foreground">{victimKindLabel(record.victim.victim_kind, lang)}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{detailLabels.criticality}</dt>
							<dd class="text-base font-bold text-foreground">{criticalityLabel(record.victim.criticality, lang)}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-border pb-3">
							<dt class="font-medium text-muted-foreground">{detailLabels.publicService}</dt>
							<dd class="text-base font-bold text-foreground">{record.victim.public_service ? (lang === 'es' ? 'Si' : 'Yes') : 'No'}</dd>
						</div>
					</dl>
				</section>

				<section>
					<div class="mb-4 flex items-center gap-2 text-muted-foreground">
						<User class="size-4 shrink-0" />
						<h3 class="text-xs font-bold tracking-widest uppercase">{t.incident.attackerProfile}</h3>
					</div>

					<div class="mb-3 flex min-w-0 items-start gap-3">
						<EntityMark name={record.attacker.name} src={record.attacker.logo_path} size="lg" tone="brand" />
						<div class="min-w-0 flex-1">
							{#if attackerHref}
								<a href={attackerHref} class="block text-xl font-bold text-brand outline-none transition-opacity hover:opacity-80 focus-visible:underline">
									{record.attacker.name ?? t.recent.unknownActor}
								</a>
							{:else}
								<p class="text-xl font-bold text-brand">{record.attacker.name ?? t.recent.unknownActor}</p>
							{/if}
						</div>
					</div>
					{#if record.attacker.summary}
						<p class="mb-6 text-base leading-relaxed text-muted-foreground">{record.attacker.summary}</p>
					{/if}

					{#if record.attacker.actor_form || record.attacker.motivation || record.attacker.attribution_basis || record.attacker.attribution_confidence || record.attacker.attack_vector || record.attacker.malware_family}
						<dl class="mb-6 space-y-4 text-sm">
							{#if record.attacker.actor_form}
								<div class="flex flex-col gap-1 border-b border-border pb-3">
									<dt class="font-medium text-muted-foreground">{detailLabels.actorForm}</dt>
									<dd class="text-base font-bold text-foreground">{actorFormLabel(record.attacker.actor_form, lang)}</dd>
								</div>
							{/if}
							{#if record.attacker.motivation}
								<div class="flex flex-col gap-1 border-b border-border pb-3">
									<dt class="font-medium text-muted-foreground">{detailLabels.motivation}</dt>
									<dd class="text-base font-bold text-foreground">{motivationLabel(record.attacker.motivation, lang)}</dd>
								</div>
							{/if}
							{#if record.attacker.attribution_basis}
								<div class="flex flex-col gap-1 border-b border-border pb-3">
									<dt class="font-medium text-muted-foreground">{detailLabels.attributionBasis}</dt>
									<dd class="text-base font-bold text-foreground">{attributionBasisLabel(record.attacker.attribution_basis, lang)}</dd>
								</div>
							{/if}
							{#if record.attacker.attribution_confidence}
								<div class="flex flex-col gap-1 border-b border-border pb-3">
									<dt class="font-medium text-muted-foreground">{detailLabels.attributionConfidence}</dt>
									<dd class="text-base font-bold text-foreground capitalize">{humanize(record.attacker.attribution_confidence)}</dd>
								</div>
							{/if}
							{#if record.attacker.attack_vector}
								<div class="flex flex-col gap-1 border-b border-border pb-3">
									<dt class="font-medium text-muted-foreground">{t.incident.attackVector}</dt>
									<dd class="text-base font-bold text-foreground">{incidentVectorLabel(record.attacker.attack_vector, lang)}</dd>
								</div>
							{/if}
							{#if record.attacker.malware_family}
								<div class="flex flex-col gap-1 border-b border-border pb-3">
									<dt class="font-medium text-muted-foreground">{t.incident.malwareFamily}</dt>
									<dd class="text-base font-bold text-foreground capitalize">{humanize(record.attacker.malware_family)}</dd>
								</div>
							{/if}
						</dl>
					{/if}

					{#if record.attacker.aliases.length > 0}
						<div>
							<span class="mb-3 block text-xs font-bold tracking-widest text-muted-foreground uppercase">
								{t.incident.aliases}
							</span>
							<div class="flex flex-wrap gap-2">
								{#each record.attacker.aliases as alias (alias)}
									<span class="rounded-full border border-border px-3 py-1.5 text-xs font-medium text-foreground/80">
										{alias}
									</span>
								{/each}
							</div>
						</div>
					{/if}
				</section>
			</aside>
		</div>
	</div>
</main>
