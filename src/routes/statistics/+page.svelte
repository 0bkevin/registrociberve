<script lang="ts">
	import { getContext } from 'svelte';
	import { browser } from '$app/environment';
	import type { EChartsOption } from 'echarts';

	import { actorTypeLabel, formatDate, monthLabel, orgTypeLabel, sectorLabel, typeLabel } from '$lib/i18n';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import EChart from '$lib/components/charts/EChart.svelte';
	import { area, donut, horizontalBar, type ChartTokens, type Row } from '$lib/components/charts/statsOptions';

	type CountRow = { label: string; count: number };
	type MonthPoint = { year: number; month: number; count: number };
	type TrendWindow = { label: string; incidents: number };
	type MatrixRow = Record<string, string | number>;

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
		byVictimType: CountRow[];
		bySeverity: CountRow[];
		byIncidentStatus: CountRow[];
		byAttacker: CountRow[];
		byActorType: CountRow[];
		bySourceCategory: CountRow[];
		bySourcePurpose: CountRow[];
		bySourceConfidence: CountRow[];
		topPublishers: CountRow[];
		byEvidenceBucket: CountRow[];
		evidencePerIncident: { avg: string; max: number };
		impactSummary: {
			service_disrupted: number;
			exfiltration_claimed: number;
			exfiltration_confirmed: number;
			has_exposed_records: number;
			total_exposed_records: string;
		};
		exposedRecordBuckets: CountRow[];
		exposedDataTypes: CountRow[];
		affectedSystemTypes: CountRow[];
		sectorTypeMatrix: MatrixRow[];
		topExposedIncidents: {
			id: string;
			title: string;
			victim: string | null;
			exposed_record_count: number;
			date: string | null;
		}[];
	};

	type LabelKind =
		| 'actor_type'
		| 'bucket'
		| 'confidence'
		| 'generic'
		| 'impact'
		| 'org'
		| 'purpose'
		| 'sector'
		| 'source'
		| 'type';

	let { data }: { data: StatisticsPageData } = $props();
	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);

	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));
	const fmt = $derived((n: number | string | null | undefined) => nf.format(Number(n ?? 0)));
	const compactNf = $derived(
		new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US', {
			notation: 'compact',
			maximumFractionDigits: 1
		})
	);
	const fmtCompact = $derived((n: number | string | null | undefined) => compactNf.format(Number(n ?? 0)));

	const totalExposed = $derived(Number(data.impactSummary.total_exposed_records));
	const peakMonth = $derived(
		data.byMonth.reduce((best, p) => (p.count > best.count ? p : best), { year: 0, month: 0, count: 0 })
	);

	// ── Enum → human label (bilingual) ───────────────────────────────────────
	function humanize(value: string | null | undefined) {
		return value?.replaceAll('_', ' ') ?? 'Desconocido';
	}
	function labelFor(value: string | null | undefined, kind: LabelKind = 'generic') {
		const maps: Record<string, Record<string, string>> = {
			source: {
				official_statement: 'Comunicado oficial',
				media_report: 'Reporte de medios',
				threat_actor_claim: 'Reclamo de actor',
				security_research: 'Investigación de seguridad',
				public_record: 'Registro público',
				social_media: 'Red social',
				archive: 'Archivo',
				other: 'Otro',
				unknown: 'Desconocido'
			},
			purpose: {
				primary: 'Primaria',
				corroborating: 'Corroborativa',
				context: 'Contexto',
				contradiction: 'Contradicción',
				attribution: 'Atribución',
				impact: 'Impacto',
				timeline: 'Cronología',
				other: 'Otra',
				unknown: 'Desconocida'
			},
			bucket: {
				'0': '0 fuentes',
				'1': '1 fuente',
				'2_3': '2 a 3 fuentes',
				'4_5': '4 a 5 fuentes',
				'6_plus': '6+ fuentes',
				under_100k: '<100k',
				'100k_1m': '100k a 1M',
				'1m_10m': '1M a 10M',
				'10m_plus': '10M+'
			},
			confidence: { high: 'Alta', medium: 'Media', low: 'Baja', unknown: 'Desconocida' },
			impact: {
				critical: 'Crítico',
				high: 'Alto',
				medium: 'Medio',
				low: 'Bajo',
				unknown: 'Desconocido'
			}
		};
		const raw = value ?? 'unknown';
		if (kind === 'sector') return sectorLabel(raw, lang);
		if (kind === 'type') return typeLabel(raw, lang);
		if (kind === 'actor_type') return actorTypeLabel(raw, lang);
		if (kind === 'org') return orgTypeLabel(raw, lang);
		if (maps[kind]) return maps[kind][raw] ?? humanize(raw);
		return humanize(raw);
	}

	const toRows = (arr: CountRow[], kind: LabelKind, max = 8): Row[] =>
		arr.slice(0, max).map((r) => ({ label: labelFor(r.label, kind), value: r.count }));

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
			'oklch(0.4 0.13 16)',
			'oklch(0.52 0.105 18)',
			'oklch(0.64 0.075 20)',
			'oklch(0.55 0.012 20)',
			'oklch(0.76 0.008 20)'
		],
		font: "'Inter Variable', sans-serif"
	};
	const tokens = $derived.by<ChartTokens>(() => {
		void ui.theme;
		if (!browser) return FALLBACK;
		const cs = getComputedStyle(document.documentElement);
		// ECharts can't interpolate oklch() (heatmap visualMap goes black), so
		// resolve each token to an rgb string the canvas + ECharts both understand.
		const probe = document.createElement('span');
		probe.style.display = 'none';
		document.body.appendChild(probe);
		const v = (name: string, fb: string) => {
			const raw = cs.getPropertyValue(name).trim();
			if (!raw) return fb;
			probe.style.color = '';
			probe.style.color = raw;
			return getComputedStyle(probe).color || fb;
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
				v('--chart-5', FALLBACK.ramp[4])
			],
			font: FALLBACK.font
		};
		probe.remove();
		return out;
	});

	// ── Matrix (indexed) for the heatmap ─────────────────────────────────────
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
	const sectorTypeMx = $derived.by(() => {
		const xs = topValues(data.sectorTypeMatrix, 'incident_type', 7);
		const ys = topValues(data.sectorTypeMatrix, 'sector', 8);
		const lookup = new Map<string, number>();
		let max = 0;
		for (const row of data.sectorTypeMatrix) {
			const x = String(row.incident_type ?? 'unknown');
			const y = String(row.sector ?? 'unknown');
			if (!xs.includes(x) || !ys.includes(y)) continue;
			const c = Number(row.count ?? 0);
			lookup.set(`${x}|${y}`, c);
			if (c > max) max = c;
		}
		const cells = ys.flatMap((y, yi) =>
			xs.map((x, xi) => ({ x: xi, y: yi, value: lookup.get(`${x}|${y}`) ?? 0 }))
		);
		return { xs: xs.map((x) => labelFor(x, 'type')), ys: ys.map((y) => labelFor(y, 'sector')), cells, max };
	});

	// ── Chart options (re-derive when tokens/lang change) ─────────────────────
	const kpis = $derived([
		{ label: lang === 'es' ? 'Incidentes' : 'Incidents', value: fmt(data.summary.total_incidents) },
		{ label: lang === 'es' ? 'Organizaciones' : 'Organizations', value: fmt(data.summary.total_victims) },
		{ label: lang === 'es' ? 'Actores' : 'Actors', value: fmt(data.summary.total_attackers) },
		{ label: lang === 'es' ? 'Fuentes' : 'Sources', value: fmt(data.summary.total_sources) }
	]);

	const activityOpt = $derived(
		area(
			data.byMonth.map((p) => ({ label: monthLabel(p.year, p.month, lang), value: p.count })),
			tokens,
			fmt
		)
	);
	const typesOpt = $derived(horizontalBar(toRows(data.byAttackType, 'type', 8), tokens, fmt));
	const sectorsOpt = $derived(horizontalBar(toRows(data.bySector, 'sector', 8), tokens, fmt));
	const actorsOpt = $derived(horizontalBar(toRows(data.byAttacker, 'generic', 10), tokens, fmt));
	const orgOpt = $derived(donut(toRows(data.byVictimType, 'org', 6), tokens, fmt));
	const actorTypeOpt = $derived(donut(toRows(data.byActorType, 'actor_type', 6), tokens, fmt));
	const sourcesPerOpt = $derived(horizontalBar(toRows(data.byEvidenceBucket, 'bucket', 6), tokens, fmt));
	const sourceCatOpt = $derived(horizontalBar(toRows(data.bySourceCategory, 'source', 8), tokens, fmt));
	const purposeOpt = $derived(horizontalBar(toRows(data.bySourcePurpose, 'purpose', 7), tokens, fmt));
	const confidenceOpt = $derived(donut(toRows(data.bySourceConfidence, 'confidence', 4), tokens, fmt));
	const publishersOpt = $derived(horizontalBar(toRows(data.topPublishers, 'generic', 10), tokens, fmt));

	const impactRows = $derived<Row[]>([
		{ label: lang === 'es' ? 'Interrupción de servicio' : 'Service disrupted', value: data.impactSummary.service_disrupted },
		{ label: lang === 'es' ? 'Exfiltración reclamada' : 'Exfiltration claimed', value: data.impactSummary.exfiltration_claimed },
		{ label: lang === 'es' ? 'Exfiltración confirmada' : 'Exfiltration confirmed', value: data.impactSummary.exfiltration_confirmed },
		{ label: lang === 'es' ? 'Con conteo de registros' : 'With record count', value: data.impactSummary.has_exposed_records }
	]);
	const impactOpt = $derived(horizontalBar(impactRows, tokens, fmt));
	const severityOpt = $derived(donut(toRows(data.bySeverity, 'impact', 6), tokens, fmt));
	const exposedOpt = $derived(horizontalBar(toRows(data.exposedRecordBuckets, 'bucket', 5), tokens, fmt));
	const dataTypesOpt = $derived(horizontalBar(toRows(data.exposedDataTypes, 'generic', 8), tokens, fmt));
	const systemsOpt = $derived(horizontalBar(toRows(data.affectedSystemTypes, 'generic', 8), tokens, fmt));

	const t = $derived({
		title: lang === 'es' ? 'Estadísticas del registro' : 'Registry statistics',
		lede:
			lang === 'es'
				? 'Actividad, actores, evidencia e impacto de los incidentes documentados.'
				: 'Activity, actors, evidence, and impact of the documented incidents.',
		m1: lang === 'es' ? 'Actividad' : 'Activity',
		m2: lang === 'es' ? 'Quién y a quién' : 'Who and whom',
		m3: lang === 'es' ? 'Evidencia y fuentes' : 'Evidence and sources',
		m4: lang === 'es' ? 'Impacto' : 'Impact',
		peak: lang === 'es' ? 'Mes pico' : 'Peak month',
		windows: { d30: lang === 'es' ? '30 días' : '30 days', d90: lang === 'es' ? '90 días' : '90 days', y1: lang === 'es' ? '12 meses' : '12 months' },
		types: lang === 'es' ? 'Tipos de incidente' : 'Incident types',
		sectors: lang === 'es' ? 'Sectores afectados' : 'Affected sectors',
		actors: lang === 'es' ? 'Actores más activos' : 'Most active actors',
		orgType: lang === 'es' ? 'Tipo de organización' : 'Organization type',
		actorType: lang === 'es' ? 'Tipo de actor' : 'Actor type',
		sectorType: lang === 'es' ? 'Sector × tipo de incidente' : 'Sector × incident type',
		sourcesPer: lang === 'es' ? 'Fuentes por incidente' : 'Sources per incident',
		sourceCat: lang === 'es' ? 'Categoría de fuente' : 'Source category',
		purpose: lang === 'es' ? 'Propósito de evidencia' : 'Evidence purpose',
		confidence: lang === 'es' ? 'Confianza de fuentes' : 'Source confidence',
		publishers: lang === 'es' ? 'Top publicadores' : 'Top publishers',
		avgSources: lang === 'es' ? 'Promedio por incidente' : 'Average per incident',
		impactInd: lang === 'es' ? 'Indicadores de impacto' : 'Impact indicators',
		severity: lang === 'es' ? 'Nivel de impacto' : 'Impact level',
		exposed: lang === 'es' ? 'Registros expuestos' : 'Exposed records',
		totalExposed: lang === 'es' ? 'Total reportado' : 'Total reported',
		dataTypes: lang === 'es' ? 'Tipos de datos expuestos' : 'Exposed data types',
		systems: lang === 'es' ? 'Sistemas afectados' : 'Affected systems',
		topExposed: lang === 'es' ? 'Mayores exposiciones de datos' : 'Largest data exposures',
		colIncident: lang === 'es' ? 'Incidente' : 'Incident',
		colVictim: lang === 'es' ? 'Víctima' : 'Victim',
		colDate: lang === 'es' ? 'Fecha' : 'Date',
		colRecords: lang === 'es' ? 'Registros' : 'Records'
	});
</script>

<svelte:head>
	<title>{t.title} | RegistroCiberVE</title>
	<meta
		name="description"
		content="Panel estadístico de incidentes, actores, evidencia e impacto del registro RegistroCiberVE."
	/>
</svelte:head>

<!-- A movement marker: wine ordinal · uppercase name · hairline out to the edge. -->
{#snippet marker(ordinal: string, label: string)}
	<div class="mb-8 flex items-center gap-4">
		<span class="tnum text-sm font-bold text-brand">{ordinal}</span>
		<span class="text-[11px] font-semibold tracking-[0.18em] text-muted-foreground uppercase">{label}</span>
		<span class="h-px flex-1 bg-border" aria-hidden="true"></span>
	</div>
{/snippet}

<!-- An open chart: a quiet title over the canvas, no card around it. -->
{#snippet chart(title: string, option: EChartsOption, h: string)}
	<figure class="min-w-0">
		<figcaption class="mb-3 text-sm font-semibold text-foreground">{title}</figcaption>
		<EChart {option} class={h} />
	</figure>
{/snippet}

<main class="bg-background text-foreground">
	<div class="mx-auto max-w-6xl px-6 pt-14 pb-20 sm:pt-20">
		<!-- Masthead -->
		<header>
			<h1 class="text-3xl font-semibold tracking-tight text-balance sm:text-4xl">{t.title}</h1>
			<p class="mt-2 max-w-2xl text-sm text-muted-foreground">{t.lede}</p>
		</header>

		<!-- KPI row, open and hairline-divided -->
		<dl class="mt-8 grid grid-cols-2 gap-x-8 gap-y-6 border-y border-border py-6 sm:grid-cols-4 sm:divide-x sm:divide-border">
			{#each kpis as kpi (kpi.label)}
				<div class="sm:px-6 sm:first:pl-0">
					<dt class="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground uppercase">{kpi.label}</dt>
					<dd class="tnum mt-2 text-4xl font-semibold text-foreground">{kpi.value}</dd>
				</div>
			{/each}
		</dl>

		<!-- 01 · Activity -->
		<section class="mt-16">
			{@render marker('01', t.m1)}
			<div class="grid gap-10 lg:grid-cols-[minmax(0,1fr)_14rem] lg:items-start">
				<div class="min-w-0">
					<EChart option={activityOpt} class="h-72 sm:h-80" />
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
		</section>

		<!-- 02 · Who and whom -->
		<section class="mt-16">
			{@render marker('02', t.m2)}
			<div class="grid gap-x-12 gap-y-10 sm:grid-cols-2">
				{@render chart(t.types, typesOpt, 'h-64')}
				{@render chart(t.sectors, sectorsOpt, 'h-64')}
				{@render chart(t.actors, actorsOpt, 'h-72')}
				{@render chart(t.orgType, orgOpt, 'h-72')}
			</div>
			<div class="mt-10 grid gap-x-12 gap-y-10 sm:grid-cols-2">
				{@render chart(t.actorType, actorTypeOpt, 'h-72')}
				<figure class="min-w-0">
					<figcaption class="mb-3 text-sm font-semibold text-foreground">{t.sectorType}</figcaption>
					<div class="overflow-x-auto">
						<div
							class="grid min-w-[560px] gap-1 text-xs"
							style="grid-template-columns: 120px repeat({sectorTypeMx.xs.length}, minmax(56px, 1fr))"
						>
							<div></div>
							{#each sectorTypeMx.xs as x (x)}
								<div class="truncate self-end pb-1 text-center font-medium text-muted-foreground">{x}</div>
							{/each}
							{#each sectorTypeMx.ys as y, yi (y)}
								<div class="truncate self-center py-1 pr-2 font-medium text-foreground">{y}</div>
								{#each sectorTypeMx.cells.filter((c) => c.y === yi) as c (c.x)}
									<div
										class={[
											'tnum flex min-h-9 items-center justify-center rounded-md',
											sectorTypeMx.max && c.value / sectorTypeMx.max > 0.5
												? 'text-primary-foreground'
												: 'text-foreground'
										]}
										style="--heat: {sectorTypeMx.max ? Math.round((c.value / sectorTypeMx.max) * 100) : 0}%"
									>
										{c.value || ''}
									</div>
								{/each}
							{/each}
						</div>
					</div>
				</figure>
			</div>
		</section>

		<!-- 03 · Evidence and sources -->
		<section class="mt-16">
			{@render marker('03', t.m3)}
			<div class="grid gap-x-12 gap-y-10 sm:grid-cols-2">
				<div class="min-w-0">
					{@render chart(t.sourcesPer, sourcesPerOpt, 'h-56')}
					<p class="mt-3 text-xs text-muted-foreground">
						{t.avgSources}: <span class="tnum font-semibold text-foreground">{data.evidencePerIncident.avg}</span> · máx. <span class="tnum font-semibold text-foreground">{data.evidencePerIncident.max}</span>
					</p>
				</div>
				{@render chart(t.sourceCat, sourceCatOpt, 'h-64')}
				{@render chart(t.purpose, purposeOpt, 'h-64')}
				{@render chart(t.confidence, confidenceOpt, 'h-64')}
			</div>
			<div class="mt-10">
				{@render chart(t.publishers, publishersOpt, 'h-72')}
			</div>
		</section>

		<!-- 04 · Impact -->
		<section class="mt-16">
			{@render marker('04', t.m4)}
			<div class="grid gap-x-12 gap-y-10 sm:grid-cols-2">
				{@render chart(t.impactInd, impactOpt, 'h-56')}
				{@render chart(t.severity, severityOpt, 'h-64')}
				<div class="min-w-0">
					{@render chart(t.exposed, exposedOpt, 'h-52')}
					<p class="mt-3 text-xs text-muted-foreground">
						{t.totalExposed}: <span class="tnum font-semibold text-foreground">{fmt(totalExposed)}</span> ({fmtCompact(totalExposed)}).
					</p>
				</div>
				{@render chart(t.dataTypes, dataTypesOpt, 'h-64')}
				{@render chart(t.systems, systemsOpt, 'h-64')}
			</div>

			<!-- Largest data exposures: an open table, not a card -->
			<div class="mt-12">
				<h3 class="mb-4 text-sm font-semibold text-foreground">{t.topExposed}</h3>
				<div class="overflow-x-auto">
					<table class="w-full min-w-[640px] text-left text-sm">
						<thead class="border-b border-border text-[11px] font-semibold tracking-[0.1em] text-muted-foreground uppercase">
							<tr>
								<th class="py-2 pr-4">{t.colIncident}</th>
								<th class="py-2 pr-4">{t.colVictim}</th>
								<th class="py-2 pr-4">{t.colDate}</th>
								<th class="py-2 text-right">{t.colRecords}</th>
							</tr>
						</thead>
						<tbody class="divide-y divide-border">
							{#each data.topExposedIncidents as row (row.id)}
								<tr class="transition-colors hover:bg-muted/40">
									<td class="max-w-[340px] py-3 pr-4">
										<a class="font-medium text-foreground hover:text-brand" href={`/incidents/${row.id}`}>
											{row.title}
										</a>
									</td>
									<td class="py-3 pr-4 text-muted-foreground">{row.victim}</td>
									<td class="tnum py-3 pr-4 text-muted-foreground">{formatDate(row.date, lang) ?? '—'}</td>
									<td class="tnum py-3 text-right font-semibold text-foreground">{fmt(row.exposed_record_count)}</td>
								</tr>
							{/each}
						</tbody>
					</table>
				</div>
			</div>
		</section>
	</div>
</main>

<style>
	/* Heatmap cell tint: brand mixed into muted by the per-cell --heat ratio. */
	[style*='--heat'] {
		background: color-mix(in oklch, var(--brand) var(--heat), var(--muted));
	}
</style>
