<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';
	import {
		ArrowLeft,
		CalendarDays,
		Clock,
		ExternalLink,
		Flag,
		Globe,
		Info,
		ShieldAlert,
		User
	} from '@lucide/svelte';

	import ChipList from '$lib/components/ChipList.svelte';
	import EntityMark from '$lib/components/EntityMark.svelte';
	import EvidenceBadge from '$lib/components/EvidenceBadge.svelte';
	import ExpandableText from '$lib/components/ExpandableText.svelte';
	import ProfileList from '$lib/components/ProfileList.svelte';
	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';
	import RecordShareMenu from '$lib/components/RecordShareMenu.svelte';
	import { registryCopy, registryReasonLabel, type RegistryStatus } from '$lib/registry';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import SocialIcon from '$lib/components/SocialIcon.svelte';
	import { buildRecordSocialImagePath } from '$lib/share/recordShareContent';
	import { safeExternalUrl } from '$lib/security/url';
	import { attackTechniqueUrl } from '$lib/taxonomy/crosswalks';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import {
		actorFormLabel,
		affectedScopeLabel,
		assetTypeLabel,
		attackTacticLabel,
		attributionBasisLabel,
		confidenceLabel,
		copy,
		criticalityLabel,
		criticalServiceImpactLabel,
		evidenceLevelLabel,
		evidenceLevelLetter,
		evidenceOriginLabel,
		evidenceRoleLabel,
		eventTypeLabel,
		formatDate,
		incidentCategoryLabel,
		incidentRoleLabel,
		motivationLabel,
		missingEvidenceLabel,
		technicalDescriptorLabel,
		orgTypeLabel,
		sectorLabel,
		rsitTypeLabel,
		sourceTypeLabel,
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
		type JsonLd,
		localizedPath
	} from '$lib/seo';

	type RecordData = {
		record: {
			incident: {
				id: string;
				registry_status: RegistryStatus;
				registry_reason_code: string;
				registry_reason: string | null;
				registry_decided_at: string | null;
				title: string | null;
				short_description: string | null;
				detailed_description: string | null;
				incident_type: string | null;
				rsit_type: string | null;
				incident_category: string | null;
				evidence_level: string | null;
				evidence_level_reason: string | null;
				attribution_note: string | null;
				classification_rationale: string | null;
				classification_confidence: string | null;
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
				malware_family: string | null;
				logo_path: string | null;
			};
			additional_attackers: {
				id: string | null;
				name: string | null;
				incident_role: string | null;
				logo_path: string | null;
			}[];
			secondary_classifications: {
				id: string;
				category: string | null;
				rsit_type: string | null;
			}[];
			assets: {
				asset_type: string;
				is_primary: boolean;
				source_id: string | null;
				evidence_location: string | null;
				evidence_quote: string | null;
			}[];
			attack_techniques: {
				id: string;
				attack_id: string;
				attack_name: string;
				tactic: string;
				attack_version: string;
				confidence_level: string;
				source_id: string | null;
				evidence_quote: string;
			}[];
			campaigns: {
				id: string;
				name: string;
				source_id: string | null;
			}[];
			severity: {
				affected_scope: string | null;
				critical_service_impact: string | null;
			};
			timeline: {
				best_estimated_incident_date: string | null;
				best_estimated_incident_date_confidence: string | null;
				probable_start_date: string | null;
				first_public_report_date: string | null;
				actor_claim_date: string | null;
				events: {
					date: string | null;
					type: string | null;
					description: string | null;
				}[];
			};
			impact: {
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
				id: string;
				url: string | null;
				title: string | null;
				publisher_site: string | null;
				archived_url: string | null;
				published_at: string | null;
				published_at_raw: string | null;
				source_type: string | null;
				evidence_role: string | null;
				evidence_origin: string | null;
				certainty: string | null;
				supported_claims: string[];
				uncertainty_explanation: string | null;
				relevance_explanation: string | null;
			}[];
			verification: {
				best_source_url: string | null;
				missing_evidence: string[];
				ambiguities_conflicts: string[];
				review_recommendation: string | null;
			};
			share_stats: {
				registry_total: number;
				same_type_count: number;
				same_year_count: number | null;
				actor_incident_count: number | null;
				victim_incident_count: number | null;
				yearly_counts: { label: string; value: number; highlight: boolean }[];
			};
		};
	};

	let { data }: { data: RecordData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));

	const record = $derived(data.record);
	const registry = $derived(registryCopy(lang));
	const outsideRegistry = $derived(record.incident.registry_status !== 'included');

	// Preserve free text and proper names; known descriptors use shared translations.
	const humanize = (value: string | null | undefined) => value?.replaceAll('_', ' ') ?? t.incident.unknown;

	const incidentDate = $derived(
		record.timeline.best_estimated_incident_date ??
			record.timeline.actor_claim_date ??
			record.timeline.first_public_report_date ??
			null
	);
	const incidentDateLabel = $derived(formatDate(incidentDate, lang) ?? incidentDate ?? t.recent.undated);
	const incidentDateBasis = $derived(
		incidentDate && incidentDate === record.timeline.probable_start_date
			? lang === 'es' ? 'Inicio estimado' : 'Estimated start'
			: incidentDate && incidentDate === record.timeline.actor_claim_date
				? lang === 'es' ? 'Fecha del reclamo' : 'Claim date'
				: incidentDate && incidentDate === record.timeline.first_public_report_date
					? lang === 'es' ? 'Reporte público' : 'Public report'
					: lang === 'es' ? 'Fecha de referencia' : 'Reference date'
	);

	const impactDetails = $derived([
		...record.impact.compromised_information,
		...record.impact.affected_systems,
		...record.impact.data_formats
	]);

	// Names link through to the actor's / target's own page when we have the id.
	const victimHref = $derived(
		record.victim.id ? localizedPath(`/victimas/${encodeURIComponent(record.victim.id)}`, lang) : null
	);
	const attackerHref = $derived(
		record.attacker.id ? localizedPath(`/atacantes/${encodeURIComponent(record.attacker.id)}`, lang) : null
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
	// Translate known evidence codes while retaining server-translated free text.
	const missingEvidence = $derived(
		record.verification.missing_evidence.map((item) => missingEvidenceLabel(item, lang)).filter(Boolean)
	);
	const hasVerificationNote = $derived(
		!!record.verification.review_recommendation || missingEvidence.length > 0
	);
	const hasOverview = $derived(!!detailedDescription || hasVerificationNote);

	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));
	const fmtNum = (value: number) => nf.format(value);

	const sourceById = $derived(new Map(record.sources.map((source, index) => [source.id, { source, index: index + 1 }])));
	function sourceLabel(sourceId: string | null | undefined) {
		if (!sourceId) return null;
		const entry = sourceById.get(sourceId);
		if (!entry) return null;
		const name = entry.source.publisher_site?.trim() || entry.source.title?.trim();
		return name ? `[${entry.index}] ${name}` : `[${entry.index}]`;
	}
	const assetsWithEvidence = $derived(
		record.assets.filter((asset) => asset.evidence_quote || asset.source_id || asset.evidence_location)
	);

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
		classification: lang === 'es' ? 'Clasificación e impacto' : 'Classification & impact',
		category: lang === 'es' ? 'Clase RSIT' : 'RSIT class',
		subtype: lang === 'es' ? 'Tipo RSIT' : 'RSIT type',
		evidence: lang === 'es' ? 'Evidencia' : 'Evidence',
		confidence: lang === 'es' ? 'Confianza' : 'Confidence',
		observedImpact: lang === 'es' ? 'Impacto observable' : 'Observable impact',
		affectedScope: lang === 'es' ? 'Alcance afectado' : 'Affected scope',
		criticalService: lang === 'es' ? 'Servicio crítico' : 'Critical service',
		alsoAffected: lang === 'es' ? 'También afectados' : 'Also affected',
		alsoLinked: lang === 'es' ? 'Otros actores vinculados' : 'Other linked actors',
		exfiltration: lang === 'es' ? 'Exfiltración de datos' : 'Data exfiltration',
		exfilConfirmed: lang === 'es' ? 'Confirmada' : 'Confirmed',
		exfilClaimed: lang === 'es' ? 'Reclamada' : 'Claimed',
		serviceDisrupted: lang === 'es' ? 'Interrupción reportada' : 'Reported disruption',
		confidentiality: lang === 'es' ? 'Confidencialidad' : 'Confidentiality',
		integrity: lang === 'es' ? 'Integridad' : 'Integrity',
		availability: lang === 'es' ? 'Disponibilidad' : 'Availability',
		hours: 'h'
	});

	// Only impact dimensions observable from public sources (scope, critical
	// service). The composite NCISS level and its victim-internal inputs are not
	// shown: public reporting rarely supports them (methodology, "Impacto").
	const severityRows = $derived(
		[
			{ label: analysisLabels.affectedScope, value: record.severity.affected_scope, fn: affectedScopeLabel },
			{ label: analysisLabels.criticalService, value: record.severity.critical_service_impact, fn: criticalServiceImpactLabel }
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

	const hasSeverityDetail = $derived(severityRows.length > 0);
	const hasClassification = $derived(
		!!record.incident.incident_category || !!record.incident.classification_rationale
	);
	const secondaryClassifications = $derived(record.secondary_classifications.filter((item) => item.rsit_type));
	// 'unknown' is the explicit "sources do not say" asset; it carries no information.
	const assets = $derived(record.assets.filter((asset) => asset.asset_type !== 'unknown'));
	const techniques = $derived(record.attack_techniques);
	const attackVersion = $derived(techniques[0]?.attack_version ?? null);
	const hasAssetsOrCampaigns = $derived(assets.length > 0 || record.campaigns.length > 0);
	const hasAnalysis = $derived(
		hasClassification ||
			hasAssetsOrCampaigns ||
			techniques.length > 0 ||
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
		recordsExposed: lang === 'es' ? 'Registros reportados como expuestos' : 'Reported exposed records',
		peopleAffected: lang === 'es' ? 'Personas afectadas según el reporte' : 'Reported affected people',
		documentedImpact: lang === 'es' ? 'Impacto documentado' : 'Documented impact'
	});
	const detailLabels = $derived({
		targetKind: lang === 'es' ? 'Tipo de objetivo' : 'Target kind',
		criticality: lang === 'es' ? 'Criticidad' : 'Criticality',
		publicService: lang === 'es' ? 'Servicio público' : 'Public service',
		actorForm: lang === 'es' ? 'Forma del actor' : 'Actor form',
		motivation: lang === 'es' ? 'Motivación' : 'Motivation',
		attributionBasis: lang === 'es' ? 'Base de atribución' : 'Attribution basis',
		attributionConfidence: lang === 'es' ? 'Confianza de atribución' : 'Attribution confidence',
		incidentRole: lang === 'es' ? 'Rol en el incidente' : 'Incident role'
	});
	// The single documented figure that defines this incident: leaked records, then
	// affected people, then the claim itself. Not registry-wide stats, this record.
	const shareHighlight = $derived.by(() => {
		if (outsideRegistry) return { variant: 'statement' as const, label: registry[record.incident.registry_status], note: registryReasonLabel(record.incident.registry_reason_code, lang), context: registry.outside };
		const type = typeLabel(record.incident.incident_type, lang);
		const same = record.share_stats.same_type_count;
		const context =
			same > 1
				? lang === 'es'
					? `1 de ${fmtNum(same)} registros de ${type.toLowerCase()}`
					: `1 of ${fmtNum(same)} ${type.toLowerCase()} records`
				: null;
		const descriptors = impactDetails.map((item) => technicalDescriptorLabel(item, lang)).filter(Boolean).slice(0, 4).join(' · ') || null;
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
		lang,
		kind: outsideRegistry ? registry[record.incident.registry_status] : (lang === 'es' ? 'Incidente' : 'Incident'),
		eyebrow: `${typeLabel(record.incident.incident_type, lang)} · ${evidenceLevelLetter(record.incident.evidence_level)} ${evidenceLevelLabel(record.incident.evidence_level, lang)} · ${incidentDateLabel}`,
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
			outsideRegistry ? registry.outside : lang === 'es'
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
	robots={outsideRegistry ? 'noindex, follow' : undefined}
/>

<main class="bg-background text-foreground">
	<div class="mx-auto max-w-6xl px-6 py-6 sm:py-10">
		<div class="flex items-center justify-between gap-4">
			<a
				href={outsideRegistry ? `/reclamos?lang=${lang}` : `/incidentes?lang=${lang}`}
				class="group inline-flex min-w-0 items-center gap-2 text-sm font-medium text-muted-foreground transition-colors outline-none hover:text-brand focus-visible:underline"
			>
				<ArrowLeft class="size-4 shrink-0 transition-transform group-hover:-translate-x-0.5" />
				<span class="truncate">{outsideRegistry ? registry.title : t.incident.back}</span>
			</a>
			<RecordShareMenu lang={lang} title={shareTitle} text={seoDescription} url={shareUrl} image={shareImage} />
		</div>

		<!-- Full-width header: the title and lede run edge to edge across the page. -->
		{#if outsideRegistry}
			<section class="mt-6 rounded-md border border-border bg-muted/50 p-4 sm:p-5" aria-label={registry.reason}>
				<p class="font-semibold">{registry[record.incident.registry_status]}</p>
				<p class="mt-1 text-sm font-medium">{registry.outside}</p>
				<p class="mt-3 text-sm">{registryReasonLabel(record.incident.registry_reason_code, lang)}</p>
				{#if record.incident.registry_reason}<p class="mt-1 max-w-prose text-sm leading-relaxed text-muted-foreground">{record.incident.registry_reason}</p>{/if}
			</section>
		{/if}
		<header class="mt-5 sm:mt-6">
			<div class="flex flex-wrap items-center gap-2">
				<span
					class="inline-flex items-center gap-1.5 rounded-md bg-primary px-2.5 py-1 text-xs font-semibold tracking-wide text-primary-foreground uppercase"
				>
					<ShieldAlert class="size-3.5" />
					{typeLabel(record.incident.incident_type, lang)}
				</span>
				<EvidenceBadge level={record.incident.evidence_level} {lang} size="md" />
				<span
					class="inline-flex items-center gap-1.5 rounded-md border border-border bg-muted px-2.5 py-1 text-xs font-semibold tracking-wide text-muted-foreground uppercase"
				>
					<Clock class="size-3.5" />
					<span>{incidentDateBasis}:</span>
					<time class="tnum" datetime={incidentDate ?? undefined}>{incidentDateLabel}</time>
				</span>
				{#if record.timeline.best_estimated_incident_date_confidence}
					<span class="text-xs text-muted-foreground">
						{lang === 'es' ? 'Confianza de la fecha' : 'Date confidence'}:
						{confidenceLabel(record.timeline.best_estimated_incident_date_confidence, lang)}
					</span>
				{/if}
			</div>

			<h1 class="mt-3 text-balance text-[1.6rem] leading-[1.15] font-bold tracking-tight text-foreground sm:mt-4 sm:text-4xl sm:leading-[1.08] md:text-5xl">
				{record.incident.title ?? 'Untitled incident'}
			</h1>

			<ExpandableText
				text={record.incident.short_description ?? t.incident.noShortDescription}
				lines={6}
				moreLabel={t.incident.showMore}
				lessLabel={t.incident.showLess}
				class="mt-3 text-base leading-relaxed text-muted-foreground sm:mt-5 sm:text-lg"
			/>
			{#if record.incident.evidence_level_reason}
				<p class="mt-4 max-w-prose text-sm leading-relaxed text-muted-foreground">
					<span class="font-semibold text-foreground">{analysisLabels.evidence}:</span>
					{record.incident.evidence_level_reason}
				</p>
			{/if}
		</header>

		<div class="mt-10 grid grid-cols-1 items-start gap-10 sm:mt-14 lg:grid-cols-[1fr_320px] lg:gap-16">
			<div class="space-y-12 sm:space-y-14">
				{#if hasOverview}
					<section>
						<h2 class="mb-5 text-xl font-bold text-foreground sm:text-2xl">{t.incident.overview}</h2>

						{#if detailedDescription}
							<ExpandableText
								text={detailedDescription}
								lines={8}
								moreLabel={t.incident.showMore}
								lessLabel={t.incident.showLess}
								class="max-w-prose text-base leading-relaxed text-foreground/85 sm:text-lg"
							/>
						{/if}

						{#if hasVerificationNote}
							<!-- Verification note: a bordered inset on a faint fill (no side-stripe).
							     A written recommendation reads as prose; when only missing-evidence
							     items exist they surface as chips, never as a raw enum token. -->
							<div class="flex gap-4 rounded-xl border border-border bg-muted/50 p-5 {detailedDescription ? 'mt-6' : ''}">
								<Info class="mt-0.5 size-5 shrink-0 text-brand" />
								<div class="min-w-0">
									{#if record.verification.review_recommendation}
										<h3 class="mb-1 text-sm font-bold tracking-wide text-brand uppercase">
											{t.incident.verificationNote}
										</h3>
										<p class="text-base leading-relaxed text-foreground/80">
											{record.verification.review_recommendation}
										</p>
									{:else}
										<h3 class="mb-2 text-sm font-bold tracking-wide text-brand uppercase">
											{t.incident.missingEvidence}
										</h3>
										<div class="flex flex-wrap gap-2">
											{#each missingEvidence as item (item)}
												<span class="rounded-md border border-border bg-background/60 px-2.5 py-1 text-sm font-medium text-foreground/80 capitalize">{item}</span>
											{/each}
										</div>
									{/if}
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
										<span class="text-sm text-muted-foreground">{lang === 'es' ? 'Registros cuya exposición fue reportada' : 'Reported exposed records'}</span>
									</p>
								{/if}
								{#if record.impact.affected_people_count != null}
									<p class="flex items-baseline gap-2.5">
										<span class="tnum text-3xl font-bold tracking-tight text-foreground sm:text-4xl">
											{fmtNum(record.impact.affected_people_count)}
										</span>
										<span class="text-sm text-muted-foreground">{lang === 'es' ? 'Personas afectadas según el reporte' : 'Reported affected people'}</span>
									</p>
								{/if}
							</div>
						{/if}

						{#if record.impact.impact_summary}
							<ExpandableText
								text={record.impact.impact_summary}
								lines={6}
								moreLabel={t.incident.showMore}
								lessLabel={t.incident.showLess}
								class="mb-5 max-w-prose text-base leading-relaxed text-foreground/80 sm:text-lg"
							/>
						{/if}
						{#if impactDetails.length > 0}
							<ChipList
								items={impactDetails.map((detail) => technicalDescriptorLabel(detail, lang))}
								max={6}
								round="md"
								chipClass="rounded-md border border-border bg-muted/50 px-3 py-1.5 text-sm font-medium text-muted-foreground capitalize"
								moreLabel={t.incident.showMore}
								lessLabel={t.incident.showLess}
							/>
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
								{#if record.incident.rsit_type}
									<div class="min-w-0">
										<dt class="text-[10px] font-bold tracking-widest text-muted-foreground uppercase">{analysisLabels.subtype}</dt>
										<dd class="mt-1 text-base font-bold text-foreground">{rsitTypeLabel(record.incident.rsit_type, lang)}</dd>
									</div>
								{/if}
								{#if record.incident.classification_confidence && record.incident.classification_confidence !== 'unknown'}
									<div class="min-w-0">
										<dt class="text-[10px] font-bold tracking-widest text-muted-foreground uppercase">{analysisLabels.confidence}</dt>
										<dd class="mt-1 text-base font-bold text-foreground">{confidenceLabel(record.incident.classification_confidence, lang)}</dd>
									</div>
								{/if}
								{#if secondaryClassifications.length > 0}
									<!-- Further RSIT effects documented for the same incident, beside
									     the primary verdict rather than replacing it. -->
									<div class="min-w-0">
										<dt class="text-[10px] font-bold tracking-widest text-muted-foreground uppercase">{t.incident.secondaryEffects}</dt>
										{#each secondaryClassifications as effect (effect.id)}
											<dd class="mt-1 text-base font-semibold text-foreground">
												{rsitTypeLabel(effect.rsit_type, lang)}
												{#if effect.category}<span class="text-sm font-normal text-muted-foreground">· {incidentCategoryLabel(effect.category, lang)}</span>{/if}
											</dd>
										{/each}
									</div>
								{/if}
							</dl>
							{#if record.incident.classification_rationale}
								<ExpandableText
									text={record.incident.classification_rationale}
									lines={5}
									moreLabel={t.incident.showMore}
									lessLabel={t.incident.showLess}
									class="mt-4 max-w-prose text-base leading-relaxed text-foreground/75"
								/>
							{/if}
						{/if}

						{#if hasAssetsOrCampaigns}
							<!-- What the sources say was hit (primary first) and the named
							     campaign(s) the incident belongs to. -->
							<dl class="flex flex-wrap gap-x-10 gap-y-4 {hasClassification ? 'mt-8' : ''}">
								{#if assets.length > 0}
									<div class="min-w-0">
										<dt class="text-[10px] font-bold tracking-widest text-muted-foreground uppercase">{t.incident.affectedAssets}</dt>
										<dd class="mt-2 flex flex-wrap gap-2">
											{#each assets as asset (asset.asset_type)}
												<span
													class="inline-flex items-center gap-1.5 rounded-md border px-3 py-1.5 text-sm font-medium {asset.is_primary ? 'border-foreground/25 text-foreground' : 'border-border bg-muted/50 text-foreground/80'}"
												>
													{assetTypeLabel(asset.asset_type, lang)}
													{#if asset.is_primary}<span class="text-[10px] font-bold tracking-wider text-muted-foreground uppercase">· {t.incident.primaryAsset}</span>{/if}
												</span>
											{/each}
										</dd>
										{#if assetsWithEvidence.length > 0}
											<details class="mt-2.5 text-xs text-muted-foreground">
												<summary class="cursor-pointer font-medium text-muted-foreground transition-colors hover:text-foreground">
													{t.incident.assetEvidenceToggle}
												</summary>
												<ul class="mt-2 space-y-2 border-l-2 border-border pl-3">
													{#each assetsWithEvidence as asset (asset.asset_type)}
														{@const srcLabel = sourceLabel(asset.source_id)}
														<li>
															<span class="font-semibold text-foreground">{assetTypeLabel(asset.asset_type, lang)}</span>
															{#if srcLabel && asset.source_id}
																<span aria-hidden="true">·</span>
																<a
																	href={`#source-${asset.source_id}`}
																	class="text-brand underline decoration-border underline-offset-2 hover:decoration-brand"
																>
																	{t.incident.evidenceSourceLabel} {srcLabel}
																</a>
															{:else if asset.evidence_location === 'impact'}
																<span aria-hidden="true">·</span>
																<span>{t.incident.evidenceFromImpact}</span>
															{:else if asset.evidence_location === 'description'}
																<span aria-hidden="true">·</span>
																<span>{t.incident.evidenceFromDescription}</span>
															{/if}
															{#if asset.evidence_quote}
																<p class="mt-0.5 italic">“{asset.evidence_quote}”</p>
															{/if}
														</li>
													{/each}
												</ul>
											</details>
										{/if}
									</div>
								{/if}
								{#if record.campaigns.length > 0}
									<div class="min-w-0">
										<dt class="text-[10px] font-bold tracking-widest text-muted-foreground uppercase">{t.incident.campaigns(record.campaigns.length)}</dt>
										<dd class="mt-2 flex flex-wrap gap-2">
											{#each record.campaigns as campaign (campaign.id)}
												{@const campSrc = sourceLabel(campaign.source_id)}
												<span class="inline-flex flex-wrap items-center gap-1.5">
													<a
														href={localizedPath(`/campanas/${encodeURIComponent(campaign.id)}`, lang)}
														class="inline-flex items-center gap-1.5 rounded-md border border-border px-3 py-1.5 text-sm font-semibold text-brand transition-colors outline-none hover:border-brand/40 hover:bg-muted/40 focus-visible:ring-2 focus-visible:ring-ring"
													>
														<Flag class="size-3.5 shrink-0" />
														{campaign.name}
													</a>
													{#if campSrc && campaign.source_id}
														<a
															href={`#source-${campaign.source_id}`}
															class="text-xs text-muted-foreground underline decoration-border underline-offset-2 hover:text-brand hover:decoration-brand"
														>
															{t.incident.evidenceSourceLabel} {campSrc}
														</a>
													{/if}
												</span>
											{/each}
										</dd>
									</div>
								{/if}
							</dl>
						{/if}

						{#if techniques.length > 0}
							<!-- ATT&CK techniques a source describes, in matrix order, each with
							     the tactic it served, the coder's confidence, the source link,
							     and the recorded excerpt. -->
							<div class="{hasClassification || hasAssetsOrCampaigns ? 'mt-8' : ''} rounded-xl border border-border bg-card p-4 sm:p-5">
								<div class="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1">
									<h3 class="text-sm font-bold tracking-wide text-foreground uppercase">{t.incident.attackTechniques}</h3>
									{#if attackVersion}
										<span class="text-xs text-muted-foreground">{t.incident.attackVersionNote(attackVersion)}</span>
									{/if}
								</div>
								<ul class="mt-3 divide-y divide-border">
									{#each techniques as technique (technique.id)}
										{@const techSource = sourceLabel(technique.source_id)}
										<li class="py-3 last:pb-0">
											<div class="flex flex-wrap items-baseline gap-x-2.5 gap-y-1">
												<a
													href={attackTechniqueUrl(technique.attack_id)}
													target="_blank"
													rel="noopener noreferrer"
													class="group inline-flex min-w-0 items-baseline gap-2 outline-none focus-visible:underline"
												>
													<span class="tnum font-mono text-sm font-semibold text-brand">{technique.attack_id}</span>
													<span class="text-sm font-semibold text-foreground group-hover:text-brand">{technique.attack_name}</span>
													<ExternalLink class="size-3 shrink-0 self-center text-muted-foreground" />
												</a>
											</div>
											<p class="mt-1 flex flex-wrap items-center gap-x-1.5 gap-y-0.5 text-xs text-muted-foreground">
												<span>{t.incident.tactic}: <span class="font-medium text-foreground/80">{attackTacticLabel(technique.tactic, lang)}</span></span>
												<span aria-hidden="true">·</span>
												<span>{analysisLabels.confidence}: <span class="font-medium text-foreground/80">{confidenceLabel(technique.confidence_level, lang)}</span></span>
												{#if techSource && technique.source_id}
													<span aria-hidden="true">·</span>
													<a
														href={`#source-${technique.source_id}`}
														class="font-medium text-brand underline decoration-border underline-offset-2 hover:decoration-brand"
													>
														{t.incident.evidenceSourceLabel} {techSource}
													</a>
												{/if}
											</p>
											<blockquote class="mt-1.5 line-clamp-2 text-sm leading-relaxed text-muted-foreground italic" title={technique.evidence_quote}>
												<span class="sr-only">{t.incident.recordedExcerpt}:</span>“{technique.evidence_quote}”
											</blockquote>
										</li>
									{/each}
								</ul>
								<p class="mt-4 border-t border-border pt-3 text-xs leading-relaxed text-muted-foreground">{t.incident.attackTechniquesNote}</p>
							</div>
						{/if}

						<!-- Observable impact: dimensions public sources can support, shown only
						     where an analyst recorded a value beyond "unknown". -->
						{#if hasSeverityDetail}
							<div class="{hasClassification || hasAssetsOrCampaigns || techniques.length > 0 ? 'mt-8' : ''} rounded-xl border border-border bg-card p-4 sm:p-5">
								<h3 class="text-sm font-bold tracking-wide text-foreground uppercase">{analysisLabels.observedImpact}</h3>
								<dl class="mt-4 grid grid-cols-2 gap-x-6 gap-y-4 sm:grid-cols-3">
									{#each severityRows as row (row.label)}
										<div class="min-w-0">
											<dt class="text-[10px] font-bold tracking-widest text-muted-foreground uppercase">{row.label}</dt>
											<dd class="mt-1 text-sm font-semibold text-foreground">{row.text}</dd>
										</div>
									{/each}
								</dl>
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
													{eventTypeLabel(event.type, lang)}
												</span>
											{/if}
										</div>
										<ExpandableText
											text={event.description ?? t.incident.noDescription}
											lines={4}
											moreLabel={t.incident.showMore}
											lessLabel={t.incident.showLess}
											class="text-base leading-relaxed text-foreground/80"
										/>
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
							{#each record.sources as source (source.id)}
								{@const href = sourceHref(source.url)}
								{@const archivedHref = sourceHref(source.archived_url)}
								<article
									id={`source-${source.id}`}
									class="min-w-0 scroll-mt-24 rounded-xl border border-border bg-card p-4 wrap-anywhere sm:p-5"
								>
									<div class="flex flex-col justify-between gap-4 sm:flex-row sm:items-start">
									<div class="min-w-0 flex-1">
										<h3 class="mb-2 text-base leading-snug font-bold text-foreground">
											{#if href}
												<a href={href} target="_blank" rel="noopener noreferrer" class="inline-flex items-center gap-2 outline-none hover:text-brand focus-visible:underline">
													{source.title ?? href}
													<ExternalLink class="size-4 shrink-0" />
												</a>
											{:else}
												{source.title ?? (lang === 'es' ? 'Fuente sin título' : 'Untitled source')}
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
											{#if archivedHref}
												<a href={archivedHref} target="_blank" rel="noopener noreferrer" class="inline-flex items-center gap-1.5 underline underline-offset-4 outline-none hover:text-brand focus-visible:text-brand">
													{lang === 'es' ? 'Copia archivada' : 'Archived copy'}
													<ExternalLink class="size-3.5 shrink-0 opacity-70" />
												</a>
											{/if}
										</div>
									</div>

									<div class="flex flex-wrap items-center gap-2 sm:flex-col sm:items-end">
										{#if source.evidence_origin}
											<span class="rounded-md border border-foreground/20 px-2.5 py-1 text-[10px] font-bold tracking-wider text-foreground uppercase">
												{evidenceOriginLabel(source.evidence_origin, lang)}
											</span>
										{/if}
										<span class="rounded-md bg-muted px-2.5 py-1 text-[10px] font-bold tracking-wider text-muted-foreground uppercase">
											{evidenceRoleLabel(source.evidence_role, lang)}
										</span>
										<span class="rounded-md border border-border px-2.5 py-1 text-[10px] font-bold tracking-wider text-muted-foreground uppercase">
											{sourceTypeLabel(source.source_type, lang)}
										</span>
										<span class="text-xs text-muted-foreground">
											{lang === 'es' ? 'Confianza de la fuente' : 'Source confidence'}:
											{confidenceLabel(source.certainty, lang)}
										</span>
									</div>
									</div>
									<div class="mt-4 space-y-3 border-t border-border pt-4 text-sm leading-relaxed text-muted-foreground">
										<div>
											<p class="font-semibold text-foreground">{lang === 'es' ? 'Qué respalda esta fuente' : 'What this source supports'}</p>
											{#if source.supported_claims.length > 0}
												<ul class="mt-1 list-disc space-y-1 pl-5">
													{#each source.supported_claims as claim, claimIndex (`${source.id}-${claimIndex}`)}
														<li>{claim}</li>
													{/each}
												</ul>
											{:else}
												<p class="mt-1">{lang === 'es' ? 'No hay afirmaciones respaldadas registradas para esta fuente.' : 'No supported claims are recorded for this source.'}</p>
											{/if}
										</div>
										{#if source.uncertainty_explanation}
											<div>
												<p class="font-semibold text-foreground">{lang === 'es' ? 'Límites de la evidencia' : 'Evidence limits'}</p>
												<p class="mt-1 whitespace-pre-line">{source.uncertainty_explanation}</p>
											</div>
										{/if}
										{#if source.relevance_explanation}
											<div>
												<p class="font-semibold text-foreground">{lang === 'es' ? 'Relación con el caso' : 'Relevance to this case'}</p>
												<p class="mt-1 whitespace-pre-line">{source.relevance_explanation}</p>
											</div>
										{/if}
									</div>
								</article>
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
									class="inline-flex size-10 items-center justify-center rounded-lg border border-border text-muted-foreground transition-colors outline-none hover:border-brand/40 hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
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
									class="inline-flex size-10 items-center justify-center rounded-lg border border-border text-muted-foreground transition-colors outline-none hover:border-brand/40 hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
								>
									<SocialIcon platform={link.platform} class="size-4" />
								</a>
							{/each}
						</div>
					{/if}

					<ProfileList
						class="mt-6"
						max={3}
						moreLabel={t.incident.showMore}
						lessLabel={t.incident.showLess}
						rows={[
							{ label: t.incident.sector, value: sectorLabel(record.victim.sector, lang) },
							...(record.victim.industry
								? [{ label: t.incident.industry, value: humanize(record.victim.industry), capitalize: true }]
								: []),
							{ label: t.incident.orgType, value: orgTypeLabel(record.victim.organization_type, lang) },
							{ label: detailLabels.targetKind, value: victimKindLabel(record.victim.victim_kind, lang) },
							{ label: detailLabels.criticality, value: criticalityLabel(record.victim.criticality, lang) },
							{ label: detailLabels.publicService, value: record.victim.public_service ? (lang === 'es' ? 'Si' : 'Yes') : 'No' }
						]}
					/>

					{#if additionalVictims.length > 0}
						<!-- Other organizations affected by this same incident, so a
						     multi-victim case never hides the rest behind the primary. -->
						<div class="mt-6">
							<span class="mb-3 block text-xs font-bold tracking-widest text-muted-foreground uppercase">{analysisLabels.alsoAffected}</span>
							<div class="space-y-2">
								{#each additionalVictims as extra (extra.id ?? extra.name)}
									{#if extra.id}
										<a href={localizedPath(`/victimas/${encodeURIComponent(extra.id)}`, lang)} class="flex min-w-0 items-center gap-2.5 rounded-lg border border-border p-2.5 transition-colors outline-none hover:border-brand/40 hover:bg-muted/40 focus-visible:ring-2 focus-visible:ring-ring">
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
					{#if record.attacker.summary ?? (!record.attacker.id ? record.incident.attribution_note : null)}
						<ExpandableText
							text={record.attacker.summary ?? record.incident.attribution_note ?? ''}
							lines={5}
							moreLabel={t.incident.showMore}
							lessLabel={t.incident.showLess}
							class="mb-6 text-base leading-relaxed text-muted-foreground"
						/>
					{/if}

					<ProfileList
						class="mb-6"
						max={3}
						moreLabel={t.incident.showMore}
						lessLabel={t.incident.showLess}
						rows={[
							...(record.attacker.incident_role && record.attacker.incident_role !== 'unknown'
								? [{ label: detailLabels.incidentRole, value: incidentRoleLabel(record.attacker.incident_role, lang) }]
								: []),
							...(record.attacker.actor_form
								? [{ label: detailLabels.actorForm, value: actorFormLabel(record.attacker.actor_form, lang) }]
								: []),
							...(record.attacker.motivation
								? [{ label: detailLabels.motivation, value: motivationLabel(record.attacker.motivation, lang) }]
								: []),
							...(record.attacker.attribution_basis
								? [{ label: detailLabels.attributionBasis, value: attributionBasisLabel(record.attacker.attribution_basis, lang) }]
								: []),
							...(record.attacker.attribution_confidence && record.attacker.attribution_confidence !== 'unknown'
								? [{ label: detailLabels.attributionConfidence, value: confidenceLabel(record.attacker.attribution_confidence, lang) }]
								: []),
							...(record.attacker.malware_family
								? [{ label: t.incident.malwareFamily, value: humanize(record.attacker.malware_family), capitalize: true }]
								: [])
						]}
					/>

					{#if record.attacker.aliases.length > 0}
						<div>
							<span class="mb-3 block text-xs font-bold tracking-widest text-muted-foreground uppercase">
								{t.incident.aliases}
							</span>
							<ChipList
								items={record.attacker.aliases}
								max={5}
								chipClass="rounded-full border border-border px-3 py-1.5 text-xs font-medium text-foreground/80"
								moreLabel={t.incident.showMore}
								lessLabel={t.incident.showLess}
							/>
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
										<a href={localizedPath(`/atacantes/${encodeURIComponent(extra.id)}`, lang)} class="flex min-w-0 items-center gap-2.5 rounded-lg border border-border p-2.5 transition-colors outline-none hover:border-brand/40 hover:bg-muted/40 focus-visible:ring-2 focus-visible:ring-ring">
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
