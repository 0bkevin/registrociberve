<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';
	import { ArrowRight, ArrowUpRight, Check, ChevronDown, Globe } from '@lucide/svelte';

	import ChipList from '$lib/components/ChipList.svelte';
	import EntityMark from '$lib/components/EntityMark.svelte';
	import ExpandableText from '$lib/components/ExpandableText.svelte';
	import ProfileList from '$lib/components/ProfileList.svelte';
	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';
	import RecordShareMenu from '$lib/components/RecordShareMenu.svelte';
	import { registryCopy, registryReasonLabel, type RegistryStatus } from '$lib/registry';
	import CiteRecord from '$lib/components/registry/CiteRecord.svelte';
	import EvidenceSwatch from '$lib/components/registry/EvidenceSwatch.svelte';
	import IncidentRow from '$lib/components/registry/IncidentRow.svelte';
	import IncidentTimeline from '$lib/components/registry/IncidentTimeline.svelte';
	import OtherParties from '$lib/components/registry/OtherParties.svelte';
	import RecordHero from '$lib/components/registry/RecordHero.svelte';
	import SectionNav from '$lib/components/registry/SectionNav.svelte';
	import RecordSection from '$lib/components/registry/RecordSection.svelte';
	import SourceList, { byOrigin, type RecordSource } from '$lib/components/registry/SourceList.svelte';
	import type { IncidentCardData } from '$lib/components/registry/types';
	import TypeGlyph from '$lib/components/registry/TypeGlyph.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import SocialIcon from '$lib/components/SocialIcon.svelte';
	import type { ExposureBasis, ExposureUnit } from '$lib/exposure';
	import { buildRecordSocialImagePath } from '$lib/share/recordShareContent';
	import { textLink } from '$lib/landing/helpers';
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
				exposure: { basis: ExposureBasis; unit: ExposureUnit; amount: number; in_total: boolean; source_id: string | null }[];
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

	type Related = {
		id: string;
		title: string | null;
		type: string | null;
		evidence: string | null;
		date: string | null;
		sources: number;
		victim: string | null;
		victim_logo: string | null;
		victims: number;
		actor: string | null;
		actor_logo: string | null;
		actors: number;
	};

	let { data }: { data: RecordData & { related: { target: Related[]; actor: Related[] } } } = $props();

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

	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));
	const fmtNum = (value: number) => nf.format(value);

	const sources = $derived(byOrigin(record.sources));
	const sourceById = $derived(new Map(sources.map((source, index) => [source.id, { source, index: index + 1 }])));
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
		exfiltration: lang === 'es' ? 'Exposición de datos' : 'Data exposure',
		exfilConfirmed: lang === 'es' ? 'Confirmada por el afectado o una autoridad' : 'Confirmed by the affected party or an authority',
		exfilClaimed: lang === 'es' ? 'Sin confirmar por el afectado ni una autoridad' : 'Not confirmed by the affected party or an authority',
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
	const L = (es: string, en: string) => (lang === 'es' ? es : en);

	// The impact section opens when there is any figure, summary, or descriptor.
	const hasImpact = $derived(
		hasImpactPanel ||
			impactDetails.length > 0 ||
			!!record.impact.impact_summary ||
			record.impact.exposure.length > 0 ||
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
	const unitNames = $derived<Record<ExposureUnit, string>>({ records: L('Registros', 'Records'), people: L('Personas', 'People'), accounts: L('Cuentas', 'Accounts'), files: L('Archivos', 'Files') });
	const basisNames = $derived<Record<ExposureBasis, string>>({
		claimed: L('según el reclamo', 'per the claim'),
		counted: L('según el recuento de un tercero', 'per a third-party count'),
		confirmed: L('según el afectado o una autoridad', 'per the affected party or an authority')
	});
	const amounts = $derived([
		...record.impact.exposure.map((e) => ({ n: e.amount, label: `${unitNames[e.unit]}, ${basisNames[e.basis]}`, source: sourceLabel(e.source_id), doubtful: !e.in_total })),
		...(record.impact.affected_people_count == null ? [] : [{ n: record.impact.affected_people_count, label: shareLabels.peopleAffected, source: null, doubtful: false }])
	]);

	// The single documented figure that defines this incident: exposed data by its
	// strongest basis, then affected people, then the claim itself. Not registry-wide stats, this record.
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

		const amount = amounts.find((a) => !a.doubtful);
		if (amount) return { variant: 'figure' as const, label: amount.label, value: fmtNum(amount.n), note: figureNote, context };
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

	// The first sentence says what the case is about; the rest supports it.
	const summary = $derived.by(() => {
		const text = record.incident.short_description ?? t.incident.noShortDescription;
		const lead = text.match(/^.{40,420}?[\p{Ll}\d)»”%]{4}[.!?](?=\s+[\p{Lu}¿¡«“"#@\d])/u)?.[0];
		if (lead) return { lead, rest: text.slice(lead.length).trim() };
		return text.length <= 420 ? { lead: text, rest: '' } : { lead: '', rest: text };
	});
	const known = (value: string | null | undefined): value is string => !!value && value !== 'unknown';
	const targetRows = $derived([
		...(known(record.victim.sector) ? [{ label: t.incident.sector, value: sectorLabel(record.victim.sector, lang) }] : []),
		...(known(record.victim.organization_type) ? [{ label: t.incident.orgType, value: orgTypeLabel(record.victim.organization_type, lang) }] : []),
		...(known(record.victim.criticality) ? [{ label: detailLabels.criticality, value: criticalityLabel(record.victim.criticality, lang) }] : []),
		...(known(record.victim.industry) ? [{ label: t.incident.industry, value: humanize(record.victim.industry), capitalize: true }] : []),
		...(known(record.victim.victim_kind) ? [{ label: detailLabels.targetKind, value: victimKindLabel(record.victim.victim_kind, lang) }] : []),
		...(record.victim.public_service != null ? [{ label: detailLabels.publicService, value: record.victim.public_service ? L('Sí', 'Yes') : 'No' }] : [])
	]);
	const actorRows = $derived([
		...(record.attacker.attribution_basis ? [{ label: detailLabels.attributionBasis, value: attributionBasisLabel(record.attacker.attribution_basis, lang) }] : []),
		...(known(record.attacker.attribution_confidence) ? [{ label: detailLabels.attributionConfidence, value: confidenceLabel(record.attacker.attribution_confidence, lang) }] : []),
		...(known(record.attacker.incident_role) ? [{ label: detailLabels.incidentRole, value: incidentRoleLabel(record.attacker.incident_role, lang) }] : []),
		...(known(record.attacker.actor_form) ? [{ label: detailLabels.actorForm, value: actorFormLabel(record.attacker.actor_form, lang) }] : []),
		...(known(record.attacker.motivation) ? [{ label: detailLabels.motivation, value: motivationLabel(record.attacker.motivation, lang) }] : []),
		...(known(record.attacker.malware_family) ? [{ label: t.incident.malwareFamily, value: humanize(record.attacker.malware_family), capitalize: true }] : [])
	]);
	const attributionText = $derived(record.attacker.summary ?? (record.attacker.id ? null : record.incident.attribution_note));
	const hasTarget = $derived(!!record.victim.name);
	const hasAttribution = $derived(!!record.attacker.name || !!attributionText);

	const related = $derived(
		[
			{ key: 'target', title: L(`Otros incidentes de ${record.victim.name}`, `Other incidents involving ${record.victim.name}`), items: data.related.target, total: record.share_stats.victim_incident_count ?? 0, href: victimHref },
			{ key: 'actor', title: L(`Otros atribuidos a ${record.attacker.name}`, `Others attributed to ${record.attacker.name}`), items: data.related.actor, total: record.share_stats.actor_incident_count ?? 0, href: attackerHref }
		].filter(({ items }) => items.length > 0)
	);
	const toCard = (i: Related): IncidentCardData => ({
		id: i.id,
		title: i.title,
		type: i.type,
		evidence: i.evidence,
		date: i.date,
		sources: i.sources,
		victim: { name: i.victim, logo: i.victim_logo, more: i.victims - 1 },
		actor: { name: i.actor, logo: i.actor_logo, more: i.actors - 1 }
	});
	const sections = $derived([
		{ id: 'resumen', label: t.incident.overview },
		...(hasImpact ? [{ id: 'impacto', label: L('Impacto', 'Impact') }] : []),
		...(record.timeline.events.length ? [{ id: 'cronologia', label: t.incident.timeline, count: record.timeline.events.length }] : []),
		{ id: 'fuentes', label: shareLabels.sources, count: record.sources.length },
		...(hasAnalysis ? [{ id: 'clasificacion', label: L('Clasificación', 'Classification') }] : [])
	]);
	/** What the folded technical part holds. */
	const analysisPreview = $derived(
		[
			record.incident.rsit_type ? rsitTypeLabel(record.incident.rsit_type, lang) : null,
			...assets.filter((asset) => asset.is_primary).map((asset) => assetTypeLabel(asset.asset_type, lang)),
			techniques.length ? L(`${techniques.length} ${techniques.length === 1 ? 'técnica' : 'técnicas'} ATT&CK`, `${techniques.length} ATT&CK ${techniques.length === 1 ? 'technique' : 'techniques'}`) : null,
			...record.campaigns.map((campaign) => campaign.name)
		].filter(Boolean).join(' · ')
	);
	let technical = $state<HTMLDetailsElement>();
	const openTechnical = () => {
		if (technical && location.hash === '#clasificacion') technical.open = true;
	};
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

<svelte:window onhashchange={openTechnical} />

<main class="bg-background pb-24 text-foreground">
	<RecordHero
		{tone}
		back={outsideRegistry
			? { href: localizedPath('/reclamos', lang), label: registry.title }
			: { href: localizedPath('/incidentes', lang), label: t.incident.back }}
	>
		{#snippet actions()}
			<div class="flex shrink-0 items-center gap-2">
				<CiteRecord title={shareTitle} url={shareUrl} />
				<RecordShareMenu {lang} title={shareTitle} text={seoDescription} url={shareUrl} image={shareImage} />
			</div>
		{/snippet}
		{#snippet art()}
			<TypeGlyph type={record.incident.incident_type} outline={tone === 'claimed' || tone === 'disputed'} />
		{/snippet}

		<p class="flex min-h-11 items-center pr-14 text-sm font-semibold text-brand md:min-h-0 md:pr-0">
			{#if record.incident.incident_type && !outsideRegistry}
				<a href={localizedPath(`/incidentes?type=${record.incident.incident_type}`, lang)} class="tap rounded-sm outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring">{typeLabel(record.incident.incident_type, lang)}</a>
			{:else}
				{typeLabel(record.incident.incident_type, lang)}
			{/if}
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

		{#snippet foot()}
			<!-- How sure, when, and on what: the three questions a reader arrives with. -->
			<dl class="facts">
				<div class="proof">
					<dt>{t.directory.facets.evidence}</dt>
					<dd>
						<EvidenceSwatch level={record.incident.evidence_level ?? 'claimed'} class="absolute top-0 left-0 size-11 text-lg" />
						<span class="value">{evidenceLevelLabel(record.incident.evidence_level, lang)}</span>
						{#if record.incident.evidence_level_reason}<ExpandableText text={record.incident.evidence_level_reason} lines={3} moreLabel={t.incident.showMore} lessLabel={t.incident.showLess} class="mt-1 max-w-[62ch] text-sm leading-normal text-pretty text-muted-foreground" />{/if}
					</dd>
				</div>
				<div>
					<dt>{incidentDateBasis}</dt>
					<dd>
						<time class="value tnum" datetime={incidentDate ?? undefined}>{incidentDateLabel}</time>
						{#if record.timeline.best_estimated_incident_date_confidence}
							<span class="note">{L('Confianza', 'Confidence')}: {confidenceLabel(record.timeline.best_estimated_incident_date_confidence, lang).toLowerCase()}</span>
						{/if}
					</dd>
				</div>
				<div>
					<dt>{shareLabels.sources}</dt>
					<dd>
						<a href="#fuentes" class="block w-fit rounded-md outline-none hover:text-brand focus-visible:ring-2 focus-visible:ring-ring">
							<span class="value tnum text-inherit">{t.recent.sourceCount(record.sources.length)}</span>
							<span class="mt-2 flex max-w-36 flex-wrap gap-1 max-sm:hidden" aria-hidden="true">
								{#each sources as source (source.id)}<i class="dot" data-origin={source.evidence_origin}></i>{/each}
							</span>
						</a>
					</dd>
				</div>
			</dl>
		{/snippet}
	</RecordHero>
	<SectionNav {sections} label={L('Partes de la ficha', 'Parts of the record')} />

	<div class="mx-auto max-w-6xl px-5 sm:px-6">
		{#if outsideRegistry}
			<section class="mt-8 rounded-[14px] border border-dashed border-foreground/25 bg-muted/40 p-5 sm:p-6" aria-label={registry.reason}>
				<p class="text-lg font-bold tracking-[-0.02em]">{registry[record.incident.registry_status]}</p>
				<p class="mt-1 text-sm font-medium text-muted-foreground">{registry.outside}</p>
				<p class="mt-4 font-semibold">{registryReasonLabel(record.incident.registry_reason_code, lang)}</p>
				{#if record.incident.registry_reason}<p class="mt-1 max-w-prose text-[15px] leading-relaxed text-muted-foreground">{record.incident.registry_reason}</p>{/if}
			</section>
		{/if}

		<div class="mt-9 grid grid-cols-1 items-start gap-12 sm:mt-12 lg:grid-cols-[minmax(0,1fr)_17.5rem] lg:gap-16">
			<div class="min-w-0 space-y-12 sm:space-y-16">
				<RecordSection id="resumen" title={t.incident.overview} quiet>
					{#if summary.lead}<p class="mb-4 max-w-[58ch] text-[1.0625rem] leading-[1.5] font-medium tracking-[-0.01em] text-pretty sm:text-[1.4375rem] sm:leading-[1.4]">{summary.lead}</p>{/if}
					{#if summary.rest}
						<ExpandableText
							text={summary.rest}
							lines={5}
							moreLabel={t.incident.showMore}
							lessLabel={t.incident.showLess}
							class="max-w-[68ch] text-base leading-relaxed text-pretty text-foreground/85"
						/>
					{/if}
					{#if detailedDescription}
						<ExpandableText
							text={detailedDescription}
							lines={6}
							always
							moreLabel={t.incident.showMore}
							lessLabel={t.incident.showLess}
							class="mt-4 max-w-[68ch] text-base leading-relaxed text-pretty text-muted-foreground"
						/>
					{/if}
					{#if hasTarget || hasAttribution}{@render gaps(false)}{/if}
				</RecordSection>

				{#if hasImpact}
					<RecordSection id="impacto" title={L('Impacto', 'Impact')}>
						{#if amounts.length}
							<dl class="mb-7 grid grid-cols-[repeat(auto-fill,minmax(min(100%,13rem),1fr))] gap-x-6 gap-y-5">
								{#each amounts as figure (figure.label)}
									<div class="flex flex-col-reverse justify-end">
										<dt class="mt-2 text-sm text-muted-foreground">
											{figure.label}
											{#if figure.source}<span class="block text-[13px]">{figure.source}</span>{/if}
											{#if figure.doubtful}<span class="block max-w-[34ch] text-[13px]">{L('No entra en los totales: incluye otros países o no está claro qué cuenta.', 'Left out of the totals: it includes other countries or it is unclear what it counts.')}</span>{/if}
										</dt>
										<dd class="figure-num text-[1.875rem] font-bold sm:text-[2.25rem] text-foreground lg:text-[2.5rem]">{fmtNum(figure.n)}</dd>
									</div>
								{/each}
							</dl>
						{/if}
						{#if compromisedProps.length > 0}
							<ul class="triad" aria-label={L('Propiedades afectadas', 'Affected properties')}>
								{#each [{ label: analysisLabels.confidentiality, on: record.impact.confidentiality_impacted }, { label: analysisLabels.integrity, on: record.impact.integrity_impacted }, { label: analysisLabels.availability, on: record.impact.availability_impacted }] as prop (prop.label)}
									<li class:hit={prop.on}>
										<span class="mark" aria-hidden="true">{#if prop.on}<Check class="size-3" strokeWidth={3.5} />{/if}</span>
										<span class="pair">
											<span class="block font-semibold">{prop.label}</span>
											<span class="state block text-[13px] text-muted-foreground">{prop.on ? L('Afectada', 'Affected') : prop.on === false ? L('Sin afectación registrada', 'No impact recorded') : L('Sin dato', 'No data')}</span>
										</span>
									</li>
								{/each}
							</ul>
						{/if}
						{#if exfiltrationState || record.impact.service_disrupted === true || severityRows.length > 0 || record.impact.cve_ids.length > 0}
							<dl class="facets">
								{#if exfiltrationState}<div><dt>{analysisLabels.exfiltration}</dt><dd>{exfiltrationState}</dd></div>{/if}
								{#if record.impact.service_disrupted === true}
									<div><dt>{analysisLabels.serviceDisrupted}</dt><dd>{L('Sí', 'Yes')}{#if record.impact.estimated_downtime_hours != null}<span class="tnum">, {fmtNum(record.impact.estimated_downtime_hours)} {analysisLabels.hours}</span>{/if}</dd></div>
								{/if}
								{#each severityRows as row (row.label)}<div><dt>{row.label}</dt><dd>{row.text}</dd></div>{/each}
								{#if record.impact.cve_ids.length > 0}<div><dt>CVE</dt><dd class="tnum">{record.impact.cve_ids.join(', ')}</dd></div>{/if}
							</dl>
						{/if}
						{#if impactDetails.length > 0}
							<div class="mt-5">
								<ChipList
									items={impactDetails.map((detail) => technicalDescriptorLabel(detail, lang))}
									max={6}
									chipClass="inline-block rounded-full bg-muted px-3 py-1 text-[13px] font-medium text-foreground/85 first-letter:uppercase"
									moreLabel={t.incident.showMore}
									lessLabel={t.incident.showLess}
								/>
							</div>
						{/if}
						{#if record.impact.impact_summary}
							<ExpandableText
								text={record.impact.impact_summary}
								lines={3}
								always
								moreLabel={t.incident.showMore}
								lessLabel={t.incident.showLess}
								class="mt-5 max-w-[68ch] text-[15px] leading-relaxed text-pretty text-muted-foreground"
							/>
						{/if}
					</RecordSection>
				{/if}

				{#if record.timeline.events.length > 0}
					<RecordSection id="cronologia" title={t.incident.timeline}>
						<IncidentTimeline events={record.timeline.events} />
					</RecordSection>
				{/if}

				<RecordSection id="fuentes" title={t.incident.evidence}>
					{#if sources.length > 0}
						<SourceList {sources} />
					{:else}
						<p class="text-muted-foreground">{t.incident.noSources}</p>
					{/if}
				</RecordSection>

				<!-- For whoever classifies incidents. Everyone else reads what it holds and goes on. -->
				{#if hasAnalysis}
					<details bind:this={technical} id="clasificacion" class="technical" {@attach openTechnical}>
						<summary>
							<span class="min-w-0">
								<span role="heading" aria-level="2" class="block text-xl font-bold tracking-[-0.03em] sm:text-2xl">{analysisLabels.classification}</span>
								<span class="mt-1 block text-sm text-pretty text-muted-foreground">{analysisPreview}</span>
							</span>
							<ChevronDown class="size-5 shrink-0 text-brand" aria-hidden="true" />
						</summary>
						<div class="pt-6">
							{#if hasClassification}
								<dl class="facets">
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
									<p class="mt-5 max-w-[68ch] text-[15px] leading-relaxed text-pretty text-muted-foreground">{record.incident.classification_rationale}</p>
								{/if}
							{/if}

							{#if hasAssetsOrCampaigns}
								<div class={['grid gap-8', assets.length > 0 && record.campaigns.length > 0 && 'sm:grid-cols-2', hasClassification && 'mt-8']}>
									{#if assets.length > 0}
										<div>
											<h3 class="font-semibold">{t.incident.affectedAssets}</h3>
											<ul class="mt-2.5 space-y-3">
												{#each assets as asset (asset.asset_type)}
													{@const srcLabel = sourceLabel(asset.source_id)}
													<li class="text-[15px]">
														<span class="font-medium">{assetTypeLabel(asset.asset_type, lang)}</span>{#if asset.is_primary}<span class="text-muted-foreground">{` · ${t.incident.primaryAsset.toLowerCase()}`}</span>{/if}
														<span class="block text-[13px] text-muted-foreground">
															{#if srcLabel && asset.source_id}
																<a href={`#source-${asset.source_id}`} class="cite">{t.incident.evidenceSourceLabel} {srcLabel}</a>
															{:else if asset.evidence_location === 'impact'}
																{t.incident.evidenceFromImpact}
															{:else if asset.evidence_location === 'description'}
																{t.incident.evidenceFromDescription}
															{/if}
														</span>
														{#if asset.evidence_quote}<p class="mt-0.5 text-sm leading-relaxed text-muted-foreground">“{asset.evidence_quote}”</p>{/if}
													</li>
												{/each}
											</ul>
										</div>
									{/if}
									{#if record.campaigns.length > 0}
										<div>
											<h3 class="font-semibold">{t.incident.campaigns(record.campaigns.length)}</h3>
											<ul class="mt-2.5 space-y-3">
												{#each record.campaigns as campaign (campaign.id)}
													{@const campSrc = sourceLabel(campaign.source_id)}
													<li class="text-[15px]">
														<a href={localizedPath(`/campanas/${encodeURIComponent(campaign.id)}`, lang)} class="cite font-semibold">{campaign.name}</a>
														{#if campSrc && campaign.source_id}<a href={`#source-${campaign.source_id}`} class="cite mt-0.5 block w-fit text-[13px]">{t.incident.evidenceSourceLabel} {campSrc}</a>{/if}
													</li>
												{/each}
											</ul>
										</div>
									{/if}
								</div>
							{/if}

							{#if techniques.length > 0}
								<div class={[(hasClassification || hasAssetsOrCampaigns) && 'mt-9']}>
									<div class="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1">
										<h3 class="font-semibold">{t.incident.attackTechniques}</h3>
										{#if attackVersion}<span class="text-[13px] text-muted-foreground">{t.incident.attackVersionNote(attackVersion)}</span>{/if}
									</div>
									<ul class="mt-1">
										{#each techniques as technique (technique.id)}
											{@const techSource = sourceLabel(technique.source_id)}
											<li class="technique">
												<span class="tnum text-sm font-bold text-brand">{technique.attack_id}</span>
												<div class="min-w-0">
													<a href={attackTechniqueUrl(technique.attack_id)} target="_blank" rel="noopener noreferrer" class="font-semibold text-foreground outline-none hover:text-brand focus-visible:underline">{technique.attack_name}<ArrowUpRight class="ml-1 inline size-3.5 text-brand" aria-hidden="true" /></a>
													<p class="mt-0.5 text-[13px] text-muted-foreground">{t.incident.tactic}: {attackTacticLabel(technique.tactic, lang)} · {analysisLabels.confidence}: {confidenceLabel(technique.confidence_level, lang).toLowerCase()}</p>
													<blockquote class="mt-2 text-[15px] leading-relaxed text-foreground/85"><span class="sr-only">{t.incident.recordedExcerpt}:</span>“{technique.evidence_quote}”</blockquote>
													{#if techSource && technique.source_id}<a href={`#source-${technique.source_id}`} class="cite tap mt-1.5 inline-block text-[13px]">{t.incident.evidenceSourceLabel} {techSource}</a>{/if}
												</div>
											</li>
										{/each}
									</ul>
									<p class="mt-3 text-[13px] leading-relaxed text-muted-foreground">{t.incident.attackTechniquesNote}</p>
								</div>
							{/if}
						</div>
					</details>
				{/if}
			</div>

			<aside class="rail">
				{#if !hasTarget && !hasAttribution}{@render gaps(true)}{/if}
				{#if hasTarget}
					<section>
						<h2>{t.incident.target}</h2>
						<svelte:element this={victimHref ? 'a' : 'p'} href={victimHref} class="name tap">{record.victim.name}</svelte:element>
						<ProfileList class="mt-2" max={3} moreLabel={t.incident.showMore} lessLabel={t.incident.showLess} rows={targetRows} />
						{#if victimWebsiteHref || victimSocialLinks.length > 0}
							<div class="mt-1.5 -ml-2 flex flex-wrap items-center gap-0.5">
								{#if victimWebsiteHref}
									<a href={victimWebsiteHref} target="_blank" rel="noopener noreferrer" class="social px-2"><Globe class="size-4" aria-hidden="true" />{record.victim.domain ?? t.incident.website}</a>
								{/if}
								{#each victimSocialLinks as link (link.href)}
									<a href={link.href} target="_blank" rel="noopener noreferrer" aria-label={link.handle ?? link.platform} title={link.handle ?? link.platform} class="social w-9 justify-center"><SocialIcon platform={link.platform} class="size-4" /></a>
								{/each}
							</div>
						{/if}
						<OtherParties title={analysisLabels.alsoAffected} route="/victimas" items={additionalVictims.map((v) => ({ id: v.id, name: v.name ?? t.recent.unknownTarget, note: sectorLabel(v.sector, lang), logo: v.logo_path }))} />
					</section>
				{/if}
				{#if hasAttribution}
					<section>
						<h2>{L('Atribución', 'Attribution')}</h2>
						<svelte:element this={attackerHref ? 'a' : 'p'} href={attackerHref} class="name tap">{record.attacker.name ?? L('Sin actor identificado', 'No identified actor')}</svelte:element>
						{#if record.attacker.aliases.length > 0}<p class="mt-0.5 text-[13px] text-pretty text-muted-foreground">{L('También', 'Also')} {record.attacker.aliases.join(', ')}</p>{/if}
						{#if attributionText}
							<ExpandableText
								text={attributionText}
								lines={4}
								perLine={42}
								always
								moreLabel={t.incident.showMore}
								lessLabel={t.incident.showLess}
								class="mt-2 text-sm leading-relaxed text-muted-foreground"
							/>
						{/if}
						<ProfileList class="mt-2" max={3} moreLabel={t.incident.showMore} lessLabel={t.incident.showLess} rows={actorRows} />
						<OtherParties title={analysisLabels.alsoLinked} route="/atacantes" items={additionalAttackers.map((a) => ({ id: a.id, name: a.name ?? t.recent.unknownActor, note: a.incident_role && a.incident_role !== 'unknown' ? incidentRoleLabel(a.incident_role, lang) : '', logo: a.logo_path }))} />
					</section>
				{/if}
				<div><RecordCorrectionDialog recordType="incident" recordId={record.incident.id} recordTitle={record.incident.title} /></div>
			</aside>
		</div>

		{#if related.length}
			<div class={['mt-16 grid gap-12 sm:mt-20 lg:gap-16', related.length > 1 && 'lg:grid-cols-2']}>
				{#each related as group (group.key)}
					<section class="min-w-0">
						<h2 class="text-xl font-bold tracking-[-0.03em] text-pretty">{group.title}</h2>
						<ul class="mt-3">
							{#each group.items as item (item.id)}<li><IncidentRow incident={toCard(item)} omit={group.key === 'target' ? 'victim' : 'actor'} compact={related.length > 1} /></li>{/each}
						</ul>
						{#if group.href && group.total - 1 > group.items.length}
							<a href={`${group.href}#incidentes`} class={[textLink, 'mt-1']}>{L(`Ver los ${fmtNum(group.total)}`, `See all ${fmtNum(group.total)}`)}<ArrowRight class="size-4 transition-transform duration-150 group-hover:translate-x-0.5" aria-hidden="true" /></a>
						{/if}
					</section>
				{/each}
			</div>
		{/if}
	</div>
</main>

<!-- What nobody has shown yet. Beside the summary when there are no parties to describe. -->
{#snippet gaps(open: boolean)}
	{#if record.verification.review_recommendation || missingEvidence.length > 0}
		<details {open} class="gaps" class:beside={open}>
			<summary>{record.verification.review_recommendation ? t.incident.verificationNote : t.incident.missingEvidence}{#if !record.verification.review_recommendation}<span class="tnum font-medium text-muted-foreground">{missingEvidence.length}</span>{/if}<ChevronDown class="size-4 text-brand" aria-hidden="true" /></summary>
			{#if record.verification.review_recommendation}
				<p class="mt-2 max-w-[68ch] text-[15px] leading-relaxed text-muted-foreground">{record.verification.review_recommendation}</p>
			{:else}
				<ul class="mt-2 space-y-2">
					{#each missingEvidence as item (item)}
						<li class="flex gap-3 text-[15px] leading-snug text-foreground/90"><i class="gap-dot" aria-hidden="true"></i><span class="first-letter:uppercase">{item}</span></li>
					{/each}
				</ul>
			{/if}
		</details>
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
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 1.25rem 1.5rem;
	}
	.proof {
		position: relative;
		grid-column: 1 / -1;
		padding-left: 3.65rem;
	}
	.facts dt {
		font-size: 13px;
		color: var(--muted-foreground);
	}
	.facts .value {
		display: block;
		margin-top: 0.1rem;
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
		gap: 0.85rem 1.5rem;
		margin-bottom: 1.5rem;
	}
	.triad li {
		display: flex;
		gap: 0.65rem;
		font-size: 15px;
		line-height: 1.35;
		color: var(--muted-foreground);
	}
	.triad .hit {
		color: var(--foreground);
	}
	.mark {
		display: flex;
		width: 1.25rem;
		height: 1.25rem;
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
	/* Short answers side by side, each under its question. */
	.facets {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 1.1rem 1.5rem;
	}
	.facets dt {
		font-size: 13px;
		color: var(--muted-foreground);
	}
	.facets dd {
		margin-top: 0.1rem;
		font-size: 15px;
		font-weight: 600;
		line-height: 1.35;
		text-wrap: pretty;
	}
	.gaps {
		margin-top: 1.25rem;
	}
	.beside {
		margin-top: 0;
	}
	.gaps summary {
		display: inline-flex;
		min-height: 2.25rem;
		align-items: center;
		gap: 0.45rem;
		border-radius: 6px;
		font-size: 15px;
		font-weight: 600;
		cursor: pointer;
		list-style: none;
		outline: none;
	}
	.technical {
		scroll-margin-top: 6rem;
	}
	.technical summary {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 1.5rem;
		border-radius: 6px;
		cursor: pointer;
		list-style: none;
		outline: none;
	}
	summary::-webkit-details-marker {
		display: none;
	}
	summary :global(svg) {
		transition: transform 160ms var(--ease-out);
	}
	details[open] > summary :global(svg) {
		transform: rotate(180deg);
	}
	summary:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.technique {
		display: grid;
		gap: 0.15rem 1.25rem;
		padding-block: 1rem;
	}
	.technique + .technique {
		border-top: 1px solid var(--border);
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
	.rail {
		display: grid;
		min-width: 0;
		gap: 2.5rem;
	}
	.rail section {
		min-width: 0;
	}
	.rail h2 {
		font-size: 13px;
		color: var(--muted-foreground);
	}
	.name {
		display: block;
		margin-top: 0.15rem;
		border-radius: 4px;
		font-size: 1.0625rem;
		font-weight: 700;
		line-height: 1.25;
		letter-spacing: -0.02em;
		overflow-wrap: anywhere;
		outline: none;
		transition: color 150ms ease;
	}
	a.name:hover {
		color: var(--brand);
	}
	a.name:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.social {
		display: inline-flex;
		height: 2.25rem;
		align-items: center;
		gap: 0.45rem;
		border-radius: 8px;
		font-size: 13px;
		font-weight: 500;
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
	@media (hover: hover) and (pointer: fine) {
		.linked:hover {
			background: var(--muted);
		}
	}
	/* On a phone every label starts at the edge and every answer on one line. */
	@media (max-width: 639px) {
		.headline {
			margin-top: 0.35rem;
			font-size: clamp(1.55rem, 0.75rem + 4vw, 2rem);
			line-height: 1.12;
			letter-spacing: -0.035em;
		}
		.parties {
			gap: 0.1rem;
			margin-top: 1.1rem;
		}
		.triad {
			gap: 0.7rem;
			margin-bottom: 0.9rem;
		}
		.triad .pair {
			display: contents;
		}
		.triad li,
		.facets > div {
			display: grid;
			grid-template-columns: minmax(0, 2fr) minmax(0, 3fr);
			align-items: baseline;
			gap: 0 1rem;
			font-size: 14px;
		}
		.triad .mark {
			display: none;
		}
		.triad .pair > :first-child {
			font-weight: 400;
			color: var(--muted-foreground);
		}
		.triad .state {
			font-size: 14px;
		}
		.triad .hit .state {
			font-weight: 600;
			color: var(--brand);
		}
		.facets {
			grid-template-columns: minmax(0, 1fr);
			gap: 0.7rem;
		}
		.facets dt,
		.facets dd {
			margin: 0;
			font-size: 14px;
		}
		.facets dd {
			grid-column: 2;
		}
	}
	@media (min-width: 640px) {
		.facts {
			grid-template-columns: minmax(0, 1fr) auto auto;
			gap: 2rem 3.5rem;
		}
		.proof {
			grid-column: auto;
		}
		.triad,
		.facets {
			grid-template-columns: repeat(3, minmax(0, 1fr));
		}
		.technique {
			grid-template-columns: 5.5rem minmax(0, 1fr);
		}
	}
	@media (min-width: 640px) and (max-width: 1023px) {
		.rail {
			grid-template-columns: repeat(2, minmax(0, 1fr));
			gap: 2rem 3rem;
		}
	}
	@media (min-width: 1024px) {
		.rail section:first-child {
			padding-top: 0.5rem;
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
