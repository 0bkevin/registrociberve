<script lang="ts">
	/**
	 * The interactive dot story. One fixed canvas draws one dot per incident:
	 * first spelling "Venezuela" in the hero's headline, then flowing down into
	 * the sticky unit chart across five arrangements (year, category, sector,
	 * critical service impact, evidence). Below the hero, everything hangs from the left thread.
	 */
	import { onMount, type Snippet } from 'svelte';
	import { goto } from '$app/navigation';
	import { ArrowRight } from '@lucide/svelte';

	import { EVIDENCE_LEVELS, criticalServiceImpactLabel, evidenceLevelLabel, formatDate, incidentCategoryLabel, monthLabel, typeLabel } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import type { LandingData } from '$lib/landing/types';
	import { RAMP, SERVICE_IMPACTS, flowNameOf, hasServiceImpact, monthIndex, pct, textLink, ymd } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import Hero from './Hero.svelte';
	import Rail from './Rail.svelte';
	import Node from './Node.svelte';
	import { columnsLayout, ledgerLayout, rowsLayout, type Group, type Layout } from './layouts';
	import { fieldGrid, sampleWord, type Wordmark } from './wordmark';
	import { colorResolver } from './color';

	let { data, children }: { data: LandingData; children?: Snippet } = $props();
	const l = useLocale();

	const items = $derived(data.incidents);
	const N = $derived(items.length);
	const total = $derived(N || 1);
	const OTHER = '__other';
	const GREY = 'color-mix(in oklch, var(--muted-foreground) 55%, var(--background))';
	const share = (n: number) => (n > 0 && n / total < 0.005 ? '<1%' : pct(n / total));
	const tint = (k: number) => `color-mix(in oklch, var(--brand) ${k}%, var(--background))`;

	const recentFrom = $derived.by(() => {
		const m = data.byMonth.slice(-12)[0];
		return m ? m.year * 12 + m.month - 1 : Infinity;
	});
	const firstYear = $derived(Math.min(...items.flatMap((it) => ymd(it.date)?.[0] ?? [])));
	const isRecent = $derived(items.map((it) => (monthIndex(it.date) ?? -1) >= recentFrom));

	const categories = $derived.by(() => {
		const m = new Map<string, number>();
		for (const it of items) if (it.category) m.set(it.category, (m.get(it.category) ?? 0) + 1);
		return [...m.entries()].sort((a, b) => b[1] - a[1]).map(([k]) => k);
	});
	const catTop = $derived(categories.slice(0, 5));
	const catKey = $derived(items.map((it) => (it.category && catTop.includes(it.category) ? it.category : OTHER)));
	const catRank = (k: string) => (k === OTHER ? 99 : catTop.indexOf(k));
	const catColor = (k: string) => (k === OTHER ? GREY : RAMP[catTop.indexOf(k)]);
	const catName = (k: string) => (k === OTHER ? l.L('Otras categorías', 'Other categories') : incidentCategoryLabel(k, l.lang));
	const catLegend = $derived(
		[...catTop, OTHER]
			.map((k) => ({ key: k, label: catName(k), color: catColor(k), count: catKey.filter((c) => c === k).length }))
			.filter((c) => c.count)
	);
	const byCat = (a: number, b: number) => catRank(catKey[a]) - catRank(catKey[b]) || a - b;

	type StepGroup = Group & { label: string; href?: string };
	type Step = {
		id: string;
		short: string;
		label: string;
		kind: 'columns' | 'rows';
		groups: StepGroup[];
		keyOf: string[];
		color: (i: number) => string;
		legend: boolean;
	};

	const groupBy = (
		keys: string[],
		order: readonly string[],
		label: (k: string) => string,
		href?: (k: string) => string | undefined,
		sort = byCat
	): StepGroup[] =>
		order
			.map((k) => ({
				key: k,
				label: label(k),
				href: href?.(k),
				items: keys.map((kk, i) => (kk === k ? i : -1)).filter((i) => i >= 0).sort(sort)
			}))
			.filter((g) => g.items.length);

	const rankKeys = (keys: string[], exclude: string[] = []) => {
		const m = new Map<string, number>();
		for (const k of keys) if (!exclude.includes(k)) m.set(k, (m.get(k) ?? 0) + 1);
		return [...m.entries()].sort((a, b) => b[1] - a[1]).map(([k]) => k);
	};

	const yearKeys = $derived(items.map((it) => String(ymd(it.date)?.[0] ?? 'undated')));
	const yearOrder = $derived.by(() => {
		const ys = yearKeys.filter((k) => k !== 'undated').map(Number);
		if (!ys.length) return ['undated'];
		const lo = Math.min(...ys);
		const hi = Math.max(...ys);
		return [...Array.from({ length: hi - lo + 1 }, (_, i) => String(lo + i)), 'undated'];
	});
	const sectorKeys = $derived.by(() => {
		const raw = items.map((it) => (it.sector && it.sector !== 'other' ? it.sector : OTHER));
		const top = rankKeys(raw, [OTHER]).slice(0, 6);
		return raw.map((k) => (top.includes(k) ? k : OTHER));
	});
	const IMPACT_TINT: Record<string, number> = { loss_of_control: 100, disrupted: 90, degraded: 78, potential: 56, none: 34 };
	const impactKeys = $derived(items.map((it) => it.critical_service_impact ?? 'unknown'));
	const EVI_TINT: Record<string, number> = { confirmed: 100, corroborated: 70, claimed: 46 };
	const eviKeys = $derived(items.map((it) => it.evidence_level));

	const steps = $derived<Step[]>([
		{
			id: 'year',
			short: l.L('Año', 'Year'),
			label: l.L('Por año', 'By year'),
			kind: 'columns',
			groups: groupBy(
				yearKeys,
				yearOrder,
				(k) => (k === 'undated' ? l.L('s/f', 'n.d.') : k),
				(k) => (k === 'undated' ? undefined : localizedPath(`/incidentes?year=${k}`, l.lang))
			),
			keyOf: yearKeys,
			color: (i) => catColor(catKey[i]),
			legend: true
		},
		{
			id: 'category',
			short: l.L('Categoría', 'Category'),
			label: l.L('Por categoría', 'By category'),
			kind: 'rows',
			groups: groupBy(catKey, [...catTop, OTHER], catName),
			keyOf: catKey,
			color: (i) => catColor(catKey[i]),
			legend: false
		},
		{
			id: 'sector',
			short: l.L('Sector', 'Sector'),
			label: l.L('Por sector', 'By sector'),
			kind: 'rows',
			groups: groupBy(
				sectorKeys,
				[...rankKeys(sectorKeys, [OTHER]), OTHER],
				(k) => (k === OTHER ? l.L('Otros sectores', 'Other sectors') : flowNameOf('sector', k, l.lang)),
				(k) => (k === OTHER ? undefined : localizedPath(`/incidentes?sector=${encodeURIComponent(k)}`, l.lang))
			),
			keyOf: sectorKeys,
			color: (i) => catColor(catKey[i]),
			legend: true
		},
		{
			id: 'impact',
			short: l.L('Impacto', 'Impact'),
			label: l.L('Impacto en servicios críticos', 'Critical service impact'),
			kind: 'rows',
			groups: groupBy(impactKeys, SERVICE_IMPACTS, (k) => criticalServiceImpactLabel(k, l.lang), undefined, (a, b) => a - b),
			keyOf: impactKeys,
			color: (i) => (IMPACT_TINT[impactKeys[i]] ? tint(IMPACT_TINT[impactKeys[i]]) : GREY),
			legend: false
		},
		{
			id: 'evidence',
			short: l.L('Evidencia', 'Evidence'),
			label: l.L('Por evidencia', 'By evidence'),
			kind: 'rows',
			groups: groupBy(eviKeys, EVIDENCE_LEVELS, (k) => evidenceLevelLabel(k, l.lang), undefined, (a, b) => a - b),
			keyOf: eviKeys,
			color: (i) => (EVI_TINT[eviKeys[i]] ? tint(EVI_TINT[eviKeys[i]]) : GREY),
			legend: false
		}
	]);

	const count = (keys: string[], pred: (k: string) => boolean) => keys.filter(pred).length;
	const peak = $derived(
		steps[0].groups
			.filter((g) => g.key !== 'undated')
			.reduce((a, b) => (b.items.length > a.items.length ? b : a), steps[0].groups[0])
	);
	const thisYear = new Date().getFullYear();
	const recentCount = $derived(isRecent.filter(Boolean).length);
	const since2024Count = $derived(items.filter((it) => (ymd(it.date)?.[0] ?? 0) >= 2024).length);
	const peakMonthText = $derived(
		data.peakMonth?.year ? `${monthLabel(data.peakMonth.year, data.peakMonth.month, l.lang)} · ${l.fmt(data.peakMonth.count)}` : ''
	);
	const topType = $derived(data.byType[0]);
	const top2CatShare = $derived(((steps[1].groups[0]?.items.length ?? 0) + (steps[1].groups[1]?.items.length ?? 0)) / total);
	const topSector = $derived(steps[2].groups.find((g) => g.key !== OTHER));
	const secondSector = $derived(steps[2].groups.filter((g) => g.key !== OTHER)[1]);
	const impacted = $derived(items.filter(hasServiceImpact).length);
	const unknownImpact = $derived(count(impactKeys, (k) => k === 'unknown'));
	const confirmed = $derived(count(eviKeys, (k) => k === 'confirmed' || k === 'corroborated'));
	const official = $derived(items.filter((i) => i.official).length);
	const medianSources = $derived.by(() => {
		const xs = items.map((i) => i.sources).sort((a, b) => a - b);
		return xs.length ? xs[Math.floor(xs.length / 2)] : 0;
	});

	type StepFact = { label: string; value: string };
	const copy = $derived<
		{ fig: string; text: string; sub: string; facts: StepFact[]; link: { href: string; text: string } }[]
	>([
		{
			fig: l.fmt(peak?.items.length ?? 0),
			text: l.L(`incidentes en ${peak?.key}, el año con más casos.`, `incidents in ${peak?.key}, the busiest year.`),
			sub: l.L(
				`${pct(since2024Count / total)} del registro (${l.fmt(since2024Count)} casos) se concentra desde 2024${yearOrder.includes(String(thisYear)) ? `; ${thisYear} sigue en curso.` : '.'}`,
				`${pct(since2024Count / total)} of the record (${l.fmt(since2024Count)} cases) occurred since 2024${yearOrder.includes(String(thisYear)) ? `; ${thisYear} is still in progress.` : '.'}`
			),
			facts: [
				{ label: l.L('Últimos 12 meses', 'Last 12 months'), value: `${l.fmt(recentCount)} ${l.L('casos', 'cases')}` },
				...(peakMonthText ? [{ label: l.L('Mes más activo', 'Busiest month'), value: peakMonthText }] : [])
			],
			link: { href: localizedPath('/estadisticas', l.lang), text: l.t.cta.statistics }
		},
		{
			fig: pct((steps[1].groups[0]?.items.length ?? 0) / total),
			text: catName(steps[1].groups[0]?.key ?? OTHER),
			sub: l.L(
				`Las dos categorías principales reúnen ${pct(top2CatShare)} del registro.`,
				`The top two categories account for ${pct(top2CatShare)} of the record.`
			),
			facts: [
				...(topType
					? [{ label: l.L('Tipo más frecuente', 'Most frequent type'), value: `${typeLabel(topType.label, l.lang)} · ${l.fmt(topType.count)}` }]
					: []),
				{ label: l.L('Categorías distintas', 'Distinct categories'), value: l.fmt(categories.length) }
			],
			link: { href: localizedPath('/incidentes', l.lang), text: l.L('Ver incidentes', 'View incidents') }
		},
		{
			fig: pct((topSector?.items.length ?? 0) / total),
			text: topSector ? `${topSector.label} · ${l.fmt(topSector.items.length)} ${l.L('incidentes', 'incidents')}` : '',
			sub: l.L('La gráfica cuenta un sector por incidente. El filtro incluye todos los sectores afectados.', 'The chart counts one sector per incident. The filter includes all affected sectors.'),
			facts: [
				{ label: l.L('Organizaciones', 'Organizations'), value: l.fmt(data.summary.organizations) },
				...(secondSector ? [{ label: l.L('Segundo sector', 'Second sector'), value: `${secondSector.label} · ${l.fmt(secondSector.items.length)}` }] : [])
			],
			link: { href: localizedPath('/victimas', l.lang), text: l.L('Ver organizaciones', 'View organizations') }
		},
		{
			fig: pct(impacted / total),
			text: l.L('de los incidentes.', 'of incidents.'),
			sub: l.L('Incluye degradación, interrupción o pérdida de control del servicio.', 'Includes service degradation, disruption or loss of control.'),
			facts: [
				{ label: l.L('Con impacto', 'With impact'), value: `${l.fmt(impacted)} ${l.L('de', 'of')} ${l.fmt(N)}` },
				{ label: l.L('Impacto desconocido', 'Unknown impact'), value: `${l.fmt(unknownImpact)} (${pct(unknownImpact / total)})` }
			],
			link: { href: localizedPath('/estadisticas', l.lang), text: l.t.cta.statistics }
		},
		{
			fig: pct(confirmed / total),
			text: l.L('confirmados o corroborados.', 'confirmed or corroborated.'),
			sub: l.L(
				'Una fuente independiente puede corroborar un caso sin confirmación oficial.',
				'An independent source can corroborate a case without official confirmation.'
			),
			facts: [
				{ label: l.L('Declaración oficial', 'Official statement'), value: `${l.fmt(official)} (${pct(official / total)})` },
				{ label: l.L('Fuentes por caso', 'Sources per case'), value: `${l.L('mediana', 'median')} ${medianSources}` }
			],
			link: { href: localizedPath('/acerca', l.lang), text: l.L('Cómo se compila', 'How it is compiled') }
		}
	]);

	let W = $state(0);
	let H = $state(0);
	/** Below this width the story is one pinned scene instead of two columns. */
	let narrow = $state(false);
	const layouts = $derived<Layout[]>(
		W > 0 && H > 0
			? steps.map((s) =>
					s.kind === 'columns'
						? columnsLayout(N, s.groups, W, H, 14)
						: narrow
							? ledgerLayout(N, s.groups, W, H, 15)
							: rowsLayout(N, s.groups, W, H, 18)
				)
			: []
	);
	let active = $state(0);
	const lay = $derived(layouts[active]);
	const step = $derived(steps[active]);

	let t = $state(0);
	let progress = $state<number[]>([0, 0, 0, 0, 0]);
	let wordReady = $state(false);

	let hover = $state<{ i: number; x: number; y: number; where: 'word' | 'chart' } | null>(null);
	let tapped = -1;
	type Focus = { by: 'cat' | 'group'; key: string };
	/** Hovering or tabbing onto a group previews it; clicking or tapping keeps it. */
	let peek = $state<Focus | null>(null);
	let pin = $state<Focus | null>(null);
	const focus = $derived(peek ?? pin);
	const togglePin = (f: Focus) => (pin = pin?.by === f.by && pin.key === f.key ? null : f);
	const peeks = (f: Focus) => ({
		onpointerenter: (e: PointerEvent) => {
			if (e.pointerType === 'mouse') peek = f;
		},
		onpointerleave: () => (peek = null),
		onfocus: (e: FocusEvent) => {
			if (e.currentTarget instanceof Element && e.currentTarget.matches(':focus-visible')) peek = f;
		},
		onblur: () => (peek = null)
	});
	const isDim = (i: number) => (focus ? (focus.by === 'cat' ? catKey[i] !== focus.key : step.keyOf[i] !== focus.key) : false);

	let wordEl = $state<HTMLElement | null>(null);
	const heroEl = $derived(wordEl?.closest<HTMLElement>('section') ?? null);
	let storyEl = $state<HTMLElement | null>(null);
	let boxEl = $state<HTMLElement | null>(null);
	let innerEl = $state<HTMLElement | null>(null);
	let stageEl = $state<HTMLElement | null>(null);
	let canvasEl = $state<HTMLCanvasElement | null>(null);
	let stepEls = $state<HTMLElement[]>([]);
	let reduced = false;

	let word: Wordmark | null = null;
	let cx = new Float32Array(0);
	let cy = new Float32Array(0);
	let cr = new Float32Array(0);
	let fx = new Float32Array(0);
	let fy = new Float32Array(0);
	let fr = new Float32Array(0);
	let tx = new Float32Array(0);
	let ty = new Float32Array(0);
	let tr = new Float32Array(0);
	let delay = new Float32Array(0);
	let colFrom = new Float32Array(0);
	let colTo = new Float32Array(0);
	let colCur = new Float32Array(0);
	let heroCol = new Float32Array(0);
	let alpha = new Float32Array(0);
	let alphaTo = new Float32Array(0);
	let jx = new Float32Array(0);
	let jy = new Float32Array(0);
	let sx = new Float32Array(0);
	let sy = new Float32Array(0);
	let idelay = new Float32Array(0);
	let moveStart = 0;
	/** Milliseconds of the dots' entrance shown so far; -1 before it starts. */
	let intro = -1;
	let placed = false;
	let res: ReturnType<typeof colorResolver> | null = null;

	const MOVE = 820;
	const SPREAD = 240;
	const INTRO = 1300;
	const ease = (k: number) => (k < 0.5 ? 4 * k * k * k : 1 - (-2 * k + 2) ** 3 / 2);
	const easeOut = (k: number) => 1 - (1 - k) ** 3;
	const clamp01 = (k: number) => (k < 0 ? 0 : k > 1 ? 1 : k);

	function alloc(n: number) {
		const f = () => new Float32Array(n);
		[cx, cy, cr, fx, fy, fr, tx, ty, tr, delay, alpha, alphaTo, jx, jy, sx, sy, idelay] = Array.from({ length: 17 }, f);
		colFrom = new Float32Array(n * 4);
		colTo = new Float32Array(n * 4);
		colCur = new Float32Array(n * 4);
		heroCol = new Float32Array(n * 4);
		alpha.fill(1);
		alphaTo.fill(1);
		for (let i = 0; i < n; i++) {
			jx[i] = (Math.random() - 0.5) * 160;
			jy[i] = (Math.random() - 0.5) * 70;
		}
		placed = false;
	}

	function settle(now: number) {
		const n = cx.length;
		for (let i = 0; i < n; i++) {
			const k = reduced ? 1 : ease(clamp01((now - moveStart - delay[i]) / MOVE));
			cx[i] = fx[i] + (tx[i] - fx[i]) * k;
			cy[i] = fy[i] + (ty[i] - fy[i]) * k;
			cr[i] = fr[i] + (tr[i] - fr[i]) * k;
			for (let c = 0; c < 4; c++) colCur[i * 4 + c] = colFrom[i * 4 + c] + (colTo[i * 4 + c] - colFrom[i * 4 + c]) * k;
		}
	}

	function retarget(layout: Layout, s: Step, instant: boolean) {
		if (!res || layout.dots.length !== cx.length) return;
		const now = performance.now();
		settle(now);
		const n = cx.length;
		for (let i = 0; i < n; i++) {
			const d = layout.dots[i];
			fx[i] = cx[i];
			fy[i] = cy[i];
			fr[i] = cr[i];
			tx[i] = d.x;
			ty[i] = d.y;
			tr[i] = d.r;
			const col = res.get(s.color(i));
			for (let c = 0; c < 4; c++) {
				colFrom[i * 4 + c] = colCur[i * 4 + c];
				colTo[i * 4 + c] = col[c];
			}
			delay[i] = (d.x / Math.max(1, W)) * SPREAD + (i % 7) * 8;
		}
		if (instant || !placed) {
			fx.set(tx);
			fy.set(ty);
			fr.set(tr);
			colFrom.set(colTo);
			colCur.set(colTo);
			cx.set(tx);
			cy.set(ty);
			cr.set(tr);
		}
		placed = true;
		moveStart = now;
		wake();
	}

	function paintHero() {
		if (!res) return;
		const accent = res.get('var(--hero-accent)');
		const older = res.get('color-mix(in oklch, var(--hero-foreground) 80%, var(--hero))');
		for (let i = 0; i < isRecent.length; i++) heroCol.set(isRecent[i] ? accent : older, i * 4);
	}

	function wordFrame() {
		if (!wordEl || !word) return null;
		const r = wordEl.getBoundingClientRect();
		return { cx: r.left + r.width / 2, cy: r.top + r.height / 2 };
	}

	function sample() {
		if (!wordEl || !N) return;
		const w = 'field' in wordEl.dataset ? fieldGrid(wordEl, N) : sampleWord(wordEl, N);
		if (!w) return;
		const first = !word;
		word = w;
		for (let i = 0; i < N; i++) {
			const p = w.points[i];
			// Each dot keeps its own scatter, so measuring again mid-entrance moves none.
			sx[i] = p.x + (jx[i] / 160) * w.r * 3;
			sy[i] = p.y + (jy[i] / 70) * w.r * 5;
			idelay[i] = (p.x / Math.max(1, w.w)) * 600 + (jx[i] / 160 + 0.5) * 90;
		}
		if (first) {
			intro = reduced ? INTRO : 0;
			wordReady = reduced;
		}
		wake();
	}

	/*
	 * The frame loop sleeps when nothing moves. Scrolling, resizing, pointing at
	 * a dot or changing the arrangement wakes it.
	 */
	let wake = () => {};
	// The lens: dots near the pointer swell and part, easing in and out.
	const lens = { x: 0, y: 0, tx: 0, ty: 0, k: 0, on: false };
	const LENS_R = 74;

	let lastKey = '';
	$effect(() => {
		const L = lay;
		const s = step;
		if (!L || !s || !res) return;
		const key = `${s.id}:${W}x${H}`;
		const sizeOnly = lastKey.split(':')[0] === s.id;
		lastKey = key;
		retarget(L, s, sizeOnly);
	});
	$effect(() => {
		const f = focus;
		const s = step;
		if (!s || alphaTo.length !== N) return;
		for (let i = 0; i < N; i++) alphaTo[i] = f ? (isDim(i) ? 0.14 : 1) : 1;
		wake();
	});

	onMount(() => {
		reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
		const narrowQuery = window.matchMedia('(max-width: 1023px)');
		const onNarrow = () => (narrow = narrowQuery.matches);
		onNarrow();
		narrowQuery.addEventListener('change', onNarrow);
		res = colorResolver();
		alloc(N);
		paintHero();
		if (lay && step) retarget(lay, step, true);

		const ctx = canvasEl!.getContext('2d')!;
		let dpr = 1;
		let vw = 0;
		let vh = 0;
		const fit = () => {
			dpr = Math.min(2, window.devicePixelRatio || 1);
			vw = canvasEl!.clientWidth;
			vh = canvasEl!.clientHeight;
			canvasEl!.width = Math.round(vw * dpr);
			canvasEl!.height = Math.round(vh * dpr);
		};
		fit();

		let resampleTimer = 0;
		// Turning a phone settles its width a moment after the resize event.
		const refit = () => {
			fit();
			sample();
		};
		document.fonts?.ready.then(() => sample());
		const onResize = () => {
			fit();
			wake();
			clearTimeout(resampleTimer);
			resampleTimer = window.setTimeout(refit, 160);
		};
		window.addEventListener('resize', onResize);

		let lastSize = '';
		const ro = new ResizeObserver(() => {
			if (!wordEl) return;
			const size = `${wordEl.offsetWidth}x${wordEl.offsetHeight}`;
			if (size === lastSize) return;
			lastSize = size;
			clearTimeout(resampleTimer);
			resampleTimer = window.setTimeout(refit, 120);
		});
		if (wordEl) ro.observe(wordEl);

		const mo = new MutationObserver(() => {
			res?.reset();
			paintHero();
			if (lay && step) retarget(lay, step, true);
			wake();
		});
		mo.observe(document.documentElement, { attributes: true, attributeFilter: ['class', 'style', 'data-theme'] });

		let visible = true;
		const io = new IntersectionObserver((entries) => {
			for (const e of entries) seen.set(e.target, e.isIntersecting);
			visible = [...seen.values()].some(Boolean);
			if (visible) wake();
		});
		const seen = new Map<Element, boolean>();
		if (wordEl) io.observe(wordEl.closest('section') ?? wordEl);
		if (storyEl) io.observe(storyEl);

		let raf = 0;
		let last = 0;
		let awakeUntil = 0;
		// Follows the scroll position with a short lag, which turns wheel steps
		// into one continuous fall. Direct on touch, where the finger leads.
		let follow = -1;
		const direct = window.matchMedia('(pointer: coarse)').matches;
		wake = () => {
			awakeUntil = performance.now() + 340;
			if (raf || !visible) return;
			last = performance.now();
			raf = requestAnimationFrame(frame);
		};
		const onScroll = () => {
			if (heading !== null) arriving();
			wake();
		};
		window.addEventListener('scroll', onScroll, { passive: true });

		const frame = (now: number) => {
			raf = 0;
			const dt = Math.min(64, Math.max(1, now - last));
			last = now;
			const toward = (ms: number) => 1 - Math.exp(-dt / ms);
			const n = cx.length;
			const story = storyEl?.getBoundingClientRect();
			const span = vh * 0.75;
			const goal = story ? clamp01((span - story.top) / span) : 0;
			follow = follow < 0 || reduced || direct ? goal : follow + (goal - follow) * toward(85);
			if (Math.abs(goal - follow) < 0.0008) follow = goal;
			const tt = follow;
			let busy =
				now < awakeUntil ||
				tt !== goal ||
				now - moveStart < MOVE + SPREAD + 60;
			// The entrance advances by frames shown, not by the clock: a phone still
			// busy loading holds it instead of skipping to its end.
			if (intro >= 0 && intro < INTRO) {
				if (intro > 0) wordReady = true;
				intro += dt;
				busy = true;
			}
			lens.k += ((lens.on ? 1 : 0) - lens.k) * toward(lens.on ? 110 : 160);
			lens.x += (lens.tx - lens.x) * toward(60);
			lens.y += (lens.ty - lens.y) * toward(60);
			if (lens.k > 0.004) busy = true;
			else lens.k = 0;
			if (Math.abs(tt - t) > 0.004 || (tt === 1 && t !== 1) || (tt === 0 && t !== 0)) t = tt;

			// A step starts when its mark crosses this line, and its bar fills until
			// the next mark does, so every bar runs from empty to full.
			let trigger = vh * 0.58;
			let marks: number[];
			if (narrow) {
				// Each step holds from halfway to it until halfway to the next.
				const { top, len } = scene();
				trigger = 1;
				marks = Array.from({ length: steps.length + 1 }, (_, k) => top + (k - 0.5) * len);
			} else {
				marks = stepEls.map((el) => {
					if (!el) return Infinity;
					const r = (el.firstElementChild ?? el).getBoundingClientRect();
					return r.top + r.height / 2;
				});
				marks.push((story?.bottom ?? 0) - (vh - trigger));
			}
			let a = 0;
			const prog = stepEls.map((_, k) => {
				if (marks[k] < trigger) a = k;
				return clamp01((trigger - marks[k]) / Math.max(1, marks[k + 1] - marks[k]));
			});
			if (a !== active) {
				active = a;
				hover = null;
				peek = null;
				pin = null;
			}
			if (prog.some((p, k) => Math.abs(p - progress[k]) > 0.004)) progress = prog;

			ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
			ctx.clearRect(0, 0, vw, vh);
			if (n && placed) {
				settle(now);
				const wf = wordFrame();
				const br = boxEl?.getBoundingClientRect();
				const hasWord = !!(word && wf && word.points.length === n);
				const hw = word ? word.w / 2 : 0;
				const hh = word ? word.h / 2 : 0;
				const fade = toward(70);
				for (let i = 0; i < n; i++) {
					const gap = alphaTo[i] - alpha[i];
					if (Math.abs(gap) < 0.004) alpha[i] = alphaTo[i];
					else {
						alpha[i] += gap * fade;
						busy = true;
					}
				}
				let hx = 0;
				let hy = 0;
				let hr = 0;
				for (let i = 0; i < n; i++) {
					let wx = 0;
					let wy = 0;
					let ia = 1;
					if (hasWord) {
						const ik = easeOut(clamp01((intro - idelay[i]) / 460));
						const p = word!.points[i];
						const lx = sx[i] + (p.x - sx[i]) * ik - hw;
						const ly = sy[i] + (p.y - sy[i]) * ik - hh;
						wx = wf!.cx + lx;
						wy = wf!.cy + ly;
						ia = ik;
					}
					const d0 = (i / n) * 0.45;
					let k = hasWord ? clamp01((tt - d0) / 0.55) : 1;
					k = reduced ? (tt > 0.5 ? 1 : 0) : ease(k);
					const chx = (br?.left ?? 0) + cx[i];
					const chy = (br?.top ?? 0) + cy[i];
					const arc = Math.sin(Math.PI * k);
					let x = hasWord ? wx + (chx - wx) * k + arc * jx[i] : chx;
					let y = hasWord ? wy + (chy - wy) * k + arc * jy[i] : chy;
					let r = hasWord ? word!.r + (cr[i] - word!.r) * k : cr[i];
					if (lens.k && k === 0) {
						const dx = x - lens.x;
						const dy = y - lens.y;
						const dist = Math.hypot(dx, dy);
						if (dist < LENS_R) {
							const f = lens.k * (0.5 + 0.5 * Math.cos((Math.PI * dist) / LENS_R));
							r *= 1 + 0.42 * f;
							if (dist > 1) {
								x += (dx / dist) * f * 7;
								y += (dy / dist) * f * 7;
							}
						}
					}
					if (x < -20 || y < -20 || x > vw + 20 || y > vh + 20) continue;
					const o = i * 4;
					const mix = (c: number) => heroCol[o + c] + (colCur[o + c] - heroCol[o + c]) * k;
					const al = mix(3) * (ia + (1 - ia) * k) * (1 + (alpha[i] - 1) * k);
					if (al <= 0.01) continue;
					ctx.fillStyle = `rgba(${mix(0) | 0},${mix(1) | 0},${mix(2) | 0},${al.toFixed(3)})`;
					ctx.beginPath();
					ctx.arc(x, y, Math.max(0.6, r), 0, Math.PI * 2);
					ctx.fill();
					if (hover && hover.i === i) {
						hx = x;
						hy = y;
						hr = r;
					}
				}
				if (hover && hr) {
					ctx.lineWidth = 1.5;
					ctx.strokeStyle =
						hover.where === 'word'
							? 'rgba(255,255,255,0.95)'
							: getComputedStyle(document.documentElement).getPropertyValue('--foreground') || '#000';
					ctx.beginPath();
					ctx.arc(hx, hy, Math.max(4, hr * 1.9), 0, Math.PI * 2);
					ctx.stroke();
					if (Math.abs(hx - hover.x) > 0.5 || Math.abs(hy - hover.y) > 0.5) hover = { ...hover, x: hx, y: hy };
				}
			}
			if (visible && busy) raf = requestAnimationFrame(frame);
		};
		wake();

		return () => {
			if (raf) cancelAnimationFrame(raf);
			clearTimeout(resampleTimer);
			wake = () => {};
			window.removeEventListener('resize', onResize);
			window.removeEventListener('scroll', onScroll);
			narrowQuery.removeEventListener('change', onNarrow);
			ro.disconnect();
			mo.disconnect();
			io.disconnect();
			res?.destroy();
		};
	});

	let pointerType = $state('mouse');
	function pickWord(e: PointerEvent) {
		pointerType = e.pointerType;
		const f = wordFrame();
		if (swipe?.turned || !word || !f || t > 0.02 || !wordReady) return;
		const x = e.clientX - f.cx + word.w / 2;
		const y = e.clientY - f.cy + word.h / 2;
		let best = -1;
		let bd = (word.pitch * 1.1) ** 2;
		word.points.forEach((p, i) => {
			const dd = (p.x - x) ** 2 + (p.y - y) ** 2;
			if (dd < bd) {
				bd = dd;
				best = i;
			}
		});
		if (!reduced && e.pointerType === 'mouse') {
			if (!lens.on && lens.k < 0.05) {
				lens.x = e.clientX;
				lens.y = e.clientY;
			}
			lens.tx = e.clientX;
			lens.ty = e.clientY;
			lens.on = true;
		}
		hover = best >= 0 ? { i: best, x: e.clientX, y: e.clientY, where: 'word' } : null;
		wake();
	}
	function pickChart(e: PointerEvent) {
		pointerType = e.pointerType;
		if (swipe?.turned || !boxEl || !lay || t < 0.98) return;
		const r = boxEl.getBoundingClientRect();
		const x = e.clientX - r.left;
		const y = e.clientY - r.top;
		let best = -1;
		let bd = Math.max(lay.pitch * 0.75, e.pointerType === 'mouse' ? 7 : 14) ** 2;
		for (let i = 0; i < cx.length; i++) {
			const dd = (cx[i] - x) ** 2 + (cy[i] - y) ** 2;
			if (dd < bd) {
				bd = dd;
				best = i;
			}
		}
		hover = best >= 0 ? { i: best, x: e.clientX, y: e.clientY, where: 'chart' } : null;
		wake();
	}
	function open() {
		if (!hover) return;
		if (pointerType !== 'mouse' && tapped !== hover.i) {
			tapped = hover.i;
			return;
		}
		goto(localizedPath(`/incidentes/${items[hover.i].id}`, l.lang));
	}
	$effect(() => {
		const el = wordEl;
		if (!el) return;
		const leave = () => {
			hover = null;
			lens.on = false;
			wake();
		};
		el.addEventListener('pointermove', pickWord);
		el.addEventListener('pointerdown', pickWord);
		el.addEventListener('pointerleave', leave);
		el.addEventListener('click', open);
		return () => {
			el.removeEventListener('pointermove', pickWord);
			el.removeEventListener('pointerdown', pickWord);
			el.removeEventListener('pointerleave', leave);
			el.removeEventListener('click', open);
		};
	});
	$effect(() => {
		if (t <= 0.02) return;
		lens.on = false;
		if (hover?.where === 'word') hover = null;
	});

	const hoverIt = $derived(hover ? items[hover.i] : null);
	const ariaFor = (s: Step) => `${s.label}: ${s.groups.map((g) => `${g.label || l.L('incidentes', 'incidents')} ${g.items.length}`).join(', ')}.`;
	const showYear = (k: string, gi: number, n: number, w: number) =>
		w >= 26 || gi === 0 || gi === n - 1 || (Number(k) % 5 === 0 && n - 1 - gi >= 3 && gi >= 3);
	/** Where the pinned scene starts and ends in the viewport and how far apart its steps are. */
	const scene = () => {
		const r = innerEl?.getBoundingClientRect();
		return r ? { top: r.top, end: r.bottom, len: (r.height - (stageEl?.offsetHeight ?? 0)) / (steps.length - 1) } : { top: 0, end: 0, len: 1 };
	};
	const goStep = (k: number) => {
		if (narrow) {
			const { top, len } = scene();
			travel(window.scrollY + top + k * len);
		} else stepEls[k]?.firstElementChild?.scrollIntoView({ behavior: reduced ? 'auto' : 'smooth', block: 'center' });
	};

	/** Where the page is heading, so that a second swipe counts from there. */
	let heading: number | null = null;
	let arrival = 0;
	function travel(to: number) {
		heading = to;
		hover = null;
		window.scrollTo({ top: to, behavior: reduced ? 'auto' : 'smooth' });
		arriving();
	}
	function arriving() {
		clearTimeout(arrival);
		arrival = window.setTimeout(() => (heading = null), 140);
	}
	/** One screen on or back: the hero, each step, and what follows them. */
	function turn(way: 1 | -1) {
		const { top, end, len } = scene();
		const stops = [0, ...steps.map((_, k) => window.scrollY + top + k * len), window.scrollY + end];
		const from = heading ?? window.scrollY;
		const to = way > 0 ? stops.find((y) => y > from + 4) : stops.findLast((y) => y < from - 4);
		if (to !== undefined) travel(to);
	}

	// Under a finger the hero and the pinned scene go one screen per swipe, up or
	// down; sideways moves between steps, as tapping a tab does. The rest of the
	// page scrolls freely.
	let swipe: { x: number; y: number; turned: boolean } | null = null;
	const TURN = 18;
	function swipeStart(e: TouchEvent) {
		const { clientX: x, clientY: y } = e.touches[0];
		swipe = !narrow || e.touches.length > 1 ? null : { x, y, turned: false };
		// A new step redraws the chart. If the finger rested on a part that goes
		// away, its events stop reaching the scene but still belong to this swipe.
		const { target } = e;
		target?.addEventListener('touchmove', hold, { passive: false });
		const release = () => target?.removeEventListener('touchmove', hold);
		target?.addEventListener('touchend', release, { once: true });
		target?.addEventListener('touchcancel', release, { once: true });
	}
	const hold = (e: Event) => {
		if (swipe?.turned && e.cancelable) e.preventDefault();
	};
	function swipeMove(e: TouchEvent) {
		if (!swipe || e.touches.length > 1) return;
		const dx = e.touches[0].clientX - swipe.x;
		const dy = e.touches[0].clientY - swipe.y;
		if (!swipe.turned) {
			const upright = Math.abs(dy) >= Math.abs(dx);
			const on = e.target instanceof Element ? e.target : null;
			// Pulling down at the top refreshes, and the left edge goes back: both are the browser's.
			if (upright ? dy > 0 && window.scrollY < 4 : swipe.x < 24 || on?.closest('.legend, .hero')) return void (swipe = null);
			if (Math.abs(upright ? dy : dx) >= TURN) {
				swipe.turned = true;
				if (upright) turn(dy < 0 ? 1 : -1);
				else if (steps[active - Math.sign(dx)]) goStep(active - Math.sign(dx));
			}
		}
		if (e.cancelable) e.preventDefault();
	}
	const swipeEnd = () => (swipe = null);
	$effect(() => {
		const parts = [heroEl, stageEl].filter((el) => !!el);
		for (const el of parts) {
			el.addEventListener('touchstart', swipeStart, { passive: true });
			el.addEventListener('touchmove', swipeMove, { passive: false });
			el.addEventListener('touchend', swipeEnd);
			el.addEventListener('touchcancel', swipeEnd);
		}
		return () => {
			clearTimeout(arrival);
			for (const el of parts) {
				el.removeEventListener('touchstart', swipeStart);
				el.removeEventListener('touchmove', swipeMove);
				el.removeEventListener('touchend', swipeEnd);
				el.removeEventListener('touchcancel', swipeEnd);
			}
		};
	});
	const labelsOpacity = $derived(clamp01((t - 0.82) / 0.18));
</script>

<Hero
	dotted={wordReady}
	pointing={hover?.where === 'word'}
	total={N}
	since={firstYear}
	recent={isRecent.filter(Boolean).length}
	confirmed={items.filter((it) => it.evidence_level === 'confirmed').length}
	bind:wordEl
/>

<Rail>
	<section bind:this={storyEl} class="story mx-auto max-w-6xl px-5 sm:px-6">
		<div bind:this={innerEl} class="inner lg:grid lg:grid-cols-[minmax(0,21rem)_minmax(0,1fr)] lg:gap-x-12">
			<div bind:this={stageEl} class="stage">
				<div class="chart lg:sticky lg:top-0 lg:z-10 lg:col-start-2 lg:row-start-1 lg:flex lg:h-svh lg:flex-col lg:self-start lg:bg-background lg:pt-20 lg:pb-10">
					<nav aria-label={l.L('Pasos', 'Steps')} class="tabs grid grid-cols-5 gap-1.5 max-[360px]:grid-cols-[0.7fr_1fr_0.8fr_1fr_1fr] sm:gap-3">
						{#each steps as s, k (s.id)}
							<button type="button" class="group flex min-h-[44px] min-w-0 flex-col justify-center text-left outline-none transition-transform duration-150 ease-[var(--ease-out)] active:scale-[0.97]" onclick={() => goStep(k)} aria-current={active === k ? 'step' : undefined}>
								<span class="block truncate text-[11px] font-semibold transition-colors sm:text-xs {active === k ? 'text-foreground' : 'text-muted-foreground group-hover:text-foreground'}">
									<span class="tnum hidden opacity-50 sm:inline">0{k + 1}&nbsp;</span>{s.short}
								</span>
								<span class="mt-1.5 block h-[3px] overflow-hidden rounded-full bg-border group-focus-visible:ring-2 group-focus-visible:ring-ring">
									<span class="block h-full origin-left rounded-full bg-brand max-lg:transition-transform max-lg:duration-300 max-lg:ease-[var(--ease-out)]" style="transform: scaleX({k < active || (narrow && k === active) ? 1 : k === active ? Math.max(0.06, progress[k]) : 0})"></span>
								</span>
							</button>
						{/each}
					</nav>
					<div class="cap flex h-5 items-baseline justify-between gap-3 text-xs lg:mt-3" style="opacity: {labelsOpacity}">
						<p class="tnum font-semibold text-foreground">{l.fmt(N)} {l.L('incidentes', 'incidents')}</p>
					</div>
					<!-- svelte-ignore a11y_click_events_have_key_events, a11y_no_static_element_interactions, a11y_no_noninteractive_element_interactions -->
					<div
						bind:this={boxEl}
						bind:clientWidth={W}
						bind:clientHeight={H}
						class="box relative min-h-0 scroll-only:pointer-events-none scroll-only:**:pointer-events-none lg:mt-2 lg:flex-1 {hover?.where === 'chart' ? 'cursor-pointer' : ''}"
						role="img"
						aria-label={ariaFor(step)}
						onpointermove={pickChart}
						onpointerdown={pickChart}
						onpointerleave={(e) => {
							if (e.pointerType !== 'mouse' || hover?.where !== 'chart') return;
							hover = null;
							wake();
						}}
						onclick={open}
					>
						{#if lay}
							{#key `${step.id}-${W}-${H}`}
								<div class="labels pointer-events-none absolute inset-0" style="opacity: {labelsOpacity}">
									{#if lay.kind === 'columns'}
										{#each lay.boxes as b, gi (b.key)}
											{@const g = step.groups[gi]}
											<span class="tnum absolute -translate-x-1/2 -translate-y-full text-[10px] font-semibold sm:text-[11px] {g.key === peak?.key ? 'text-foreground' : 'text-muted-foreground'}" style="left: {b.tx}px; top: {b.ty}px">{g.items.length}</span>
											{#if showYear(g.key, gi, lay.boxes.length, b.w)}
												<a href={g.href} class="pointer-events-auto tnum absolute -translate-x-1/2 text-[10px] font-semibold whitespace-nowrap text-muted-foreground outline-none hover:text-brand focus-visible:text-brand sm:text-[11px]" style="left: {b.x}px; top: {b.y}px">{b.w >= 26 || gi === 0 || gi === lay.boxes.length - 1 || g.key === 'undated' ? g.label : `’${g.label.slice(2)}`}</a>
											{/if}
										{/each}
										{#if lay.base}<span class="absolute inset-x-0 h-px bg-border" style="top: {lay.base + 3}px"></span>{/if}
									{:else}
										{#each lay.boxes as b, gi (b.key)}
											{@const g = step.groups[gi]}
											<!-- svelte-ignore a11y_no_static_element_interactions -->
											<svelte:element
												this={g.href ? 'a' : 'button'}
												href={g.href}
												type={g.href ? undefined : 'button'}
												class="absolute flex max-w-full items-baseline gap-1.5 rounded font-semibold text-foreground outline-none hover:text-brand focus-visible:ring-2 focus-visible:ring-ring {lay.kind === 'ledger' ? `text-left text-[13px] leading-4 *:pointer-events-auto ${lay.stacked ? 'flex-col !gap-0' : ''}` : 'pointer-events-auto text-[13px] leading-none lg:gap-2'}"
												style="left: {b.x}px; top: {b.y}px{lay.kind === 'ledger' ? '; right: 0' : ''}"
												onclick={g.href ? undefined : () => togglePin({ by: 'group', key: g.key })}
												{...peeks({ by: 'group', key: g.key })}
											>
												<span class={lay.kind === 'ledger' ? '' : 'truncate'} style={lay.kind === 'ledger' ? `width: ${b.w}px` : undefined}>{g.label}</span>
												<span class="tnum font-normal text-muted-foreground {lay.kind === 'ledger' ? `text-xs leading-4 ${lay.stacked ? '' : 'ml-auto'}` : ''}">{l.fmt(g.items.length)} · {share(g.items.length)}</span>
											</svelte:element>
										{/each}
									{/if}
								</div>
							{/key}
						{/if}
					</div>
				</div>

				<ol class="lg:relative lg:col-start-1 lg:row-start-1">
					{#each steps as s, k (s.id)}
						{@const c = copy[k]}
						<li bind:this={stepEls[k]} class="lg:flex lg:min-h-[96svh] lg:flex-col lg:justify-center lg:py-16 {k === steps.length - 1 ? 'lg:min-h-[140svh] lg:pb-[calc(4rem+44svh)]' : ''}">
							<div class="step" class:on={active === k} class:past={k < active}>
								<div class="part head">
									<p class="eyebrow relative flex items-center gap-3 text-xs font-semibold text-brand">
										<Node on={active === k} />
										<span class="tnum">0{k + 1}</span>
										<span class="h-px w-8 bg-brand/40"></span>
										<span>{s.label}</span>
									</p>
									<p class="figure-num tnum fig text-[clamp(4.5rem,9vw,8.5rem)] leading-[0.82] lg:mt-5 font-bold tracking-[-0.05em] text-foreground">{c.fig}</p>
									<p class="say text-lg leading-snug lg:mt-4 font-semibold text-foreground">{c.text}</p>
									<p class="sub text-sm leading-relaxed text-muted-foreground lg:mt-2">{c.sub}</p>
								</div>
								<div class="part foot">
									{#if c.facts.length}
										<dl class="facts text-xs lg:mt-5 lg:space-y-2 lg:border-t lg:border-border lg:pt-3.5">
											{#each c.facts as fact (fact.label)}
												<div class="lg:flex lg:items-baseline lg:justify-between lg:gap-3">
													<dt class="text-muted-foreground">{fact.label}</dt>
													<dd class="tnum font-semibold lg:text-right text-foreground">{fact.value}</dd>
												</div>
											{/each}
										</dl>
									{/if}
									{#if s.legend}
										<ul class="legend flex gap-1.5 lg:mt-5 lg:flex-wrap">
											{#each catLegend as cat (cat.key)}
												<li>
													<button
														type="button"
														aria-pressed={pin?.by === 'cat' && pin.key === cat.key}
														class="inline-flex min-h-[34px] items-center gap-1.5 rounded-full whitespace-nowrap px-3 py-1 text-xs transition-[transform,background-color,color] duration-150 ease-[var(--ease-out)] outline-none active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-ring {focus?.key === cat.key ? 'bg-foreground text-background' : 'bg-muted/50 text-muted-foreground hover:bg-muted hover:text-foreground'}"
														onclick={() => togglePin({ by: 'cat', key: cat.key })}
														{...peeks({ by: 'cat', key: cat.key })}
													>
														<span class="size-2 rounded-full" style="background: {cat.color}"></span>
														{cat.label}
													</button>
												</li>
											{/each}
										</ul>
									{/if}
									<a href={c.link.href} class="{textLink} lg:mt-6">{c.link.text}<ArrowRight class="size-4 transition-transform group-hover:translate-x-0.5" /></a>
								</div>
							</div>
						</li>
					{/each}
				</ol>
			</div>
		</div>
	</section>
	{@render children?.()}
</Rail>

<canvas bind:this={canvasEl} class="pointer-events-none fixed inset-0 z-20 h-full w-full" aria-hidden="true"></canvas>

{#if hover && hoverIt}
	{@const onWine = hover.where === 'word'}
	{@const below = hover.y < 165}
	{@const hasActor = !!hoverIt.actor && hoverIt.actor_type !== 'unknown'}
	<div
		class="pointer-events-none fixed z-30 w-64 max-w-[calc(100vw-1.5rem)] rounded-lg px-3.5 py-2.5 shadow-lg sm:w-72 {onWine ? 'bg-hero-foreground text-hero' : 'bg-foreground text-background'} {below ? 'translate-y-4' : '-translate-y-full'}"
		style="left: clamp(0.75rem, {hover.x - 128}px, calc(100vw - 16.75rem)); top: {below ? hover.y + 6 : hover.y - 14}px"
	>
		<p class="flex items-center justify-between gap-2 text-[10.5px] font-semibold tracking-[0.06em] uppercase opacity-70">
			<span>{formatDate(hoverIt.date, l.lang) ?? l.t.recent.undated}</span>
			{#if hoverIt.sources > 0}
				<span class="tnum">{hoverIt.sources} {hoverIt.sources === 1 ? l.L('fuente', 'source') : l.L('fuentes', 'sources')}</span>
			{/if}
		</p>
		<p class="mt-1 line-clamp-2 text-[13px] leading-snug font-semibold">{hoverIt.title}</p>
		<p class="mt-1 truncate text-xs opacity-75">
			{hoverIt.victim ?? l.t.recent.unknownTarget}{#if hasActor}{' · '}{hoverIt.actor}{/if}
		</p>
		{#if pointerType !== 'mouse'}
			<p class="mt-1.5 border-t border-current/15 pt-1 text-[10.5px] font-semibold opacity-80">
				{l.L('Toca de nuevo para abrir el caso →', 'Tap again to open case →')}
			</p>
		{/if}
	</div>
{/if}

<style>
	@media (min-width: 1024px) {
		.inner {
			padding-left: var(--rail-w);
		}
		.stage {
			display: contents;
		}
		.step {
			opacity: 0.2;
			transition: opacity 300ms ease;
		}
		.step.on {
			opacity: 1;
		}
	}
	/*
	 * Narrow screens: one pinned scene per step. Headline, chart and facts share
	 * the viewport and change together while the page scrolls underneath, so no
	 * text is ever cut by the chart.
	 */
	@media (max-width: 1023px) {
		.inner {
			height: calc(100svh + 4 * 45svh);
		}
		.stage {
			position: sticky;
			top: 0;
			z-index: 10;
			display: grid;
			grid-template-columns: minmax(0, 1fr);
			grid-template-rows: auto auto auto minmax(0, 1fr) auto;
			height: 100svh;
			margin-inline: calc(-1 * var(--px));
			padding: 0.5rem var(--px) 2.4rem;
			background: var(--background);
			/* Covers the strip a collapsed browser toolbar uncovers. */
			box-shadow: 0 5rem 0 var(--background);
			/* Makes room for the navbar, which returns when scrolling up. */
			transform: translateY(calc(var(--pin) * 0.74));
			transition: transform 300ms var(--ease-out);
		}
		.chart,
		ol,
		li,
		.step {
			display: contents;
		}
		.tabs {
			grid-row: 1;
		}
		.part {
			grid-column: 1;
			opacity: 0;
			visibility: hidden;
			transform: translateY(14px);
			transition:
				opacity 120ms ease,
				transform 120ms ease,
				visibility 0s 120ms;
		}
		.past .part {
			transform: translateY(-14px);
		}
		.on .part {
			opacity: 1;
			visibility: visible;
			transform: none;
			transition:
				opacity 280ms var(--ease-out) 100ms,
				transform 420ms var(--ease-out) 100ms,
				visibility 0s 100ms;
		}
		.head {
			grid-row: 2;
			display: grid;
			grid-template-columns: auto minmax(0, 1fr);
			align-content: start;
			align-items: end;
			column-gap: 1rem;
			margin-top: 1rem;
		}
		.eyebrow {
			display: none;
		}
		.fig {
			font-size: clamp(3.6rem, 19vw, 6.5rem);
		}
		.say {
			font-size: clamp(1.0625rem, 4.2vw, 1.375rem);
			line-height: 1.18;
			text-wrap: balance;
		}
		.sub {
			grid-column: 1 / -1;
			margin-top: 0.8rem;
			font-size: clamp(0.875rem, 2.4vw, 1rem);
			line-height: 1.4;
			text-wrap: pretty;
		}
		/* The hero has just given the total. */
		.cap {
			display: none;
		}
		.box {
			grid-row: 4;
			margin-top: 1.5rem;
		}
		.foot {
			grid-row: 5;
			display: flex;
			flex-direction: column;
			justify-content: flex-end;
			margin-top: 0.75rem;
		}
		.facts {
			display: grid;
			grid-template-columns: 1fr 1fr;
			column-gap: 1rem;
			padding-top: 0.6rem;
		}
		.legend {
			order: -1;
			overflow-x: auto;
			overscroll-behavior-x: contain;
			scrollbar-width: none;
			margin-inline: calc(-1 * var(--px));
			padding: 0 var(--px) 0.7rem;
			mask-image: linear-gradient(to right, transparent, #000 var(--px), #000 calc(100% - 2.5rem), transparent);
		}
	}
	@media (min-width: 640px) and (max-width: 1023px) and (min-height: 601px) {
		.stage {
			padding-bottom: 3.5rem;
			transform: translateY(calc(var(--pin) * 1.05));
		}
	}
	/* On a phone one figure per screen is enough: the pages behind it hold the rest. */
	@media (max-width: 639px) {
		.facts {
			display: none;
		}
	}
	/* Short phones keep the headline, the chart and the way on. */
	@media (max-width: 1023px) and (max-height: 600px) {
		.sub,
		.facts {
			display: none;
		}
	}
	/* Phones on their side: headline left, chart right. */
	@media (max-width: 1023px) and (max-height: 480px) {
		.stage {
			grid-template-columns: minmax(0, 15rem) minmax(0, 1fr);
			grid-template-rows: auto auto minmax(0, 1fr);
			column-gap: 2rem;
			padding-bottom: 0.75rem;
		}
		.tabs {
			grid-column: 1 / -1;
		}
		.legend {
			display: none;
		}
		.head {
			grid-template-columns: 1fr;
			row-gap: 0.75rem;
		}
		.box {
			grid-column: 2;
			grid-row: 2 / span 2;
		}
		.foot {
			grid-row: 3;
		}
	}
	.labels {
		animation: fade-in 260ms var(--ease-out) 420ms both;
	}
	@keyframes fade-in {
		from {
			opacity: 0;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.labels {
			animation: none;
		}
		.step,
		.stage {
			transition: none;
		}
		.part,
		.past .part {
			transform: none;
		}
	}
</style>
