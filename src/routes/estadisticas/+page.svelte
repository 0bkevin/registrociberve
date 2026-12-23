<script lang="ts">
	import { getContext, onMount, type Snippet } from 'svelte';
	import { MediaQuery } from 'svelte/reactivity';
	import { browser } from '$app/environment';
	import { goto, onNavigate, replaceState } from '$app/navigation';
	import { navigating, page } from '$app/state';
	import { ExternalLink, Maximize2, SlidersHorizontal } from '@lucide/svelte';
	import type { EChartsOption } from 'echarts';
	import spanishLocale from 'echarts/lib/i18n/langES.js';

	import {
		actorTypeLabel,
		assetTypeLabel,
		attackTacticLabel,
		criticalityLabel,
		EVIDENCE_LEVELS,
		evidenceLevelLabel,
		evidenceLevelLetter,
		monthLabel,
		motivationLabel,
		orgTypeLabel,
		sectorLabel,
		technicalDescriptorLabel,
		typeLabel
	} from '$lib/i18n';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { ATTACK_TACTICS, ATTACK_VERSION, attackTechniqueUrl } from '$lib/taxonomy/crosswalks';
	import * as Dialog from '$lib/components/ui/dialog/index.js';
	import * as Drawer from '$lib/components/ui/drawer/index.js';
	import EChart from '$lib/components/charts/EChart.svelte';
	import EmptyState from '$lib/components/registry/EmptyState.svelte';
	import FilterChips from '$lib/components/registry/FilterChips.svelte';
	import FilterMenu from '$lib/components/registry/FilterMenu.svelte';
	import PageHeader from '$lib/components/registry/PageHeader.svelte';
	import RecordSection from '$lib/components/registry/RecordSection.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import Buckets from './Buckets.svelte';
	import DateRangeFilter from './DateRangeFilter.svelte';
	import DelayRows, { type DelayRow } from './DelayRows.svelte';
	import FigureHead from './FigureHead.svelte';
	import { firstRows, growOnly, holdFrames, releaseFrames, steadyRows } from './steady';
	import HeatGrid from './HeatGrid.svelte';
	import MonthField from './MonthField.svelte';
	import RankBars, { type RankRow } from './RankBars.svelte';
	import SectionBar from './SectionBar.svelte';
	import ShareBar, { type ShareRow } from './ShareBar.svelte';
	import ShareMenu from './ShareMenu.svelte';
	import { composeShareImage } from './shareImage';
	import type { VisualDataset } from '$lib/landing/types';
	import WeeklyActivityExplorer from './visuals/WeeklyActivityExplorer.svelte';
	import ActorSectorOrbit from './visuals/ActorSectorOrbit.svelte';
	import SectorCategoryMatrix from './visuals/SectorCategoryMatrix.svelte';
	import SourcesUnitChart from './visuals/SourcesUnitChart.svelte';
	import AttributionCrossHighlight from './visuals/AttributionCrossHighlight.svelte';
	import CompletenessMatrix from './visuals/CompletenessMatrix.svelte';
	import CiaImpactGrids from './visuals/CiaImpactGrids.svelte';
	import ServiceImpactBand from './visuals/ServiceImpactBand.svelte';
	import { createBreadcrumbJsonLd, localeFor, localizedPath } from '$lib/seo';
	import {
		area,
		boxplot,
		donut,
		horizontalBar,
		sankey,
		sparkline,
		themeRiver,
		type ChartFilterMeta,
		type ChartTokens,
		type Row,
		type ThemeRiverPoint
	} from '$lib/components/charts/statsOptions';

	type CountRow = { label: string; count: number; value?: string };
	type MonthPoint = { year: number; month: number; count: number };
	type TrendWindow = { label: string; incidents: number };
	type MatrixRow = Record<string, string | number>;
	type KpiMetric = 'incidents' | 'organizations' | 'actors' | 'exposed';
	type StatsRequirement =
		| 'official_response'
		| 'official_source'
		| 'archived_source'
		| 'high_confidence_source'
		| 'two_plus_sources'
		| 'service_disrupted'
		| 'exfiltration_claimed'
		| 'exfiltration_confirmed'
		| 'exposed_records';
	type FacetOption = { value: string; label: string };
	type TechniqueRow = { attack_id: string; attack_name: string; count: number };
	type FacetParam =
		| 'type'
		| 'level'
		| 'asset'
		| 'tactic'
		| 'technique'
		| 'scope'
		| 'sector'
		| 'org'
		| 'victim'
		| 'criticality'
		| 'public_service'
		| 'actor'
		| 'actor_type'
		| 'motivation'
		| 'attribution_confidence'
		| 'source'
		| 'source_count'
		| 'lag'
		| 'response'
		| 'response_delay'
		| 'publisher'
		| 'evidence'
		| 'exposed'
		| 'data_type'
		| 'impact_dim'
		| 'must';
	type EChartClickEvent = { data?: unknown };

	type StatisticsPageData = {
		summary: {
			total_incidents: number;
			total_victims: number;
			total_attackers: number;
			total_sources: number;
		};
		byMonth: MonthPoint[];
		recentWindows: TrendWindow[];
		bySector: CountRow[];
		byAttackType: CountRow[];
		byEvidenceLevel: CountRow[];
		byPrimaryAsset: CountRow[];
		byAttackTactic: CountRow[];
		topAttackTechniques: TechniqueRow[];
		attackCoverage: { with_technique: number };
		byAffectedScope: CountRow[];
		byVictimCriticality: CountRow[];
		publicServiceExposure: {
			public_service_incidents: number;
			other_incidents: number;
			total_incidents: number;
		};
		byVictim: CountRow[];
		byAttacker: CountRow[];
		byActorMotivation: CountRow[];
		byAttributionConfidence: CountRow[];
		byAttributionBasis: CountRow[];
		bySourceCategory: CountRow[];
		topPublishers: CountRow[];
		byEvidenceBucket: CountRow[];
		evidencePerIncident: { avg: string; max: number };
		timelineLag: { comparable: number; median_days: number | null };
		byTimelineLagBucket: CountRow[];
		sourceCoverage: { total_sources: number; archived: number };
		evidenceStrength: {
			two_plus_high_confidence: number;
			with_official_source: number;
			actor_claim_no_official: number;
			strong_evidence_bundle: number;
		};
		impactSummary: {
			service_disrupted: number;
			exfiltration_claimed: number;
			exfiltration_confirmed: number;
			has_exposed_records: number;
			total_exposed_records: string;
		};
		impactDimensions: CountRow[];
		exposedRecordBuckets: CountRow[];
		exposedDataTypes: CountRow[];
		sectorTypeMatrix: MatrixRow[];
		actorSectorMatrix: MatrixRow[];
		orgTypeMatrix: MatrixRow[];
		typesByMonth: { year: number | null; month: number | null; type: string; count: number }[];
		sankeyTriples: { actor_type: string; sector: string; incident_type: string; count: number }[];
		reportingDelays: { type: string; days: number }[];
		officialResponse: { responded: number; no_response: number; unknown: number };
		responseDelays: number[];
		kpiTrends: Record<KpiMetric, { series: number[]; labels?: { year: number; month: number }[]; delta: number }>;
		filterOptions: {
			types: string[];
			evidenceLevels: string[];
			assetTypes: string[];
			tactics: string[];
			techniques: FacetOption[];
			sectors: string[];
			orgTypes: string[];
			victims: string[];
			criticalities: string[];
			actors: string[];
			actorTypes: string[];
			motivations: string[];
			attributionConfidences: string[];
			affectedScopes: string[];
			sourceCategories: string[];
		};
		visualDataset?: VisualDataset;
		filters?: {
			range: { from: string; to: string } | null;
			type: string[];
			level: string[];
			asset: string[];
			tactic: string[];
			technique: string[];
			sector: string[];
			org: string[];
			victim: string[];
			criticality: string[];
			publicService: string[];
			actor: string[];
			actorType: string[];
			motivation: string[];
			attributionConfidence: string[];
			scope: string[];
			source: string[];
			sourceCount: string[];
			lag: string[];
			response: string[];
			responseDelay: string[];
			publisher: string[];
			evidence: string[];
			exposed: string[];
			dataType: string[];
			impactDim: string[];
			must: StatsRequirement[];
		};
	};

	type LabelKind =
		| 'level'
		| 'asset'
		| 'tactic'
		| 'bucket'
		| 'confidence'
		| 'criticality'
		| 'data_type'
		| 'generic'
		| 'impact'
		| 'impact_dim'
		| 'lag'
		| 'motivation'
		| 'org'
		| 'public_service'
		| 'scope'
		| 'sector'
		| 'type';

	let { data }: { data: StatisticsPageData } = $props();
	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const es = $derived(lang === 'es');

	const nf = $derived(new Intl.NumberFormat(es ? 'es-VE' : 'en-US'));
	const fmt = $derived((n: number | string | null | undefined) => nf.format(Number(n ?? 0)));
	const compactNf = $derived(
		new Intl.NumberFormat(es ? 'es-VE' : 'en-US', { notation: 'compact', maximumFractionDigits: 1 })
	);
	const fmtCompact = $derived((n: number | string | null | undefined) => compactNf.format(Number(n ?? 0)));

	const totalExposed = $derived(Number(data.impactSummary.total_exposed_records));
	const peakMonth = $derived(
		data.byMonth.reduce((best, p) => (p.count > best.count ? p : best), { year: 0, month: 0, count: 0 })
	);

	// ── Enum → human label (bilingual) ───────────────────────────────────────
	function humanize(value: string | null | undefined) {
		return !value || value === 'unknown' ? (es ? 'Desconocido' : 'Unknown') : value.replaceAll('_', ' ');
	}
	function confidenceLabel(value: string | null | undefined) {
		const raw = value ?? 'unknown';
		const labels: Record<string, string> = {
			high: es ? 'Alta' : 'High',
			medium: es ? 'Media' : 'Medium',
			low: es ? 'Baja' : 'Low',
			unknown: es ? 'Desconocida' : 'Unknown'
		};
		return labels[raw] ?? humanize(raw);
	}
	function publicServiceLabel(value: string | null | undefined) {
		if (value === 'yes') return es ? 'Servicio público' : 'Public service';
		if (value === 'no') return es ? 'Otros objetivos' : 'Other targets';
		return humanize(value);
	}
	function impactDimensionLabel(value: string | null | undefined) {
		const raw = value ?? 'unknown';
		const labels: Record<string, string> = {
			confidentiality: es ? 'Confidencialidad' : 'Confidentiality',
			integrity: es ? 'Integridad' : 'Integrity',
			availability: es ? 'Disponibilidad' : 'Availability',
			data: es ? 'Datos' : 'Data',
			people: es ? 'Personas' : 'People',
			systems: es ? 'Sistemas' : 'Systems',
			money: es ? 'Dinero' : 'Money',
			service_availability: es ? 'Servicio disponible' : 'Service availability',
			unknown: es ? 'Desconocido' : 'Unknown'
		};
		return labels[raw] ?? humanize(raw);
	}
	function affectedScopeLabel(value: string | null | undefined) {
		const raw = value ?? 'unknown';
		const labels: Record<string, string> = {
			single_user: es ? 'Un usuario' : 'Single user',
			multiple_users: es ? 'Varios usuarios' : 'Multiple users',
			single_system: es ? 'Un sistema' : 'Single system',
			multiple_systems: es ? 'Varios sistemas' : 'Multiple systems',
			organization: es ? 'Organización' : 'Organization',
			sector: es ? 'Sector' : 'Sector',
			cross_sector: es ? 'Varios sectores' : 'Cross-sector',
			national: es ? 'Nacional' : 'National',
			unknown: es ? 'Desconocido' : 'Unknown'
		};
		return labels[raw] ?? humanize(raw);
	}
	function labelFor(value: string | null | undefined, kind: LabelKind = 'generic') {
		const maps: Record<string, Record<string, string>> = {
			bucket: {
				'0': es ? '0 fuentes' : '0 sources',
				'1': es ? '1 fuente' : '1 source',
				'2_3': es ? '2 a 3' : '2 to 3',
				'4_5': es ? '4 a 5' : '4 to 5',
				'6_plus': '6+',
				under_100k: '<100k',
				'100k_1m': '100k–1M',
				'1m_10m': '1M–10M',
				'10m_plus': '10M+'
			},
			lag: {
				before_claim: es ? 'Antes del reclamo' : 'Before claim',
				same_day: es ? 'Mismo día' : 'Same day',
				'1_7_days': es ? '1–7 días' : '1–7 days',
				'8_30_days': es ? '8–30 días' : '8–30 days',
				'31_plus_days': es ? '31+ días' : '31+ days'
			},
			impact: {
				emergency: es ? 'Emergencia' : 'Emergency',
				severe: es ? 'Severo' : 'Severe',
				critical: es ? 'Crítico' : 'Critical',
				high: es ? 'Alto' : 'High',
				medium: es ? 'Medio' : 'Medium',
				low: es ? 'Bajo' : 'Low',
				baseline_minor: es ? 'Base: menor' : 'Baseline: minor',
				baseline_negligible: es ? 'Base: insignificante' : 'Baseline: negligible',
				unknown: es ? 'Desconocido' : 'Unknown'
			}
		};
		const raw = value ?? 'unknown';
		if (kind === 'sector') return sectorLabel(raw, lang);
		if (kind === 'type') return typeLabel(raw, lang);
		if (kind === 'level') return `${evidenceLevelLetter(raw)} · ${evidenceLevelLabel(raw, lang)}`;
		if (kind === 'data_type') return technicalDescriptorLabel(raw, lang);
		if (kind === 'org') return orgTypeLabel(raw, lang);
		if (kind === 'asset') return assetTypeLabel(raw, lang);
		if (kind === 'tactic') return attackTacticLabel(raw, lang);
		if (kind === 'criticality') return criticalityLabel(raw, lang);
		if (kind === 'motivation') return motivationLabel(raw, lang);
		if (kind === 'confidence') return confidenceLabel(raw);
		if (kind === 'public_service') return publicServiceLabel(raw);
		if (kind === 'impact_dim') return impactDimensionLabel(raw);
		if (kind === 'scope') return affectedScopeLabel(raw);
		if (maps[kind]) return maps[kind][raw] ?? humanize(raw);
		return humanize(raw);
	}
	function sourceCategoryLabel(value: string | null | undefined) {
		const raw = value ?? 'unknown';
		const labels: Record<string, string> = {
			official_statement: es ? 'Comunicado oficial' : 'Official statement',
			media_report: es ? 'Reporte de medios' : 'Media report',
			threat_actor_claim: es ? 'Reclamo de actor' : 'Threat actor claim',
			security_research: es ? 'Investigación de seguridad' : 'Security research',
			public_record: es ? 'Registro público' : 'Public record',
			social_media: es ? 'Redes sociales' : 'Social media',
			archive: es ? 'Archivo' : 'Archive',
			other: es ? 'Otro' : 'Other',
			unknown: es ? 'Desconocido' : 'Unknown'
		};
		return labels[raw] ?? humanize(raw);
	}
	function requirementLabel(value: string) {
		const labels: Record<StatsRequirement, string> = {
			official_response: es ? 'Respuesta oficial' : 'Official response',
			official_source: es ? 'Fuente oficial' : 'Official source',
			archived_source: es ? 'Fuente archivada' : 'Archived source',
			high_confidence_source: es ? 'Fuente de alta confianza' : 'High-confidence source',
			two_plus_sources: es ? '2+ fuentes' : '2+ sources',
			service_disrupted: es ? 'Interrupción de servicio' : 'Service disruption',
			exfiltration_claimed: es ? 'Exfiltración reclamada' : 'Exfiltration claimed',
			exfiltration_confirmed: es ? 'Exfiltración confirmada' : 'Exfiltration confirmed',
			exposed_records: es ? 'Registros expuestos' : 'Exposed records'
		};
		return labels[value as StatsRequirement] ?? humanize(value);
	}
	function attributionBasisLabel(value: string | null | undefined) {
		const raw = value ?? 'unknown';
		const labels: Record<string, string> = {
			actor_claim: es ? 'Reivindicación del actor' : 'Actor claim',
			victim_statement: es ? 'Declaración de la víctima' : 'Victim statement',
			authority_statement: es ? 'Declaración de una autoridad' : 'Authority statement',
			researcher_assessment: es ? 'Evaluación de investigadores' : 'Researcher assessment',
			media_report: es ? 'Reporte de medios' : 'Media report',
			contested: es ? 'Atribución disputada' : 'Contested attribution',
			unknown: es ? 'Desconocida' : 'Unknown'
		};
		return labels[raw] ?? humanize(raw);
	}
	const asOptions = (values: string[], labeler: (value: string) => string): FacetOption[] =>
		values.map((value) => ({ value, label: labeler(value) }));

	function responseStatusLabel(value: string) {
		const labels: Record<string, string> = {
			responded: es ? 'Respondió' : 'Responded',
			no_response: es ? 'Sin respuesta' : 'No response',
			unknown: es ? 'Desconocido' : 'Unknown'
		};
		return labels[value] ?? humanize(value);
	}
	function evidenceFilterLabel(value: string) {
		const labels: Record<string, string> = {
			with_official_source: es ? 'Con fuente oficial' : 'With official source',
			strong_evidence_bundle: es ? 'Evidencia robusta' : 'Strong evidence bundle',
			two_plus_high_confidence: es ? '2+ fuentes de alta confianza' : '2+ high-confidence sources',
			actor_claim_no_official: es ? 'Solo reclamo de actor' : 'Actor claim only'
		};
		return labels[value] ?? humanize(value);
	}
	function publisherKey(value: string | null | undefined) {
		return (value && value !== '' ? value : 'unknown').replace(/^www\./, '').toLowerCase();
	}
	function pad2(value: number) {
		return String(value).padStart(2, '0');
	}
	function monthRange(year: number, month: number) {
		const last = new Date(Date.UTC(year, month, 0)).getUTCDate();
		return { from: `${year}-${pad2(month)}-01`, to: `${year}-${pad2(month)}-${pad2(last)}` };
	}
	function filterFor(param: FacetParam, values: string | string[]): ChartFilterMeta {
		const list = Array.isArray(values) ? values : [values];
		return { filters: [{ param, values: list.filter(Boolean) }] };
	}
	function rangeFilter(year: number, month: number): ChartFilterMeta {
		return { range: monthRange(year, month) };
	}
	function combineFilters(...metas: ChartFilterMeta[]): ChartFilterMeta {
		return {
			range: metas.find((meta) => meta.range)?.range,
			filters: metas.flatMap((meta) => meta.filters ?? [])
		};
	}

	const toFilterRows = (arr: CountRow[], kind: LabelKind, param: FacetParam): Row[] =>
		arr.map((r) => ({
			label: labelFor(r.label, kind),
			value: r.count,
			filter: filterFor(param, r.value ?? r.label)
		}));

	// Ordinal scales (criticality, confidence) keep their intrinsic
	// order, most severe first — never a count-ranked donut.
	const CRITICALITY_ORDER = ['critical', 'essential', 'important', 'ordinary', 'unknown'];
	const CONFIDENCE_ORDER = ['high', 'medium', 'low', 'unknown'];
	// ATT&CK tactics follow the matrix (kill-chain) order.
	const TACTIC_ORDER = ATTACK_TACTICS.map((tactic) => tactic.shortname);
	const inOrder = (rows: CountRow[], order: string[]): CountRow[] =>
		[...rows].sort((a, b) => {
			const ia = order.indexOf(a.label);
			const ib = order.indexOf(b.label);
			return (ia === -1 ? order.length : ia) - (ib === -1 ? order.length : ib);
		});

	// ── Token resolution: follow the live theme ──────────────────────────────
	const FALLBACK: ChartTokens = {
		brand: 'oklch(0.4 0.13 16)',
		foreground: 'oklch(0.21 0.012 20)',
		muted: 'oklch(0.5 0.012 20)',
		border: 'oklch(0.9 0.006 20)',
		track: 'oklch(0.965 0.005 20)',
		card: 'oklch(0.995 0.004 20)',
		popover: 'oklch(1 0.003 20)',
		popoverFg: 'oklch(0.21 0.012 20)',
		ramp: [
			'oklch(0.44 0.14 16)',
			'oklch(0.66 0.13 8)',
			'oklch(0.55 0.13 42)',
			'oklch(0.43 0.11 340)',
			'oklch(0.66 0.12 72)',
			'oklch(0.57 0.11 355)'
		],
		font: "'Inter Variable', sans-serif"
	};
	const tokens = $derived.by<ChartTokens>(() => {
		void ui.theme;
		if (!browser) return FALLBACK;
		const cs = getComputedStyle(document.documentElement);
		// zrender (ECharts' color engine) can't parse oklch(), so hover/emphasis
		// color lifts and visualMap interpolation silently fail — and computed
		// style keeps oklch() as-is, so a probe element doesn't convert it.
		// Rasterize each token through a 1×1 canvas to get a plain rgb()/rgba().
		const ctx = document.createElement('canvas').getContext('2d', { willReadFrequently: true });
		const v = (name: string, fb: string) => {
			const raw = cs.getPropertyValue(name).trim() || fb;
			if (!ctx) return fb;
			ctx.clearRect(0, 0, 1, 1);
			ctx.fillStyle = '#808080';
			ctx.fillStyle = raw;
			ctx.fillRect(0, 0, 1, 1);
			const [r, g, b, a] = ctx.getImageData(0, 0, 1, 1).data;
			return a === 255 ? `rgb(${r}, ${g}, ${b})` : `rgba(${r}, ${g}, ${b}, ${(a / 255).toFixed(3)})`;
		};
		const out: ChartTokens = {
			brand: v('--brand', FALLBACK.brand),
			foreground: v('--foreground', FALLBACK.foreground),
			muted: v('--muted-foreground', FALLBACK.muted),
			border: v('--border', FALLBACK.border),
			track: v('--muted', FALLBACK.track),
			card: v('--card', FALLBACK.card),
			popover: v('--popover', FALLBACK.popover),
			popoverFg: v('--popover-foreground', FALLBACK.popoverFg),
			ramp: [
				v('--chart-1', FALLBACK.ramp[0]),
				v('--chart-2', FALLBACK.ramp[1]),
				v('--chart-3', FALLBACK.ramp[2]),
				v('--chart-4', FALLBACK.ramp[3]),
				v('--chart-5', FALLBACK.ramp[4]),
				v('--chart-6', FALLBACK.ramp[5])
			],
			font: FALLBACK.font
		};
		return out;
	});

	// ── Matrix (indexed) for the actor × sector heatmap ──────────────────────
	function topValues(rows: MatrixRow[], key: string, max: number) {
		const totals = new Map<string, number>();
		for (const row of rows) {
			const k = String(row[key] ?? 'unknown');
			totals.set(k, (totals.get(k) ?? 0) + Number(row.count ?? 0));
		}
		return [...totals.entries()]
			.sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
			.slice(0, max)
			.map(([k]) => k);
	}
	// Heat grid: ys are the left row labels, xs the top column headers. The cell
	// value at (row yi, col xi) is the count; max scales the per-cell tint.
	function buildMatrix(
		rows: MatrixRow[],
		xKey: string,
		yKey: string,
		xKind: LabelKind,
		yKind: LabelKind
	) {
		const xs = topValues(rows, xKey, 7);
		const ys = topValues(rows, yKey, 8);
		const lookup = new Map<string, number>();
		let max = 0;
		for (const row of rows) {
			const x = String(row[xKey] ?? 'unknown');
			const y = String(row[yKey] ?? 'unknown');
			if (!xs.includes(x) || !ys.includes(y)) continue;
			const c = Number(row.count ?? 0);
			lookup.set(`${x}|${y}`, c);
			if (c > max) max = c;
		}
		const cells = ys.flatMap((y, yi) =>
			xs.map((x, xi) => {
				const value = lookup.get(`${x}|${y}`) ?? 0;
				const filters = [
					xKey === 'incident_type' ? { param: 'type', values: [x] } : null,
					xKey === 'sector' ? { param: 'sector', values: [x] } : null,
					yKey === 'sector' ? { param: 'sector', values: [y] } : null,
					yKey === 'actor' ? { param: 'actor', values: [y] } : null,
					yKey === 'org_type' ? { param: 'org', values: [y] } : null
				].filter((filter): filter is { param: string; values: string[] } => filter != null);
				return { x: xi, y: yi, value, filter: value ? { filters } : undefined };
			})
		);
		return {
			xs: xs.map((raw) => ({ raw, label: labelFor(raw, xKind) })),
			ys: ys.map((raw) => ({ raw, label: labelFor(raw, yKind) })),
			cells,
			max
		};
	}

	// ── Reporting delay by incident type (boxplot) ────────────────────────────
	// Linear-interpolated percentile over a sorted numeric array.
	function quantile(sorted: number[], q: number) {
		if (!sorted.length) return 0;
		const pos = (sorted.length - 1) * q;
		const base = Math.floor(pos);
		const rest = pos - base;
		return sorted[base + 1] !== undefined
			? sorted[base] + rest * (sorted[base + 1] - sorted[base])
			: sorted[base];
	}
	function reportingBoxOf(d: StatisticsPageData) {
		const byType = new Map<string, number[]>();
		for (const r of d.reportingDelays) {
			const arr = byType.get(r.type) ?? [];
			arr.push(r.days);
			byType.set(r.type, arr);
		}
		// Keep types with enough points for a meaningful box; order by sample size.
		const kept = [...byType.entries()].filter(([, v]) => v.length >= 8).sort((a, b) => b[1].length - a[1].length);
		const categories = kept.map(([k, v]) => `${labelFor(k, 'type')} (${fmt(v.length)})`);
		const stats = kept.map(([, v]) => {
			const s = [...v].sort((a, b) => a - b);
			return [s[0], quantile(s, 0.25), quantile(s, 0.5), quantile(s, 0.75), s[s.length - 1]].map(Math.round);
		});
		return {
			categories,
			stats: stats.map((value, i) => ({ value, filter: filterFor('type', kept[i][0]) }))
		};
	}
	type Technique = StatisticsPageData['topAttackTechniques'][number];
	const steadyTechniques = steadyRows<Technique>((row) => row.attack_id, (row) => ({ ...row, count: 0 }));

	function delayRowsOf(d: StatisticsPageData): DelayRow[] {
		const byType = new Map<string, number[]>();
		for (const r of d.reportingDelays) byType.set(r.type, [...(byType.get(r.type) ?? []), r.days]);
		return [...byType]
			.map(([type, list]) => {
				const days = list.sort((a, b) => a - b);
				return { type, label: labelFor(type, 'type'), days, median: Math.round(quantile(days, 0.5)), max: days[days.length - 1], filter: filterFor('type', type) };
			})
			.sort((a, b) => b.days.length - a.days.length);
	}

	// ── Official response from the targeted organization ──────────────────────
	function responseRowsOf(d: StatisticsPageData): Row[] {
		return [
			{ label: responseStatusLabel('responded'), value: d.officialResponse.responded, filter: filterFor('response', 'responded') },
			{ label: responseStatusLabel('no_response'), value: d.officialResponse.no_response, filter: filterFor('response', 'no_response') },
			{ label: responseStatusLabel('unknown'), value: d.officialResponse.unknown, filter: filterFor('response', 'unknown') }
		];
	}
	const respondedPct = $derived.by(() => {
		const total = data.officialResponse.responded + data.officialResponse.no_response + data.officialResponse.unknown;
		return total ? Math.round((data.officialResponse.responded / total) * 100) : 0;
	});
	// Delay until that official response (small sample; bucketed + median).
	function responseDelayOf(d: StatisticsPageData) {
		const days = [...d.responseDelays].sort((a, b) => a - b);
		const buckets = [
			{ label: 'same_day', n: days.filter((x) => x === 0).length },
			{ label: '1_7_days', n: days.filter((x) => x >= 1 && x <= 7).length },
			{ label: '8_30_days', n: days.filter((x) => x >= 8 && x <= 30).length },
			{ label: '31_plus_days', n: days.filter((x) => x >= 31).length }
		];
		return {
			rows: buckets.map((b) => ({ label: labelFor(b.label, 'lag'), value: b.n, filter: filterFor('response_delay', b.label) })),
			median: Math.round(quantile(days, 0.5)),
			n: days.length
		};
	}
	const responseDelay = $derived(responseDelayOf(data));

	// ── Streamgraph: incident-type composition over time ──────────────────────
	// Keep the top 5 types by total; fold the rest into "Otros" so the river has a
	// fixed, legible set of bands. Emit a value (0 if absent) for every month so
	// the bands stay continuous.
	function typesRiverOf(d: StatisticsPageData) {
		const rows = d.typesByMonth.filter((r) => r.year != null && r.month != null);
		if (!rows.length) return { points: [], categories: [], filters: [] };
		const totals = new Map<string, number>();
		for (const r of rows) totals.set(r.type, (totals.get(r.type) ?? 0) + r.count);
		const top = [...totals.entries()]
			.sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
			.slice(0, 5)
			.map(([k]) => k);
		const otherTypes = [...totals.keys()].filter((type) => !top.includes(type));
		const otros = es ? 'Otros' : 'Other';
		const catKey = (type: string) => (top.includes(type) ? type : '__other__');

		const months = [...new Set(rows.map((r) => `${r.year}-${String(r.month).padStart(2, '0')}`))].sort();
		const keys = [...top, '__other__'];
		const grid = new Map<string, number>();
		for (const r of rows) {
			const mk = `${r.year}-${String(r.month).padStart(2, '0')}`;
			const gk = `${mk}|${catKey(r.type)}`;
			grid.set(gk, (grid.get(gk) ?? 0) + r.count);
		}
		const labelOf = (k: string) => (k === '__other__' ? otros : labelFor(k, 'type'));
		const categories = keys.map(labelOf);
		const points: ThemeRiverPoint[] = [];
		const filters: ChartFilterMeta[] = [];
		for (const mk of months) {
			const [year, month] = mk.split('-').map(Number);
			for (const k of keys) {
				const types = k === '__other__' ? otherTypes : [k];
				const name = labelOf(k);
				points.push([`${mk}-01`, grid.get(`${mk}|${k}`) ?? 0, name]);
				filters.push(combineFilters(rangeFilter(year, month), filterFor('type', types)));
			}
		}
		return { points, categories, filters };
	}

	// ── Sankey: actor type → sector → incident type ───────────────────────────
	// Cap each stage to its top values and keep only flows among them, so the
	// diagram reads cleanly. Nodes are tinted by stage from the brand ramp.
	function sankeyDataOf(d: StatisticsPageData) {
		const triples = d.sankeyTriples;
		const topBy = (key: 'actor_type' | 'sector' | 'incident_type', n: number) => {
			const totals = new Map<string, number>();
			for (const r of triples) totals.set(r[key], (totals.get(r[key]) ?? 0) + r.count);
			return new Set(
				[...totals.entries()]
					.sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
					.slice(0, n)
					.map(([k]) => k)
			);
		};
		const actors = topBy('actor_type', 5);
		const sectors = topBy('sector', 6);
		const types = topBy('incident_type', 6);

		const aLabel = (v: string) => `${actorTypeLabel(v, lang)}`;
		const sLabel = (v: string) => sectorLabel(v, lang);
		const tLabel = (v: string) => typeLabel(v, lang);
		const aNode = (v: string) => `actor:${v}`;
		const sNode = (v: string) => `sector:${v}`;
		const tNode = (v: string) => `type:${v}`;

		type SankeyLink = {
			source: string;
			target: string;
			value: number;
			filter: ChartFilterMeta;
			sourceLabel: string;
			targetLabel: string;
		};
		const link1 = new Map<string, SankeyLink>();
		const link2 = new Map<string, SankeyLink>();
		const addLink = (
			map: Map<string, SankeyLink>,
			source: string,
			target: string,
			count: number,
			filter: ChartFilterMeta,
			sourceLabel: string,
			targetLabel: string
		) => {
			const key = `${source}|${target}`;
			const existing = map.get(key);
			if (existing) existing.value += count;
			else map.set(key, { source, target, value: count, filter, sourceLabel, targetLabel });
		};
		for (const r of triples) {
			if (actors.has(r.actor_type) && sectors.has(r.sector))
				addLink(
					link1,
					aNode(r.actor_type),
					sNode(r.sector),
					r.count,
					{ filters: [{ param: 'actor_type', values: [r.actor_type] }, { param: 'sector', values: [r.sector] }] },
					aLabel(r.actor_type),
					sLabel(r.sector)
				);
			if (sectors.has(r.sector) && types.has(r.incident_type))
				addLink(
					link2,
					sNode(r.sector),
					tNode(r.incident_type),
					r.count,
					{ filters: [{ param: 'sector', values: [r.sector] }, { param: 'type', values: [r.incident_type] }] },
					sLabel(r.sector),
					tLabel(r.incident_type)
				);
		}
		const links = [...link1.values(), ...link2.values()];
		const used = new Set<string>();
		for (const l of links) {
			used.add(l.source);
			used.add(l.target);
		}
		const nodeFilters = new Map<string, ChartFilterMeta>();
		const nodeLabels = new Map<string, string>();
		for (const actorType of actors) {
			nodeFilters.set(aNode(actorType), filterFor('actor_type', actorType));
			nodeLabels.set(aNode(actorType), aLabel(actorType));
		}
		for (const sector of sectors) {
			nodeFilters.set(sNode(sector), filterFor('sector', sector));
			nodeLabels.set(sNode(sector), sLabel(sector));
		}
		for (const incidentType of types) {
			nodeFilters.set(tNode(incidentType), filterFor('type', incidentType));
			nodeLabels.set(tNode(incidentType), tLabel(incidentType));
		}
		const colorFor = (name: string) => {
			if (name.startsWith('actor:')) return tokens.ramp[0];
			if (name.startsWith('sector:')) return tokens.ramp[2];
			return tokens.ramp[4];
		};
		const nodes = [...used].map((name) => ({
			name,
			displayName: nodeLabels.get(name) ?? name,
			itemStyle: { color: colorFor(name) },
			// Last-stage labels sit to the node's left, inside the canvas —
			// on the right they clip off the edge on narrow viewports.
			...(name.startsWith('type:') ? { label: { position: 'left' as const } } : {}),
			filter: nodeFilters.get(name)
		}));
		return { nodes, links };
	}

	function evidenceStrengthRowsOf(d: StatisticsPageData): Row[] {
		return [
			{ label: evidenceFilterLabel('with_official_source'), value: d.evidenceStrength.with_official_source, filter: filterFor('evidence', 'with_official_source') },
			{ label: evidenceFilterLabel('strong_evidence_bundle'), value: d.evidenceStrength.strong_evidence_bundle, filter: filterFor('evidence', 'strong_evidence_bundle') },
			{ label: evidenceFilterLabel('two_plus_high_confidence'), value: d.evidenceStrength.two_plus_high_confidence, filter: filterFor('evidence', 'two_plus_high_confidence') },
			{ label: evidenceFilterLabel('actor_claim_no_official'), value: d.evidenceStrength.actor_claim_no_official, filter: filterFor('evidence', 'actor_claim_no_official') }
		];
	}
	function impactRowsOf(d: StatisticsPageData): Row[] {
		return [
			{ label: es ? 'Interrupción de servicio' : 'Service disrupted', value: d.impactSummary.service_disrupted, filter: filterFor('must', 'service_disrupted') },
			{ label: es ? 'Exfiltración reclamada' : 'Exfiltration claimed', value: d.impactSummary.exfiltration_claimed, filter: filterFor('must', 'exfiltration_claimed') },
			{ label: es ? 'Exfiltración confirmada' : 'Exfiltration confirmed', value: d.impactSummary.exfiltration_confirmed, filter: filterFor('must', 'exfiltration_confirmed') },
			{ label: es ? 'Con conteo de registros' : 'With record count', value: d.impactSummary.has_exposed_records, filter: filterFor('must', 'exposed_records') }
		];
	}
	function publicServiceRowsOf(d: StatisticsPageData): Row[] {
		return [
			{
				label: publicServiceLabel('yes'),
				value: d.publicServiceExposure.public_service_incidents,
				filter: filterFor('public_service', 'yes')
			},
			{
				label: publicServiceLabel('no'),
				value: d.publicServiceExposure.other_incidents,
				filter: filterFor('public_service', 'no')
			}
		];
	}

	// ── Chart registry: every expandable chart, keyed, buildable from any
	//    payload (the page's or the modal's range-filtered fetch) ─────────────
	type RankKey =
		| 'types'
		| 'assets'
		| 'tactics'
		| 'affectedScope'
		| 'sectors'
		| 'criticality'
		| 'victims'
		| 'actors'
		| 'motivation'
		| 'attribution'
		| 'attributionBasis'
		| 'sourceMix'
		| 'strength'
		| 'publishers'
		| 'dataTypes'
		| 'impactDimensions'
		| 'impact';
	type BucketKey = 'responseDelay' | 'sourcesPer' | 'lag' | 'exposed';
	type ShareKey = 'evidenceLevels' | 'publicService' | 'response';
	type CanvasKey = 'activity' | 'typesRiver' | 'sankey' | 'reportingBox';
	type EchartKey = RankKey | BucketKey | ShareKey | CanvasKey;
	type MatrixKey = 'sectorType' | 'actorSector' | 'orgType';
	// HTML tables: expandable and linkable, but not rasterized for share images.
	type TableKey = 'techniques';
	type ChartKey = EchartKey | MatrixKey | TableKey;

	// A name printed by the statistics query, matched to its record in the dataset.
	const actorRecords = $derived(new Map((data.visualDataset?.incidents ?? []).flatMap((i) => (i.actor && i.actor_id ? [[i.actor, i.actor_id] as const] : []))));
	const victimRecords = $derived(new Map((data.visualDataset?.incidents ?? []).flatMap((i) => (i.victim && i.victim_id ? [[i.victim, i.victim_id] as const] : []))));
	const actorLogos = $derived(new Map((data.visualDataset?.actors ?? []).map((a) => [a.name, a.logo_path])));
	const recordHref = (base: string, id: string | undefined) => (id ? localizedPath(`${base}/${id}`, lang) : undefined);

	const rankSets: Record<RankKey, (d: StatisticsPageData) => RankRow[]> = {
		types: (d) => d.byAttackType.map((r) => ({ label: labelFor(r.label, 'type'), value: r.count, glyph: r.label, filter: filterFor('type', r.label) })),
		assets: (d) => toFilterRows(d.byPrimaryAsset, 'asset', 'asset'),
		tactics: (d) => toFilterRows(inOrder(d.byAttackTactic, TACTIC_ORDER), 'tactic', 'tactic'),
		affectedScope: (d) => toFilterRows(d.byAffectedScope, 'scope', 'scope'),
		sectors: (d) => toFilterRows(d.bySector, 'sector', 'sector'),
		criticality: (d) => toFilterRows(inOrder(d.byVictimCriticality, CRITICALITY_ORDER), 'criticality', 'criticality'),
		victims: (d) =>
			d.byVictim.map((r) => ({ label: r.label, value: r.count, filter: filterFor('victim', r.label), href: recordHref('/victimas', victimRecords.get(r.label)) })),
		actors: (d) =>
			d.byAttacker.map((r) => ({
				label: r.label,
				value: r.count,
				mark: { name: r.label, logo: actorLogos.get(r.label) },
				filter: filterFor('actor', r.label),
				href: recordHref('/atacantes', actorRecords.get(r.label))
			})),
		motivation: (d) => toFilterRows(d.byActorMotivation, 'motivation', 'motivation'),
		attribution: (d) => toFilterRows(inOrder(d.byAttributionConfidence, CONFIDENCE_ORDER), 'confidence', 'attribution_confidence'),
		attributionBasis: (d) => d.byAttributionBasis.map((r) => ({ label: attributionBasisLabel(r.label), value: r.count })),
		sourceMix: (d) => d.bySourceCategory.map((r) => ({ label: sourceCategoryLabel(r.label), value: r.count, filter: filterFor('source', r.label) })),
		strength: (d) => evidenceStrengthRowsOf(d),
		publishers: (d) => d.topPublishers.map((r) => ({ label: r.label, value: r.count, filter: filterFor('publisher', publisherKey(r.label)) })),
		dataTypes: (d) => toFilterRows(d.exposedDataTypes, 'data_type', 'data_type').map((r) => ({ ...r, label: r.label.charAt(0).toLocaleUpperCase() + r.label.slice(1) })),
		impactDimensions: (d) => toFilterRows(d.impactDimensions, 'impact_dim', 'impact_dim'),
		impact: (d) => impactRowsOf(d)
	};
	// Percentages only where every row counts incidents of the same selection.
	const PER_INCIDENT: readonly RankKey[] = ['types', 'assets', 'sectors', 'criticality', 'affectedScope', 'strength', 'impact', 'impactDimensions'];
	/** Rankings that take the whole width of the sheet, in two columns. */
	const WIDE_RANKS: readonly RankKey[] = ['strength', 'dataTypes'];
	const isRankKey = (key: ChartKey): key is RankKey => key in rankSets;

	const bucketSets: Record<BucketKey, (d: StatisticsPageData) => Row[]> = {
		responseDelay: (d) => responseDelayOf(d).rows,
		sourcesPer: (d) => toFilterRows(d.byEvidenceBucket, 'bucket', 'source_count'),
		lag: (d) => toFilterRows(d.byTimelineLagBucket, 'lag', 'lag'),
		exposed: (d) => toFilterRows(d.exposedRecordBuckets, 'bucket', 'exposed')
	};
	const isBucketKey = (key: ChartKey): key is BucketKey => key in bucketSets;

	const SHARE_INKS = ['full', 'soft', 'open'] as const;
	const shareSets: Record<ShareKey, (d: StatisticsPageData) => ShareRow[]> = {
		// Ordinal A–D scale: keep the evidence order, never rank by count.
		evidenceLevels: (d) =>
			EVIDENCE_LEVELS.map((level) => ({
				label: evidenceLevelLabel(level, lang),
				value: d.byEvidenceLevel.find((r) => r.label === level)?.count ?? 0,
				ink: level,
				filter: filterFor('level', level)
			})),
		publicService: (d) => publicServiceRowsOf(d).map((r, i) => ({ ...r, ink: SHARE_INKS[i] })),
		response: (d) => responseRowsOf(d).map((r, i) => ({ ...r, ink: SHARE_INKS[i] }))
	};
	const isShareKey = (key: ChartKey): key is ShareKey => key in shareSets;

	const canvasBuilders: Record<CanvasKey, (d: StatisticsPageData) => EChartsOption> = {
		activity: (d) =>
			area(d.byMonth.map((p) => ({ label: monthLabel(p.year, p.month, lang), value: p.count, filter: rangeFilter(p.year, p.month) })), tokens, fmt),
		typesRiver: (d) => {
			const r = typesRiverOf(d);
			return themeRiver(r.points, r.categories, tokens, fmt);
		},
		sankey: (d) => {
			const s = sankeyDataOf(d);
			return sankey(s.nodes, s.links, tokens, fmt);
		},
		reportingBox: (d) => {
			const b = reportingBoxOf(d);
			return boxplot(b.categories, b.stats, tokens, fmt, lang);
		}
	};
	const isCanvasKey = (key: ChartKey): key is CanvasKey => key in canvasBuilders;
	/** Every figure as an ECharts option: what the shared image is drawn from. */
	const chartOption = (key: EchartKey, d: StatisticsPageData): EChartsOption => {
		if (isRankKey(key)) return horizontalBar(rankSets[key](d).slice(0, 10), tokens, fmt);
		if (isBucketKey(key)) return horizontalBar(bucketSets[key](d), tokens, fmt);
		if (isShareKey(key)) return key === 'evidenceLevels' ? horizontalBar(shareSets[key](d), tokens, fmt) : donut(shareSets[key](d), tokens, fmt);
		return canvasBuilders[key](d);
	};
	const chartPointFilters = (key: CanvasKey, d: StatisticsPageData) =>
		key === 'typesRiver' ? typesRiverOf(d).filters : undefined;

	const matrixBuilders = {
		// Sectors down the side, incident types across the top.
		sectorType: (d: StatisticsPageData) => buildMatrix(d.sectorTypeMatrix, 'incident_type', 'sector', 'type', 'sector'),
		// Actors down the side (long names fit the wide left column), sectors across.
		actorSector: (d: StatisticsPageData) => buildMatrix(d.actorSectorMatrix, 'sector', 'actor', 'sector', 'generic'),
		// Organization ownership down the side, incident types across the top.
		orgType: (d: StatisticsPageData) => buildMatrix(d.orgTypeMatrix, 'incident_type', 'org_type', 'type', 'org')
	};
	const matrixFor = (key: MatrixKey, d: StatisticsPageData) => matrixBuilders[key](d);
	const MATRIX_KEYS: readonly ChartKey[] = ['sectorType', 'actorSector', 'orgType'];
	const isMatrixKey = (key: ChartKey): key is MatrixKey => MATRIX_KEYS.includes(key);
	const TABLE_KEYS: readonly ChartKey[] = ['techniques'];
	const isEchartKey = (key: ChartKey): key is EchartKey => isRankKey(key) || isBucketKey(key) || isShareKey(key) || isCanvasKey(key);

	// ── Page-level filters: URL-driven so the server load re-filters ─────────
	// Derive active filters from server-parsed `data.filters` so the UI never
	// displays chips for invalid, unnormalized, or duplicate URL parameters that
	// the server ignored.
	const pageFrom = $derived(data.filters?.range?.from === '1970-01-01' ? '' : (data.filters?.range?.from ?? ''));
	const pageTo = $derived(data.filters?.range?.to === '2100-12-31' ? '' : (data.filters?.range?.to ?? ''));
	/** URL parameter → its key in the filters the server parsed. */
	const FILTER_KEYS = {
		type: 'type',
		level: 'level',
		asset: 'asset',
		tactic: 'tactic',
		technique: 'technique',
		scope: 'scope',
		sector: 'sector',
		org: 'org',
		victim: 'victim',
		criticality: 'criticality',
		public_service: 'publicService',
		actor: 'actor',
		actor_type: 'actorType',
		motivation: 'motivation',
		attribution_confidence: 'attributionConfidence',
		source: 'source',
		source_count: 'sourceCount',
		lag: 'lag',
		response: 'response',
		response_delay: 'responseDelay',
		publisher: 'publisher',
		evidence: 'evidence',
		exposed: 'exposed',
		data_type: 'dataType',
		impact_dim: 'impactDim',
		must: 'must'
	} as const satisfies Record<FacetParam, string>;
	const isFacetParam = (name: string): name is FacetParam => name in FILTER_KEYS;
	const facetParams = Object.keys(FILTER_KEYS).filter(isFacetParam);
	const listParam = (name: FacetParam): string[] => data.filters?.[FILTER_KEYS[name]] ?? [];
	const activeFilterCount = $derived(facetParams.reduce((n, name) => n + listParam(name).length, 0) + (pageFrom || pageTo ? 1 : 0));
	let filtersOpen = $state(false);
	const filterOptions = $derived({
		type: asOptions(data.filterOptions.types, (value) => typeLabel(value, lang)),
		level: asOptions(data.filterOptions.evidenceLevels, (value) => labelFor(value, 'level')),
		asset: asOptions(data.filterOptions.assetTypes, (value) => assetTypeLabel(value, lang)),
		tactic: asOptions(data.filterOptions.tactics, (value) => attackTacticLabel(value, lang)),
		// ATT&CK technique names stay in their official English form.
		technique: data.filterOptions.techniques.map((option) => ({
			value: option.value,
			label: `${option.value} · ${option.label}`
		})),
		scope: asOptions(data.filterOptions.affectedScopes, affectedScopeLabel),
		sector: asOptions(data.filterOptions.sectors, (value) => sectorLabel(value, lang)),
		org: asOptions(data.filterOptions.orgTypes, (value) => orgTypeLabel(value, lang)),
		victim: asOptions(data.filterOptions.victims, (value) => value),
		criticality: asOptions(data.filterOptions.criticalities, (value) => criticalityLabel(value, lang)),
		publicService: asOptions(['yes', 'no'], publicServiceLabel),
		actor: asOptions(data.filterOptions.actors, (value) => value),
		actorType: asOptions(data.filterOptions.actorTypes, (value) => actorTypeLabel(value, lang)),
		motivation: asOptions(data.filterOptions.motivations, (value) => motivationLabel(value, lang)),
		attributionConfidence: asOptions(data.filterOptions.attributionConfidences, confidenceLabel),
		source: asOptions(data.filterOptions.sourceCategories, sourceCategoryLabel),
		sourceCount: asOptions(['0', '1', '2_3', '4_5', '6_plus'], (value) => labelFor(value, 'bucket')),
		lag: asOptions(['before_claim', 'same_day', '1_7_days', '8_30_days', '31_plus_days'], (value) => labelFor(value, 'lag')),
		response: asOptions(['responded', 'no_response', 'unknown'], responseStatusLabel),
		responseDelay: asOptions(['same_day', '1_7_days', '8_30_days', '31_plus_days'], (value) => labelFor(value, 'lag')),
		evidence: asOptions(
			['with_official_source', 'strong_evidence_bundle', 'two_plus_high_confidence', 'actor_claim_no_official'],
			evidenceFilterLabel
		),
		exposed: asOptions(['under_100k', '100k_1m', '1m_10m', '10m_plus'], (value) => labelFor(value, 'bucket')),
		impactDim: asOptions(
			['confidentiality', 'integrity', 'availability', 'data', 'people', 'systems', 'money', 'service_availability'],
			impactDimensionLabel
		),
		must: asOptions(
			[
				'official_response',
				'official_source',
				'archived_source',
				'high_confidence_source',
				'two_plus_sources',
				'service_disrupted',
				'exfiltration_claimed',
				'exfiltration_confirmed',
				'exposed_records'
			],
			requirementLabel
		)
	});
	function optionLabel(options: FacetOption[], value: string) {
		return options.find((option) => option.value === value)?.label ?? humanize(value);
	}
	function queryParamsFor(from: string, to: string) {
		const params = new URLSearchParams(page.url.searchParams);
		params.set('lang', lang);
		params.delete('chart');
		params.delete('verification');
		if (from) params.set('from', from);
		else params.delete('from');
		if (to) params.set('to', to);
		else params.delete('to');
		return params;
	}
	let sheets = $state<HTMLElement>();
	onNavigate(({ from, to, type }) => {
		const refilters = to?.route.id === from?.route.id && to?.url.searchParams.get('lang') === from?.url.searchParams.get('lang');
		// Going back restores its own scroll position.
		if (sheets && refilters && type !== 'popstate') return holdFrames(sheets);
	});
	function navigateWith(params: URLSearchParams) {
		const qs = params.toString();
		return goto(qs ? `?${qs}` : page.url.pathname, { noScroll: true, keepFocus: true });
	}
	function setPageRange(from: string, to: string) {
		navigateWith(queryParamsFor(from, to));
	}
	function setPageList(name: FacetParam, values: string[]) {
		const params = queryParamsFor(pageFrom, pageTo);
		if (values.length) params.set(name, values.join(','));
		else params.delete(name);
		navigateWith(params);
	}
	function clearPageFilters() {
		const params = new URLSearchParams(page.url.searchParams);
		params.delete('from');
		params.delete('to');
		params.delete('chart');
		params.delete('verification');
		for (const name of facetParams) params.delete(name);
		navigateWith(params);
	}
	function chartFilterFromDatum(datum: unknown): ChartFilterMeta | null {
		if (!datum || typeof datum !== 'object') return null;
		const filter = (datum as { filter?: unknown }).filter;
		if (!filter || typeof filter !== 'object') return null;
		return filter as ChartFilterMeta;
	}
	function applyChartFilters(filter: ChartFilterMeta, from = pageFrom, to = pageTo) {
		const params = queryParamsFor(from, to);
		if (filter.range) {
			params.set('from', filter.range.from);
			params.set('to', filter.range.to);
		}
		for (const item of filter.filters ?? []) {
			if (!isFacetParam(item.param)) continue;
			const values = item.values.map((value) => value.trim()).filter(Boolean);
			if (values.length) params.set(item.param, values.join(','));
			else params.delete(item.param);
		}
		void navigateWith(params).then(() => {
			if (modalOpen) modalOpen = false;
		});
	}
	/** A row stays marked while it is what the page is filtered by. */
	const isOn = (row: Row) => {
		const filters = row.filter?.filters ?? [];
		return (
			filters.length > 0 &&
			filters.every(({ param, values }) => {
				const active = isFacetParam(param) ? listParam(param) : [];
				return active.length === values.length && values.every((v) => active.includes(v));
			})
		);
	};
	function pickRow(row: Row, from = pageFrom, to = pageTo) {
		if (!row.filter) return;
		if (isOn(row)) applyChartFilters({ filters: row.filter.filters?.map((f) => ({ param: f.param, values: [] })) }, from, to);
		else applyChartFilters(row.filter, from, to);
	}
	function applyChartClick(event: EChartClickEvent, from = pageFrom, to = pageTo) {
		const filter = chartFilterFromDatum(event.data);
		if (filter) applyChartFilters(filter, from, to);
	}

	// ── Expanded-chart modal (Dialog ≥md, Drawer below) ───────────────────────
	const isDesktop = new MediaQuery('(min-width: 768px)');
	let modalOpen = $state(false);
	let expanded = $state<ChartKey | null>(null);
	let modalFrom = $state('');
	let modalTo = $state('');
	let modalData = $state<StatisticsPageData | null>(null);
	let modalLoading = $state(false);
	let modalFailed = $state(false);
	let fetchSeq = 0;

	function openExpanded(key: ChartKey) {
		expanded = key;
		modalFrom = pageFrom;
		modalTo = pageTo;
		modalData = null;
		modalLoading = false;
		modalFailed = false;
		fetchSeq++;
		modalOpen = true;
	}

	async function setModalRange(from: string, to: string) {
		modalFrom = from;
		modalTo = to;
		const seq = ++fetchSeq;
		modalFailed = false;
		// The page payload already covers the page's own range: no fetch needed.
		if (from === pageFrom && to === pageTo) {
			modalData = null;
			modalLoading = false;
			return;
		}
		modalLoading = true;
		try {
			const params = queryParamsFor(from, to);
			const qs = params.toString();
			const res = await fetch(qs ? `/estadisticas/datos?${qs}` : '/estadisticas/datos');
			if (!res.ok) throw new Error(`statistics data ${res.status}`);
			const payload = (await res.json()) as StatisticsPageData;
			if (seq === fetchSeq) modalData = payload;
		} catch (err) {
			console.error(err);
			if (seq === fetchSeq) modalFailed = true;
		} finally {
			if (seq === fetchSeq) modalLoading = false;
		}
	}
	// The dataset the expanded chart reads: the modal's own fetch, else the page's.
	const modalSource = $derived(modalData ?? data);
	const refreshing = $derived(navigating.to?.route.id === '/estadisticas');
	const visual = $derived(data.visualDataset?.incidents.length ? data.visualDataset : null);

	// ── Share: deep link (?chart=…&from=…&to=…) + branded image card. The same
	//    handlers serve every figure header (page range) and the modal (its own
	//    range) — each chart's ShareMenu closes over its key and range. ───────
	const isChartKey = (k: string | null): k is ChartKey =>
		!!k && k in chartTitles;
	function shareUrlFor(key: ChartKey, from: string, to: string) {
		const params = queryParamsFor(from, to);
		params.set('chart', key);
		return `${page.url.origin}/estadisticas?${params}`;
	}
	async function copyLinkFor(key: ChartKey, from: string, to: string) {
		await navigator.clipboard.writeText(shareUrlFor(key, from, to));
	}
	/** Drawn off screen at the card's own size, so a phone shares the same image as a desktop. */
	async function chartImage(key: EchartKey, d: StatisticsPageData) {
		const echarts = await import('echarts');
		const inst = echarts.init(document.createElement('div'), null, { width: 1104, height: 370, locale: es ? spanishLocale : 'EN' });
		try {
			inst.setOption({ ...chartOption(key, d), animation: false });
			return inst.getDataURL({ pixelRatio: 2 });
		} finally {
			inst.dispose();
		}
	}
	async function copyImageFor(key: EchartKey, d: StatisticsPageData, from: string, to: string) {
		const title = chartTitles[key];
		const rangeLabel = rangeLabelOf(from, to);
		const url = shareUrlFor(key, from, to);
		const blob = await composeShareImage({
			chartDataUrl: await chartImage(key, d),
			title,
			rangeLabel,
			footnote: es
				? `${title}. Incidentes de ciberseguridad en Venezuela (${rangeLabel.toLowerCase()}). Escanea el código para abrir este gráfico con sus filtros.`
				: `${title}. Cybersecurity incidents in Venezuela (${rangeLabel.toLowerCase()}). Scan the code to open this chart with its filters.`,
			url,
			tokens: {
				background: getComputedStyle(document.documentElement).getPropertyValue('--background').trim(),
				foreground: tokens.foreground,
				muted: tokens.muted,
				border: tokens.border,
				brand: tokens.brand
			}
		});
		// Clipboard first; if the browser refuses image writes, download instead.
		try {
			await navigator.clipboard.write([new ClipboardItem({ 'image/png': blob })]);
		} catch {
			const a = document.createElement('a');
			a.href = URL.createObjectURL(blob);
			a.download = `registrociberve-${key}.png`;
			a.click();
			URL.revokeObjectURL(a.href);
		}
	}

	// A shared link opens straight into its chart; closing the modal drops the
	// ?chart= param so a refresh doesn't reopen it.
	onMount(() => {
		const key = page.url.searchParams.get('chart');
		if (isChartKey(key)) openExpanded(key);
	});
	let wasOpen = false;
	$effect(() => {
		if (modalOpen) {
			wasOpen = true;
		} else if (wasOpen) {
			wasOpen = false;
			if (page.url.searchParams.has('chart')) {
				const params = new URLSearchParams(page.url.searchParams);
				params.delete('chart');
				const qs = params.toString();
				replaceState(qs ? `?${qs}` : page.url.pathname, {});
			}
		}
	});

	// ── KPI ledger cards: value + sparkline + 30-day delta ───────────────────
	// Exposed records run to the millions, so that card formats compact while the
	// count metrics stay exact.
	const kpiLabels = $derived<Record<KpiMetric, string>>({
		incidents: es ? 'Incidentes' : 'Incidents',
		organizations: es ? 'Organizaciones' : 'Organizations',
		actors: es ? 'Actores' : 'Actors',
		exposed: es ? 'Datos expuestos' : 'Exposed records'
	});
	const kpis = $derived([
		{ key: 'incidents' as const, value: fmt(data.summary.total_incidents), delta: fmt(data.kpiTrends.incidents.delta) },
		{ key: 'organizations' as const, value: fmt(data.summary.total_victims), delta: fmt(data.kpiTrends.organizations.delta) },
		{ key: 'actors' as const, value: fmt(data.summary.total_attackers), delta: fmt(data.kpiTrends.actors.delta) },
		// Most selections carry no usable count of exposed records: leave the figure out rather than print a zero.
		...(totalExposed ? [{ key: 'exposed' as const, value: fmtCompact(totalExposed), delta: fmtCompact(data.kpiTrends.exposed.delta) }] : [])
	]);
	const sparkLabels = (key: KpiMetric) =>
		data.kpiTrends[key].labels?.map((point) => monthLabel(point.year, point.month, lang)) ?? [];
	const sparkFilters = (key: KpiMetric) =>
		data.kpiTrends[key].labels?.map((point) => rangeFilter(point.year, point.month)) ?? [];
	const sparkOpts = $derived<Record<KpiMetric, EChartsOption>>({
		incidents: sparkline(data.kpiTrends.incidents.series, tokens, { labels: sparkLabels('incidents'), metricLabel: kpiLabels.incidents, fmt, filters: sparkFilters('incidents') }),
		organizations: sparkline(data.kpiTrends.organizations.series, tokens, { labels: sparkLabels('organizations'), metricLabel: kpiLabels.organizations, fmt, filters: sparkFilters('organizations') }),
		actors: sparkline(data.kpiTrends.actors.series, tokens, { labels: sparkLabels('actors'), metricLabel: kpiLabels.actors, fmt, filters: sparkFilters('actors') }),
		exposed: sparkline(data.kpiTrends.exposed.series, tokens, { labels: sparkLabels('exposed'), metricLabel: kpiLabels.exposed, fmt: fmtCompact, filters: sparkFilters('exposed') })
	});

	const archivedPct = $derived(
		data.sourceCoverage.total_sources
			? Math.round((data.sourceCoverage.archived / data.sourceCoverage.total_sources) * 100)
			: 0
	);
	const publicServicePct = $derived(
		data.publicServiceExposure.total_incidents
			? Math.round((data.publicServiceExposure.public_service_incidents / data.publicServiceExposure.total_incidents) * 100)
			: 0
	);

	const t = $derived({
		title: es ? 'Estadísticas del registro' : 'Registry statistics',
		lede: es
			? 'Actividad, evidencia e impacto de los incidentes documentados.'
			: 'Activity, evidence, and impact of the documented incidents.',
		clearFilters: es ? 'Limpiar filtros' : 'Clear filters',
		groupIncident: es ? 'Incidente' : 'Incident',
		groupTarget: es ? 'Objetivo' : 'Target',
		groupActor: es ? 'Actor' : 'Actor',
		groupEvidence: es ? 'Evidencia' : 'Evidence',
		groupImpact: es ? 'Impacto y respuesta' : 'Impact and response',
		filters: es ? 'Filtros' : 'Filters',
		period: es ? 'Periodo' : 'Period',
		seeAll: (n: number) => (es ? `Ver las ${n}` : `See all ${n}`),
		seeResults: (n: number) => (es ? `Ver ${fmt(n)} ${n === 1 ? 'incidente' : 'incidentes'}` : `See ${fmt(n)} ${n === 1 ? 'incident' : 'incidents'}`),
		emptyTitle: es ? 'Ningún incidente cumple estos filtros' : 'No incident matches these filters',
		emptyBody: es ? 'Quita alguno de los filtros o amplía el periodo para volver a ver las estadísticas.' : 'Remove one of the filters or widen the period to see the statistics again.',
		noData: es ? 'Ningún incidente de esta selección tiene este dato.' : 'No incident in this selection has this information.',
		loadFailed: es ? 'No se pudieron cargar los datos de este periodo.' : 'The data for this period could not be loaded.',
		retry: es ? 'Reintentar' : 'Try again',
		of: es ? 'de' : 'of',
		added: (n: string) => (es ? `+${n} en 30 días` : `+${n} in 30 days`),
		last12: es ? 'últimos 12 meses' : 'last 12 months',
		sourcesCited: es ? 'Fuentes citadas' : 'Cited sources',
		withArchive: es ? 'con copia archivada' : 'with an archived copy',
		window: (label: string) =>
			label === '30_days'
				? es ? 'incidentes en los últimos 30 días' : 'incidents in the last 30 days'
				: label === '90_days'
					? es ? 'en los últimos 90 días' : 'in the last 90 days'
					: es ? 'en los últimos 12 meses' : 'in the last 12 months',
		mTargets: es ? 'Objetivos' : 'Targets',
		mActors: es ? 'Actores' : 'Actors',
		mImpact: es ? 'Impacto' : 'Impact',
		crossings: es ? 'Cruces' : 'Cross-tabulations',
		exposedEmpty: es
			? 'Ningún incidente de esta selección tiene un recuento de registros expuestos que se pueda sumar.'
			: 'No incident in this selection has an exposed-record count that can be added up.',
		filterType: es ? 'Tipo' : 'Type',
		filterLevel: es ? 'Nivel de evidencia' : 'Evidence level',
		filterAsset: es ? 'Activo afectado' : 'Affected asset',
		filterTactic: es ? 'Táctica ATT&CK' : 'ATT&CK tactic',
		filterTechnique: es ? 'Técnica ATT&CK' : 'ATT&CK technique',
		filterScope: es ? 'Alcance' : 'Scope',
		filterSector: es ? 'Sector' : 'Sector',
		filterOrg: es ? 'Organización' : 'Organization',
		filterVictim: es ? 'Objetivo' : 'Target',
		filterCriticality: es ? 'Criticidad' : 'Criticality',
		filterPublicService: es ? 'Servicio público' : 'Public service',
		filterActor: es ? 'Actor' : 'Actor',
		filterActorType: es ? 'Tipo de actor' : 'Actor type',
		filterMotivation: es ? 'Motivación' : 'Motivation',
		filterAttributionConfidence: es ? 'Confianza atribución' : 'Attribution confidence',
		filterSource: es ? 'Tiene fuente' : 'Has source',
		filterSourceCount: es ? 'Fuentes' : 'Sources',
		filterLag: es ? 'Demora' : 'Delay',
		filterResponse: es ? 'Respuesta' : 'Response',
		filterResponseDelay: es ? 'Demora respuesta' : 'Response delay',
		filterPublisher: es ? 'Publicador' : 'Publisher',
		filterEvidence: es ? 'Evidencia' : 'Evidence',
		filterExposed: es ? 'Registros' : 'Records',
		filterDataType: es ? 'Dato expuesto' : 'Exposed data',
		filterImpactDim: es ? 'Dimensión de impacto' : 'Impact dimension',
		filterMust: es ? 'Debe incluir' : 'Must include',
		mHow: es ? 'Tipos y técnicas' : 'Types and techniques',
		m3: es ? 'Evidencia y fuentes' : 'Evidence and sources',
		expand: es ? 'Expandir gráfico' : 'Expand chart',
		activityChart: es ? 'Actividad mensual' : 'Monthly activity',
		typesTrend: es ? 'Tipos de incidente en el tiempo' : 'Incident types over time',
		flow: es ? 'Del actor al incidente' : 'From actor to incident',
		flowNote: es
			? 'Flujo de tipo de actor a sector afectado y tipo de incidente.'
			: 'Flow from actor type to affected sector and incident type.',
		types: es ? 'Tipos de incidente' : 'Incident types',
		assets: es ? 'Activo afectado principal' : 'Primary affected asset',
		assetsNote: es
			? 'Qué fue afectado o atacado según las fuentes o el resumen del registro; un activo principal por incidente.'
			: 'What was affected or targeted, according to the sources or the registry summary; one primary asset per incident.',
		tactics: es ? 'Tácticas ATT&CK' : 'ATT&CK tactics',
		techniques: es ? 'Técnicas ATT&CK más frecuentes' : 'Most frequent ATT&CK techniques',
		attackCoverage: es ? 'incidentes con al menos una técnica documentada' : 'incidents with at least one documented technique',
		attackNote: es
			? `MITRE ATT&CK Enterprise v${ATTACK_VERSION}. Solo se codifica una técnica cuando una fuente describe el método; el resto no se cuenta como ausencia. Un incidente puede tener técnicas en varias tácticas.`
			: `MITRE ATT&CK Enterprise v${ATTACK_VERSION}. A technique is coded only when a source describes the method; the rest are not counted as absent. One incident can have techniques under several tactics.`,
		techniquesNote: es
			? 'Nombres oficiales de MITRE ATT&CK. El identificador abre la ficha en attack.mitre.org; el nombre filtra el registro.'
			: 'Official MITRE ATT&CK names. The ID opens the entry on attack.mitre.org; the name filters the registry.',
		techniquesEmpty: es ? 'Ningún incidente de esta selección tiene una técnica documentada.' : 'No incident in this selection has a documented technique.',
		opensMitre: es ? 'abre attack.mitre.org' : 'opens attack.mitre.org',
		evidenceLevels: es ? 'Nivel de evidencia' : 'Evidence level',
		affectedScope: es ? 'Alcance afectado' : 'Affected scope',
		sectors: es ? 'Sectores afectados' : 'Affected sectors',
		criticality: es ? 'Criticidad del objetivo' : 'Target criticality',
		publicService: es ? 'Exposición de servicios públicos' : 'Public-service exposure',
		publicServiceNote: es ? 'de los incidentes involucran servicios públicos' : 'of the incidents involve public services',
		victims: es ? 'Organizaciones más afectadas' : 'Most targeted organizations',
		actors: es ? 'Actores más activos' : 'Most active actors',
		motivation: es ? 'Motivación del actor' : 'Actor motivation',
		attribution: es ? 'Confianza de atribución' : 'Attribution confidence',
		attributionBasis: es ? 'Base de la atribución' : 'Attribution basis',
		attributionBasisNote: es
			? 'En qué se apoya la atribución de cada incidente a su actor.'
			: 'What grounds each incident’s attribution to its actor.',
		sourceMix: es ? 'Categorías de fuentes' : 'Source categories',
		sectorType: es ? 'Sector × tipo de incidente' : 'Sector × incident type',
		actorSector: es ? 'Actor × sector' : 'Actor × sector',
		orgType: es ? 'Tipo de organización × incidente' : 'Organization type × incident',
		m5: es ? 'Respuesta y divulgación' : 'Response and disclosure',
		boxNote: es ? 'Mediana, rango intercuartil y extremos, en días.' : 'Median, interquartile range and extremes, in days.',
		reportingDelay: es ? 'Demora hasta divulgación, por tipo' : 'Disclosure delay, by type',
		reportingDelayNote: es
			? 'Días entre la fecha del incidente y su reporte público.'
			: 'Days between the incident date and its public report.',
		response: es ? '¿Respondió la organización?' : 'Did the target respond?',
		respShare: es
			? 'de los incidentes tienen un comunicado oficial de la organización afectada'
			: 'of the incidents have an official statement from the affected organization',
		responseDelayTitle: es ? 'Demora de la respuesta oficial' : 'Official response delay',
		based: es ? 'sobre' : 'based on',
		respCases: es ? 'casos con respuesta fechada' : 'cases with a dated response',
		sourcesPer: es ? 'Fuentes por incidente' : 'Sources per incident',
		avgSources: es ? 'Promedio por incidente' : 'Average per incident',
		max: es ? 'Máximo' : 'Highest',
		strength: es ? 'Fortaleza de la evidencia' : 'Evidence strength',
		strengthNote: es ? 'Incidentes que cumplen cada condición.' : 'Incidents meeting each condition.',
		archived: es ? 'Fuentes archivadas' : 'Archived sources',
		publishers: es ? 'Principales publicadores' : 'Top publishers',
		lag: es ? 'Del reclamo al reporte' : 'Claim to disclosure',
		lagMedian: es ? 'Mediana' : 'Median',
		lagDays: es ? 'días' : 'days',
		lagNote: es ? 'incidentes comparables' : 'comparable incidents',
		impactInd: es ? 'Indicadores de impacto' : 'Impact indicators',
		impactDimensions: es ? 'Dimensiones afectadas' : 'Affected dimensions',
		exposed: es ? 'Registros expuestos' : 'Exposed records',
		totalExposed: es ? 'Total reportado' : 'Total reported',
		dataTypes: es ? 'Tipos de datos expuestos' : 'Exposed data types'
	});
	type Facet = { param: FacetParam; label: string; options: FacetOption[] };
	const facetGroups = $derived<{ title: string; facets: Facet[] }[]>([
		{
			title: t.groupIncident,
			facets: [
				{ param: 'type', label: t.filterType, options: filterOptions.type },
				{ param: 'level', label: t.filterLevel, options: filterOptions.level },
				{ param: 'asset', label: t.filterAsset, options: filterOptions.asset },
				{ param: 'scope', label: t.filterScope, options: filterOptions.scope },
				{ param: 'tactic', label: t.filterTactic, options: filterOptions.tactic },
				{ param: 'technique', label: t.filterTechnique, options: filterOptions.technique }
			]
		},
		{
			title: t.groupTarget,
			facets: [
				{ param: 'sector', label: t.filterSector, options: filterOptions.sector },
				{ param: 'org', label: t.filterOrg, options: filterOptions.org },
				{ param: 'victim', label: t.filterVictim, options: filterOptions.victim },
				{ param: 'criticality', label: t.filterCriticality, options: filterOptions.criticality },
				{ param: 'public_service', label: t.filterPublicService, options: filterOptions.publicService }
			]
		},
		{
			title: t.groupActor,
			facets: [
				{ param: 'actor', label: t.filterActor, options: filterOptions.actor },
				{ param: 'actor_type', label: t.filterActorType, options: filterOptions.actorType },
				{ param: 'motivation', label: t.filterMotivation, options: filterOptions.motivation },
				{ param: 'attribution_confidence', label: t.filterAttributionConfidence, options: filterOptions.attributionConfidence }
			]
		},
		{
			title: t.groupEvidence,
			facets: [
				{ param: 'source', label: t.filterSource, options: filterOptions.source },
				{ param: 'source_count', label: t.filterSourceCount, options: filterOptions.sourceCount },
				{ param: 'evidence', label: t.filterEvidence, options: filterOptions.evidence },
				{ param: 'must', label: t.filterMust, options: filterOptions.must }
			]
		},
		{
			title: t.groupImpact,
			facets: [
				{ param: 'impact_dim', label: t.filterImpactDim, options: filterOptions.impactDim },
				{ param: 'exposed', label: t.filterExposed, options: filterOptions.exposed },
				{ param: 'lag', label: t.filterLag, options: filterOptions.lag },
				{ param: 'response', label: t.filterResponse, options: filterOptions.response },
				{ param: 'response_delay', label: t.filterResponseDelay, options: filterOptions.responseDelay }
			]
		}
	]);
	const sections = $derived([
		{ id: 'actividad', label: es ? 'Actividad' : 'Activity' },
		{ id: 'tipos', label: t.mHow },
		{ id: 'objetivos', label: t.mTargets },
		{ id: 'actores', label: t.mActors },
		{ id: 'evidencia', label: es ? 'Evidencia' : 'Evidence' },
		{ id: 'impacto', label: t.mImpact },
		{ id: 'respuesta', label: es ? 'Respuesta' : 'Response' }
	]);
	let cross = $state<MatrixKey | 'category'>('sectorType');
	const crossings = $derived([
		{ key: 'sectorType' as const, label: t.sectorType },
		{ key: 'actorSector' as const, label: t.actorSector },
		{ key: 'orgType' as const, label: t.orgType },
		{ key: 'category' as const, label: es ? 'Sector × categoría RSIT' : 'Sector × RSIT category' }
	]);
	/** Filters reached only by picking a row, without a menu of their own. */
	const rowFacets = $derived<Facet[]>([
		{ param: 'publisher', label: t.filterPublisher, options: asOptions(listParam('publisher'), humanize) },
		{
			param: 'data_type',
			label: t.filterDataType,
			options: asOptions(listParam('data_type'), (value) =>
				technicalDescriptorLabel(data.exposedDataTypes.find((row) => row.value === value)?.label ?? value, lang)
			)
		}
	]);
	const chips = $derived([
		...(pageFrom || pageTo ? [{ key: 'range', label: rangeLabelOf(pageFrom, pageTo), remove: () => setPageRange('', '') }] : []),
		...[...facetGroups.flatMap((group) => group.facets), ...rowFacets].flatMap(({ param, label, options }) =>
			listParam(param).map((value) => ({
				key: `${param}:${value}`,
				label: `${label}: ${optionLabel(options, value)}`,
				remove: () => setPageList(param, listParam(param).filter((v) => v !== value))
			}))
		)
	]);

	const chartTitles = $derived<Record<ChartKey, string>>({
		activity: t.activityChart,
		typesRiver: t.typesTrend,
		sankey: t.flow,
		reportingBox: t.reportingDelay,
		response: t.response,
		responseDelay: t.responseDelayTitle,
		types: t.types,
		evidenceLevels: t.evidenceLevels,
		assets: t.assets,
		tactics: t.tactics,
		techniques: t.techniques,
		affectedScope: t.affectedScope,
		sectors: t.sectors,
		criticality: t.criticality,
		publicService: t.publicService,
		victims: t.victims,
		actors: t.actors,
		motivation: t.motivation,
		attribution: t.attribution,
		attributionBasis: t.attributionBasis,
		sourceMix: t.sourceMix,
		sourcesPer: t.sourcesPer,
		strength: t.strength,
		publishers: t.publishers,
		lag: t.lag,
		exposed: t.exposed,
		dataTypes: t.dataTypes,
		impactDimensions: t.impactDimensions,
		impact: t.impactInd,
		sectorType: t.sectorType,
		actorSector: t.actorSector,
		orgType: t.orgType
	});

	const dfShort = $derived(
		new Intl.DateTimeFormat(es ? 'es-VE' : 'en-US', { day: 'numeric', month: 'short', year: 'numeric' })
	);
	function rangeLabelOf(from: string, to: string) {
		const day = (s: string) => dfShort.format(new Date(`${s}T00:00:00`));
		if (from && to) return `${day(from)} – ${day(to)}`;
		if (from) return `${es ? 'Desde' : 'From'} ${day(from)}`;
		if (to) return `${es ? 'Hasta' : 'Until'} ${day(to)}`;
		return es ? 'Todo el registro' : 'All time';
	}

	// ── SEO: a shared chart link carries its own title/description/OG tags,
	//    rendered server-side so previews unfurl with the chart's identity ────
	const sharedKey = $derived.by(() => {
		const k = page.url.searchParams.get('chart');
		return isChartKey(k) ? k : null;
	});
	const headTitle = $derived(
		sharedKey ? `${chartTitles[sharedKey]} | ${t.title} | RegistroCiberVE` : `${t.title} | RegistroCiberVE`
	);
	const headDescription = $derived(
		sharedKey
			? es
				? `${chartTitles[sharedKey]}. ${rangeLabelOf(pageFrom, pageTo)}. Datos del registro de incidentes de ciberseguridad en Venezuela.`
				: `${chartTitles[sharedKey]}. ${rangeLabelOf(pageFrom, pageTo)}. Data from RegistroCiberVE's cybersecurity incident registry.`
			: es
				? 'Estadísticas sobre incidentes, fuentes e impacto en RegistroCiberVE.'
				: 'Statistics on incidents, sources, and impact in RegistroCiberVE.'
	);
	const statsSocialPath = $derived(
		sharedKey ? `${page.url.pathname}${page.url.search}` : '/estadisticas'
	);
	const statsStructuredData = $derived(
		createBreadcrumbJsonLd(page.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: t.title, path: '/estadisticas' }
		])
	);

</script>

<SeoHead
	title={headTitle}
	description={headDescription}
	canonicalPath="/estadisticas"
	socialPath={statsSocialPath}
	locale={localeFor(lang)}
	structuredData={statsStructuredData}
/>

{#snippet actions(key: ChartKey)}
	<ShareMenu
		{lang}
		onCopyLink={() => copyLinkFor(key, pageFrom, pageTo)}
		onCopyImage={isEchartKey(key) ? () => copyImageFor(key, data, pageFrom, pageTo) : undefined}
	/>
	<button type="button" class="figure-action" aria-label="{t.expand}: {chartTitles[key]}" title={t.expand} onclick={() => openExpanded(key)}>
		<Maximize2 class="size-4" aria-hidden="true" />
	</button>
{/snippet}

<!-- One figure on the sheet: title, optional caveat, the figure, optional reading. -->
{#snippet figure(key: ChartKey, note = '', footer?: Snippet)}
	<figure class="min-w-0">
		<figcaption class="mb-4">
			{#snippet own()}{@render actions(key)}{/snippet}
			<FigureHead title={chartTitles[key]} {note} actions={own} />
		</figcaption>
		{@render body(key, data, pageFrom, pageTo, false)}
		{#if footer}<p class="mt-4 text-[13px] leading-relaxed text-pretty text-muted-foreground">{@render footer()}</p>{/if}
	</figure>
{/snippet}

<!-- The figure itself, shared between the page and the expanded view. -->
{#snippet body(key: ChartKey, d: StatisticsPageData, from: string, to: string, whole: boolean)}
	{@const pick = (row: Row) => pickRow(row, from, to)}
	{#if isRankKey(key)}
		<RankBars
			rows={rankSets[key](d)}
			total={PER_INCIDENT.includes(key) ? d.summary.total_incidents : 0}
			limit={whole ? Infinity : 6}
			wide={!whole && WIDE_RANKS.includes(key)}
			{isOn}
			onpick={pick}
			onmore={() => openExpanded(key)}
		/>
	{:else if isBucketKey(key)}
		{@const rows = bucketSets[key](d)}
		{#if rows.length}<Buckets {rows} {isOn} onpick={pick} />{:else}<p class="text-sm leading-relaxed text-muted-foreground">{key === 'exposed' ? t.exposedEmpty : t.noData}</p>{/if}
	{:else if isShareKey(key)}
		<ShareBar rows={shareSets[key](d)} {isOn} onpick={pick} />
	{:else if key === 'reportingBox'}
		<DelayRows rows={delayRowsOf(d)} {isOn} onpick={pick} />
		{#if whole}
			<p class="mt-6 text-[13px] text-muted-foreground">{t.boxNote}</p>
			{@render canvas(key, d, from, to, 'mt-3 h-96')}
		{/if}
	{:else if isMatrixKey(key)}
		<HeatGrid matrix={matrixFor(key, d)} label={chartTitles[key]} onpick={(filter) => applyChartFilters(filter, from, to)} />
	{:else if key === 'techniques'}
		{@render techniqueTable(d, from, to, whole ? Infinity : 8)}
	{:else if key === 'sankey'}
		<!-- Three columns of labels need room: narrow screens scroll it sideways. -->
		<!-- svelte-ignore a11y_no_noninteractive_tabindex -->
		<div class="-mx-1 overflow-x-auto overscroll-x-contain rounded-md px-1 outline-none focus-visible:ring-2 focus-visible:ring-ring" role="region" aria-label={chartTitles[key]} tabindex="0">
			{@render canvas(key, d, from, to, whole ? 'h-[52svh] min-h-80 min-w-[40rem]' : 'h-[26rem] min-w-[40rem] sm:h-[30rem]')}
		</div>
	{:else if isCanvasKey(key)}
		{@render canvas(key, d, from, to, whole ? 'h-[52svh] min-h-72' : 'h-72 sm:h-80')}
	{/if}
{/snippet}

{#snippet canvas(key: CanvasKey, d: StatisticsPageData, from: string, to: string, size: string)}
	<EChart
		{lang}
		label={chartTitles[key]}
		option={canvasBuilders[key](d)}
		class={size}
		pointFilters={chartPointFilters(key, d)}
		onpointclick={(event) => applyChartClick(event, from, to)}
	/>
{/snippet}

{#snippet techniqueTable(d: StatisticsPageData, from: string, to: string, limit: number)}
	{@const techniqueRow = (row: Technique): Row => ({ label: row.attack_name, value: row.count, filter: filterFor('technique', row.attack_id) })}
	{@const steady = steadyTechniques(d.topAttackTechniques, (row) => isOn(techniqueRow(row)))}
	{@const max = Math.max(1, ...steady.full.map((row) => row.count), ...steady.rows.map((row) => row.count))}
	{#if steady.rows.length}
		<ul class="grid gap-x-10 md:grid-cols-2">
			{#each firstRows(steady.rows, limit, (row) => isOn(techniqueRow(row))) as row (row.attack_id)}
				{@const on = isOn(techniqueRow(row))}
				<li class="flex items-center gap-1 border-b border-border">
					<button
						type="button"
						class={['technique', on && 'text-brand', !row.count && 'text-muted-foreground']}
						aria-pressed={on}
						onclick={() => pickRow(techniqueRow(row), from, to)}
					>
						<span class="min-w-0 flex-1 text-[14px] leading-snug">{row.attack_name}</span>
						<span class="dots hidden w-24 sm:block" aria-hidden="true">{#if row.count}<span style="--share: {row.count / max}"></span>{/if}</span>
						<span class="tnum w-8 text-right text-[13px] font-semibold">{fmt(row.count)}</span>
					</button>
					<a
						href={attackTechniqueUrl(row.attack_id)}
						target="_blank"
						rel="noopener noreferrer"
						class="tnum inline-flex min-h-11 w-28 shrink-0 items-center justify-end gap-1.5 rounded-md text-[13px] font-medium text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring"
					>
						{row.attack_id}<ExternalLink class="size-3.5 opacity-70" aria-hidden="true" /><span class="sr-only">({t.opensMitre})</span>
					</a>
				</li>
			{/each}
		</ul>
		{#if steady.rows.length > limit}
			<button type="button" class="tap mt-3 min-h-8 rounded-md text-[13px] font-semibold text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring" onclick={() => openExpanded('techniques')}>
				{t.seeAll(steady.rows.length)}
			</button>
		{/if}
	{:else}
		<p class="text-sm text-muted-foreground">{t.techniquesEmpty}</p>
	{/if}
{/snippet}

{#snippet strong(value: string)}<span class="tnum font-semibold text-foreground">{value}</span>{/snippet}

<main class="bg-background pb-24 text-foreground">
	<PageHeader title={t.title} lead={t.lede} />

	<div class="mt-8 sm:mt-10">
		<SectionBar {sections}>
			<div class="hidden lg:block"><DateRangeFilter from={pageFrom} to={pageTo} {lang} onchange={setPageRange} /></div>
			<button
				type="button"
				class={[
					'tap inline-flex h-9 items-center gap-2 rounded-lg border px-3 text-sm font-medium outline-none transition-colors duration-150 hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring',
					activeFilterCount ? 'border-brand/50 bg-brand/8' : 'border-input'
				]}
				aria-haspopup="dialog"
				onclick={() => (filtersOpen = true)}
			>
				<SlidersHorizontal class="size-4" aria-hidden="true" />
				{t.filters}
				<!-- The slot is always there, so the count never pushes the date range. -->
				<span class={['tnum -mr-1 flex size-5 items-center justify-center rounded-full bg-primary text-[11px] font-semibold text-primary-foreground', !activeFilterCount && 'invisible']}>{activeFilterCount}</span>
			</button>
		</SectionBar>
	</div>

	<div bind:this={sheets} {@attach releaseFrames} class={['mx-auto max-w-6xl px-5 transition-opacity duration-200 sm:px-6', refreshing && 'opacity-50']} aria-busy={refreshing}>
		<div class="min-h-13 pt-4"><FilterChips {chips} onclear={clearPageFilters} /></div>

		{#if data.summary.total_incidents === 0}
			<div class="mt-10">
				<EmptyState title={t.emptyTitle} body={t.emptyBody}>
					<button type="button" class="tap inline-flex h-9 items-center rounded-lg bg-primary px-3.5 text-sm font-semibold text-primary-foreground outline-none transition-transform active:scale-[0.98] focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background" onclick={clearPageFilters}>{t.clearFilters}</button>
				</EmptyState>
			</div>
		{:else}
			<dl class="kpis">
				{#each kpis as kpi (kpi.key)}
					<div>
						<dt class="text-sm font-medium text-muted-foreground">{kpiLabels[kpi.key]}</dt>
						<dd>
							<span class="figure-num block text-[2.25rem] font-bold sm:text-[2.75rem]">{kpi.value}</span>
							<EChart {lang} label="{kpiLabels[kpi.key]}, {t.last12}" option={sparkOpts[kpi.key]} class="mt-3 h-9" onpointclick={applyChartClick} />
							<span class="tnum mt-2 block text-[13px] text-muted-foreground">{t.added(kpi.delta)}</span>
						</dd>
					</div>
				{/each}
				<div>
					<dt class="text-sm font-medium text-muted-foreground">{t.sourcesCited}</dt>
					<dd>
						<span class="figure-num block text-[2.25rem] font-bold sm:text-[2.75rem]">{fmt(data.summary.total_sources)}</span>
						<span class="archived" style="--share: {archivedPct / 100}" aria-hidden="true"></span>
						<span class="tnum mt-2 block text-[13px] text-muted-foreground">{archivedPct}% {t.withArchive}</span>
					</dd>
				</div>
			</dl>

			<div class="mt-10 space-y-20 sm:mt-14 sm:space-y-28">
				<div id="actividad" class="scroll-mt-24">
					{#if visual}
						{#snippet activityActions()}{@render actions('activity')}{/snippet}
						<MonthField incidents={visual.incidents} byMonth={data.byMonth} actions={activityActions} onpick={(from, to) => applyChartFilters({ range: { from, to } })} />
						<p class="mt-4 text-sm text-muted-foreground">
							{#each data.recentWindows as w, i (w.label)}{i ? ', ' : ''}{@render strong(fmt(w.incidents))} {t.window(w.label)}{/each}.
						</p>
					{/if}
					<div class="sheet mt-10">
						<div class="full">{@render figure('typesRiver')}</div>
						{#if visual}
							<div class="full"><WeeklyActivityExplorer incidents={visual.incidents} byType={data.byAttackType} bySector={data.bySector} /></div>
						{/if}
					</div>
				</div>

				<RecordSection id="tipos" title={t.mHow}>
					<div class="sheet">
						<div class="half">{@render figure('types')}</div>
						<div class="half">{@render figure('assets', t.assetsNote)}</div>
						<div class="half">
							{#snippet coverage()}{@render strong(fmt(data.attackCoverage.with_technique))} {t.of} {@render strong(fmt(data.summary.total_incidents))} {t.attackCoverage}. {t.attackNote}{/snippet}
							{@render figure('tactics', '', coverage)}
						</div>
						<div class="half">{@render figure('affectedScope')}</div>
						<div class="full">{@render figure('techniques', t.techniquesNote)}</div>
					</div>
				</RecordSection>

				<RecordSection id="objetivos" title={t.mTargets}>
					<div class="sheet">
						<div class="half">{@render figure('sectors')}</div>
						<div class="half">{@render figure('victims')}</div>
						<div class="half">{@render figure('criticality')}</div>
						<div class="half">
							{#snippet publicShare()}{@render strong(`${publicServicePct}%`)} {t.publicServiceNote}.{/snippet}
							{@render figure('publicService', '', publicShare)}
						</div>
						<div class="full">
							<figure class="min-w-0">
								<figcaption class="mb-5">
									{#snippet crossActions()}{#if cross !== 'category'}{@render actions(cross)}{:else}<span class="h-9 w-18"></span>{/if}{/snippet}
									<FigureHead title={t.crossings} actions={crossActions}>
										<div class="crossings" role="group" aria-label={t.crossings}>
											{#each crossings as option (option.key)}
												<button type="button" aria-pressed={cross === option.key} onclick={() => (cross = option.key)}>{option.label}</button>
											{/each}
										</div>
									</FigureHead>
								</figcaption>
								{#if cross === 'category'}
									{#if visual}<SectorCategoryMatrix incidents={visual.incidents} />{/if}
								{:else}
									{@render body(cross, data, pageFrom, pageTo, false)}
								{/if}
							</figure>
						</div>
					</div>
				</RecordSection>

				<RecordSection id="actores" title={t.mActors}>
					<div class="sheet">
						<div class="half">{@render figure('actors')}</div>
						<div class="half">{@render figure('motivation')}</div>
						{#if visual}
							<div class="full"><ActorSectorOrbit incidents={visual.incidents} actors={visual.actors} /></div>
							<div class="full">
								{#snippet confidenceActions()}{@render actions('attribution')}{/snippet}
								{#snippet basisActions()}{@render actions('attributionBasis')}{/snippet}
								<AttributionCrossHighlight incidents={visual.incidents} {confidenceActions} {basisActions} basisNote={t.attributionBasisNote} />
							</div>
						{/if}
						<div class="full">{@render figure('sankey', t.flowNote)}</div>
					</div>
				</RecordSection>

				<RecordSection id="evidencia" title={t.m3}>
					<div class="sheet">
						<div class="half">{@render figure('evidenceLevels')}</div>
						<div class="half">
							{#snippet perIncident()}{t.avgSources}: {@render strong(fmt(data.evidencePerIncident.avg))}. {t.max}: {@render strong(String(data.evidencePerIncident.max))}.{/snippet}
							{@render figure('sourcesPer', '', perIncident)}
						</div>
						<div class="full">
							{#snippet archive()}{t.archived}: {@render strong(`${archivedPct}%`)} ({fmt(data.sourceCoverage.archived)} {t.of} {fmt(data.sourceCoverage.total_sources)}).{/snippet}
							{@render figure('strength', t.strengthNote, archive)}
						</div>
						{#if visual}
							<div class="full">
								{#snippet kindActions()}{@render actions('sourceMix')}{/snippet}
								{#snippet publisherActions()}{@render actions('publishers')}{/snippet}
								<SourcesUnitChart
									evidence={visual.evidence}
									publishers={visual.publishers}
									{kindActions}
									{publisherActions}
									onpublisher={(name) => pickRow({ label: name, value: 0, filter: filterFor('publisher', publisherKey(name)) })}
								/>
							</div>
							<div class="full"><CompletenessMatrix incidents={visual.incidents} /></div>
						{/if}
					</div>
				</RecordSection>

				<RecordSection id="impacto" title={t.mImpact}>
					<div class="sheet">
						<div class="half space-y-10">
							{@render figure('impact')}
							{#snippet reported()}{t.totalExposed}: {@render strong(fmt(totalExposed))}.{/snippet}
							{@render figure('exposed', '', totalExposed ? reported : undefined)}
						</div>
						<div class="half">{@render figure('impactDimensions')}</div>
						{#if visual}
							<div class="full"><CiaImpactGrids incidents={visual.incidents} /></div>
							<div class="full"><ServiceImpactBand incidents={visual.incidents} /></div>
						{/if}
						<div class="full">{@render figure('dataTypes')}</div>
					</div>
				</RecordSection>

				<RecordSection id="respuesta" title={t.m5}>
					<div class="sheet">
						<div class="half">
							{#snippet answered()}{@render strong(`${respondedPct}%`)} {t.respShare}.{/snippet}
							{@render figure('response', '', answered)}
						</div>
						<div class="half">
							{#snippet answerDelay()}{t.lagMedian}: {@render strong(`${fmt(responseDelay.median)} ${t.lagDays}`)}, {t.based} {fmt(responseDelay.n)} {t.respCases}.{/snippet}
							{@render figure('responseDelay', '', responseDelay.n ? answerDelay : undefined)}
						</div>
						<div class="full">{@render figure('reportingBox', t.reportingDelayNote)}</div>
						<div class="full">
							{#snippet claimLag()}{t.lagMedian}: {@render strong(`${fmt(data.timelineLag.median_days)} ${t.lagDays}`)}, {t.based} {fmt(data.timelineLag.comparable)} {t.lagNote}.{/snippet}
							{@render figure('lag', '', data.timelineLag.median_days != null ? claimLag : undefined)}
						</div>
					</div>
				</RecordSection>
			</div>
		{/if}
	</div>
</main>

<!-- Every filter in one place; each change applies at once. -->
{#snippet filterPanel()}
	<div class="space-y-6">
		<div class="lg:hidden">
			<h3 class="mb-2.5 text-sm font-semibold text-foreground">{t.period}</h3>
			<DateRangeFilter from={pageFrom} to={pageTo} {lang} onchange={setPageRange} />
		</div>
		{#each facetGroups as group (group.title)}
			<section>
				<h3 class="mb-2.5 text-sm font-semibold text-foreground">{group.title}</h3>
				<div class="flex flex-wrap gap-2">
					{#each group.facets as facet (facet.param)}
						<FilterMenu size="sm" label={facet.label} options={facet.options} selected={listParam(facet.param)} onchange={(values) => setPageList(facet.param, values)} />
					{/each}
				</div>
			</section>
		{/each}
	</div>
{/snippet}
{#snippet filterFooter()}
	<div class="flex items-center justify-between gap-3">
		<button type="button" class="tap h-9 rounded-lg px-2 text-sm font-semibold text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring disabled:invisible" disabled={!activeFilterCount} onclick={clearPageFilters}>{t.clearFilters}</button>
		<button type="button" class="tap h-9 rounded-lg bg-primary px-3.5 text-sm font-semibold text-primary-foreground outline-none transition-transform active:scale-[0.98] focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-popover" aria-live="polite" onclick={() => (filtersOpen = false)}>
			{t.seeResults(data.summary.total_incidents)}
		</button>
	</div>
{/snippet}

<!-- Expanded figure: the same body over the modal's own range. -->
{#snippet expandedBody()}
	{#if expanded}
		{@const key = expanded}
		<div class="flex flex-wrap items-center justify-between gap-2">
			<DateRangeFilter from={modalFrom} to={modalTo} {lang} onchange={setModalRange} />
			<ShareMenu
				{lang}
				onCopyLink={() => copyLinkFor(key, modalFrom, modalTo)}
				onCopyImage={isEchartKey(key) ? () => copyImageFor(key, modalSource, modalFrom, modalTo) : undefined}
			/>
		</div>
		{#if modalFailed}
			<p class="mt-4 flex flex-wrap items-center gap-x-3 rounded-lg bg-muted px-4 py-2 text-sm" role="alert">
				{t.loadFailed}
				<button type="button" class="min-h-9 font-semibold text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring" onclick={() => setModalRange(modalFrom, modalTo)}>{t.retry}</button>
			</p>
		{/if}
		<div {@attach growOnly} class={['mt-5 min-w-0 transition-opacity duration-200', modalLoading && 'opacity-50']} aria-busy={modalLoading}>
			{@render body(key, modalSource, modalFrom, modalTo, true)}
		</div>
	{/if}
{/snippet}

{#if isDesktop.current}
	<Dialog.Root bind:open={modalOpen}>
		<Dialog.Content class={['flex max-h-[88svh] flex-col gap-4', expanded && (isCanvasKey(expanded) || isMatrixKey(expanded) || expanded === 'techniques') ? 'sm:max-w-5xl' : 'sm:max-w-2xl']}>
			<Dialog.Header>
				<Dialog.Title class="pr-8 text-xl font-bold tracking-[-0.025em]">{expanded ? chartTitles[expanded] : ''}</Dialog.Title>
			</Dialog.Header>
			<div class="-mx-3 min-h-0 overflow-y-auto overscroll-contain px-3 py-1">{@render expandedBody()}</div>
		</Dialog.Content>
	</Dialog.Root>
	<Dialog.Root bind:open={filtersOpen}>
		<Dialog.Content class="flex max-h-[88svh] flex-col gap-5 sm:max-w-2xl">
			<Dialog.Header><Dialog.Title class="text-xl font-bold tracking-[-0.025em]">{t.filters}</Dialog.Title></Dialog.Header>
			<div class="-mx-3 min-h-0 overflow-y-auto overscroll-contain px-3 py-1">{@render filterPanel()}</div>
			<div class="border-t border-border pt-4">{@render filterFooter()}</div>
		</Dialog.Content>
	</Dialog.Root>
{:else}
	<Drawer.Root bind:open={modalOpen}>
		<Drawer.Content>
			<Drawer.Header class="text-left!"><Drawer.Title class="text-xl font-bold tracking-[-0.025em]">{expanded ? chartTitles[expanded] : ''}</Drawer.Title></Drawer.Header>
			<div class="min-h-0 overflow-y-auto overscroll-contain px-4 pb-[max(1.5rem,env(safe-area-inset-bottom))]">{@render expandedBody()}</div>
		</Drawer.Content>
	</Drawer.Root>
	<Drawer.Root bind:open={filtersOpen}>
		<Drawer.Content>
			<Drawer.Header class="text-left!"><Drawer.Title class="text-xl font-bold tracking-[-0.025em]">{t.filters}</Drawer.Title></Drawer.Header>
			<div class="min-h-0 overflow-y-auto overscroll-contain px-4 pb-5">{@render filterPanel()}</div>
			<div class="border-t border-border px-4 pt-3 pb-[max(0.75rem,env(safe-area-inset-bottom))]">{@render filterFooter()}</div>
		</Drawer.Content>
	</Drawer.Root>
{/if}

<style>
	/* Figures share one sheet, ruled by hairlines instead of boxed one by one. */
	.sheet {
		display: grid;
		gap: 1px;
		overflow: hidden;
		border: 1px solid var(--border);
		border-radius: 18px;
		background: var(--border);
	}
	.sheet > div {
		min-width: 0;
		background: var(--card);
		padding: 1.5rem 1.125rem 1.75rem;
	}
	/* A figure with nothing to draw leaves no empty panel behind. */
	.sheet > div:not(:has(*)) {
		display: none;
	}
	.figure-action {
		display: flex;
		width: 2.25rem;
		height: 2.25rem;
		align-items: center;
		justify-content: center;
		border-radius: 8px;
		color: var(--muted-foreground);
		outline: none;
		transition:
			background-color 150ms ease,
			color 150ms ease;
	}
	.figure-action:focus-visible,
	.technique:focus-visible,
	.crossings button:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.kpis {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
	}
	.kpis > div {
		min-width: 0;
		padding-block: 1rem;
	}
	.kpis > div:nth-child(odd) {
		padding-right: 1.25rem;
	}
	.kpis > div:nth-child(even) {
		border-left: 1px solid var(--border);
		padding-left: 1.25rem;
	}
	.kpis > div:nth-child(n + 3) {
		border-top: 1px solid var(--border);
	}
	.kpis dt {
		margin-bottom: 0.75rem;
	}
	.archived,
	.dots {
		height: 7px;
		background: radial-gradient(circle closest-side, color-mix(in oklch, var(--foreground) 11%, transparent) 60%, transparent 74%) 0 0 / 7px 7px;
	}
	.archived {
		display: block;
		margin-top: 2.375rem;
		margin-bottom: 0.75rem;
	}
	.archived::before,
	.dots > span {
		display: block;
		width: max(7px, round(down, calc(var(--share) * 100%), 7px));
		height: 7px;
		background: radial-gradient(circle closest-side, var(--brand) 76%, transparent 88%) 0 0 / 7px 7px;
		content: '';
	}
	.technique {
		display: flex;
		min-width: 0;
		min-height: 3rem;
		flex: 1;
		align-items: center;
		gap: 0.75rem;
		border-radius: 8px;
		text-align: left;
		outline: none;
		transition: color 150ms ease;
	}
	.technique[aria-pressed='true'] {
		color: var(--brand);
	}
	.crossings {
		display: flex;
		gap: 0.375rem;
		margin-top: 0.875rem;
		overflow-x: auto;
		padding: 2px;
		scrollbar-width: none;
	}
	.crossings button {
		min-height: 2.25rem;
		flex-shrink: 0;
		border-radius: 999px;
		background: color-mix(in oklch, var(--foreground) 5%, transparent);
		padding-inline: 0.875rem;
		font-size: 13px;
		font-weight: 500;
		outline: none;
		transition:
			background-color 150ms ease,
			color 150ms ease;
	}
	.crossings button[aria-pressed='true'] {
		background: var(--primary);
		font-weight: 600;
		color: var(--primary-foreground);
	}
	@media (hover: hover) and (pointer: fine) {
		.figure-action:hover {
			background: var(--muted);
			color: var(--foreground);
		}
		.technique:hover {
			color: var(--brand);
		}
		.crossings button[aria-pressed='false']:hover {
			background: color-mix(in oklch, var(--brand) 12%, transparent);
		}
	}
	@media (pointer: coarse) {
		.figure-action {
			width: 2.75rem;
			height: 2.75rem;
		}
		.crossings button {
			min-height: 2.75rem;
		}
	}
	@media (min-width: 768px) {
		.sheet {
			grid-template-columns: repeat(2, minmax(0, 1fr));
		}
		.sheet > .full {
			grid-column: 1 / -1;
		}
		.sheet > div {
			padding: 1.875rem 2rem 2.125rem;
		}
	}
	@media (min-width: 640px) {
		.kpis {
			grid-auto-columns: minmax(0, 1fr);
			grid-auto-flow: column;
			grid-template-columns: none;
		}
		.kpis > div:nth-child(n) {
			border-top: 0;
			padding: 0 1.5rem;
		}
		.kpis > div + div {
			border-left: 1px solid var(--border);
		}
		.kpis > div:first-child:nth-child(n) {
			padding-left: 0;
		}
		.kpis > div:last-child:nth-child(n) {
			padding-right: 0;
		}
	}
</style>
