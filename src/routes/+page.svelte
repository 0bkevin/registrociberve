<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';
	import {
		ArrowRight,
		ArrowUpRight,
		Building2,
		ChevronDown,
		Layers,
		Users
	} from '@lucide/svelte';

	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import {
		copy,
		formatDate,
		monthLabel,
		orgTypeLabel,
		sectorLabel,
		typeLabel
	} from '$lib/i18n';
	import type { LandingData } from '$lib/landing/types';
	import EntityMark from '$lib/components/EntityMark.svelte';
	import EvidenceBadge from '$lib/components/EvidenceBadge.svelte';
	import Navbar from '$lib/components/Navbar.svelte';
	import Footer from '$lib/components/Footer.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import CountUp from '$lib/components/CountUp.svelte';
	import RecordTimeline from '$lib/components/charts/RecordTimeline.svelte';
	import BarList from '$lib/components/charts/BarList.svelte';
	import {
		buildSeoTitle,
		createOrganizationJsonLd,
		createRegistryDatasetJsonLd,
		createWebsiteJsonLd,
		localeFor,
		localizedPath
	} from '$lib/seo';

	let { data }: { data: LandingData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));

	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));
	const fmt = $derived((n: number) => nf.format(n));

	const s = $derived(data.summary);
	const recent = $derived(data.recent);

	// ── Data shaping ────────────────────────────────────────────────────────
	// The hairline ribbon carries the registry's headline totals, incidents first.
	const ribbon = $derived([
		{ value: s.incidents, label: t.stats.incidents },
		{ value: s.organizations, label: t.stats.organizations },
		{ value: s.actors, label: t.stats.actors }
	]);

	// The three most recent incidents, surfaced beside the statement in the hero.
	const topRecent = $derived(recent.slice(0, 3));
	// The recent register (section 04) shows at most six entries.
	const latestList = $derived(recent.slice(0, 6));

	const typeRows = $derived(data.byType.map((r) => ({ label: typeLabel(r.label, lang), count: r.count })));
	const sectorRows = $derived(
		data.bySector.map((r) => ({ label: sectorLabel(r.label, lang), count: r.count }))
	);
	const orgRows = $derived(
		data.byOrgType.map((r) => ({ label: orgTypeLabel(r.label, lang), count: r.count }))
	);
	const actorRows = $derived(data.byActor.map((r) => ({ label: r.label, count: r.count })));

	const span = $derived(
		data.byMonth.length
			? `${monthLabel(data.byMonth[0].year, data.byMonth[0].month, lang)} – ${monthLabel(
					data.byMonth[data.byMonth.length - 1].year,
					data.byMonth[data.byMonth.length - 1].month,
					lang
				)}`
			: ''
	);
	const seriesAria = $derived(
		t.record.seriesAria(span, fmt(data.peakMonth.count), data.peakMonth.year)
	);

	// Supporting figures that give the record-over-time stream context: the busiest
	// month, the average monthly cadence, and the running total over the window.
	const windowTotal = $derived(data.byMonth.reduce((sum, m) => sum + m.count, 0));
	const monthlyAvg = $derived(
		data.byMonth.length ? Math.round(windowTotal / data.byMonth.length) : 0
	);
	// The trailing-12-month window: count and label for the third stat.
	const last12 = $derived(data.byMonth.slice(-12));
	const last12Total = $derived(last12.reduce((sum, m) => sum + m.count, 0));
	const peakMonthLabel = $derived(monthLabel(data.peakMonth.year, data.peakMonth.month, lang));

	// The breakdown columns annotate the share their leading category holds of the
	// record; the actor ledger ranks the most active actors on one shared bar scale,
	// rank 01 lifted in scale rather than boxed off into a separate card.
	const actorPeak = $derived(Math.max(1, ...actorRows.map((r) => r.count)));
	const pct = (n: number) => `${Math.round(n * 100)}%`;
	const rank2 = (n: number) => n.toString().padStart(2, '0');
	const topActors = $derived(actorRows.slice(0, 8));
	const seoTitle = $derived(
		buildSeoTitle(
			lang === 'es'
				? 'RegistroCiberVE | Incidentes de ciberseguridad en Venezuela'
				: 'RegistroCiberVE | Cybersecurity incidents in Venezuela'
		)
	);
	const seoDescription = $derived(
		lang === 'es'
			? 'Consulta incidentes de ciberseguridad que afectan a Venezuela, con fechas, actores, objetivos y fuentes para revisar cada caso.'
			: 'Explore cybersecurity incidents affecting Venezuela, with dates, actors, targets, and sources for each case.'
	);
	const homeStructuredData = $derived([
		createOrganizationJsonLd(page.url.origin),
		createWebsiteJsonLd(page.url.origin, seoDescription, lang),
		createRegistryDatasetJsonLd(page.url.origin, seoDescription, lang)
	]);
</script>

<SeoHead
	title={seoTitle}
	description={seoDescription}
	canonicalPath="/"
	locale={localeFor(lang)}
	structuredData={homeStructuredData}
/>

<!-- Movement marker: the broadsheet's section rule. A wine ordinal, a short
     uppercase section name, and a hairline that runs out to the column edge —
     "01  EVOLUCIÓN ─────". No box; it just opens the movement. -->
{#snippet marker(ordinal: string, label: string)}
	<div class="flex items-center gap-4">
		<span class="figure-num tnum text-sm font-bold text-brand">{ordinal}</span>
		<span class="text-[11px] font-semibold tracking-[0.18em] text-muted-foreground uppercase">{label}</span>
		<span class="h-px flex-1 bg-border" aria-hidden="true"></span>
	</div>
{/snippet}

<!-- One column of the anatomy register: a quiet iconed title over a token bar
     list, footed by the share its leading category holds of the record. No card;
     columns are divided from their neighbours by hairlines alone. -->
{#snippet breakdownCol(title: string, Icon: typeof Building2, rows: { label: string; count: number }[], maxN: number)}
	{@const total = rows.reduce((sum, r) => sum + r.count, 0)}
	{@const top = rows[0]}
	<div
		class="flex flex-col py-7 first:pt-0 last:pb-0 sm:px-8 sm:py-0 sm:first:pt-0 sm:first:pl-0 sm:last:pb-0 sm:last:pr-0"
	>
		<div class="flex items-center gap-2">
			<Icon class="size-3.5 shrink-0 text-brand" />
			<h3 class="text-[12px] font-semibold tracking-[0.08em] text-foreground uppercase">{title}</h3>
		</div>
		<div class="mt-5 flex-1"><BarList {rows} format={fmt} max={maxN} /></div>
		{#if top && total > 0}
			<p class="mt-5 text-xs text-muted-foreground">
				<span class="font-semibold text-foreground">{top.label}</span> · {t.overview.share(pct(top.count / total))}
			</p>
		{/if}
	</div>
{/snippet}

<!-- The shared shell, in its over-the-wine mode: floats fixed over the hero. -->
<Navbar overHero />

<!-- ════ HERO — full-viewport, edge-to-edge wine poster, left-aligned ═════ -->
<section class="relative isolate flex min-h-svh flex-col overflow-hidden bg-hero text-hero-foreground">
	<!-- Wine field: two slow glows, a vignette and a fine grain for printed depth.
	     Inert under prefers-reduced-motion (the glows simply hold position). The
	     glows lean right, anchoring the poster numeral. -->
	<div class="pointer-events-none absolute inset-0 -z-10" aria-hidden="true">
		<div
			class="hero-drift-a absolute -top-1/4 -right-1/6 h-[54rem] w-[54rem] rounded-full opacity-60 blur-3xl"
			style="background: radial-gradient(circle, var(--hero-glow), transparent 62%)"
		></div>
		<div
			class="hero-drift-b absolute -bottom-1/3 left-0 h-[44rem] w-[44rem] rounded-full opacity-40 blur-3xl"
			style="background: radial-gradient(circle, var(--hero-deep), transparent 66%)"
		></div>
		<div class="hero-vignette absolute inset-0"></div>
		<div class="hero-grain absolute inset-0"></div>
	</div>

	<!-- The poster: an asymmetric grid. Statement copy left, the latest incidents
	     beside it. The registry's totals run along a hairline ribbon at the foot. -->
	<div class="mx-auto flex w-full max-w-6xl flex-1 flex-col px-5 pt-20 pb-8 sm:px-6 sm:pt-24 sm:pb-10">
		<div class="grid min-w-0 flex-1 items-center gap-8 lg:grid-cols-[1.05fr_0.95fr] lg:gap-14">
			<!-- LEFT: the statement — a tighter headline over two calls to action. -->
			<div class="min-w-0">
				<h1
					class="max-w-[18ch] text-[clamp(2.35rem,6.5vw,5rem)] leading-[1.03] font-bold tracking-[-0.035em] text-balance text-hero-foreground"
				>
					{t.hero.headline}
				</h1>

				<div class="mt-9 flex w-full flex-col gap-3 sm:w-auto sm:flex-row">
					<a
						href={localizedPath('/incidentes', lang)}
						class="inline-flex h-12 items-center justify-center gap-2 rounded-md bg-hero-foreground px-7 text-sm font-bold text-hero transition-all outline-none hover:bg-hero-foreground/90 focus-visible:ring-2 focus-visible:ring-hero-foreground focus-visible:ring-offset-2 focus-visible:ring-offset-[var(--hero)]"
					>
						{t.hero.ctaPrimary}
						<ArrowRight class="size-4" />
					</a>
					<a
						href={localizedPath('/victimas', lang)}
						class="inline-flex h-12 items-center justify-center gap-2 rounded-md border border-hero-line px-7 text-sm font-bold text-hero-foreground transition-all outline-none hover:border-hero-foreground/45 hover:bg-hero-panel focus-visible:ring-2 focus-visible:ring-hero-foreground focus-visible:ring-offset-2 focus-visible:ring-offset-[var(--hero)]"
					>
						{t.hero.ctaSecondary}
					</a>
				</div>
			</div>

			<!-- RIGHT: the latest incidents — a borderless live feed, set off from the
			     statement by a single hairline rule rather than a boxed card. Larger
			     editorial titles, a date·type overline, and an arrow that resolves on
			     hover give it presence without a container. -->
			<div class="min-w-0 border-t border-hero-line pt-8 lg:border-t-0 lg:border-l lg:pt-0 lg:pl-12">
				<div class="flex items-center justify-between gap-3">
					<p class="min-w-0 truncate text-[11px] font-semibold tracking-[0.18em] text-hero-muted uppercase">
						{lang === 'es' ? 'Últimos incidentes' : 'Latest incidents'}
					</p>
					<a
						href={localizedPath('/incidentes', lang)}
						class="group hidden shrink-0 items-center gap-1 text-[12px] font-semibold text-hero-muted transition-colors outline-none hover:text-hero-foreground focus-visible:underline sm:inline-flex"
					>
						{t.recent.viewAll}
						<ArrowRight class="size-3.5 transition-transform group-hover:translate-x-0.5" />
					</a>
				</div>

				{#if topRecent.length}
					<ul class="mt-3">
						{#each topRecent as it, i (it.id)}
							<li class={i > 0 ? 'border-t border-hero-line' : ''}>
								<a
									href={localizedPath(`/incidentes/${it.id}`, lang)}
									class="group flex items-start gap-4 rounded-lg py-4 outline-none transition-colors focus-visible:ring-2 focus-visible:ring-hero-foreground focus-visible:ring-inset sm:py-5"
								>
									<div class="min-w-0 flex-1">
										<div class="flex items-center gap-2.5 text-[11px] font-semibold tracking-[0.1em] uppercase">
											<time class="tnum shrink-0 whitespace-nowrap text-hero-muted">
												{formatDate(it.incident_date, lang) ?? t.recent.undated}
											</time>
											<span class="text-hero-muted/40" aria-hidden="true">·</span>
											<span class="truncate text-hero-accent">{typeLabel(it.incident_type, lang)}</span>
										</div>
										<h3
											class="mt-2 line-clamp-2 text-lg leading-snug font-semibold text-hero-foreground underline-offset-4 group-hover:underline sm:text-xl"
										>
											{it.title}
										</h3>
									</div>
									<ArrowUpRight
										class="mt-1 size-4 shrink-0 -translate-x-1 text-hero-muted opacity-0 transition-all duration-200 group-hover:translate-x-0 group-hover:opacity-100"
									/>
								</a>
							</li>
						{/each}
					</ul>
				{:else}
					<p class="mt-4 text-sm text-hero-muted">{t.recent.empty}</p>
				{/if}
			</div>
		</div>

		<!-- Hairline ribbon pinned to the bottom of the fold: the registry's headline
		     totals in enlarged tabular figures, with a soft scroll cue. -->
		<div class="mt-8 border-t border-hero-line pt-7">
			<div class="flex flex-wrap items-end justify-between gap-x-10 gap-y-6">
				<dl class="flex flex-wrap items-baseline gap-x-10 gap-y-5 sm:gap-x-16">
					{#each ribbon as f (f.label)}
						<div class="flex items-baseline gap-2.5">
							<dd class="figure-num tnum text-4xl font-bold text-hero-foreground sm:text-5xl">
								<CountUp value={f.value} format={fmt} />
							</dd>
							<dt class="text-[11px] font-semibold tracking-[0.12em] text-hero-muted uppercase sm:text-xs">
								{f.label}
							</dt>
						</div>
					{/each}
				</dl>

				<span class="scroll-cue hidden text-hero-muted/70 sm:inline-flex" aria-hidden="true">
					<ChevronDown class="size-5" />
				</span>
			</div>
		</div>
	</div>
</section>

<!-- ════ 01 · The record over time — an open stream, no frame ═══════════ -->
<section class="border-t border-border bg-background">
	<div class="mx-auto max-w-6xl px-6 py-20 sm:py-24">
		{@render marker('01', lang === 'es' ? 'Evolución' : 'Over time')}
		<div class="mt-10 grid gap-12 lg:grid-cols-[16rem_minmax(0,1fr)] lg:gap-16">
			<!-- LEFT rail: the heading over a vertical stat ledger. The figures that
			     give the stream context flank it from the side, not a boxed footer. -->
			<div>
				<h2 class="text-3xl font-bold tracking-tight text-balance text-foreground sm:text-4xl">
					{t.record.heading}
				</h2>
				<p class="mt-4 max-w-sm text-sm leading-relaxed text-muted-foreground">{t.record.lede}</p>

				<dl class="mt-9 border-t border-border">
					<div class="flex items-baseline justify-between gap-4 border-b border-border py-4">
						<dt class="text-[11px] font-semibold tracking-[0.12em] text-muted-foreground uppercase">
							{lang === 'es' ? 'Mes más activo' : 'Busiest month'}
						</dt>
						<dd class="text-right">
							<span class="figure-num tnum text-2xl font-bold text-foreground">{fmt(data.peakMonth.count)}</span>
							<span class="block text-[11px] text-muted-foreground">{peakMonthLabel}</span>
						</dd>
					</div>
					<div class="flex items-baseline justify-between gap-4 border-b border-border py-4">
						<dt class="text-[11px] font-semibold tracking-[0.12em] text-muted-foreground uppercase">
							{lang === 'es' ? 'Promedio mensual' : 'Monthly average'}
						</dt>
						<dd class="text-right">
							<span class="figure-num tnum text-2xl font-bold text-foreground">{fmt(monthlyAvg)}</span>
							<span class="block text-[11px] text-muted-foreground">{lang === 'es' ? 'por mes' : 'per month'}</span>
						</dd>
					</div>
					<div class="flex items-baseline justify-between gap-4 border-b border-border py-4">
						<dt class="text-[11px] font-semibold tracking-[0.12em] text-muted-foreground uppercase">
							{lang === 'es' ? `Últimos ${last12.length} meses` : `Last ${last12.length} months`}
						</dt>
						<dd class="text-right">
							<span class="figure-num tnum text-2xl font-bold text-foreground">{fmt(last12Total)}</span>
							<span class="block text-[11px] text-muted-foreground">{lang === 'es' ? 'incidentes' : 'incidents'}</span>
						</dd>
					</div>
				</dl>
			</div>

			<!-- RIGHT: the stream itself, open on the page. The chart draws its own
			     baseline rule, so it needs no card to sit in. -->
			<div>
				<RecordTimeline series={data.byMonth} {lang} ariaLabel={seriesAria} height={360} />
				{#if span}
					<p class="mt-5 border-t border-border pt-4 text-xs text-muted-foreground">
						<span class="tnum">{span}</span>
						<span class="text-muted-foreground/40"> · </span>
						{lang === 'es' ? 'pico' : 'peak'} {peakMonthLabel}
					</p>
				{/if}
			</div>
		</div>
	</div>
</section>

<!-- ════ 02 · The anatomy — three breakdowns, divided by hairlines ══════ -->
<section class="border-t border-border bg-background">
	<div class="mx-auto max-w-6xl px-6 py-20 sm:py-24">
		{@render marker('02', lang === 'es' ? 'Anatomía' : 'Anatomy')}
		<div class="mt-10 max-w-2xl">
			<h2 class="text-3xl font-bold tracking-tight text-balance text-foreground sm:text-4xl">
				{t.overview.heading}
			</h2>
			<p class="mt-4 text-sm leading-relaxed text-muted-foreground">{t.overview.lede}</p>
		</div>

		<div class="mt-12 grid divide-y divide-border sm:grid-cols-3 sm:divide-x sm:divide-y-0">
			{@render breakdownCol(t.targets.typesTitle, Layers, typeRows, 6)}
			{@render breakdownCol(t.targets.sectorsTitle, Building2, sectorRows, 6)}
			{@render breakdownCol(t.cards.orgTypes, Users, orgRows, 6)}
		</div>
	</div>
</section>

<!-- ════ 03 · The actors — one ranked ledger, rank 01 lifted in scale ═══ -->
<section class="border-t border-border bg-background">
	<div class="mx-auto max-w-5xl px-6 py-20 sm:py-24">
		{@render marker('03', lang === 'es' ? 'Actores' : 'Threat actors')}
		<div class="mt-10 flex flex-wrap items-end justify-between gap-x-6 gap-y-4">
			<div class="max-w-xl">
				<h2 class="text-3xl font-bold tracking-tight text-balance text-foreground sm:text-4xl">
					{t.actors.heading}
				</h2>
				<p class="mt-3 text-sm leading-relaxed text-muted-foreground">{t.actors.lede}</p>
			</div>
			<a
				href={localizedPath('/atacantes', lang)}
				class="group inline-flex shrink-0 items-center gap-1.5 text-sm font-semibold text-brand transition-colors outline-none hover:text-foreground focus-visible:underline"
			>
				{t.actors.viewAll}
				<ArrowRight class="size-4 transition-transform group-hover:translate-x-0.5" />
			</a>
		</div>

		{#if topActors.length}
			<!-- One ranked ledger on a single shared scale. Rank 01 is lifted in type
			     size and weight for emphasis instead of broken out into its own card;
			     the bars run from under the name out to the column edge, comparable
			     row to row. -->
			<ol class="mt-10">
				{#each topActors as a, i (a.label)}
					{@const lead = i === 0}
					<li class="border-b border-border last:border-0">
						<a
							href={localizedPath('/atacantes', lang)}
							class="group block rounded-md py-4 outline-none transition-colors focus-visible:ring-2 focus-visible:ring-brand focus-visible:ring-inset sm:py-5"
						>
							<div class="flex items-baseline gap-4">
								<span
									class="figure-num tnum w-7 shrink-0 font-bold {lead ? 'text-brand' : 'text-brand/45'}"
								>
									{rank2(i + 1)}
								</span>
								<span
									class="min-w-0 flex-1 truncate font-semibold text-foreground transition-colors group-hover:text-brand {lead
										? 'text-lg sm:text-xl'
										: 'text-sm sm:text-base'}"
								>
									{a.label}
								</span>
								<span
									class="figure-num tnum shrink-0 font-bold text-foreground {lead
										? 'text-2xl sm:text-3xl'
										: 'text-base'}"
								>
									{fmt(a.count)}
								</span>
							</div>
							<div
								class="mt-2.5 ml-11 overflow-hidden rounded-full bg-muted {lead ? 'h-1.5' : 'h-1'}"
								aria-hidden="true"
							>
								<div
									class="h-full rounded-full {lead ? 'bg-brand' : 'bg-brand/70'}"
									style="width: {(a.count / actorPeak) * 100}%"
								></div>
							</div>
						</a>
					</li>
				{/each}
			</ol>
		{/if}
	</div>
</section>

<!-- ════ 04 · Latest on the record — an editorial register ══════════════ -->
<section class="border-t border-border bg-background">
	<div class="mx-auto max-w-5xl px-6 py-20 sm:py-24">
		{@render marker('04', lang === 'es' ? 'Recientes' : 'Recent')}
		<div class="mt-10 flex flex-wrap items-end justify-between gap-x-6 gap-y-2">
			<div>
				<h2 class="text-3xl font-bold tracking-tight text-balance text-foreground sm:text-4xl">
					{t.recent.heading}
				</h2>
				<p class="mt-3 text-sm leading-relaxed text-muted-foreground">{t.recent.lede}</p>
			</div>
			<a
				href={localizedPath('/incidentes', lang)}
				class="group inline-flex shrink-0 items-center gap-1.5 text-sm font-semibold text-brand transition-colors outline-none hover:text-foreground focus-visible:underline"
			>
				{t.recent.viewAll}
				<ArrowRight class="size-4 transition-transform group-hover:translate-x-0.5" />
			</a>
		</div>

		{#if latestList.length}
			<ul class="mt-10 border-b border-border">
				{#each latestList as it (it.id)}
					<li>
						<a
							href={localizedPath(`/incidentes/${it.id}`, lang)}
							class="group grid gap-x-8 gap-y-3 border-t border-border px-3 py-6 text-left outline-none transition-colors hover:bg-card/60 focus-visible:bg-card focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-brand sm:grid-cols-[7rem_minmax(0,1fr)_auto] sm:items-baseline"
						>
							<!-- the entry's date, set apart -->
							<div>
								<time class="tnum text-xs font-semibold tracking-wide text-foreground">
									{formatDate(it.incident_date, lang) ?? t.recent.undated}
								</time>
							</div>

							<!-- the entry: type, the title in full voice, then target → actor -->
							<div class="min-w-0">
								<span class="flex flex-wrap items-center gap-2">
									<span class="inline-flex items-center rounded-full bg-brand/10 px-2 py-0.5 text-[11px] font-bold tracking-wide text-brand uppercase">
										{typeLabel(it.incident_type, lang)}
									</span>
									<EvidenceBadge level={it.evidence_level} {lang} />
								</span>
								<h3 class="mt-2.5 text-base leading-snug font-semibold text-foreground transition-colors group-hover:text-brand sm:text-lg">
									{it.title}
								</h3>
								<div class="mt-2.5 flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-muted-foreground">
									<span class="inline-flex min-w-0 items-center gap-1.5">
										<EntityMark name={it.victim_name} src={it.victim_logo_path} size="xs" />
										<span class="truncate">{it.victim_name ?? t.recent.unknownTarget}</span>
									</span>
									<span class="inline-flex min-w-0 items-center gap-1.5 text-brand">
										<EntityMark name={it.attacker_name} src={it.attacker_logo_path} size="xs" tone="brand" />
										<span class="truncate">{it.attacker_name ?? t.recent.unknownActor}</span>
									</span>
								</div>
							</div>

							<!-- source count + a reveal arrow, right-aligned on desktop -->
							<div class="hidden items-center gap-3 sm:flex">
								<span class="tnum text-[10px] font-semibold tracking-wider text-muted-foreground uppercase">
									{t.recent.sourceCount(it.evidence_count)}
								</span>
								<ArrowUpRight
									class="size-4 shrink-0 -translate-x-1 text-muted-foreground opacity-0 transition-all duration-200 group-hover:translate-x-0 group-hover:opacity-100"
								/>
							</div>
						</a>
					</li>
				{/each}
			</ul>
		{:else}
			<p class="mt-8 text-sm text-muted-foreground">{t.recent.empty}</p>
		{/if}
	</div>
</section>

<!-- ════ Wine bookend — quiet closing call to action ═════════════════════ -->
<section class="relative isolate overflow-hidden border-t border-hero-line bg-hero text-hero-foreground">
	<div class="pointer-events-none absolute inset-0 -z-10" aria-hidden="true">
		<div
			class="absolute top-0 left-1/2 h-[30rem] w-[30rem] -translate-x-1/2 rounded-full opacity-50 blur-3xl"
			style="background: radial-gradient(circle, var(--hero-glow), transparent 62%)"
		></div>
		<div class="hero-vignette absolute inset-0"></div>
	</div>
	<div class="mx-auto max-w-3xl px-6 py-20 text-center sm:py-24">
		<h2 class="text-2xl font-bold tracking-tight text-balance sm:text-3xl">{t.cta.heading}</h2>
		<p class="mx-auto mt-3 max-w-prose leading-relaxed text-hero-muted">{t.cta.body}</p>
		<div class="mt-9 flex flex-col justify-center gap-3 sm:flex-row">
			<a
				href={localizedPath('/incidentes', lang)}
				class="inline-flex h-11 items-center justify-center gap-2 rounded-md bg-hero-foreground px-6 text-[13px] font-bold text-hero transition-all outline-none hover:bg-hero-foreground/90 focus-visible:ring-2 focus-visible:ring-hero-foreground focus-visible:ring-offset-2 focus-visible:ring-offset-[var(--hero)]"
			>
				{t.cta.browse}
				<ArrowRight class="size-4" />
			</a>
			<a
				href={localizedPath('/estadisticas', lang)}
				class="inline-flex h-11 items-center justify-center gap-2 rounded-md border border-hero-line px-6 text-[13px] font-bold text-hero-foreground transition-all outline-none hover:border-hero-foreground/45 hover:bg-hero-panel focus-visible:ring-2 focus-visible:ring-hero-foreground focus-visible:ring-offset-2 focus-visible:ring-offset-[var(--hero)]"
			>
				{t.cta.statistics}
			</a>
		</div>
	</div>
</section>

<!-- The shared app footer closes the landing too, so the record reads the same
     everywhere (and theme + language now live only there). -->
<Footer />

<style>
	/* The scroll cue gently bobs to invite scrolling past the fold. */
	@media (prefers-reduced-motion: no-preference) {
		.scroll-cue {
			animation: cue-bob 2.2s ease-in-out infinite;
		}
	}
	@keyframes cue-bob {
		0%,
		100% {
			transform: translateY(0);
			opacity: 0.7;
		}
		50% {
			transform: translateY(4px);
			opacity: 1;
		}
	}
</style>
