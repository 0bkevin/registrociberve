<script lang="ts">
	import { getContext, onMount } from 'svelte';
	import { MediaQuery } from 'svelte/reactivity';
	import { browser } from '$app/environment';
	import { goto, replaceState } from '$app/navigation';
	import { page } from '$app/state';
	import { ChevronDown, ExternalLink, ListFilter, Maximize2, X } from '@lucide/svelte';
	import type { ECharts, EChartsOption } from 'echarts';

	import {
		actorTypeLabel,
		assetTypeLabel,
		attackTacticLabel,
		criticalityLabel,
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
	import SeoHead from '$lib/components/SeoHead.svelte';
	import DateRangeFilter from './DateRangeFilter.svelte';
	import FacetFilter from './FacetFilter.svelte';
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
	import { createBreadcrumbJsonLd, localeFor } from '$lib/seo';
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
	type FilterChip = { id: string; param: FacetParam; group: string; label: string; value: string };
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

	const toFilterRows = (arr: CountRow[], kind: LabelKind, param: FacetParam, max = 8): Row[] =>
		arr.slice(0, max).map((r) => ({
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
	type Matrix = ReturnType<typeof buildMatrix>;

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
	type EchartKey =
		| 'activity'
		| 'typesRiver'
		| 'sankey'
		| 'reportingBox'
		| 'response'
		| 'responseDelay'
		| 'types'
		| 'evidenceLevels'
		| 'assets'
		| 'tactics'
		| 'affectedScope'
		| 'sectors'
		| 'criticality'
		| 'publicService'
		| 'victims'
		| 'actors'
		| 'motivation'
		| 'attribution'
		| 'attributionBasis'
		| 'sourceMix'
		| 'sourcesPer'
		| 'strength'
		| 'publishers'
		| 'lag'
		| 'exposed'
		| 'dataTypes'
		| 'impactDimensions'
		| 'impact';
	type MatrixKey = 'sectorType' | 'actorSector' | 'orgType';
	// HTML tables: expandable and linkable, but not rasterized for share images.
	type TableKey = 'techniques';
	type ChartKey = EchartKey | MatrixKey | TableKey;

	const chartBuilders: Record<EchartKey, (d: StatisticsPageData) => EChartsOption> = {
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
		},
		response: (d) => donut(responseRowsOf(d), tokens, fmt),
		responseDelay: (d) => horizontalBar(responseDelayOf(d).rows, tokens, fmt),
		types: (d) => horizontalBar(toFilterRows(d.byAttackType, 'type', 'type', 8), tokens, fmt),
		// Ordinal A–D scale: keep the evidence order, never rank by count.
		evidenceLevels: (d) => horizontalBar(toFilterRows(d.byEvidenceLevel, 'level', 'level', 4), tokens, fmt),
		assets: (d) => horizontalBar(toFilterRows(d.byPrimaryAsset, 'asset', 'asset', 12), tokens, fmt),
		tactics: (d) =>
			horizontalBar(toFilterRows(inOrder(d.byAttackTactic, TACTIC_ORDER), 'tactic', 'tactic', 15), tokens, fmt),
		affectedScope: (d) => horizontalBar(toFilterRows(d.byAffectedScope, 'scope', 'scope', 9), tokens, fmt),
		sectors: (d) => horizontalBar(toFilterRows(d.bySector, 'sector', 'sector', 8), tokens, fmt),
		criticality: (d) =>
			horizontalBar(toFilterRows(inOrder(d.byVictimCriticality, CRITICALITY_ORDER), 'criticality', 'criticality', 5), tokens, fmt),
		publicService: (d) => donut(publicServiceRowsOf(d), tokens, fmt),
		victims: (d) => horizontalBar(toFilterRows(d.byVictim, 'generic', 'victim', 10), tokens, fmt),
		actors: (d) => horizontalBar(toFilterRows(d.byAttacker, 'generic', 'actor', 10), tokens, fmt),
		motivation: (d) => horizontalBar(toFilterRows(d.byActorMotivation, 'motivation', 'motivation', 6), tokens, fmt),
		attribution: (d) =>
			horizontalBar(
				toFilterRows(inOrder(d.byAttributionConfidence, CONFIDENCE_ORDER), 'confidence', 'attribution_confidence', 4),
				tokens,
				fmt
			),
		attributionBasis: (d) =>
			horizontalBar(
				d.byAttributionBasis.slice(0, 6).map((r) => ({ label: attributionBasisLabel(r.label), value: r.count })),
				tokens,
				fmt
			),
		sourceMix: (d) =>
			horizontalBar(
				d.bySourceCategory.slice(0, 8).map((r) => ({
					label: sourceCategoryLabel(r.label),
					value: r.count,
					filter: filterFor('source', r.label)
				})),
				tokens,
				fmt
			),
		sourcesPer: (d) => horizontalBar(toFilterRows(d.byEvidenceBucket, 'bucket', 'source_count', 6), tokens, fmt),
		strength: (d) => horizontalBar(evidenceStrengthRowsOf(d), tokens, fmt),
		publishers: (d) =>
			horizontalBar(
				d.topPublishers.slice(0, 8).map((r) => ({ label: r.label, value: r.count, filter: filterFor('publisher', publisherKey(r.label)) })),
				tokens,
				fmt
			),
		lag: (d) => horizontalBar(toFilterRows(d.byTimelineLagBucket, 'lag', 'lag', 5), tokens, fmt),
		exposed: (d) => horizontalBar(toFilterRows(d.exposedRecordBuckets, 'bucket', 'exposed', 5), tokens, fmt),
		dataTypes: (d) => horizontalBar(toFilterRows(d.exposedDataTypes, 'data_type', 'data_type', 8), tokens, fmt),
		impactDimensions: (d) => horizontalBar(toFilterRows(d.impactDimensions, 'impact_dim', 'impact_dim', 8), tokens, fmt),
		impact: (d) => horizontalBar(impactRowsOf(d), tokens, fmt)
	};
	const chartOption = (key: EchartKey, d: StatisticsPageData) => chartBuilders[key](d);
	const chartPointFilters = (key: EchartKey, d: StatisticsPageData) =>
		key === 'typesRiver' ? typesRiverOf(d).filters : undefined;

	const matrixBuilders: Record<MatrixKey, (d: StatisticsPageData) => Matrix> = {
		// Sectors down the side, incident types across the top.
		sectorType: (d) => buildMatrix(d.sectorTypeMatrix, 'incident_type', 'sector', 'type', 'sector'),
		// Actors down the side (long names fit the wide left column), sectors across.
		actorSector: (d) => buildMatrix(d.actorSectorMatrix, 'sector', 'actor', 'sector', 'generic'),
		// Organization ownership down the side, incident types across the top.
		orgType: (d) => buildMatrix(d.orgTypeMatrix, 'incident_type', 'org_type', 'type', 'org')
	};
	const matrixFor = (key: MatrixKey, d: StatisticsPageData) => matrixBuilders[key](d);
	const MATRIX_KEYS: readonly ChartKey[] = ['sectorType', 'actorSector', 'orgType'];
	const isMatrixKey = (key: ChartKey): key is MatrixKey => MATRIX_KEYS.includes(key);
	const TABLE_KEYS: readonly ChartKey[] = ['techniques'];
	const isEchartKey = (key: ChartKey): key is EchartKey => key in chartBuilders;

	// ── Page-level filters: URL-driven so the server load re-filters ─────────
	// Derive active filters from server-parsed `data.filters` so the UI never
	// displays chips for invalid, unnormalized, or duplicate URL parameters that
	// the server ignored.
	const pageFrom = $derived(data.filters?.range?.from === '1970-01-01' ? '' : (data.filters?.range?.from ?? ''));
	const pageTo = $derived(data.filters?.range?.to === '2100-12-31' ? '' : (data.filters?.range?.to ?? ''));
	const facetParams: readonly FacetParam[] = [
		'type',
		'level',
		'asset',
		'tactic',
		'technique',
		'scope',
		'sector',
		'org',
		'victim',
		'criticality',
		'public_service',
		'actor',
		'actor_type',
		'motivation',
		'attribution_confidence',
		'source',
		'source_count',
		'lag',
		'response',
		'response_delay',
		'publisher',
		'evidence',
		'exposed',
		'data_type',
		'impact_dim',
		'must'
	];
	function listParam(name: FacetParam): string[] {
		const f = data.filters;
		if (!f) return [];
		switch (name) {
			case 'type':
				return f.type;
			case 'level':
				return f.level;
			case 'asset':
				return f.asset;
			case 'tactic':
				return f.tactic;
			case 'technique':
				return f.technique;
			case 'scope':
				return f.scope;
			case 'sector':
				return f.sector;
			case 'org':
				return f.org;
			case 'victim':
				return f.victim;
			case 'criticality':
				return f.criticality;
			case 'public_service':
				return f.publicService;
			case 'actor':
				return f.actor;
			case 'actor_type':
				return f.actorType;
			case 'motivation':
				return f.motivation;
			case 'attribution_confidence':
				return f.attributionConfidence;
			case 'source':
				return f.source;
			case 'source_count':
				return f.sourceCount;
			case 'lag':
				return f.lag;
			case 'response':
				return f.response;
			case 'response_delay':
				return f.responseDelay;
			case 'publisher':
				return f.publisher;
			case 'evidence':
				return f.evidence;
			case 'exposed':
				return f.exposed;
			case 'data_type':
				return f.dataType;
			case 'impact_dim':
				return f.impactDim;
			case 'must':
				return f.must;
		}
	}
	const pageTypes = $derived(listParam('type'));
	const pageLevels = $derived(listParam('level'));
	const pageAssets = $derived(listParam('asset'));
	const pageTactics = $derived(listParam('tactic'));
	const pageTechniques = $derived(listParam('technique'));
	const pageScope = $derived(listParam('scope'));
	const pageSectors = $derived(listParam('sector'));
	const pageOrgTypes = $derived(listParam('org'));
	const pageVictims = $derived(listParam('victim'));
	const pageCriticality = $derived(listParam('criticality'));
	const pagePublicService = $derived(listParam('public_service'));
	const pageActors = $derived(listParam('actor'));
	const pageActorTypes = $derived(listParam('actor_type'));
	const pageMotivation = $derived(listParam('motivation'));
	const pageAttributionConfidence = $derived(listParam('attribution_confidence'));
	const pageSources = $derived(listParam('source'));
	const pageSourceCounts = $derived(listParam('source_count'));
	const pageLags = $derived(listParam('lag'));
	const pageResponse = $derived(listParam('response'));
	const pageResponseDelay = $derived(listParam('response_delay'));
	const pagePublishers = $derived(listParam('publisher'));
	const pageEvidence = $derived(listParam('evidence'));
	const pageExposed = $derived(listParam('exposed'));
	const pageDataTypes = $derived(listParam('data_type'));
	const pageImpactDim = $derived(listParam('impact_dim'));
	const pageMust = $derived(listParam('must'));
	const activeFacetCount = $derived(
		pageTypes.length +
			pageLevels.length +
			pageAssets.length +
			pageTactics.length +
			pageTechniques.length +
			pageScope.length +
			pageSectors.length +
			pageOrgTypes.length +
			pageVictims.length +
			pageCriticality.length +
			pagePublicService.length +
			pageActors.length +
			pageActorTypes.length +
			pageMotivation.length +
			pageAttributionConfidence.length +
			pageSources.length +
			pageSourceCounts.length +
			pageLags.length +
			pageResponse.length +
			pageResponseDelay.length +
			pagePublishers.length +
			pageEvidence.length +
			pageExposed.length +
			pageDataTypes.length +
			pageImpactDim.length +
			pageMust.length
	);
	const activeFilterCount = $derived(activeFacetCount + (pageFrom || pageTo ? 1 : 0));
	const hasActiveFilters = $derived(activeFilterCount > 0);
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
	function chipsFor(param: FacetParam, group: string, values: string[], options: FacetOption[]): FilterChip[] {
		return values.map((value) => ({
			id: `${param}:${value}`,
			param,
			group,
			label: optionLabel(options, value),
			value
		}));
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
	function removeFilterChip(chip: FilterChip) {
		setPageList(chip.param, listParam(chip.param).filter((value) => value !== chip.value));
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
			if (!(facetParams as readonly string[]).includes(item.param)) continue;
			const values = item.values.map((value) => value.trim()).filter(Boolean);
			if (values.length) params.set(item.param, values.join(','));
			else params.delete(item.param);
		}
		void navigateWith(params).then(() => {
			if (modalOpen) modalOpen = false;
		});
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
	let modalChart = $state<ECharts>();
	// Page-level chart instances, keyed, so sharing works without opening the modal.
	const pageCharts = $state<Partial<Record<EchartKey, ECharts>>>({});
	let fetchSeq = 0;

	function openExpanded(key: ChartKey) {
		expanded = key;
		modalFrom = pageFrom;
		modalTo = pageTo;
		modalData = null;
		modalLoading = false;
		fetchSeq++;
		modalOpen = true;
	}

	async function setModalRange(from: string, to: string) {
		modalFrom = from;
		modalTo = to;
		const seq = ++fetchSeq;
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
		} finally {
			if (seq === fetchSeq) modalLoading = false;
		}
	}
	// The dataset the expanded chart reads: the modal's own fetch, else the page's.
	const modalSource = $derived(modalData ?? data);

	// ── Share: deep link (?chart=…&from=…&to=…) + branded image card. The same
	//    handlers serve every figure header (page range) and the modal (its own
	//    range) — each chart's ShareMenu closes over its key and range. ───────
	const isChartKey = (k: string | null): k is ChartKey =>
		!!k && (k in chartBuilders || ([...MATRIX_KEYS, ...TABLE_KEYS] as readonly string[]).includes(k));
	function shareUrlFor(key: ChartKey, from: string, to: string) {
		const params = queryParamsFor(from, to);
		params.set('chart', key);
		return `${page.url.origin}/estadisticas?${params}`;
	}
	async function copyLinkFor(key: ChartKey, from: string, to: string) {
		await navigator.clipboard.writeText(shareUrlFor(key, from, to));
	}
	async function copyImageFor(key: EchartKey, inst: ECharts | undefined, from: string, to: string) {
		if (!inst) throw new Error('chart instance not ready');
		const title = chartTitles[key];
		const rangeLabel = rangeLabelOf(from, to);
		const url = shareUrlFor(key, from, to);
		const blob = await composeShareImage({
			chartDataUrl: inst.getDataURL({ pixelRatio: 2 }),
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
	const kpis = $derived<{ key: KpiMetric; label: string; value: string; delta: string }[]>([
		{ key: 'incidents', label: kpiLabels.incidents, value: fmt(data.summary.total_incidents), delta: `+${fmt(data.kpiTrends.incidents.delta)}` },
		{ key: 'organizations', label: kpiLabels.organizations, value: fmt(data.summary.total_victims), delta: `+${fmt(data.kpiTrends.organizations.delta)}` },
		{ key: 'actors', label: kpiLabels.actors, value: fmt(data.summary.total_attackers), delta: `+${fmt(data.kpiTrends.actors.delta)}` },
		{ key: 'exposed', label: kpiLabels.exposed, value: fmtCompact(totalExposed), delta: `+${fmtCompact(data.kpiTrends.exposed.delta)}` }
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
		refineData: es ? 'Refinar datos' : 'Refine data',
		clearFilters: es ? 'Limpiar filtros' : 'Clear filters',
		filterSearch: es ? 'Buscar...' : 'Search...',
		filterEmpty: es ? 'Sin opciones' : 'No options',
		removeFilter: (label: string) => (es ? `Quitar ${label}` : `Remove ${label}`),
		groupIncident: es ? 'Incidente' : 'Incident',
		groupTarget: es ? 'Objetivo y actor' : 'Target and actor',
		groupEvidence: es ? 'Evidencia e impacto' : 'Evidence and impact',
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
		m1: es ? 'Actividad' : 'Activity',
		m2: es ? 'Quién y a quién' : 'Who and whom',
		mHow: es ? 'Activos y técnicas' : 'Assets and techniques',
		m3: es ? 'Evidencia y fuentes' : 'Evidence and sources',
		m4: es ? 'Cronología e impacto' : 'Timeline and impact',
		peak: es ? 'Mes pico' : 'Peak month',
		new30: es ? 'nuevos · 30 d' : 'new · 30d',
		windows: { d30: es ? '30 días' : '30 days', d90: es ? '90 días' : '90 days', y1: es ? '12 meses' : '12 months' },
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
		technique: es ? 'Técnica' : 'Technique',
		incidentsCol: es ? 'Incidentes' : 'Incidents',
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
		publicServiceNote: es ? 'incidentes involucran servicios públicos' : 'incidents involve public services',
		victims: es ? 'Organizaciones más afectadas' : 'Most targeted organizations',
		actors: es ? 'Actores más activos' : 'Most active actors',
		motivation: es ? 'Motivación del actor' : 'Actor motivation',
		attribution: es ? 'Confianza de atribución' : 'Attribution confidence',
		attributionBasis: es ? 'Base de la atribución' : 'Attribution basis',
		attributionBasisNote: es
			? 'En qué se apoya la atribución de cada incidente a su actor.'
			: 'What grounds each incident’s attribution to its actor.',
		sourceMix: es ? 'Categorías de fuentes' : 'Source categories',
		sourceMixNote: es
			? 'Composición de la evidencia: comunicados, medios, reclamos de actores.'
			: 'What the evidence is made of: statements, media, actor claims.',
		sectorType: es ? 'Sector × tipo de incidente' : 'Sector × incident type',
		actorSector: es ? 'Actor × sector' : 'Actor × sector',
		orgType: es ? 'Tipo de organización × incidente' : 'Organization type × incident',
		m5: es ? 'Respuesta y divulgación' : 'Response and disclosure',
		reportingDelay: es ? 'Demora hasta divulgación, por tipo' : 'Disclosure delay, by type',
		reportingDelayNote: es
			? 'Días entre la fecha del incidente y su reporte público (mediana, rango intercuartil).'
			: 'Days between the incident date and its public report (median, interquartile range).',
		response: es ? '¿Respondió la organización?' : 'Did the target respond?',
		responseNote: es
			? 'Incidentes con un comunicado oficial de la organización afectada.'
			: 'Incidents with an official statement from the affected organization.',
		respShare: es ? 'respondieron oficialmente' : 'responded officially',
		responseDelayTitle: es ? 'Demora de la respuesta oficial' : 'Official response delay',
		responseDelayNote: es ? 'Mediana' : 'Median',
		based: es ? 'sobre' : 'based on',
		respCases: es ? 'casos con respuesta fechada' : 'cases with a dated response',
		sourcesPer: es ? 'Fuentes por incidente' : 'Sources per incident',
		avgSources: es ? 'Promedio por incidente' : 'Average per incident',
		max: es ? 'máx.' : 'max',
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
	const selectedFilterChips = $derived.by<FilterChip[]>(() => [
		...chipsFor('type', t.filterType, pageTypes, filterOptions.type),
		...chipsFor('level', t.filterLevel, pageLevels, filterOptions.level),
		...chipsFor('asset', t.filterAsset, pageAssets, filterOptions.asset),
		...chipsFor('tactic', t.filterTactic, pageTactics, filterOptions.tactic),
		...chipsFor('technique', t.filterTechnique, pageTechniques, filterOptions.technique),
		...chipsFor('scope', t.filterScope, pageScope, filterOptions.scope),
		...chipsFor('sector', t.filterSector, pageSectors, filterOptions.sector),
		...chipsFor('org', t.filterOrg, pageOrgTypes, filterOptions.org),
		...chipsFor('victim', t.filterVictim, pageVictims, filterOptions.victim),
		...chipsFor('criticality', t.filterCriticality, pageCriticality, filterOptions.criticality),
		...chipsFor('public_service', t.filterPublicService, pagePublicService, filterOptions.publicService),
		...chipsFor('actor_type', t.filterActorType, pageActorTypes, filterOptions.actorType),
		...chipsFor('motivation', t.filterMotivation, pageMotivation, filterOptions.motivation),
		...chipsFor(
			'attribution_confidence',
			t.filterAttributionConfidence,
			pageAttributionConfidence,
			filterOptions.attributionConfidence
		),
		...chipsFor('actor', t.filterActor, pageActors, filterOptions.actor),
		...chipsFor('source', t.filterSource, pageSources, filterOptions.source),
		...chipsFor('source_count', t.filterSourceCount, pageSourceCounts, filterOptions.sourceCount),
		...chipsFor('lag', t.filterLag, pageLags, filterOptions.lag),
		...chipsFor('response', t.filterResponse, pageResponse, filterOptions.response),
		...chipsFor('response_delay', t.filterResponseDelay, pageResponseDelay, filterOptions.responseDelay),
		...chipsFor('publisher', t.filterPublisher, pagePublishers, asOptions(pagePublishers, humanize)),
		...chipsFor('evidence', t.filterEvidence, pageEvidence, filterOptions.evidence),
		...chipsFor('exposed', t.filterExposed, pageExposed, filterOptions.exposed),
		...chipsFor('data_type', t.filterDataType, pageDataTypes, asOptions(pageDataTypes, (value) =>
			technicalDescriptorLabel(data.exposedDataTypes.find((row) => row.value === value)?.label ?? value, lang)
		)),
		...chipsFor('impact_dim', t.filterImpactDim, pageImpactDim, filterOptions.impactDim),
		...chipsFor('must', t.filterMust, pageMust, filterOptions.must)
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

<!-- A movement marker: wine ordinal · uppercase name · hairline out to the edge. -->
{#snippet marker(ordinal: string, label: string)}
	<div class="mb-8 flex items-center gap-4">
		<span class="tnum text-sm font-bold text-brand">{ordinal}</span>
		<span class="text-[11px] font-semibold tracking-[0.18em] text-muted-foreground uppercase">{label}</span>
		<span class="h-px flex-1 bg-border" aria-hidden="true"></span>
	</div>
{/snippet}

<!-- The expand affordance every figure carries in its title row. -->
{#snippet expandBtn(key: ChartKey)}
	<button
		type="button"
		class="rounded-md p-1 text-muted-foreground transition-colors hover:bg-accent hover:text-accent-foreground"
		aria-label={t.expand}
		title={t.expand}
		onclick={() => openExpanded(key)}
	>
		<Maximize2 class="size-3.5" />
	</button>
{/snippet}

<!-- The per-figure action cluster: one share menu + the expand affordance. -->
{#snippet chartActions(key: ChartKey)}
	<div class="flex items-center gap-0.5">
		<ShareMenu
			{lang}
			onCopyLink={() => copyLinkFor(key, pageFrom, pageTo)}
			onCopyImage={isEchartKey(key) ? () => copyImageFor(key, pageCharts[key], pageFrom, pageTo) : undefined}
		/>
		{@render expandBtn(key)}
	</div>
{/snippet}

<!-- An open chart: a quiet title over the canvas, no card around it. -->
{#snippet chart(key: EchartKey, title: string, h: string)}
	<figure class="min-w-0">
		<figcaption class="mb-3 flex items-center justify-between gap-2">
			<span class="text-sm font-semibold text-foreground">{title}</span>
			{@render chartActions(key)}
		</figcaption>
		<EChart
			{lang}
			option={chartOption(key, data)}
			class={h}
			bind:chart={pageCharts[key]}
			pointFilters={chartPointFilters(key, data)}
			onpointclick={applyChartClick}
		/>
	</figure>
{/snippet}

<!-- The heat cells alone (shared between the page figure and the modal). -->
{#snippet heatCells(mx: Matrix, from: string, to: string)}
	<div class="overflow-x-auto">
		<div
			class="grid min-w-[560px] gap-1 text-xs"
			style="grid-template-columns: 120px repeat({mx.xs.length}, minmax(56px, 1fr))"
		>
			<div></div>
			{#each mx.xs as x (x.raw)}
				<div class="truncate self-end pb-1 text-center font-medium text-muted-foreground">{x.label}</div>
			{/each}
			{#each mx.ys as y, yi (y.raw)}
				<div class="truncate self-center py-1 pr-2 font-medium text-foreground">{y.label}</div>
				{#each mx.cells.filter((c) => c.y === yi) as c (c.x)}
					<button
						type="button"
						class={[
							'tnum flex min-h-9 appearance-none items-center justify-center rounded-md border-0 p-0 transition outline-none focus-visible:ring-2 focus-visible:ring-ring/50 disabled:cursor-default',
							c.value && 'cursor-pointer hover:ring-1 hover:ring-brand/35',
							mx.max && c.value / mx.max > 0.5 ? 'text-primary-foreground' : 'text-foreground'
						]}
						style="--heat: {mx.max ? Math.round((c.value / mx.max) * 100) : 0}%"
						disabled={!c.value || !c.filter}
						aria-label={`${y.label} · ${mx.xs[c.x]?.label}: ${fmt(c.value)}`}
						onclick={() => c.filter && applyChartFilters(c.filter, from, to)}
					>
						{c.value || ''}
					</button>
				{/each}
			{/each}
		</div>
	</div>
{/snippet}

<!-- Top ATT&CK techniques table (shared between the page figure and the modal). -->
{#snippet techniqueTable(d: StatisticsPageData, from: string, to: string)}
	{@const maxCount = d.topAttackTechniques[0]?.count ?? 0}
	{#if d.topAttackTechniques.length === 0}
		<p class="rounded-lg border border-dashed border-border px-4 py-6 text-center text-xs text-muted-foreground">
			{t.techniquesEmpty}
		</p>
	{:else}
		<div class="overflow-x-auto">
			<table class="w-full border-collapse text-left text-xs">
				<thead>
					<tr class="border-b border-border text-[11px] font-semibold tracking-[0.12em] text-muted-foreground uppercase">
						<th class="py-2 pr-3 font-semibold">ID</th>
						<th class="py-2 pr-4 font-semibold">{t.technique}</th>
						<th class="w-28 py-2 text-right font-semibold">{t.incidentsCol}</th>
					</tr>
				</thead>
				<tbody class="divide-y divide-border/70">
					{#each d.topAttackTechniques as row (row.attack_id)}
						{@const pct = maxCount ? Math.max(4, Math.round((row.count / maxCount) * 100)) : 0}
						<tr class="group transition-colors hover:bg-muted/40">
							<td class="py-2 pr-3 whitespace-nowrap">
								<a
									href={attackTechniqueUrl(row.attack_id)}
									target="_blank"
									rel="noopener noreferrer"
									title={`${row.attack_id} (${t.opensMitre})`}
									class="tnum inline-flex items-center gap-1 font-mono text-[11px] font-medium text-brand hover:underline"
								>
									<span>{row.attack_id}</span>
									<ExternalLink class="size-3 shrink-0 opacity-70" />
									<span class="sr-only">({t.opensMitre})</span>
								</a>
							</td>
							<td class="py-2 pr-4">
								<button
									type="button"
									class="cursor-pointer text-left font-medium text-foreground transition-colors hover:text-brand hover:underline"
									onclick={() =>
										applyChartFilters({ filters: [{ param: 'technique', values: [row.attack_id] }] }, from, to)}
								>
									{row.attack_name}
								</button>
							</td>
							<td class="py-2 text-right whitespace-nowrap">
								<div class="flex items-center justify-end gap-2.5">
									<span class="hidden h-1.5 w-16 overflow-hidden rounded-full bg-muted sm:inline-block" aria-hidden="true">
										<span class="block h-full rounded-full bg-brand/75" style="width: {pct}%"></span>
									</span>
									<span class="tnum font-semibold text-foreground">{fmt(row.count)}</span>
								</div>
							</td>
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
	{/if}
{/snippet}

<!-- A heat grid: row labels down the side, column headers across the top, each
     cell tinted from neutral toward brand by its share of the matrix max. -->
{#snippet heatGrid(key: MatrixKey, title: string)}
	<figure class="min-w-0">
		<figcaption class="mb-3 flex items-center justify-between gap-2">
			<span class="text-sm font-semibold text-foreground">{title}</span>
			{@render chartActions(key)}
		</figcaption>
		{@render heatCells(matrixFor(key, data), pageFrom, pageTo)}
	</figure>
{/snippet}

<main class="bg-background text-foreground">
	<div class="mx-auto max-w-6xl px-6 pt-14 pb-20 sm:pt-20">
		<!-- Masthead -->
		<header>
			<h1 class="text-3xl font-semibold tracking-tight text-balance sm:text-4xl">{t.title}</h1>
			<p class="mt-2 max-w-2xl text-sm text-muted-foreground">{t.lede}</p>
		</header>

		<!-- Filter toolbar: date stays visible; advanced facets are progressive. -->
		<div class="mt-8 border-y border-border py-4">
			<div class="flex flex-col gap-3">
				<div class="flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
					<div class="flex flex-wrap items-center gap-2">
						<DateRangeFilter from={pageFrom} to={pageTo} {lang} onchange={setPageRange} />
						<button
							type="button"
							class={[
								'inline-flex h-8 items-center gap-2 rounded-md border px-2.5 text-xs font-medium transition-colors outline-none focus-visible:ring-2 focus-visible:ring-ring/50',
								filtersOpen || activeFacetCount
									? 'border-brand/30 bg-brand/5 text-foreground'
									: 'border-border text-muted-foreground hover:bg-accent hover:text-accent-foreground'
							]}
							aria-expanded={filtersOpen}
							onclick={() => (filtersOpen = !filtersOpen)}
						>
							<ListFilter class={['size-3.5 shrink-0', activeFacetCount && 'text-brand']} />
							<span>{t.refineData}</span>
							{#if activeFacetCount}
								<span class="tnum inline-flex h-5 min-w-5 items-center justify-center rounded-full bg-brand px-1.5 text-[11px] font-semibold text-primary-foreground">
									{activeFacetCount}
								</span>
							{/if}
							<ChevronDown class={['size-3 shrink-0 transition-transform', filtersOpen && 'rotate-180']} />
						</button>
					</div>
					{#if hasActiveFilters}
						<button
							type="button"
							class="inline-flex h-8 items-center gap-1.5 self-start rounded-md px-2 text-xs font-medium text-muted-foreground transition-colors outline-none hover:bg-accent hover:text-accent-foreground focus-visible:ring-2 focus-visible:ring-ring/50 sm:self-auto"
							onclick={clearPageFilters}
						>
							<X class="size-3.5" />
							<span>{t.clearFilters}</span>
						</button>
					{/if}
				</div>

				{#if selectedFilterChips.length}
					<div class="flex flex-wrap items-center gap-1.5">
						{#each selectedFilterChips as chip (chip.id)}
							<button
								type="button"
								class="inline-flex h-7 max-w-full items-center gap-1.5 rounded-full border border-border bg-muted/40 px-2.5 text-xs text-foreground transition-colors outline-none hover:border-brand/30 hover:bg-brand/5 focus-visible:ring-2 focus-visible:ring-ring/50"
								aria-label={t.removeFilter(chip.label)}
								onclick={() => removeFilterChip(chip)}
							>
								<span class="shrink-0 text-muted-foreground">{chip.group}:</span>
								<span class="truncate">{chip.label}</span>
								<X class="size-3 shrink-0 text-muted-foreground" />
							</button>
						{/each}
					</div>
				{/if}

				{#if filtersOpen}
					<div class="grid gap-5 border-t border-border pt-4 md:grid-cols-3">
						<div class="min-w-0">
							<p class="mb-2 text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">
								{t.groupIncident}
							</p>
							<div class="flex flex-col gap-2">
								<FacetFilter
									label={t.filterType}
									options={filterOptions.type}
									selected={pageTypes}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('type', values)}
								/>
								<FacetFilter
									label={t.filterLevel}
									options={filterOptions.level}
									selected={pageLevels}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('level', values)}
								/>
								<FacetFilter
									label={t.filterAsset}
									options={filterOptions.asset}
									selected={pageAssets}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('asset', values)}
								/>
								<FacetFilter
									label={t.filterTactic}
									options={filterOptions.tactic}
									selected={pageTactics}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('tactic', values)}
								/>
								<FacetFilter
									label={t.filterTechnique}
									options={filterOptions.technique}
									selected={pageTechniques}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									searchable
									onchange={(values) => setPageList('technique', values)}
								/>
								<FacetFilter
									label={t.filterScope}
									options={filterOptions.scope}
									selected={pageScope}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('scope', values)}
								/>
							</div>
						</div>

						<div class="min-w-0">
							<p class="mb-2 text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">
								{t.groupTarget}
							</p>
							<div class="flex flex-col gap-2">
								<FacetFilter
									label={t.filterSector}
									options={filterOptions.sector}
									selected={pageSectors}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('sector', values)}
								/>
								<FacetFilter
									label={t.filterOrg}
									options={filterOptions.org}
									selected={pageOrgTypes}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('org', values)}
								/>
								<FacetFilter
									label={t.filterVictim}
									options={filterOptions.victim}
									selected={pageVictims}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									searchable
									onchange={(values) => setPageList('victim', values)}
								/>
								<FacetFilter
									label={t.filterCriticality}
									options={filterOptions.criticality}
									selected={pageCriticality}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('criticality', values)}
								/>
								<FacetFilter
									label={t.filterPublicService}
									options={filterOptions.publicService}
									selected={pagePublicService}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('public_service', values)}
								/>
								<FacetFilter
									label={t.filterActorType}
									options={filterOptions.actorType}
									selected={pageActorTypes}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('actor_type', values)}
								/>
								<FacetFilter
									label={t.filterMotivation}
									options={filterOptions.motivation}
									selected={pageMotivation}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('motivation', values)}
								/>
								<FacetFilter
									label={t.filterAttributionConfidence}
									options={filterOptions.attributionConfidence}
									selected={pageAttributionConfidence}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('attribution_confidence', values)}
								/>
								<FacetFilter
									label={t.filterActor}
									options={filterOptions.actor}
									selected={pageActors}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									searchable
									onchange={(values) => setPageList('actor', values)}
								/>
							</div>
						</div>

						<div class="min-w-0">
							<p class="mb-2 text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">
								{t.groupEvidence}
							</p>
							<div class="flex flex-col gap-2">
								<FacetFilter
									label={t.filterSource}
									options={filterOptions.source}
									selected={pageSources}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('source', values)}
								/>
								<FacetFilter
									label={t.filterImpactDim}
									options={filterOptions.impactDim}
									selected={pageImpactDim}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('impact_dim', values)}
								/>
								<FacetFilter
									label={t.filterMust}
									options={filterOptions.must}
									selected={pageMust}
									clearLabel={t.clearFilters}
									searchPlaceholder={t.filterSearch}
									emptyLabel={t.filterEmpty}
									class="w-full justify-between bg-background"
									onchange={(values) => setPageList('must', values)}
								/>
							</div>
						</div>
					</div>
				{/if}
			</div>
		</div>

		<!-- KPI ledger cards: value + sparkline + 30-day delta, scoped to the range -->
		<dl class="mt-8 grid grid-cols-2 gap-3 sm:grid-cols-4 sm:gap-4">
			{#each kpis as kpi (kpi.key)}
				<div class="rounded-lg border border-border bg-card p-4">
					<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{kpi.label}</dt>
					<dd class="tnum mt-1.5 text-3xl font-semibold text-foreground sm:text-4xl">{kpi.value}</dd>
					<div class="mt-3 grid min-w-0 grid-cols-[minmax(0,1fr)_auto] items-end gap-2">
						<EChart {lang} option={sparkOpts[kpi.key]} class="h-8 min-w-0" onpointclick={applyChartClick} />
						<span class="tnum justify-self-end text-right text-[11px] leading-none whitespace-nowrap text-muted-foreground">{kpi.delta} {t.new30}</span>
					</div>
				</div>
			{/each}
		</dl>

		<!-- 01 · Activity -->
		<section class="mt-16">
			{@render marker('01', t.m1)}
			<div class="grid gap-10 lg:grid-cols-[minmax(0,1fr)_14rem] lg:items-start">
				<div class="min-w-0">
					<div class="mb-3 flex items-center justify-between gap-2">
						<span class="text-sm font-semibold text-foreground">{t.activityChart}</span>
						{@render chartActions('activity')}
					</div>
					<EChart {lang} option={chartOption('activity', data)} class="h-72 sm:h-80" bind:chart={pageCharts.activity} onpointclick={applyChartClick} />
					{#if peakMonth.year}
						<p class="mt-3 text-xs text-muted-foreground">
							{t.peak}: <span class="font-medium text-foreground">{monthLabel(peakMonth.year, peakMonth.month, lang)}</span>, {fmt(peakMonth.count)}.
						</p>
					{/if}
				</div>
				<dl class="grid grid-cols-3 gap-x-6 gap-y-4 lg:grid-cols-1">
					{#each data.recentWindows as w (w.label)}
						<div class="border-t border-border pt-3 lg:border-t-0 lg:border-l lg:pt-0 lg:pl-4">
							<dt class="text-[11px] font-semibold tracking-[0.12em] text-muted-foreground uppercase">
								{w.label === '30_days' ? t.windows.d30 : w.label === '90_days' ? t.windows.d90 : t.windows.y1}
							</dt>
							<dd class="tnum mt-1 text-2xl font-semibold text-foreground">{fmt(w.incidents)}</dd>
						</div>
					{/each}
				</dl>
			</div>
			<div class="mt-12">
				{@render chart('typesRiver', t.typesTrend, 'h-72')}
			</div>
			{#if data.visualDataset && data.visualDataset.incidents.length > 0}
				<div class="mt-12 border-t border-border pt-10">
					<WeeklyActivityExplorer
						incidents={data.visualDataset.incidents}
						byType={data.byAttackType}
						bySector={data.bySector}
					/>
				</div>
			{/if}
		</section>

		<!-- 02 · Who and whom -->
		<section class="mt-16">
			{@render marker('02', t.m2)}
			<div class="grid gap-x-12 gap-y-10 sm:grid-cols-2 lg:grid-cols-3">
				{@render chart('types', t.types, 'h-64')}
				{@render chart('evidenceLevels', t.evidenceLevels, 'h-64')}
				{@render chart('sectors', t.sectors, 'h-64')}
			</div>
			<div class="mt-10 grid gap-x-12 gap-y-10 lg:grid-cols-2">
				{@render chart('victims', t.victims, 'h-72')}
				{@render chart('actors', t.actors, 'h-72')}
			</div>
			<div class="mt-10 grid gap-x-12 gap-y-10 sm:grid-cols-2">
				{@render chart('criticality', t.criticality, 'h-64')}
				<div class="min-w-0">
					{@render chart('publicService', t.publicService, 'h-64')}
					<p class="mt-3 text-xs text-muted-foreground">
						<span class="tnum font-semibold text-foreground">{publicServicePct}%</span> {t.publicServiceNote}
						({fmt(data.publicServiceExposure.public_service_incidents)} / {fmt(data.publicServiceExposure.total_incidents)}).
					</p>
				</div>
				{@render chart('motivation', t.motivation, 'h-64')}
				{@render chart('attribution', t.attribution, 'h-64')}
			</div>
			<div class="mt-12 grid gap-x-12 gap-y-10 lg:grid-cols-2">
				{@render heatGrid('sectorType', t.sectorType)}
				{@render heatGrid('actorSector', t.actorSector)}
			</div>
			<div class="mt-10">
				{@render heatGrid('orgType', t.orgType)}
			</div>
			<figure class="mt-12 min-w-0">
				<figcaption class="flex items-center justify-between gap-2 text-sm font-semibold text-foreground">
					<span>{t.flow}</span>
					{@render chartActions('sankey')}
				</figcaption>
				<p class="mt-1 mb-3 max-w-2xl text-xs text-muted-foreground">{t.flowNote}</p>
				<EChart {lang} option={chartOption('sankey', data)} class="h-96" bind:chart={pageCharts.sankey} onpointclick={applyChartClick} />
			</figure>
			{#if data.visualDataset && data.visualDataset.incidents.length > 0}
				<div class="mt-12 border-t border-border pt-10">
					<ActorSectorOrbit incidents={data.visualDataset.incidents} actors={data.visualDataset.actors} />
				</div>
				<div class="mt-12 border-t border-border pt-10">
					<SectorCategoryMatrix incidents={data.visualDataset.incidents} />
				</div>
			{/if}
		</section>

		<!-- 03 · Assets and techniques -->
		<section class="mt-16">
			{@render marker('03', t.mHow)}
			<div class="grid gap-x-12 gap-y-10 sm:grid-cols-2">
				<div class="min-w-0">
					{@render chart('assets', t.assets, 'h-72')}
					<p class="mt-3 text-xs text-muted-foreground">{t.assetsNote}</p>
				</div>
				<div class="min-w-0">
					{@render chart('tactics', t.tactics, 'h-72')}
					<p class="mt-3 text-xs text-muted-foreground">
						<span class="tnum font-semibold text-foreground">{fmt(data.attackCoverage.with_technique)}</span> /
						<span class="tnum font-semibold text-foreground">{fmt(data.summary.total_incidents)}</span>
						{t.attackCoverage}. {t.attackNote}
					</p>
				</div>
			</div>
			<figure class="mt-10 min-w-0">
				<figcaption class="mb-3 flex items-center justify-between gap-2">
					<span class="text-sm font-semibold text-foreground">{t.techniques}</span>
					{@render chartActions('techniques')}
				</figcaption>
				{@render techniqueTable(data, pageFrom, pageTo)}
				<p class="mt-3 text-xs text-muted-foreground">{t.techniquesNote}</p>
			</figure>
		</section>

		<!-- 04 · Evidence and sources -->
		<section class="mt-16">
			{@render marker('04', t.m3)}
			<div class="grid gap-x-12 gap-y-10 sm:grid-cols-2">
				<div class="min-w-0">
					{@render chart('sourcesPer', t.sourcesPer, 'h-56')}
					<p class="mt-3 text-xs text-muted-foreground">
						{t.avgSources}: <span class="tnum font-semibold text-foreground">{data.evidencePerIncident.avg}</span> · {t.max} <span class="tnum font-semibold text-foreground">{data.evidencePerIncident.max}</span>
					</p>
				</div>
				<div class="min-w-0">
					{@render chart('strength', t.strength, 'h-56')}
					<p class="mt-3 text-xs text-muted-foreground">
						{t.archived}: <span class="tnum font-semibold text-foreground">{archivedPct}%</span> ({fmt(data.sourceCoverage.archived)} / {fmt(data.sourceCoverage.total_sources)}). {t.strengthNote}
					</p>
				</div>
			</div>
			<div class="mt-10 grid gap-x-12 gap-y-10 sm:grid-cols-2">
				<div class="min-w-0">
					{@render chart('sourceMix', t.sourceMix, 'h-56')}
					<p class="mt-3 text-xs text-muted-foreground">{t.sourceMixNote}</p>
				</div>
				<div class="min-w-0">
					{@render chart('attributionBasis', t.attributionBasis, 'h-56')}
					<p class="mt-3 text-xs text-muted-foreground">{t.attributionBasisNote}</p>
				</div>
			</div>
			<div class="mt-10">
				{@render chart('publishers', t.publishers, 'h-64')}
			</div>
			{#if data.visualDataset && data.visualDataset.incidents.length > 0}
				<div class="mt-12 border-t border-border pt-10">
					<SourcesUnitChart
						evidence={data.visualDataset.evidence}
						publishers={data.visualDataset.publishers}
					/>
				</div>
				<div class="mt-12 border-t border-border pt-10">
					<AttributionCrossHighlight incidents={data.visualDataset.incidents} />
				</div>
				<div class="mt-12 border-t border-border pt-10">
					<CompletenessMatrix incidents={data.visualDataset.incidents} />
				</div>
			{/if}
		</section>

		<!-- 05 · Timeline and impact -->
		<section class="mt-16">
			{@render marker('05', t.m4)}
			<div class="grid gap-x-12 gap-y-10 sm:grid-cols-2">
				<figure class="min-w-0">
					<figcaption class="mb-3 flex items-center justify-between gap-2">
						<span class="text-sm font-semibold text-foreground">{t.lag}</span>
						{@render chartActions('lag')}
					</figcaption>
					{#if data.timelineLag.median_days != null}
						<p class="mb-4 text-sm text-muted-foreground">
							{t.lagMedian}: <span class="tnum text-2xl font-semibold text-foreground">{fmt(data.timelineLag.median_days)}</span> {t.lagDays}
							<span class="text-xs">· {fmt(data.timelineLag.comparable)} {t.lagNote}</span>
						</p>
					{/if}
					<EChart {lang} option={chartOption('lag', data)} class="h-44" bind:chart={pageCharts.lag} onpointclick={applyChartClick} />
				</figure>
				{@render chart('affectedScope', t.affectedScope, 'h-56')}
				<div class="min-w-0">
					{@render chart('exposed', t.exposed, 'h-52')}
					<p class="mt-3 text-xs text-muted-foreground">
						{t.totalExposed}: <span class="tnum font-semibold text-foreground">{fmt(totalExposed)}</span> ({fmtCompact(totalExposed)}).
					</p>
				</div>
				{@render chart('impactDimensions', t.impactDimensions, 'h-56')}
				{@render chart('impact', t.impactInd, 'h-56')}
			</div>
			<div class="mt-10">
				{@render chart('dataTypes', t.dataTypes, 'h-64')}
			</div>
			{#if data.visualDataset && data.visualDataset.incidents.length > 0}
				<div class="mt-12 border-t border-border pt-10">
					<CiaImpactGrids incidents={data.visualDataset.incidents} />
				</div>
				<div class="mt-12 border-t border-border pt-10">
					<ServiceImpactBand incidents={data.visualDataset.incidents} />
				</div>
			{/if}
		</section>

		<!-- 06 · Response and disclosure -->
		<section class="mt-16">
			{@render marker('06', t.m5)}
			<figure class="min-w-0">
				<figcaption class="flex items-center justify-between gap-2 text-sm font-semibold text-foreground">
					<span>{t.reportingDelay}</span>
					{@render chartActions('reportingBox')}
				</figcaption>
				<p class="mt-1 mb-3 max-w-2xl text-xs text-muted-foreground">{t.reportingDelayNote}</p>
				<EChart {lang} option={chartOption('reportingBox', data)} class="h-72" bind:chart={pageCharts.reportingBox} onpointclick={applyChartClick} />
			</figure>
			<div class="mt-12 grid gap-x-12 gap-y-10 sm:grid-cols-2">
				<div class="min-w-0">
					{@render chart('response', t.response, 'h-64')}
					<p class="mt-3 text-xs text-muted-foreground">
						<span class="tnum font-semibold text-foreground">{respondedPct}%</span> {t.respShare} ({fmt(data.officialResponse.responded)} / {fmt(data.officialResponse.responded + data.officialResponse.no_response + data.officialResponse.unknown)}). {t.responseNote}
					</p>
				</div>
				<figure class="min-w-0">
					<figcaption class="mb-3 flex items-center justify-between gap-2">
						<span class="text-sm font-semibold text-foreground">{t.responseDelayTitle}</span>
						{@render chartActions('responseDelay')}
					</figcaption>
					<p class="mb-4 text-sm text-muted-foreground">
						{t.responseDelayNote}: <span class="tnum text-2xl font-semibold text-foreground">{fmt(responseDelay.median)}</span> {t.lagDays}
						<span class="text-xs">· {t.based} {fmt(responseDelay.n)} {t.respCases}</span>
					</p>
					<EChart {lang} option={chartOption('responseDelay', data)} class="h-44" bind:chart={pageCharts.responseDelay} onpointclick={applyChartClick} />
				</figure>
			</div>
		</section>
	</div>
</main>

<!-- Expanded chart: the same option builders over the modal's own range. -->
{#snippet expandedBody(chartH: string)}
	<div class="flex flex-wrap items-center justify-between gap-2">
		<DateRangeFilter from={modalFrom} to={modalTo} {lang} onchange={setModalRange} />
		{#if expanded}
			{@const key = expanded}
			<ShareMenu
				{lang}
				class="border border-border p-1.5"
				onCopyLink={() => copyLinkFor(key, modalFrom, modalTo)}
				onCopyImage={isEchartKey(key) ? () => copyImageFor(key, modalChart, modalFrom, modalTo) : undefined}
			/>
		{/if}
	</div>
	<div class={['mt-4 min-w-0 transition-opacity', modalLoading && 'opacity-50']}>
		{#if expanded}
			{@const key = expanded}
			{#if isMatrixKey(key)}
				{@render heatCells(matrixFor(key, modalSource), modalFrom, modalTo)}
			{:else if key === 'techniques'}
				<div class="max-h-[60vh] overflow-y-auto pr-1">
					{@render techniqueTable(modalSource, modalFrom, modalTo)}
				</div>
			{:else}
				<EChart
					{lang}
					option={chartOption(key, modalSource)}
					class={chartH}
					bind:chart={modalChart}
					pointFilters={chartPointFilters(key, modalSource)}
					onpointclick={(event) => applyChartClick(event, modalFrom, modalTo)}
				/>
			{/if}
		{/if}
	</div>
{/snippet}

{#if isDesktop.current}
	<Dialog.Root bind:open={modalOpen}>
		<Dialog.Content class="sm:max-w-5xl">
			<Dialog.Header>
				<Dialog.Title>{expanded ? chartTitles[expanded] : ''}</Dialog.Title>
			</Dialog.Header>
			{@render expandedBody('h-[60vh]')}
		</Dialog.Content>
	</Dialog.Root>
{:else}
	<Drawer.Root bind:open={modalOpen}>
		<Drawer.Content>
			<Drawer.Header class="text-left">
				<Drawer.Title>{expanded ? chartTitles[expanded] : ''}</Drawer.Title>
			</Drawer.Header>
			<div class="overflow-y-auto px-4 pb-6">
				{@render expandedBody('h-[45vh]')}
			</div>
		</Drawer.Content>
	</Drawer.Root>
{/if}

<style>
	/* Heat grid cell tint: brand mixed into muted by the per-cell --heat ratio. */
	[style*='--heat'] {
		background: color-mix(in oklch, var(--brand) var(--heat), var(--muted));
	}
</style>
