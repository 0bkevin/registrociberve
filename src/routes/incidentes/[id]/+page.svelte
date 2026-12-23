<script lang="ts">
	import { page } from '$app/state';
	import { getContext, onMount, tick } from 'svelte';
	import { ArrowUpRight, Check, Globe } from '@lucide/svelte';

	import ChipList from '$lib/components/ChipList.svelte';
	import EntityMark from '$lib/components/EntityMark.svelte';
	import EvidenceBadge from '$lib/components/EvidenceBadge.svelte';
	import ExpandableText from '$lib/components/ExpandableText.svelte';
	import ProfileList from '$lib/components/ProfileList.svelte';
	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';
	import RecordShareMenu from '$lib/components/RecordShareMenu.svelte';
	import { registryCopy, registryReasonLabel, type RegistryStatus } from '$lib/registry';
	import { Button } from '$lib/components/ui/button/index.js';
	import CiteRecord from '$lib/components/registry/CiteRecord.svelte';
	import RecordHero from '$lib/components/registry/RecordHero.svelte';
	import RecordSection from '$lib/components/registry/RecordSection.svelte';
	import SourceCard, { type RecordSource } from '$lib/components/registry/SourceCard.svelte';
	import TypeGlyph from '$lib/components/registry/TypeGlyph.svelte';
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
			sources: RecordSource[];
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

	const yesNo = (value: boolean | null | undefined) =>
		value == null ? t.incident.unknown : value ? (lang === 'es' ? 'Sí' : 'Yes') : 'No';

	// Section labels for the classification & severity block, kept inline in the
	// same es/en pattern the page already uses for detail and share labels.
	const analysisLabels = $derived({
		classification: lang === 'es' ? 'Clasificación técnica' : 'Technical classification',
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

	const hasImpactPanel = $derived(
		compromisedProps.length > 0 ||
			!!exfiltrationState ||
			record.impact.service_disrupted === true ||
			severityRows.length > 0 ||
			record.impact.cve_ids.length > 0
	);
	// The registry's ink rule: the field behind the record follows its evidence.
	const tone = $derived(
		(['confirmed', 'corroborated', 'disputed'] as const).find((level) => level === record.incident.evidence_level) ?? 'claimed'
	);
	// Where the evidence comes from, strongest origin first.
	const ORIGINS = ['victim_or_authority', 'independent', 'actor', 'relay', 'context', 'unknown'];
	const origins = $derived(
		ORIGINS.map((key) => ({
			key,
			sources: record.sources.map((source, i) => ({ id: source.id, n: i + 1, origin: source.evidence_origin ?? 'unknown' })).filter((s) => s.origin === key)
		})).filter((o) => o.sources.length > 0)
	);
	const L = (es: string, en: string) => (lang === 'es' ? es : en);

	// Long source lists open folded. A citation can point into the folded part, so
	// following one unfolds the list and brings its card into view.
	const FOLD = 6;
	let allSources = $state(false);
	let cited = $state('');
	const shownSources = $derived(
		allSources || record.sources.length <= FOLD + 1 ? record.sources : record.sources.slice(0, FOLD)
	);
	async function followCitation() {
		cited = decodeURIComponent(location.hash.replace('#source-', ''));
		if (!record.sources.some((source) => source.id === cited) || shownSources.some((source) => source.id === cited)) return;
		allSources = true;
		await tick();
		document.getElementById(`source-${cited}`)?.scrollIntoView();
	}
	onMount(followCitation);

	// The impact section opens when there is any figure, summary, or descriptor.
	const hasImpact = $derived(
		hasImpactPanel ||
			impactDetails.length > 0 ||
			!!record.impact.impact_summary ||
			record.impact.leaked_record_count != null ||
			record.impact.affected_people_count != null
	);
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
			techniques.length > 0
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

<svelte:window onhashchange={followCitation} />

<main class="bg-background pb-24 text-foreground">
	<RecordHero
		{tone}
		back={outsideRegistry
			? { href: localizedPath('/reclamos', lang), label: registry.title }
			: { href: localizedPath('/incidentes', lang), label: t.incident.back }}
	>
		{#snippet actions()}
			<RecordShareMenu {lang} title={shareTitle} text={seoDescription} url={shareUrl} image={shareImage} />
		{/snippet}
		{#snippet art()}
			<TypeGlyph type={record.incident.incident_type} outline={tone === 'claimed' || tone === 'disputed'} />
		{/snippet}

		<p class="flex min-h-[3.9rem] flex-wrap content-start items-center gap-x-3 gap-y-2 pr-20 text-sm font-semibold text-brand md:min-h-0 md:pr-0">
			{typeLabel(record.incident.incident_type, lang)}
			<EvidenceBadge level={record.incident.evidence_level} {lang} size="md" />
		</p>
		<h1 class="headline">{record.incident.title ?? L('Incidente sin título', 'Untitled incident')}</h1>

		<!-- Who and whom, in the same form the cards use. -->
		<div class="parties">
			{#snippet party(name: string, role: string, href: string | null, logo: string | null, brand: boolean, extra: number, known: boolean)}
				<svelte:element this={href ? 'a' : 'div'} {href} class={['party', href && 'linked']}>
					<EntityMark name={known ? name : null} src={logo} size="md" tone={brand ? 'brand' : 'neutral'} loading="eager" />
					<span class="min-w-0">
						<span class="block text-[13px] text-muted-foreground">{role}</span>
						<span class="party-name">{name}{extra > 0 ? L(` y ${extra} más`, ` and ${extra} more`) : ''}</span>
					</span>
				</svelte:element>
			{/snippet}
			{@render party(record.attacker.name ?? L('Sin actor identificado', 'No identified actor'), record.attacker.name ? L('Atribuido a', 'Attributed to') : L('Atribución', 'Attribution'), attackerHref, record.attacker.logo_path, true, additionalAttackers.length, !!record.attacker.name)}
			<span class="thread" class:open={!record.attacker.name} aria-hidden="true"></span>
			{@render party(record.victim.name ?? t.recent.unknownTarget, record.victim.sector ? sectorLabel(record.victim.sector, lang) : t.incident.target, victimHref, record.victim.logo_path, false, additionalVictims.length, !!record.victim.name)}
		</div>
	</RecordHero>

	<div class="mx-auto max-w-6xl px-5 sm:px-6">
		{#if outsideRegistry}
			<section class="mt-8 rounded-[14px] border border-dashed border-foreground/25 bg-muted/40 p-5 sm:p-6" aria-label={registry.reason}>
				<p class="text-lg font-bold tracking-[-0.02em]">{registry[record.incident.registry_status]}</p>
				<p class="mt-1 text-sm font-medium text-muted-foreground">{registry.outside}</p>
				<p class="mt-4 font-semibold">{registryReasonLabel(record.incident.registry_reason_code, lang)}</p>
				{#if record.incident.registry_reason}<p class="mt-1 max-w-prose text-[15px] leading-relaxed text-muted-foreground">{record.incident.registry_reason}</p>{/if}
			</section>
		{/if}

		<!-- When, how sure, and on what: the three questions a reader arrives with. -->
		<dl class="facts">
			<div>
				<dt>{incidentDateBasis}</dt>
				<dd>
					<time class="value tnum" datetime={incidentDate ?? undefined}>{incidentDateLabel}</time>
					{#if record.timeline.best_estimated_incident_date_confidence}
						<span class="note">{L('Confianza de la fecha', 'Date confidence')}: {confidenceLabel(record.timeline.best_estimated_incident_date_confidence, lang).toLowerCase()}</span>
					{/if}
				</dd>
			</div>
			<div class="wide">
				<dt>{t.directory.facets.evidence}</dt>
				<dd>
					<span class="value">{evidenceLevelLetter(record.incident.evidence_level)} · {evidenceLevelLabel(record.incident.evidence_level, lang)}</span>
					{#if record.incident.evidence_level_reason}<span class="note">{record.incident.evidence_level_reason}</span>{/if}
				</dd>
			</div>
			<div>
				<dt>{shareLabels.sources}</dt>
				<dd>
					<a href="#fuentes" class="group block rounded-md outline-none focus-visible:ring-2 focus-visible:ring-ring">
						<span class="value tnum group-hover:text-brand">{t.recent.sourceCount(record.sources.length)}</span>
						<span class="mt-2.5 flex flex-wrap gap-1" aria-hidden="true">
							{#each record.sources as source (source.id)}<i class="dot" data-origin={source.evidence_origin}></i>{/each}
						</span>
					</a>
				</dd>
			</div>
		</dl>

		<div class="mt-12 grid grid-cols-1 items-start gap-14 sm:mt-16 lg:grid-cols-[minmax(0,1fr)_20rem] lg:gap-16">
			<div class="min-w-0 space-y-16 sm:space-y-20">
				<RecordSection title={t.incident.overview}>
					<ExpandableText
						text={record.incident.short_description ?? t.incident.noShortDescription}
						lines={8}
						moreLabel={t.incident.showMore}
						lessLabel={t.incident.showLess}
						class="max-w-[68ch] text-[1.0625rem] leading-[1.65] text-pretty text-foreground/90 sm:text-lg sm:leading-[1.65]"
					/>
					{#if detailedDescription}
						<ExpandableText
							text={detailedDescription}
							lines={8}
							moreLabel={t.incident.showMore}
							lessLabel={t.incident.showLess}
							class="mt-5 max-w-[68ch] text-base leading-relaxed text-pretty text-muted-foreground"
						/>
					{/if}
					{#if record.verification.review_recommendation || missingEvidence.length > 0}
						<div class="mt-8 rounded-[14px] bg-muted/60 p-5 sm:p-6">
							{#if record.verification.review_recommendation}
								<h3 class="font-semibold text-foreground">{t.incident.verificationNote}</h3>
								<p class="mt-1.5 max-w-[68ch] text-[15px] leading-relaxed text-muted-foreground">{record.verification.review_recommendation}</p>
							{:else}
								<h3 class="font-semibold text-foreground">{t.incident.missingEvidence}</h3>
								<ul class="mt-3 space-y-2.5">
									{#each missingEvidence as item (item)}
										<li class="flex gap-3 text-[15px] leading-snug text-foreground/90"><i class="gap-dot" aria-hidden="true"></i><span class="first-letter:uppercase">{item}</span></li>
									{/each}
								</ul>
							{/if}
						</div>
					{/if}
				</RecordSection>

				{#if hasImpact}
					<RecordSection title={t.incident.impactDetails}>
						{#if record.impact.leaked_record_count != null || record.impact.affected_people_count != null}
							<dl class="mb-6 flex flex-wrap gap-x-14 gap-y-6">
								{#each [{ n: record.impact.leaked_record_count, label: shareLabels.recordsExposed }, { n: record.impact.affected_people_count, label: shareLabels.peopleAffected }] as figure (figure.label)}
									{#if figure.n != null}
										<div class="flex flex-col-reverse">
											<dt class="mt-2 text-sm text-muted-foreground">{figure.label}</dt>
											<dd class="figure-num text-[clamp(2.25rem,6vw,3.25rem)] font-bold text-foreground">{fmtNum(figure.n)}</dd>
										</div>
									{/if}
								{/each}
							</dl>
						{/if}
						{#if record.impact.impact_summary}
							<ExpandableText
								text={record.impact.impact_summary}
								lines={6}
								moreLabel={t.incident.showMore}
								lessLabel={t.incident.showLess}
								class="max-w-[68ch] text-base leading-relaxed text-pretty text-foreground/90"
							/>
						{/if}
						{#if hasImpactPanel}
							<div class={[(record.impact.impact_summary || record.impact.leaked_record_count != null) && 'mt-7']}>
								{#if compromisedProps.length > 0}
									<ul class="triad" aria-label={L('Propiedades afectadas', 'Affected properties')}>
										{#each [{ label: analysisLabels.confidentiality, on: record.impact.confidentiality_impacted }, { label: analysisLabels.integrity, on: record.impact.integrity_impacted }, { label: analysisLabels.availability, on: record.impact.availability_impacted }] as prop (prop.label)}
											<li class:hit={prop.on}>
												<span class="mark" aria-hidden="true">{#if prop.on}<Check class="size-3.5" strokeWidth={3} />{/if}</span>
												<span class="min-w-0">
													<span class="block font-semibold">{prop.label}</span>
													<span class="block text-[13px] text-muted-foreground">{prop.on ? L('Afectada', 'Affected') : prop.on === false ? L('Sin afectación registrada', 'No impact recorded') : L('Sin dato', 'No data')}</span>
												</span>
											</li>
										{/each}
									</ul>
								{/if}
								{#if exfiltrationState || record.impact.service_disrupted === true || severityRows.length > 0 || record.impact.cve_ids.length > 0}
									<dl class="pairs mt-4">
										{#if exfiltrationState}<div><dt>{analysisLabels.exfiltration}</dt><dd>{exfiltrationState}</dd></div>{/if}
										{#if record.impact.service_disrupted === true}
											<div><dt>{analysisLabels.serviceDisrupted}</dt><dd>{yesNo(true)}{#if record.impact.estimated_downtime_hours != null}<span class="tnum">, {fmtNum(record.impact.estimated_downtime_hours)} {analysisLabels.hours}</span>{/if}</dd></div>
										{/if}
										{#each severityRows as row (row.label)}<div><dt>{row.label}</dt><dd>{row.text}</dd></div>{/each}
										{#if record.impact.cve_ids.length > 0}<div><dt>CVE</dt><dd class="tnum">{record.impact.cve_ids.join(', ')}</dd></div>{/if}
									</dl>
								{/if}
							</div>
						{/if}
						{#if impactDetails.length > 0}
							<div class="mt-6">
								<ChipList
									items={impactDetails.map((detail) => technicalDescriptorLabel(detail, lang))}
									max={6}
									chipClass="inline-block rounded-full bg-muted px-3 py-1.5 text-sm font-medium text-foreground/85 first-letter:uppercase"
									moreLabel={t.incident.showMore}
									lessLabel={t.incident.showLess}
								/>
							</div>
						{/if}
					</RecordSection>
				{/if}

				<RecordSection title={t.incident.timeline}>
					{#if record.timeline.events.length > 0}
						<ol class="events">
							{#each record.timeline.events as event, i (i)}
								<li>
									<i class="node" class:first={i === 0} aria-hidden="true"></i>
									<time class="tnum" datetime={event.date?.slice(0, 10)}>{formatDate(event.date, lang) ?? event.date ?? t.recent.undated}</time>
									<div class="min-w-0">
										{#if event.type}<p class="text-[13px] font-semibold text-brand">{eventTypeLabel(event.type, lang)}</p>{/if}
										<ExpandableText
											text={event.description ?? t.incident.noDescription}
											lines={4}
											moreLabel={t.incident.showMore}
											lessLabel={t.incident.showLess}
											class="mt-0.5 text-base leading-relaxed text-pretty text-foreground/90"
										/>
									</div>
								</li>
							{/each}
						</ol>
					{:else}
						<p class="text-muted-foreground">{t.incident.noTimeline}</p>
					{/if}
				</RecordSection>

				{#if hasAnalysis}
					<RecordSection title={analysisLabels.classification}>
						{#if hasClassification}
							<dl class="pairs">
								{#if record.incident.incident_category}<div><dt>{analysisLabels.category}</dt><dd>{incidentCategoryLabel(record.incident.incident_category, lang)}</dd></div>{/if}
								{#if record.incident.rsit_type}<div><dt>{analysisLabels.subtype}</dt><dd>{rsitTypeLabel(record.incident.rsit_type, lang)}</dd></div>{/if}
								{#if record.incident.classification_confidence && record.incident.classification_confidence !== 'unknown'}<div><dt>{analysisLabels.confidence}</dt><dd>{confidenceLabel(record.incident.classification_confidence, lang)}</dd></div>{/if}
								{#if secondaryClassifications.length > 0}
									<div>
										<dt>{t.incident.secondaryEffects}</dt>
										{#each secondaryClassifications as effect (effect.id)}
											<dd>{rsitTypeLabel(effect.rsit_type, lang)}{#if effect.category}<span class="block text-[13px] font-normal text-muted-foreground">{incidentCategoryLabel(effect.category, lang)}</span>{/if}</dd>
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
									class="mt-4 max-w-[68ch] text-[15px] leading-relaxed text-muted-foreground"
								/>
							{/if}
						{/if}

						{#if hasAssetsOrCampaigns}
							<div class={['grid gap-8', assets.length > 0 && record.campaigns.length > 0 && 'sm:grid-cols-2', hasClassification && 'mt-9']}>
								{#if assets.length > 0}
									<div>
										<h3 class="font-semibold">{t.incident.affectedAssets}</h3>
										<ul class="mt-3 flex flex-wrap gap-2">
											{#each assets as asset (asset.asset_type)}
												<li class={['rounded-full px-3 py-1.5 text-sm font-medium', asset.is_primary ? 'bg-brand/12 text-foreground' : 'bg-muted text-foreground/85']}>
													{assetTypeLabel(asset.asset_type, lang)}{#if asset.is_primary}<span class="text-muted-foreground">{` · ${t.incident.primaryAsset.toLowerCase()}`}</span>{/if}
												</li>
											{/each}
										</ul>
										{#if assetsWithEvidence.length > 0}
											<details class="mt-3 text-sm text-muted-foreground">
												<summary class="tap inline-flex min-h-8 cursor-pointer items-center rounded-md text-[13px] font-semibold text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring">{t.incident.assetEvidenceToggle}</summary>
												<ul class="mt-2 space-y-3">
													{#each assetsWithEvidence as asset (asset.asset_type)}
														{@const srcLabel = sourceLabel(asset.source_id)}
														<li>
															<span class="font-semibold text-foreground">{assetTypeLabel(asset.asset_type, lang)}</span>
															{#if srcLabel && asset.source_id}
																· <a href={`#source-${asset.source_id}`} class="cite">{t.incident.evidenceSourceLabel} {srcLabel}</a>
															{:else if asset.evidence_location === 'impact'}
																· {t.incident.evidenceFromImpact}
															{:else if asset.evidence_location === 'description'}
																· {t.incident.evidenceFromDescription}
															{/if}
															{#if asset.evidence_quote}<p class="mt-0.5 leading-relaxed">“{asset.evidence_quote}”</p>{/if}
														</li>
													{/each}
												</ul>
											</details>
										{/if}
									</div>
								{/if}
								{#if record.campaigns.length > 0}
									<div>
										<h3 class="font-semibold">{t.incident.campaigns(record.campaigns.length)}</h3>
										<ul class="mt-3 space-y-2">
											{#each record.campaigns as campaign (campaign.id)}
												{@const campSrc = sourceLabel(campaign.source_id)}
												<li class="flex flex-wrap items-center gap-x-3 gap-y-1">
													<a href={localizedPath(`/campanas/${encodeURIComponent(campaign.id)}`, lang)} class="rounded-full bg-primary px-3.5 py-1.5 text-sm font-semibold text-primary-foreground outline-none transition-opacity hover:opacity-90 focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background">{campaign.name}</a>
													{#if campSrc && campaign.source_id}<a href={`#source-${campaign.source_id}`} class="cite text-[13px]">{t.incident.evidenceSourceLabel} {campSrc}</a>{/if}
												</li>
											{/each}
										</ul>
									</div>
								{/if}
							</div>
						{/if}

						{#if techniques.length > 0}
							<div class={[(hasClassification || hasAssetsOrCampaigns) && 'mt-10']}>
								<div class="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1">
									<h3 class="font-semibold">{t.incident.attackTechniques}</h3>
									{#if attackVersion}<span class="text-[13px] text-muted-foreground">{t.incident.attackVersionNote(attackVersion)}</span>{/if}
								</div>
								<ul class="mt-3 border-t border-border">
									{#each techniques as technique (technique.id)}
										{@const techSource = sourceLabel(technique.source_id)}
										<li class="technique">
											<span class="tnum text-sm font-bold text-brand">{technique.attack_id}</span>
											<div class="min-w-0">
												<a href={attackTechniqueUrl(technique.attack_id)} target="_blank" rel="noopener noreferrer" class="font-semibold text-foreground outline-none hover:text-brand focus-visible:underline">{technique.attack_name}<ArrowUpRight class="ml-1 inline size-3.5 text-brand" aria-hidden="true" /></a>
												<p class="mt-0.5 text-[13px] text-muted-foreground">{t.incident.tactic}: {attackTacticLabel(technique.tactic, lang)} · {analysisLabels.confidence}: {confidenceLabel(technique.confidence_level, lang).toLowerCase()}</p>
												<blockquote class="mt-2 line-clamp-3 text-[15px] leading-relaxed text-foreground/85" title={technique.evidence_quote}><span class="sr-only">{t.incident.recordedExcerpt}:</span>“{technique.evidence_quote}”</blockquote>
												{#if techSource && technique.source_id}<a href={`#source-${technique.source_id}`} class="cite mt-1.5 inline-block text-[13px]">{t.incident.evidenceSourceLabel} {techSource}</a>{/if}
											</div>
										</li>
									{/each}
								</ul>
								<p class="mt-3 text-[13px] leading-relaxed text-muted-foreground">{t.incident.attackTechniquesNote}</p>
							</div>
						{/if}
					</RecordSection>
				{/if}
			</div>

			<aside class="grid min-w-0 gap-5 sm:max-lg:grid-cols-2 lg:gap-6">
				<section class="profile">
					<h2>{t.incident.targetProfile}</h2>
					<div class="flex min-w-0 items-center gap-3">
						<EntityMark name={record.victim.name} src={record.victim.logo_path} size="lg" />
						<div class="min-w-0">
							{#if victimHref}
								<a href={victimHref} class="name">{record.victim.name ?? t.recent.unknownTarget}</a>
							{:else}
								<p class="name">{record.victim.name ?? t.recent.unknownTarget}</p>
							{/if}
							{#if record.victim.domain}<p class="truncate text-[13px] text-muted-foreground">{record.victim.domain}</p>{/if}
						</div>
					</div>
					<ProfileList
						class="mt-3"
						max={3}
						moreLabel={t.incident.showMore}
						lessLabel={t.incident.showLess}
						rows={[
							{ label: t.incident.sector, value: sectorLabel(record.victim.sector, lang) },
							{ label: t.incident.orgType, value: orgTypeLabel(record.victim.organization_type, lang) },
							{ label: detailLabels.criticality, value: criticalityLabel(record.victim.criticality, lang) },
							...(record.victim.industry
								? [{ label: t.incident.industry, value: humanize(record.victim.industry), capitalize: true }]
								: []),
							{ label: detailLabels.targetKind, value: victimKindLabel(record.victim.victim_kind, lang) },
							{ label: detailLabels.publicService, value: yesNo(record.victim.public_service) }
						]}
					/>
					{#if victimWebsiteHref || victimSocialLinks.length > 0}
						<div class="mt-2 -ml-2.5 flex flex-wrap">
							{#if victimWebsiteHref}
								<a href={victimWebsiteHref} target="_blank" rel="noopener noreferrer" aria-label={t.incident.website} title={t.incident.website} class="social"><Globe class="size-[18px]" /></a>
							{/if}
							{#each victimSocialLinks as link (link.href)}
								<a href={link.href} target="_blank" rel="noopener noreferrer" aria-label={link.handle ?? link.platform} title={link.handle ?? link.platform} class="social"><SocialIcon platform={link.platform} class="size-4" /></a>
							{/each}
						</div>
					{/if}
					{@render others(analysisLabels.alsoAffected, additionalVictims.map((v) => ({ id: v.id, name: v.name ?? t.recent.unknownTarget, note: sectorLabel(v.sector, lang), logo: v.logo_path })), '/victimas', false)}
				</section>

				<section class="profile">
					<h2>{t.incident.attackerProfile}</h2>
					<div class="flex min-w-0 items-center gap-3">
						<EntityMark name={record.attacker.name} src={record.attacker.logo_path} size="lg" tone="brand" />
						<div class="min-w-0">
							{#if attackerHref}
								<a href={attackerHref} class="name">{record.attacker.name ?? t.recent.unknownActor}</a>
							{:else}
								<p class="name">{record.attacker.name ?? t.recent.unknownActor}</p>
							{/if}
							{#if record.attacker.aliases.length > 0}<p class="text-[13px] text-pretty text-muted-foreground">{L('También', 'Also')} {record.attacker.aliases.join(', ')}</p>{/if}
						</div>
					</div>
					{#if record.attacker.summary ?? (!record.attacker.id ? record.incident.attribution_note : null)}
						<ExpandableText
							text={record.attacker.summary ?? record.incident.attribution_note ?? ''}
							lines={5}
							moreLabel={t.incident.showMore}
							lessLabel={t.incident.showLess}
							class="mt-4 text-sm leading-relaxed text-muted-foreground"
						/>
					{/if}
					<ProfileList
						class="mt-3"
						max={3}
						moreLabel={t.incident.showMore}
						lessLabel={t.incident.showLess}
						rows={[
							...(record.attacker.attribution_basis
								? [{ label: detailLabels.attributionBasis, value: attributionBasisLabel(record.attacker.attribution_basis, lang) }]
								: []),
							...(record.attacker.attribution_confidence && record.attacker.attribution_confidence !== 'unknown'
								? [{ label: detailLabels.attributionConfidence, value: confidenceLabel(record.attacker.attribution_confidence, lang) }]
								: []),
							...(record.attacker.incident_role && record.attacker.incident_role !== 'unknown'
								? [{ label: detailLabels.incidentRole, value: incidentRoleLabel(record.attacker.incident_role, lang) }]
								: []),
							...(record.attacker.actor_form
								? [{ label: detailLabels.actorForm, value: actorFormLabel(record.attacker.actor_form, lang) }]
								: []),
							...(record.attacker.motivation
								? [{ label: detailLabels.motivation, value: motivationLabel(record.attacker.motivation, lang) }]
								: []),
							...(record.attacker.malware_family
								? [{ label: t.incident.malwareFamily, value: humanize(record.attacker.malware_family), capitalize: true }]
								: [])
						]}
					/>
					{@render others(analysisLabels.alsoLinked, additionalAttackers.map((a) => ({ id: a.id, name: a.name ?? t.recent.unknownActor, note: a.incident_role && a.incident_role !== 'unknown' ? incidentRoleLabel(a.incident_role, lang) : '', logo: a.logo_path })), '/atacantes', true)}
				</section>
			</aside>
		</div>

		<!-- Sources take the full width: they are what the record stands on. -->
		<div class="mt-16 border-t border-border pt-12 sm:mt-20 sm:pt-16">
			<RecordSection id="fuentes" title={t.incident.evidence}>
				{#if record.sources.length > 0}
					<ul class="origins" aria-label={L('Fuentes por origen de la evidencia', 'Sources by origin of the evidence')}>
						{#each origins as origin (origin.key)}
							<li>
								<span class="text-sm font-medium text-foreground">{evidenceOriginLabel(origin.key, lang)}</span>
								<span class="flex flex-wrap gap-1">
									{#each origin.sources as s (s.id)}
										<a href={`#source-${s.id}`} class="exhibit tnum" data-origin={origin.key} aria-label="{t.incident.evidenceSourceLabel} {s.n}">{s.n}</a>
									{/each}
								</span>
							</li>
						{/each}
					</ul>
					<div class="grid items-start gap-4 lg:grid-cols-[minmax(0,1fr)_20rem] lg:gap-16">
						<div class="min-w-0 space-y-4">
							{#each shownSources as source, i (source.id)}
								<SourceCard {source} index={i + 1} cited={cited === source.id} />
							{/each}
							{#if shownSources.length < record.sources.length}
								<Button variant="outline" class="tap h-10 w-full rounded-[12px]" onclick={() => (allSources = true)}>
									{L(`Ver las ${record.sources.length} fuentes`, `See all ${record.sources.length} sources`)}
								</Button>
							{/if}
						</div>
						<div class="space-y-5 max-lg:mt-8 lg:sticky lg:top-24">
							<CiteRecord title={shareTitle} url={shareUrl} />
							<RecordCorrectionDialog
								recordType="incident"
								recordId={record.incident.id}
								recordTitle={record.incident.title}
								class="w-full justify-center"
							/>
						</div>
					</div>
				{:else}
					<p class="text-muted-foreground">{t.incident.noSources}</p>
				{/if}
			</RecordSection>
		</div>
	</div>
</main>

{#snippet others(title: string, items: { id: string | null; name: string; note: string; logo: string | null }[], base: string, brand: boolean)}
	{#if items.length > 0}
		<h3 class="mt-5 text-[13px] font-semibold text-foreground">{title}</h3>
		<ul class="mt-1.5 -mx-2">
			{#each items as item (item.id ?? item.name)}
				<li>
					<svelte:element
						this={item.id ? 'a' : 'div'}
						href={item.id ? localizedPath(`${base}/${encodeURIComponent(item.id)}`, lang) : undefined}
						class={['flex min-h-12 min-w-0 items-center gap-2.5 rounded-lg px-2 py-1.5 outline-none', item.id && 'transition-colors hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring']}
					>
						<EntityMark name={item.name} src={item.logo} size="sm" tone={brand ? 'brand' : 'neutral'} />
						<span class="min-w-0 flex-1">
							<span class="block truncate text-sm font-semibold text-foreground">{item.name}</span>
							{#if item.note}<span class="block truncate text-xs text-muted-foreground">{item.note}</span>{/if}
						</span>
					</svelte:element>
				</li>
			{/each}
		</ul>
	{/if}
{/snippet}

<style>
	.headline {
		margin-top: 1rem;
		max-width: 24ch;
		font-size: clamp(1.55rem, 0.75rem + 4.4vw, 3.35rem);
		font-weight: 700;
		line-height: 1.06;
		letter-spacing: -0.04em;
		text-wrap: balance;
		overflow-wrap: anywhere;
	}
	.parties {
		display: grid;
		gap: 0.35rem;
		margin-top: 1.6rem;
	}
	.party {
		display: flex;
		min-width: 0;
		align-items: center;
		gap: 0.8rem;
		border-radius: 10px;
		margin-inline: -0.5rem;
		padding: 0.4rem 0.5rem;
		outline: none;
		transition: background-color 150ms ease;
	}
	.party-name {
		display: block;
		font-weight: 600;
		line-height: 1.3;
		text-wrap: pretty;
	}
	.linked:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.thread {
		display: none;
	}
	.facts {
		display: grid;
		gap: 1.4rem 2.5rem;
		padding-block: 1.75rem;
		border-bottom: 1px solid var(--border);
	}
	.facts dt {
		font-size: 13px;
		color: var(--muted-foreground);
	}
	.facts .value {
		display: block;
		margin-top: 0.2rem;
		font-size: 1.125rem;
		font-weight: 700;
		letter-spacing: -0.02em;
		color: var(--foreground);
	}
	.facts .note {
		display: block;
		margin-top: 0.3rem;
		max-width: 62ch;
		font-size: 14px;
		line-height: 1.5;
		text-wrap: pretty;
		color: var(--muted-foreground);
	}
	.dot {
		width: 9px;
		height: 9px;
		border-radius: 50%;
		box-shadow: inset 0 0 0 1.25px var(--brand);
	}
	.dot[data-origin='victim_or_authority'],
	.dot[data-origin='independent'] {
		background: var(--brand);
	}
	.gap-dot {
		width: 9px;
		height: 9px;
		flex-shrink: 0;
		margin-top: 0.36em;
		border: 1.25px dashed var(--brand);
		border-radius: 50%;
	}
	.triad {
		display: grid;
		gap: 0.5rem;
	}
	.triad li {
		display: flex;
		align-items: center;
		gap: 0.8rem;
		border-radius: 12px;
		padding: 0.85rem 1rem;
		background: var(--muted);
		color: var(--muted-foreground);
	}
	.triad .hit {
		background: color-mix(in oklch, var(--brand) 11%, transparent);
		color: var(--foreground);
	}
	.mark {
		display: flex;
		width: 1.5rem;
		height: 1.5rem;
		flex-shrink: 0;
		align-items: center;
		justify-content: center;
		border: 1.5px solid color-mix(in oklch, var(--muted-foreground) 50%, transparent);
		border-radius: 50%;
	}
	.hit .mark {
		border-color: transparent;
		background: var(--primary);
		color: var(--primary-foreground);
	}
	.pairs {
		display: grid;
		font-size: 15px;
	}
	.pairs > div {
		display: grid;
		grid-template-columns: minmax(0, 2fr) minmax(0, 3fr);
		gap: 0 1.25rem;
		border-bottom: 1px solid var(--border);
		padding-block: 0.7rem;
	}
	.pairs dt {
		color: var(--muted-foreground);
	}
	.pairs dd {
		grid-column: 2;
		font-weight: 600;
		text-wrap: pretty;
	}
	.events li {
		position: relative;
		display: grid;
		gap: 0.15rem;
		padding: 0 0 2rem 1.75rem;
	}
	.events li:last-child {
		padding-bottom: 0;
	}
	.events li:not(:last-child)::before {
		content: '';
		position: absolute;
		top: 0.8rem;
		bottom: -0.6rem;
		left: 5.5px;
		width: 1px;
		background: color-mix(in oklch, var(--brand) 32%, var(--border));
	}
	.events time {
		font-size: 14px;
		font-weight: 600;
		white-space: nowrap;
	}
	.node {
		position: absolute;
		top: 0.3rem;
		left: 0;
		width: 12px;
		height: 12px;
		border: 2px solid var(--brand);
		border-radius: 50%;
		background: var(--background);
	}
	.node.first {
		background: var(--brand);
	}
	.technique {
		display: grid;
		gap: 0.15rem 1.25rem;
		border-bottom: 1px solid var(--border);
		padding-block: 1rem;
	}
	.cite {
		font-weight: 500;
		color: var(--brand);
		text-decoration: underline;
		text-decoration-color: color-mix(in oklch, var(--brand) 35%, transparent);
		text-underline-offset: 3px;
	}
	.cite:hover {
		text-decoration-color: var(--brand);
	}
	.profile {
		min-width: 0;
		align-self: start;
		border: 1px solid var(--border);
		border-radius: 14px;
		padding: 1.15rem 1.2rem 1rem;
		background: var(--card);
	}
	.profile > h2 {
		margin-bottom: 0.9rem;
		font-size: 13px;
		font-weight: 500;
		color: var(--muted-foreground);
	}
	.profile .name {
		display: block;
		font-size: 1.0625rem;
		font-weight: 700;
		line-height: 1.25;
		letter-spacing: -0.02em;
		overflow-wrap: anywhere;
		outline: none;
		transition: color 150ms ease;
	}
	a.name:hover,
	a.name:focus-visible {
		color: var(--brand);
	}
	.social {
		display: inline-flex;
		width: 2.75rem;
		height: 2.75rem;
		align-items: center;
		justify-content: center;
		border-radius: 8px;
		color: var(--muted-foreground);
		outline: none;
		transition:
			color 150ms ease,
			background-color 150ms ease;
	}
	.social:hover {
		background: var(--muted);
		color: var(--foreground);
	}
	.social:focus-visible {
		box-shadow: inset 0 0 0 2px var(--ring);
	}
	.origins {
		display: flex;
		flex-wrap: wrap;
		gap: 0.9rem 2.5rem;
		margin-bottom: 1.75rem;
	}
	.origins li {
		display: grid;
		gap: 0.5rem;
	}
	.exhibit {
		display: flex;
		width: 2rem;
		height: 2rem;
		align-items: center;
		justify-content: center;
		border-radius: 8px;
		font-size: 13px;
		font-weight: 700;
		color: var(--brand);
		box-shadow: inset 0 0 0 1px color-mix(in oklch, var(--brand) 45%, transparent);
		outline: none;
		transition: background-color 150ms ease;
	}
	.exhibit[data-origin='victim_or_authority'],
	.exhibit[data-origin='independent'] {
		background: var(--primary);
		color: var(--primary-foreground);
		box-shadow: none;
	}
	.exhibit:focus-visible {
		box-shadow:
			0 0 0 2px var(--background),
			0 0 0 4px var(--ring);
	}
	@media (pointer: coarse) {
		.exhibit {
			width: 2.5rem;
			height: 2.5rem;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.linked:hover {
			background: var(--muted);
		}
		.exhibit:not([data-origin='victim_or_authority'], [data-origin='independent']):hover {
			background: color-mix(in oklch, var(--brand) 14%, transparent);
		}
	}
	@media (min-width: 640px) {
		.facts {
			grid-template-columns: minmax(0, 1fr) minmax(0, 2.2fr) auto;
		}
		.triad {
			grid-template-columns: repeat(3, minmax(0, 1fr));
		}
		.events li {
			grid-template-columns: 7.5rem minmax(0, 1fr);
			gap: 1.25rem;
		}
		.technique {
			grid-template-columns: 5.5rem minmax(0, 1fr);
		}
	}
	@media (min-width: 768px) {
		.parties {
			display: flex;
			align-items: center;
			gap: 1.1rem;
			margin-top: 2.25rem;
		}
		.party {
			margin: 0;
		}
		.party:first-child {
			margin-left: -0.5rem;
			flex-shrink: 0;
			max-width: 42%;
		}
		.thread {
			position: relative;
			display: block;
			height: 1px;
			min-width: 2rem;
			max-width: 6rem;
			flex: 1 1 4rem;
			background: var(--brand);
		}
		.thread::before,
		.thread::after {
			content: '';
			position: absolute;
			top: -4px;
			width: 9px;
			height: 9px;
			border-radius: 50%;
			background: var(--brand);
		}
		.thread::before {
			left: 0;
		}
		.thread::after {
			right: 0;
		}
		.thread.open {
			background: repeating-linear-gradient(to right, var(--muted-foreground) 0 3px, transparent 3px 7px);
		}
		.thread.open::before {
			display: none;
		}
	}
</style>
