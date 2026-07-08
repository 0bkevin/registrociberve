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
	import { safeExternalUrl } from '$lib/security/url';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import {
		actorFormLabel,
		actorTypeLabel,
		affectedScopeLabel,
		attributionBasisLabel,
		confidenceLabel,
		copy,
		criticalityLabel,
		criticalServiceImpactLabel,
		formatDate,
		functionalImpactLabel,
		incidentCategoryLabel,
		incidentRoleLabel,
		incidentStatusLabel,
		incidentVectorLabel,
		informationImpactLabel,
		motivationLabel,
		orgTypeLabel,
		publicConfidenceImpactLabel,
		recoverabilityLabel,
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
				incident_category: string | null;
				classification_rationale: string | null;
				classification_confidence: string | null;
				impact_level: string | null;
				incident_status: string | null;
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
				social_links: { platform: string; url: string; handle?: string }[];
				logo_path: string | null;
			};
			additional_victims: {
				id: string | null;
				name: string | null;
				sector: string | null;
				criticality: string | null;
				incident_victim_role: string | null;
				logo_path: string | null;
			}[];
			attacker: {
				id: string | null;
				name: string | null;
				aliases: string[];
				actor_type: string | null;
				actor_form: string | null;
				motivation: string | null;
				incident_role: string | null;
				attribution_confidence: string | null;
				attribution_basis: string | null;
				summary: string | null;
				attack_vector: string | null;
				attack_vector_detail: string | null;
				malware_family: string | null;
				logo_path: string | null;
			};
			additional_attackers: {
				id: string | null;
				name: string | null;
				incident_role: string | null;
				logo_path: string | null;
			}[];
			severity: {
				severity_level: string | null;
				functional_impact: string | null;
				information_impact: string | null;
				recoverability: string | null;
				affected_scope: string | null;
				critical_service_impact: string | null;
				public_confidence_impact: string | null;
				confidence_level: string | null;
				rationale: string | null;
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
				cve_ids: string[];
				leaked_record_count: number | null;
				affected_people_count: number | null;
				exfiltration_claimed: boolean | null;
				exfiltration_confirmed: boolean | null;
				service_disrupted: boolean | null;
				estimated_downtime_hours: number | null;
				financial_impact: string | null;
				financial_impact_currency: string | null;
				confidentiality_impacted: boolean | null;
				integrity_impacted: boolean | null;
				availability_impacted: boolean | null;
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
	const yesNo = (value: boolean | null | undefined) =>
		value == null ? t.incident.unknown : value ? (lang === 'es' ? 'Sí' : 'Yes') : 'No';

	// Section labels for the classification & severity block, kept inline in the
	// same es/en pattern the page already uses for detail and share labels.
	const analysisLabels = $derived({
		classification: lang === 'es' ? 'Clasificación y severidad' : 'Classification & severity',
		category: lang === 'es' ? 'Categoría' : 'Category',
		subtype: lang === 'es' ? 'Subtipo' : 'Subtype',
		confidence: lang === 'es' ? 'Confianza' : 'Confidence',
		severity: lang === 'es' ? 'Evaluación de severidad' : 'Severity assessment',
		functionalImpact: lang === 'es' ? 'Impacto funcional' : 'Functional impact',
		informationImpact: lang === 'es' ? 'Impacto en la información' : 'Information impact',
		recoverability: lang === 'es' ? 'Recuperabilidad' : 'Recoverability',
		affectedScope: lang === 'es' ? 'Alcance afectado' : 'Affected scope',
		criticalService: lang === 'es' ? 'Servicio crítico' : 'Critical service',
		publicConfidence: lang === 'es' ? 'Confianza pública' : 'Public confidence',
		alsoAffected: lang === 'es' ? 'También afectados' : 'Also affected',
		alsoLinked: lang === 'es' ? 'Otros actores vinculados' : 'Other linked actors',
		exfiltration: lang === 'es' ? 'Exfiltración de datos' : 'Data exfiltration',
		exfilConfirmed: lang === 'es' ? 'Confirmada' : 'Confirmed',
		exfilClaimed: lang === 'es' ? 'Reclamada' : 'Claimed',
		serviceDisrupted: lang === 'es' ? 'Servicio interrumpido' : 'Service disrupted',
		confidentiality: lang === 'es' ? 'Confidencialidad' : 'Confidentiality',
		integrity: lang === 'es' ? 'Integridad' : 'Integrity',
		availability: lang === 'es' ? 'Disponibilidad' : 'Availability',
		hours: 'h'
	});

	// The severity dimensions that carry a real assessment (drop 'unknown'/null so
	// the panel shows only what analysts actually recorded).
	const severityRows = $derived(
		[
			{ label: analysisLabels.functionalImpact, value: record.severity.functional_impact, fn: functionalImpactLabel },
			{ label: analysisLabels.informationImpact, value: record.severity.information_impact, fn: informationImpactLabel },
			{ label: analysisLabels.affectedScope, value: record.severity.affected_scope, fn: affectedScopeLabel },
			{ label: analysisLabels.criticalService, value: record.severity.critical_service_impact, fn: criticalServiceImpactLabel },
			{ label: analysisLabels.publicConfidence, value: record.severity.public_confidence_impact, fn: publicConfidenceImpactLabel },
			{ label: analysisLabels.recoverability, value: record.severity.recoverability, fn: recoverabilityLabel }
		]
			.filter((row) => row.value && row.value !== 'unknown')
			.map((row) => ({ label: row.label, text: row.fn(row.value, lang) }))
	);

	// CIA triad + exfiltration/service flags recorded as true — shown as evidence
	// chips. Only the properties actually marked compromised appear.
	const compromisedProps = $derived(
		[
			{ label: analysisLabels.confidentiality, on: record.impact.confidentiality_impacted },
			{ label: analysisLabels.integrity, on: record.impact.integrity_impacted },
			{ label: analysisLabels.availability, on: record.impact.availability_impacted }
		].filter((prop) => prop.on)
	);
	const exfiltrationState = $derived(
		record.impact.exfiltration_confirmed
			? analysisLabels.exfilConfirmed
			: record.impact.exfiltration_claimed
				? analysisLabels.exfilClaimed
				: null
	);

	const hasSeverityDetail = $derived(
		severityRows.length > 0 ||
			!!record.severity.rationale ||
			(!!record.severity.severity_level && record.severity.severity_level !== 'unknown')
	);
	const hasClassification = $derived(
		!!record.incident.incident_category || !!record.incident.classification_rationale
	);
	const hasAnalysis = $derived(
		hasClassification ||
			hasSeverityDetail ||
			compromisedProps.length > 0 ||
			!!exfiltrationState ||
			record.impact.service_disrupted === true ||
			record.impact.cve_ids.length > 0
	);

	const additionalVictims = $derived(record.additional_victims ?? []);
	const additionalAttackers = $derived(record.additional_attackers ?? []);
	const sourceHref = (value: string | null | undefined) => safeExternalUrl(value, { allowHttp: true });
	const victimWebsiteHref = $derived(safeExternalUrl(record.victim.website_url));
	const victimSocialLinks = $derived(
		record.victim.social_links
			.map((link) => ({ ...link, href: safeExternalUrl(link.url) }))
			.filter((link): link is typeof link & { href: string } => !!link.href)
	);

	const sourceCount = $derived(record.sources.filter((source) => sourceHref(source.url)).length);
	const incidentFallbackTitle = $derived(lang === 'es' ? 'Incidente registrado' : 'Incident record');
	const victimFallbackName = $derived(lang === 'es' ? 'un objetivo en Venezuela' : 'a Venezuelan target');
	const seoSourceCount = $derived.by(() => {
		if (lang === 'es') return sourceCount === 1 ? '1 fuente' : `${fmtNum(sourceCount)} fuentes`;
		return sourceCount === 1 ? '1 source' : `${fmtNum(sourceCount)} sources`;
	});
	const seoTitle = $derived(buildSeoTitle(compactText(record.incident.title, incidentFallbackTitle, 78)));
	const seoDescription = $derived(
		compactText(
			record.incident.short_description,
			lang === 'es'
				? `${record.incident.title ?? incidentFallbackTitle} afecta a ${record.victim.name ?? victimFallbackName}${record.attacker.name ? ` y se vincula con ${record.attacker.name}` : ''}. Incluye cronología, impacto y ${seoSourceCount}.`
				: `${record.incident.title ?? incidentFallbackTitle} affecting ${record.victim.name ?? victimFallbackName}${record.attacker.name ? ` and linked to ${record.attacker.name}` : ''}. Includes timeline, impact, and ${seoSourceCount}.`
		)
	);
	const canonicalPath = $derived(`/incidentes/${encodeURIComponent(record.incident.id)}`);
	const shareUrl = $derived(localizedUrl(canonicalPath, page.url.origin, lang));
	const shareTitle = $derived(record.incident.title ?? (lang === 'es' ? 'Incidente sin título' : 'Untitled incident'));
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
		attributionConfidence: lang === 'es' ? 'Confianza de atribución' : 'Attribution confidence',
		incidentRole: lang === 'es' ? 'Rol en el incidente' : 'Incident role'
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
				{ name: record.incident.title ?? incidentFallbackTitle, path: canonicalPath }
			]),
			{
				'@type': 'Article',
				mainEntityOfPage: { '@id': `${localizedUrl(canonicalPath, page.url.origin, lang)}#webpage` },
				headline: record.incident.title ?? incidentFallbackTitle,
				description: seoDescription,
				url: localizedUrl(canonicalPath, page.url.origin, lang),
				inLanguage: schemaLanguageFor(lang),
				datePublished: incidentDate ?? undefined,
				publisher: { '@id': `${page.url.origin}/#organization` },
				about,
				citation: record.sources.map((source) => sourceHref(source.url)).filter(Boolean)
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
				{#if record.incident.incident_status && record.incident.incident_status !== 'unknown'}
					<span
						class="inline-flex items-center gap-1.5 rounded-md border border-border bg-muted px-2.5 py-1 text-xs font-semibold tracking-wide text-muted-foreground uppercase"
					>
						<Activity class="size-3.5" />
						{incidentStatusLabel(record.incident.incident_status, lang)}
					</span>
				{/if}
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
			<dl class="mt-6 grid grid-cols-1 gap-px overflow-hidden rounded-xl border border-border bg-border sm:mt-8 sm:grid-cols-3">
				<div class="min-w-0 bg-card p-4 sm:p-5">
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

				<div class="min-w-0 bg-card p-4 sm:p-5">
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

				<div class="min-w-0 bg-card p-4 sm:p-5">
					<dt class="flex items-center gap-1.5 text-[10px] font-bold tracking-widest text-muted-foreground uppercase">
						<Activity class="size-3.5 shrink-0" />
						{t.incident.knownImpact}
					</dt>
					<dd class="mt-2 text-lg font-bold text-foreground">{severityLabel(record.impact.victim_risk_level, lang)}</dd>
					{#if record.incident.impact_level && severityLabel(record.incident.impact_level, lang) !== severityLabel(record.impact.victim_risk_level, lang)}
						<p class="mt-0.5 text-xs text-muted-foreground">{severityLabel(record.incident.impact_level, lang)}</p>
					{/if}
				</div>
			</dl>
		</Tooltip.Provider>

		<div class="mt-10 grid grid-cols-1 items-start gap-10 sm:mt-14 lg:grid-cols-[1fr_320px] lg:gap-16">
			<div class="space-y-12 sm:space-y-14">
				{#if hasOverview}
					<section>
						<h2 class="mb-5 text-xl font-bold text-foreground sm:text-2xl">{t.incident.overview}</h2>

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
						<h2 class="mb-5 text-xl font-bold text-foreground sm:text-2xl">{t.incident.impactDetails}</h2>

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

				{#if hasAnalysis}
					<section>
						<h2 class="mb-5 text-xl font-bold text-foreground sm:text-2xl">{analysisLabels.classification}</h2>

						<!-- Classification: the taxonomy verdict (category → subtype) with its
						     confidence, then the analyst rationale when recorded. -->
						{#if hasClassification}
							<dl class="flex flex-wrap gap-x-10 gap-y-4">
								{#if record.incident.incident_category}
									<div class="min-w-0">
										<dt class="text-[10px] font-bold tracking-widest text-muted-foreground uppercase">{analysisLabels.category}</dt>
										<dd class="mt-1 text-base font-bold text-foreground">{incidentCategoryLabel(record.incident.incident_category, lang)}</dd>
									</div>
								{/if}
								{#if record.incident.incident_type}
									<div class="min-w-0">
										<dt class="text-[10px] font-bold tracking-widest text-muted-foreground uppercase">{analysisLabels.subtype}</dt>
										<dd class="mt-1 text-base font-bold text-foreground">{typeLabel(record.incident.incident_type, lang)}</dd>
									</div>
								{/if}
								{#if record.incident.classification_confidence && record.incident.classification_confidence !== 'unknown'}
									<div class="min-w-0">
										<dt class="text-[10px] font-bold tracking-widest text-muted-foreground uppercase">{analysisLabels.confidence}</dt>
										<dd class="mt-1 text-base font-bold text-foreground">{confidenceLabel(record.incident.classification_confidence, lang)}</dd>
									</div>
								{/if}
							</dl>
							{#if record.incident.classification_rationale}
								<p class="mt-4 max-w-prose text-base leading-relaxed text-foreground/75">{record.incident.classification_rationale}</p>
							{/if}
						{/if}

						<!-- Severity assessment: the CISA/NIST dimensions the registry records,
						     shown only where an analyst gave a value beyond "unknown". -->
						{#if hasSeverityDetail}
							<div class="{hasClassification ? 'mt-8' : ''} rounded-xl border border-border bg-card p-4 sm:p-5">
								<div class="flex flex-wrap items-baseline justify-between gap-2">
									<h3 class="text-sm font-bold tracking-wide text-foreground uppercase">{analysisLabels.severity}</h3>
									{#if record.severity.severity_level && record.severity.severity_level !== 'unknown'}
										<span class="rounded-md bg-primary px-2.5 py-1 text-xs font-bold tracking-wide text-primary-foreground uppercase">
											{severityLabel(record.severity.severity_level, lang)}
										</span>
									{/if}
								</div>
								{#if severityRows.length > 0}
									<dl class="mt-4 grid grid-cols-2 gap-x-6 gap-y-4 sm:grid-cols-3">
										{#each severityRows as row (row.label)}
											<div class="min-w-0">
												<dt class="text-[10px] font-bold tracking-widest text-muted-foreground uppercase">{row.label}</dt>
												<dd class="mt-1 text-sm font-semibold text-foreground">{row.text}</dd>
											</div>
										{/each}
									</dl>
								{/if}
								{#if record.severity.rationale}
									<p class="mt-4 border-t border-border pt-4 text-sm leading-relaxed text-foreground/75">{record.severity.rationale}</p>
								{/if}
							</div>
						{/if}

						<!-- Impact evidence flags: exfiltration state, service disruption, the
						     CIA properties compromised, and any linked CVEs. -->
						{#if !!exfiltrationState || record.impact.service_disrupted === true || compromisedProps.length > 0 || record.impact.cve_ids.length > 0}
							<div class="mt-6 flex flex-wrap gap-2">
								{#if exfiltrationState}
									<span class="inline-flex items-center gap-1.5 rounded-md border border-border bg-muted/50 px-3 py-1.5 text-sm font-medium text-foreground/80">
										{analysisLabels.exfiltration}<span class="text-muted-foreground">· {exfiltrationState}</span>
									</span>
								{/if}
								{#if record.impact.service_disrupted === true}
									<span class="rounded-md border border-border bg-muted/50 px-3 py-1.5 text-sm font-medium text-foreground/80">
										{analysisLabels.serviceDisrupted}{#if record.impact.estimated_downtime_hours != null}<span class="text-muted-foreground"> · {fmtNum(record.impact.estimated_downtime_hours)}{analysisLabels.hours}</span>{/if}
									</span>
								{/if}
								{#each compromisedProps as prop (prop.label)}
									<span class="rounded-md border border-border bg-muted/50 px-3 py-1.5 text-sm font-medium text-foreground/80">{prop.label}</span>
								{/each}
								{#each record.impact.cve_ids as cve (cve)}
									<span class="tnum rounded-md border border-border px-3 py-1.5 text-sm font-medium text-brand">{cve}</span>
								{/each}
							</div>
						{/if}
					</section>
				{/if}

				<section>
					<h2 class="mb-7 text-xl font-bold text-foreground sm:text-2xl">{t.incident.timeline}</h2>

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

									<div class="rounded-xl border border-border bg-card p-4 transition hover:border-brand/40 sm:p-5">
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
						<h2 class="text-xl font-bold text-foreground sm:text-2xl">{t.incident.evidence}</h2>
						<span class="tnum shrink-0 text-sm font-semibold text-muted-foreground">
							{t.recent.sourceCount(record.sources.length)}
						</span>
					</div>

					{#if record.sources.length > 0}
						<div class="space-y-4">
							{#each record.sources as source, index (source.url ?? `${source.title}-${index}`)}
								{@const href = sourceHref(source.url)}
								<a
									href={href ?? '#'}
									target={href ? '_blank' : undefined}
									rel="noopener noreferrer"
									class="group flex flex-col justify-between gap-4 rounded-xl border border-border bg-card p-4 transition outline-none hover:border-brand/40 focus-visible:ring-2 focus-visible:ring-brand sm:flex-row sm:items-center sm:p-5"
								>
									<div class="min-w-0 flex-1">
										<h3 class="mb-2 flex items-center gap-2 text-base leading-snug font-bold text-foreground transition-colors group-hover:text-brand">
											{source.title ?? href ?? 'Untitled source'}
											{#if href}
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

					{#if victimWebsiteHref || victimSocialLinks.length > 0}
						<!-- The target's web presence: an icon-only website link beside the
						     organization's social accounts, when recorded. -->
						<div class="mt-4 flex flex-wrap gap-2">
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

					<dl class="mt-6 space-y-4 text-sm">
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

					{#if additionalVictims.length > 0}
						<!-- Other organizations affected by this same incident, so a
						     multi-victim case never hides the rest behind the primary. -->
						<div class="mt-6">
							<span class="mb-3 block text-xs font-bold tracking-widest text-muted-foreground uppercase">{analysisLabels.alsoAffected}</span>
							<div class="space-y-2">
								{#each additionalVictims as extra (extra.id ?? extra.name)}
									{#if extra.id}
										<a href={`/victimas/${encodeURIComponent(extra.id)}`} class="flex min-w-0 items-center gap-2.5 rounded-lg border border-border p-2.5 transition-colors outline-none hover:border-brand/40 hover:bg-muted/40 focus-visible:ring-2 focus-visible:ring-ring">
											<EntityMark name={extra.name} src={extra.logo_path} size="sm" />
											<span class="min-w-0 flex-1">
												<span class="block truncate text-sm font-semibold text-foreground">{extra.name ?? t.recent.unknownTarget}</span>
												<span class="block truncate text-xs text-muted-foreground">{sectorLabel(extra.sector, lang)}</span>
											</span>
										</a>
									{:else}
										<div class="flex min-w-0 items-center gap-2.5 rounded-lg border border-border p-2.5">
											<EntityMark name={extra.name} src={extra.logo_path} size="sm" />
											<span class="min-w-0 flex-1">
												<span class="block truncate text-sm font-semibold text-foreground">{extra.name ?? t.recent.unknownTarget}</span>
												<span class="block truncate text-xs text-muted-foreground">{sectorLabel(extra.sector, lang)}</span>
											</span>
										</div>
									{/if}
								{/each}
							</div>
						</div>
					{/if}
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

					{#if record.attacker.incident_role || record.attacker.actor_form || record.attacker.motivation || record.attacker.attribution_basis || record.attacker.attribution_confidence || record.attacker.attack_vector || record.attacker.malware_family}
						<dl class="mb-6 space-y-4 text-sm">
							{#if record.attacker.incident_role && record.attacker.incident_role !== 'unknown'}
								<div class="flex flex-col gap-1 border-b border-border pb-3">
									<dt class="font-medium text-muted-foreground">{detailLabels.incidentRole}</dt>
									<dd class="text-base font-bold text-foreground">{incidentRoleLabel(record.attacker.incident_role, lang)}</dd>
								</div>
							{/if}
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
									{#if record.attacker.attack_vector_detail}
										<dd class="text-sm text-muted-foreground">{record.attacker.attack_vector_detail}</dd>
									{/if}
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

					{#if additionalAttackers.length > 0}
						<!-- Additional actors linked to the same incident (co-claimants,
						     facilitators) so multi-actor cases surface every party. -->
						<div class="mt-6">
							<span class="mb-3 block text-xs font-bold tracking-widest text-muted-foreground uppercase">{analysisLabels.alsoLinked}</span>
							<div class="space-y-2">
								{#each additionalAttackers as extra (extra.id ?? extra.name)}
									{#if extra.id}
										<a href={`/atacantes/${encodeURIComponent(extra.id)}`} class="flex min-w-0 items-center gap-2.5 rounded-lg border border-border p-2.5 transition-colors outline-none hover:border-brand/40 hover:bg-muted/40 focus-visible:ring-2 focus-visible:ring-ring">
											<EntityMark name={extra.name} src={extra.logo_path} size="sm" tone="brand" />
											<span class="min-w-0 flex-1">
												<span class="block truncate text-sm font-semibold text-brand">{extra.name ?? t.recent.unknownActor}</span>
												{#if extra.incident_role && extra.incident_role !== 'unknown'}
													<span class="block truncate text-xs text-muted-foreground">{incidentRoleLabel(extra.incident_role, lang)}</span>
												{/if}
											</span>
										</a>
									{:else}
										<div class="flex min-w-0 items-center gap-2.5 rounded-lg border border-border p-2.5">
											<EntityMark name={extra.name} src={extra.logo_path} size="sm" tone="brand" />
											<span class="min-w-0 flex-1">
												<span class="block truncate text-sm font-semibold text-brand">{extra.name ?? t.recent.unknownActor}</span>
												{#if extra.incident_role && extra.incident_role !== 'unknown'}
													<span class="block truncate text-xs text-muted-foreground">{incidentRoleLabel(extra.incident_role, lang)}</span>
												{/if}
											</span>
										</div>
									{/if}
								{/each}
							</div>
						</div>
					{/if}
				</section>

				<RecordCorrectionDialog
					recordType="incident"
					recordId={record.incident.id}
					recordTitle={record.incident.title}
					class="w-full justify-center"
				/>
			</aside>
		</div>
	</div>
</main>
