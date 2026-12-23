<script lang="ts">
	/**
	 * Interactive Actor ↔ Sector Orbit (extracted from Constelación).
	 * On narrow screens both rings open into facing columns. Outer ring: most active named actors; inner ring: target sectors; curved
	 * threads weighted by incident count; center readout updates on hover/focus.
	 */
	import { actorTypeLabel } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import type { RegistryActor, RegistryIncident } from '$lib/landing/types';
	import { OTHER, buildFlow, flowNameOf, pct } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import FigureHead from '../FigureHead.svelte';

	let {
		incidents,
		actors: rawActors
	}: {
		incidents: RegistryIncident[];
		actors: RegistryActor[];
	} = $props();
	const l = useLocale();

	const flow = $derived(buildFlow(incidents));

	let stage = $state<HTMLElement>();
	let box = $state({ W: 0, H: 0 });
	$effect(() => {
		if (!stage) return;
		const measure = () => {
			const r = stage!.getBoundingClientRect();
			box = { W: r.width, H: r.height };
		};
		const ro = new ResizeObserver(measure);
		ro.observe(stage);
		measure();
		return () => ro.disconnect();
	});
	const compact = $derived(box.W > 0 && box.W < 760);

	const actors = $derived(rawActors.filter((a) => a.actor_type !== 'unknown').slice(0, compact ? 6 : 10));
	const aMax = $derived(Math.max(1, ...actors.map((a) => a.count)));
	const sectors = $derived(compact ? flow.nodes.sector.filter((s) => s.key !== OTHER).slice(0, 5) : flow.nodes.sector);
	const sMax = $derived(Math.max(1, ...sectors.map((s) => s.count)));

	type Pair = { a: number; s: number; n: number };
	const pairs = $derived.by(() => {
		const m = new Map<string, Pair>();
		for (const it of incidents) {
			const a = actors.findIndex((x) => x.id === it.actor_id);
			if (a < 0) continue;
			const s = sectors.findIndex((x) => x.key === flow.keyOf.sector(it));
			if (s < 0) continue;
			const id = `${a}|${s}`;
			const hit = m.get(id);
			if (hit) hit.n++;
			else m.set(id, { a, s, n: 1 });
		}
		return [...m.values()].sort((x, y) => x.n - y.n);
	});
	const pMax = $derived(Math.max(1, ...pairs.map((p) => p.n)));
	const ringTotal = $derived(pairs.reduce((n, p) => n + p.n, 0));
	const profile = $derived(
		actors.map((a, i) => {
			const mine = pairs.filter((p) => p.a === i).sort((x, y) => y.n - x.n);
			const cats = new Map<string, number>();
			for (const it of incidents) if (it.actor_id === a.id && it.category) cats.set(it.category, (cats.get(it.category) ?? 0) + 1);
			const cat = [...cats.entries()].sort((x, y) => y[1] - x[1])[0];
			return { sector: mine[0], category: cat?.[0] ?? null };
		})
	);

	const A_WIDE = [-90, 90, 168, -12, -122, 58, 192, 12, -58, 122];
	const S_WIDE = [-90, -132, -48, 90, 132, 48, 180];
	/** On a phone the rings open into two facing columns, whose names never meet. */
	const ROW = 72;

	const geo = $derived.by(() => {
		const { W, H } = box;
		if (!W) return null;
		const cx = W / 2;
		if (compact) return { cx, cy: H - 74, rxIn: W / 2, ryIn: 0, rxOut: 0, ryOut: 0 };
		const cy = H / 2;
		const rxIn = Math.min(W * 0.2, 240);
		const ryIn = H * 0.27;
		// Leave the widest name its own width beside the ring, down to a ring that still surrounds the sectors.
		const label = Math.max(120, ...actors.map((a) => (a.name.length + 3) * aSize(a.count) * 0.56));
		const rxOut = Math.max(rxIn + 40, Math.min(W / 2 - label - 14, rxIn + 250));
		const ryOut = H / 2 - 50;
		return { cx, cy, rxIn, ryIn, rxOut, ryOut };
	});

	let drift = $state(0);
	const at = (rx: number, ry: number, deg: number) => {
		const g = geo!;
		const t = (deg * Math.PI) / 180;
		return { x: g.cx + rx * Math.cos(t), y: g.cy + ry * Math.sin(t), c: Math.cos(t), s: Math.sin(t) };
	};
	type Place = { x: number; y: number; lx: number; ang: number; mode: 'r' | 'l' | 't' | 'b' | 'start' | 'end' };
	function place(ang: number, p: { x: number; y: number; c: number; s: number }, chars: number, fs: number): Place {
		const side = Math.abs(p.c) > 0.62;
		if (side) return { x: p.x, y: p.y, lx: p.x, ang, mode: p.c > 0 ? 'r' : 'l' };
		const half = (chars * fs * 0.56 + 26) / 2;
		const lx = Math.max(half + 6, Math.min(box.W - half - 6, p.x));
		return { x: p.x, y: p.y, lx, ang, mode: p.s < 0 ? 't' : 'b' };
	}
	const aSize = (n: number) => (compact ? 11 + Math.sqrt(n / aMax) * 5 : 12 + Math.sqrt(n / aMax) * 9);
	const aPos = $derived(
		geo
			? actors.map((a, i) => {
					if (compact) return { x: 6, y: 34 + i * ROW, lx: 0, ang: 0, mode: 'start' as const };
					const ang = (A_WIDE[i] ?? 0) + drift;
					return place(ang, at(geo.rxOut, geo.ryOut, ang), a.name.length + 3, aSize(a.count));
				})
			: []
	);
	const sPos = $derived(
		geo
			? sectors.map((s, j) => {
					if (compact) return { x: box.W - 8, y: 34 + (j + 0.5) * ROW, lx: box.W, ang: 0, mode: 'end' as const };
					const ang = (S_WIDE[j] ?? 0) - drift * 0.6;
					return place(ang, at(geo.rxIn, geo.ryIn, ang), flowNameOf('sector', s.key, l.lang).length + 4, 12);
				})
			: []
	);
	const sR = (n: number) => 3 + Math.sqrt(n / sMax) * (compact ? 4 : 6);

	const threads = $derived.by(() => {
		if (!geo) return [];
		const g = geo;
		return pairs
			.map((p, k) => {
				const a = aPos[p.a];
				const s = sPos[p.s];
				if (!a || !s) return null;
				if (compact) return { ...p, k, d: `M${a.x},${a.y} C${g.cx},${a.y} ${g.cx},${s.y} ${s.x},${s.y}` };
				const d = Math.abs(((((a.ang - s.ang) % 360) + 540) % 360) - 180);
				const k2 = d / 180;
				const f = 1 - 0.55 * k2;
				const tw = 30 * k2;
				const c1 = at(g.rxOut * f, g.ryOut * f, a.ang + tw);
				const c2 = at(g.rxIn * f, g.ryIn * f, s.ang - tw);
				return { ...p, k, d: `M${a.x},${a.y} C${c1.x},${c1.y} ${c2.x},${c2.y} ${s.x},${s.y}` };
			})
			.filter((t) => t != null);
	});

	type Focus = { kind: 'a' | 's'; i: number } | null;
	let focus = $state<Focus>(null);
	const lit = (p: Pair) => !focus || (focus.kind === 'a' ? p.a === focus.i : p.s === focus.i);
	const actorOn = (i: number) => !focus || (focus.kind === 'a' ? focus.i === i : pairs.some((p) => p.a === i && p.s === focus!.i));
	const sectorOn = (j: number) => !focus || (focus.kind === 's' ? focus.i === j : pairs.some((p) => p.s === j && p.a === focus!.i));
	const pairN = (a: number, s: number) => pairs.find((p) => p.a === a && p.s === s)?.n ?? 0;
	const fromActors = (j: number) => pairs.filter((p) => p.s === j).reduce((n, p) => n + p.n, 0);

	$effect(() => {
		if (!stage || matchMedia('(prefers-reduced-motion: reduce)').matches) return;
		let raf = 0;
		let last = 0;
		let visible = false;
		const t0 = performance.now();
		const io = new IntersectionObserver(([e]) => (visible = e.isIntersecting));
		io.observe(stage);
		const tick = (now: number) => {
			raf = requestAnimationFrame(tick);
			if (!visible || focus || now - last < 33) return;
			last = now;
			drift = 4 * Math.sin(((now - t0) / 1000) * ((2 * Math.PI) / 60));
		};
		raf = requestAnimationFrame(tick);
		return () => {
			cancelAnimationFrame(raf);
			io.disconnect();
		};
	});

	const sectorHref = (key: string) =>
		localizedPath(key === OTHER ? '/incidentes' : `/incidentes?sector=${encodeURIComponent(key)}`, l.lang);
	const LABEL_SHIFT: Record<Place['mode'], string> = {
		r: 'translate(10px, -50%)',
		l: 'translate(calc(-100% - 10px), -50%)',
		t: 'translate(-50%, calc(-100% - 9px))',
		b: 'translate(-50%, 9px)',
		start: 'translate(0, calc(-100% - 6px))',
		end: 'translate(-100%, calc(-100% - 8px))'
	};
</script>

{#if actors.length > 0 && sectors.length > 0}
	<div>
		<FigureHead
			title={l.L('Quién ataca a qué sector', 'Who targets which sector')}
			note={l.L('Los actores con más incidentes y los sectores a los que apuntan. Señalar un nombre aísla sus conexiones; seleccionarlo abre su registro o sus incidentes.', 'The actors with the most incidents and the sectors they target. Pointing at a name isolates its connections; selecting it opens its record or its incidents.')}
		/>

		<div bind:this={stage} class="orbit relative mt-4 h-[38rem] w-full lg:h-[42rem]">
			{#if geo}
				<svg class="pointer-events-none absolute inset-0 h-full w-full overflow-visible" width={box.W} height={box.H} aria-hidden="true">
					{#if !compact}<ellipse class="ring" cx={geo.cx} cy={geo.cy} rx={geo.rxOut} ry={geo.ryOut} fill="none" stroke="var(--foreground)" stroke-width="1" />
					<ellipse class="ring dotted" cx={geo.cx} cy={geo.cy} rx={geo.rxIn} ry={geo.ryIn} fill="none" stroke="var(--foreground)" stroke-width="1.25" />{/if}
					{#each threads as th (th.a + '|' + th.s)}
						{@const on = lit(th)}
						<path
							d={th.d}
							class="thread"
							fill="none"
							stroke={focus && on ? 'var(--brand)' : 'var(--foreground)'}
							stroke-linecap="round"
							stroke-width={(focus && on ? 1.2 : 0.6) + (th.n / pMax) * (focus && on ? 3.4 : 2.4)}
							style="opacity: {focus ? (on ? 0.85 : 0.04) : 0.1 + (th.n / pMax) * 0.3}"
						/>
					{/each}
					{#each sectors as s, j (s.key)}
						{@const p = sPos[j]}
						{#if p}
							<circle class="node" cx={p.x} cy={p.y} r={sR(s.count)} fill="var(--card)" stroke="var(--foreground)" stroke-width="1.5" style="opacity: {sectorOn(j) ? 1 : 0.3}" />
						{/if}
					{/each}
				</svg>

				<ul class="pointer-events-none absolute inset-0 z-20" aria-label={l.L('Actores más activos', 'Most active actors')}>
					{#each actors as a, i (a.id)}
						{@const p = aPos[i]}
						{#if p}
							<li>
								<span class="star pointer-events-none absolute rounded-full bg-brand" style="left: {p.x}px; top: {p.y}px; --s: {5 + Math.sqrt(a.count / aMax) * 6}px; opacity: {actorOn(i) ? 1 : 0.3}"></span>
								<a
									href={localizedPath(`/atacantes/${a.id}`, l.lang)}
									class="{compact ? 'sector-chip' : ''} pointer-events-auto absolute inline-flex items-baseline rounded font-semibold tracking-[-0.02em] outline-none {p.mode === 'r' || p.mode === 'l' ? 'w-max leading-tight' : 'whitespace-nowrap'} transition-[opacity,color] duration-200 focus-visible:ring-2 focus-visible:ring-ring {focus?.kind === 'a' && focus.i === i ? 'text-brand' : 'text-foreground'}"
									style="left: {p.lx}px; top: {p.y}px; transform: {LABEL_SHIFT[p.mode]}; font-size: {aSize(a.count)}px; opacity: {actorOn(i) ? 1 : 0.28}{p.mode === 'r' || p.mode === 'l' ? `; max-width: ${box.W / 2 - geo.rxOut - 10}px` : ''}"
									onmouseenter={() => (focus = { kind: 'a', i })}
									onmouseleave={() => (focus = null)}
									onfocus={() => (focus = { kind: 'a', i })}
									onblur={() => (focus = null)}
								>
									{a.name}<sup class="tnum ml-1 text-[10px] font-semibold text-muted-foreground">{focus?.kind === 's' && pairN(i, focus.i) ? `${pairN(i, focus.i)} / ` : ''}{a.count}</sup>
								</a>
							</li>
						{/if}
					{/each}
				</ul>

				<ul class="pointer-events-none absolute inset-0 z-20" aria-label={l.L('Sectores', 'Sectors')}>
					{#each sectors as s, j (s.key)}
						{@const p = sPos[j]}
						{#if p}
							<li>
								<a
									href={sectorHref(s.key)}
									class="sector-chip pointer-events-auto absolute rounded px-1 text-[13px] leading-tight font-medium {compact ? 'w-max max-w-[8.5rem] text-right' : 'whitespace-nowrap'} outline-none transition-[opacity,color] duration-200 focus-visible:ring-2 focus-visible:ring-ring {focus?.kind === 's' && focus.i === j ? 'text-brand' : 'text-foreground/80'}"
									style="left: {p.lx}px; top: {p.y}px; transform: {LABEL_SHIFT[p.mode]}; opacity: {sectorOn(j) ? 1 : 0.3}"
									onmouseenter={() => (focus = { kind: 's', i: j })}
									onmouseleave={() => (focus = null)}
									onfocus={() => (focus = { kind: 's', i: j })}
									onblur={() => (focus = null)}
								>
									{flowNameOf('sector', s.key, l.lang)}
									<span class="tnum ml-1 text-xs text-muted-foreground">{#if focus?.kind === 'a' && pairN(focus.i, j)}<span class="text-foreground">{pairN(focus.i, j)}</span> / {/if}{s.count}</span>
								</a>
							</li>
						{/if}
					{/each}
				</ul>

				<div
					class="core pointer-events-none absolute z-10 flex -translate-x-1/2 -translate-y-1/2 flex-col items-center justify-center text-center"
					style="left: {geo.cx}px; top: {geo.cy}px; width: {Math.max(150, geo.rxIn * 2 - (compact ? 40 : 90))}px"
					aria-live="polite"
				>
					{#if focus?.kind === 'a'}
						{@const a = actors[focus.i]}
						{@const p = profile[focus.i]}
						<p class="text-[13px] font-medium text-muted-foreground">{actorTypeLabel(a.actor_type, l.lang)}</p>
						<p class="mt-1 text-lg leading-tight font-bold tracking-tight text-foreground sm:text-xl">{a.name}</p>
						<p class="mt-2 flex items-baseline gap-1.5">
							<span class="figure-num tnum text-4xl font-bold text-brand sm:text-5xl">{l.fmt(a.count)}</span>
							<span class="text-sm text-muted-foreground">{l.L('incidentes', 'incidents')} · {pct(a.count / Math.max(1, incidents.length))}</span>
						</p>
						{#if p.sector}<p class="mt-2 text-xs text-muted-foreground">{l.L('Sector principal', 'Main sector')}: <span class="font-semibold text-foreground">{flowNameOf('sector', sectors[p.sector.s].key, l.lang)} · {p.sector.n}</span></p>{/if}
						{#if p.category && !compact}<p class="text-xs text-muted-foreground">{l.L('Categoría principal', 'Main category')}: <span class="font-semibold text-foreground">{flowNameOf('category', p.category, l.lang)}</span></p>{/if}
					{:else if focus?.kind === 's'}
						{@const s = sectors[focus.i]}
						<p class="text-[13px] font-medium text-muted-foreground">{l.L('Sector', 'Sector')}</p>
						<p class="mt-1 text-lg leading-tight font-bold tracking-tight text-foreground sm:text-xl">{flowNameOf('sector', s.key, l.lang)}</p>
						<p class="mt-2 flex items-baseline gap-1.5">
							<span class="figure-num tnum text-4xl font-bold text-brand sm:text-5xl">{l.fmt(s.count)}</span>
							<span class="text-sm text-muted-foreground">{l.L('incidentes', 'incidents')} · {pct(s.count / Math.max(1, flow.total))}</span>
						</p>
						<p class="mt-2 text-xs text-muted-foreground">{l.L('De los actores del anillo', 'From the actors on the ring')}: <span class="font-semibold text-foreground">{fromActors(focus.i)}</span></p>
					{:else}
						<p class="figure-num tnum text-4xl font-bold tracking-tight text-foreground sm:text-5xl">{l.fmt(ringTotal)}</p>
						<p class="mt-2 max-w-[16rem] text-xs leading-snug text-muted-foreground">
							{l.L(`incidentes unen a los ${actors.length} actores más activos con ${sectors.length} sectores.`, `incidents join the ${actors.length} most active actors to ${sectors.length} sectors.`)}
						</p>
					{/if}
				</div>
			{/if}
		</div>
	</div>
{/if}

<style>
	/* Threads fade out behind the figure so it stays readable. */
	.core {
		padding: 1.5rem 0;
		background: radial-gradient(closest-side, var(--card) 55%, transparent);
	}
	.ring {
		opacity: 0.2;
	}
	.ring.dotted {
		stroke-dasharray: 2 5;
		opacity: 0.35;
	}
	.star {
		width: var(--s);
		height: var(--s);
		transform: translate(-50%, -50%);
		transition: opacity 250ms ease-out;
	}
	.sector-chip {
		background: color-mix(in oklch, var(--card) 88%, transparent);
	}
	.thread,
	.node {
		transition:
			opacity 240ms ease-out,
			stroke-width 240ms ease-out,
			stroke 240ms ease-out;
	}
</style>
