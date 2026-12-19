<script lang="ts">
	/**
	 * Who attacks, how activity waves evolved, and structural repeat targeting:
	 * 1. Interactive alluvial flow (Actor type → Category → Sector).
	 * 2. Most active actors over time (dot-wave lanes with All / 24m toggle).
	 * 3. Repeat victimization (53 orgs hit 2+ times account for 46% of cases).
	 */
	import { ArrowRight } from '@lucide/svelte';

	import { actorTypeLabel, formatDate, sectorLabel } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import EntityMark from '$lib/components/EntityMark.svelte';
	import type { LandingData, RegistryIncident } from '$lib/landing/types';
	import { buildFlow, dayNumber, fromDayNumber, monthIndex, pct, textLink } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import FlowDiagram from './FlowDiagram.svelte';
	import Node from './Node.svelte';

	let { data }: { data: LandingData } = $props();
	const l = useLocale();
	const flow = $derived(buildFlow(data.incidents));

	// ── Actor wave lanes ─────────────────────────────────────────────────────
	let spanMode = $state<'all' | '24m'>('all');
	const named = (it: RegistryIncident) => !!it.actor_id && it.actor_type !== 'unknown';

	const lastMonthIdx = $derived.by(() => {
		const m = data.byMonth[data.byMonth.length - 1];
		return m ? m.year * 12 + m.month - 1 : 0;
	});
	const cutoffMonth = $derived(spanMode === '24m' ? lastMonthIdx - 23 : -Infinity);

	const scopedInc = $derived(
		data.incidents.filter((it) => {
			if (!named(it)) return false;
			if (spanMode === 'all') return true;
			const mi = monthIndex(it.date);
			return mi != null && mi >= cutoffMonth;
		})
	);

	const datedDays = $derived(
		data.incidents.map((it) => dayNumber(it.date)).filter((d): d is number => d != null)
	);
	const maxDay = $derived(datedDays.length ? Math.max(...datedDays) : 0);
	const minDayAll = $derived(datedDays.length ? Math.min(...datedDays) : 0);
	const d0 = $derived(spanMode === '24m' ? Math.max(minDayAll, maxDay - 730) : minDayAll);
	const d1 = $derived(Math.max(d0 + 1, maxDay));

	type Cluster = { id: string; x: number; items: RegistryIncident[] };
	let trackW = $state(0);
	// Dynamic pixel-aware merge gap so numbered wave circles never collide on narrow tracks
	const clusterGap = $derived(trackW > 0 ? Math.max(0.025, 34 / trackW) : 0.055);
	function clusterDots(pts: { it: RegistryIncident; x: number }[], gap: number): Cluster[] {
		const out: Cluster[] = [];
		for (const p of pts) {
			const prev = out[out.length - 1];
			if (prev && p.x - prev.x < gap) {
				prev.items.push(p.it);
				prev.x = (prev.x * (prev.items.length - 1) + p.x) / prev.items.length;
			} else {
				out.push({ id: p.it.id, x: p.x, items: [p.it] });
			}
		}
		return out;
	}

	const actorMeta = $derived(new Map(data.actors.map((a) => [a.id, a])));
	const lanes = $derived.by(() => {
		const gap = clusterGap;
		const grouped = new Map<string, RegistryIncident[]>();
		for (const it of scopedInc) {
			if (!it.actor_id) continue;
			const list = grouped.get(it.actor_id);
			if (list) list.push(it);
			else grouped.set(it.actor_id, [it]);
		}
		return [...grouped.entries()]
			.sort((a, b) => b[1].length - a[1].length)
			.slice(0, 6)
			.map(([id, own]) => {
				const meta = actorMeta.get(id);
				const pts = own
					.map((it) => {
						const dn = dayNumber(it.date);
						const x = dn != null ? Math.min(1, Math.max(0, (dn - d0) / (d1 - d0))) : 0;
						return { it, x };
					})
					.sort((a, b) => a.x - b.x);
				return {
					id,
					name: meta?.name ?? own[0]?.actor ?? '—',
					logo: meta?.logo_path ?? null,
					kind: own[0]?.actor_type ?? meta?.actor_type ?? null,
					count: own.length,
					clusters: clusterDots(pts, gap)
				};
			});
	});
	const maxCluster = $derived(Math.max(2, ...lanes.flatMap((a) => a.clusters.map((c) => c.items.length))));
	const nodeSize = (n: number) => (n <= 1 ? 10 : Math.round(18 + Math.sqrt((n - 1) / maxCluster) * 14));

	const axisFmt = $derived(
		spanMode === '24m'
			? new Intl.DateTimeFormat(l.locale, { month: 'short', year: '2-digit' })
			: new Intl.DateTimeFormat(l.locale, { year: 'numeric' })
	);
	const axisTicks = $derived.by(() => {
		const count = 5;
		return Array.from({ length: count }, (_, i) => {
			const frac = i / (count - 1);
			const day = Math.round(d0 + frac * (d1 - d0));
			return { key: i, x: frac, label: axisFmt.format(fromDayNumber(day)).replace('.', '') };
		});
	});

	let hoveredCluster = $state<{ actor: string; cluster: Cluster } | null>(null);
	let hoveredActor = $state<string | null>(null);

	// ── Repeat victimization ─────────────────────────────────────────────────
	const totalInc = $derived(data.incidents.length || 1);
	const rs = $derived(data.repeatStats);
	const repeatShareInc = $derived(rs.incidents_on_repeat_victims / totalInc);
	const repeatShareOrg = $derived(rs.repeat_victims / Math.max(1, rs.unique_victims));
	const topTargets = $derived(data.targets.slice(0, 8));
	const maxTargetCount = $derived(Math.max(1, ...topTargets.map((t) => t.count)));
</script>

<section class="mx-auto max-w-6xl px-5 pt-28 sm:px-6 sm:pt-36">
	<div class="inner">
		<header class="relative flex flex-wrap items-end justify-between gap-x-6 gap-y-3">
			<span class="anchor h-10 sm:h-12"><Node size="lg" on /></span>
			<div class="min-w-0">
				<h2 class="text-3xl font-bold tracking-[-0.035em] text-foreground sm:text-5xl">
					{l.L('Quién ataca y quién recibe el golpe', 'Who attacks and who gets hit')}
				</h2>
				<p class="mt-2.5 max-w-2xl text-sm leading-relaxed text-muted-foreground">
					{l.L(
						'Cómo se conectan el tipo de actor, la categoría del incidente y el sector objetivo — y cómo los mismos blancos reaparecen en el tiempo.',
						'How actor type, incident category and target sector connect — and how the same targets are hit repeatedly.'
					)}
				</p>
			</div>
			<a href={localizedPath('/atacantes', l.lang)} class={textLink}>
				{l.L('Ver actores', 'All actors')}
				<ArrowRight class="size-4 transition-transform group-hover:translate-x-0.5" />
			</a>
		</header>

		<!-- 1. Alluvial flow -->
		<div class="mt-12">
			<FlowDiagram {flow} />
		</div>

		<!-- 2. Actor activity waves over time -->
		<div class="mt-20 border-t border-border pt-14">
			<div class="flex flex-wrap items-end justify-between gap-4">
				<div>
					<h3 class="text-xl font-bold tracking-[-0.025em] text-foreground sm:text-2xl">
						{l.L('Actores más activos en el tiempo', 'Most active actors over time')}
					</h3>
					<p class="mt-1.5 max-w-xl text-sm text-muted-foreground">
						{l.L(
							'Cada punto es un incidente atribuido; los nodos numerados agrupan oleadas en fechas cercanas.',
							'Each dot is an attributed incident; numbered nodes group waves occurring close together.'
						)}
					</p>
				</div>
				<div class="inline-flex rounded-full border border-border bg-muted/40 p-0.5 text-xs font-semibold" role="group" aria-label={l.L('Periodo', 'Time span')}>
					<button
						type="button"
						class="min-h-[36px] rounded-full px-3.5 py-1 transition-[transform,background-color,color] duration-150 ease-[var(--ease-out)] active:scale-[0.97] {spanMode === 'all' ? 'bg-foreground text-background' : 'text-muted-foreground hover:text-foreground'}"
						aria-pressed={spanMode === 'all'}
						onclick={() => (spanMode = 'all')}
					>
						{l.L('Todo el registro', 'All time')}
					</button>
					<button
						type="button"
						class="min-h-[36px] rounded-full px-3.5 py-1 transition-[transform,background-color,color] duration-150 ease-[var(--ease-out)] active:scale-[0.97] {spanMode === '24m' ? 'bg-foreground text-background' : 'text-muted-foreground hover:text-foreground'}"
						aria-pressed={spanMode === '24m'}
						onclick={() => (spanMode = '24m')}
					>
						{l.L('Últimos 24 meses', 'Last 24 months')}
					</button>
				</div>
			</div>

			<div class="mt-4 flex min-h-8 items-center text-xs text-muted-foreground" aria-live="polite">
				{#if hoveredCluster}
					{@const n = hoveredCluster.cluster.items.length}
					{@const first = hoveredCluster.cluster.items[0]}
					{@const last = hoveredCluster.cluster.items[n - 1]}
					{#if n === 1}
						<p class="flex flex-wrap items-baseline gap-x-2 gap-y-0.5">
							<span class="font-semibold text-brand">{hoveredCluster.actor}</span>
							<span class="tnum text-muted-foreground">{formatDate(first.date, l.lang) ?? l.t.recent.undated}</span>
							<span class="font-medium text-foreground">{first.title}</span>
							{#if first.victim}<span class="text-muted-foreground">· {first.victim}</span>{/if}
						</p>
					{:else}
						<p class="flex flex-wrap items-baseline gap-x-2 gap-y-0.5">
							<span class="font-semibold text-brand">{hoveredCluster.actor}</span>
							<span class="tnum font-semibold text-foreground">{n} {l.L('incidentes', 'incidents')}</span>
							<span class="tnum text-muted-foreground">
								({formatDate(first.date, l.lang) ?? ''} – {formatDate(last.date, l.lang) ?? ''})
							</span>
							<span class="truncate text-muted-foreground">· {first.victim ?? first.title}</span>
						</p>
					{/if}
				{:else}
					<p>
						<span class="hidden md:inline">{l.L('Pasa el cursor por un punto o nodo para inspeccionar la oleada; haz clic para abrir el caso.', 'Hover a dot or node to inspect the wave; click to open the case.')}</span>
						<span class="md:hidden">{l.L('Toca cualquier punto o nodo numerado para abrir el caso más reciente de esa oleada.', 'Tap any dot or numbered node to open the latest case in that wave.')}</span>
					</p>
				{/if}
			</div>

			<ul class="mt-3 space-y-5">
				{#each lanes as a (a.id)}
					<li
						class="grid grid-cols-[minmax(0,1fr)] items-center gap-x-6 gap-y-2 transition-opacity duration-200 md:grid-cols-[minmax(0,13.5rem)_minmax(0,1fr)] {hoveredActor && hoveredActor !== a.id ? 'opacity-35' : ''}"
						onmouseenter={() => (hoveredActor = a.id)}
						onmouseleave={() => (hoveredActor = null)}
					>
						<a href={localizedPath(`/atacantes/${a.id}`, l.lang)} class="group flex min-w-0 items-center gap-2.5 outline-none focus-visible:ring-2 focus-visible:ring-ring">
							<EntityMark name={a.name} src={a.logo} size="sm" tone="brand" />
							<span class="min-w-0 flex-1">
								<span class="block truncate text-sm font-semibold text-foreground group-hover:text-brand">{a.name}</span>
								<span class="block truncate text-[11px] text-muted-foreground">
									{actorTypeLabel(a.kind, l.lang)} · <span class="tnum font-semibold text-foreground">{a.count}</span>
								</span>
							</span>
						</a>

						<div class="relative h-10 px-4">
							<span class="pointer-events-none absolute inset-x-0 top-1/2 h-px -translate-y-1/2 bg-border"></span>
							<div class="relative h-full w-full">
								{#each a.clusters as c (c.id)}
									{@const n = c.items.length}
									{@const sz = nodeSize(n)}
									{@const lead = c.items[n - 1]}
									{@const active = hoveredCluster?.cluster.id === c.id}
									<a
										href={localizedPath(`/incidentes/${lead.id}`, l.lang)}
										class="lane-node tnum absolute top-1/2 inline-flex -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full border-2 border-background font-bold text-primary-foreground outline-none transition-transform duration-150 ease-[var(--ease-out)] active:scale-95 focus-visible:ring-2 focus-visible:ring-ring {n > 1 ? 'bg-brand text-[10px] shadow-xs' : 'bg-brand/85'} {active ? 'z-20 scale-120' : n > 1 ? 'z-10' : ''}"
										style="left: {c.x * 100}%; width: {sz}px; height: {sz}px"
										aria-label="{a.name}: {n > 1 ? `${n} ${l.L('incidentes', 'incidents')}` : lead.title}"
										onmouseenter={() => (hoveredCluster = { actor: a.name, cluster: c })}
										onmouseleave={() => (hoveredCluster = null)}
										onfocus={() => (hoveredCluster = { actor: a.name, cluster: c })}
										onblur={() => (hoveredCluster = null)}
									>
										{#if n > 1}{n}{/if}
									</a>
								{/each}
							</div>
						</div>
					</li>
				{/each}
			</ul>

			<div class="mt-3 grid grid-cols-[minmax(0,1fr)] md:grid-cols-[minmax(0,13.5rem)_minmax(0,1fr)] md:gap-x-6">
				<div class="hidden md:block"></div>
				<div bind:clientWidth={trackW} class="relative h-5 border-t border-border/60 px-4">
					<div class="relative h-full w-full">
						{#each axisTicks as tick, idx (tick.key)}
							<span
								class="tnum absolute top-1.5 text-[11px] font-medium text-muted-foreground {idx === 0 ? 'translate-x-0' : idx === axisTicks.length - 1 ? '-translate-x-full' : '-translate-x-1/2'}"
								style="left: {tick.x * 100}%"
							>
								{tick.label}
							</span>
						{/each}
					</div>
				</div>
			</div>
		</div>

		<!-- 3. Repeat victimization -->
		{#if topTargets.length > 0}
			<div class="mt-20 border-t border-border pt-14">
				<div class="flex flex-wrap items-end justify-between gap-4">
					<div>
						<h3 class="text-xl font-bold tracking-[-0.025em] text-foreground sm:text-2xl">
							{l.L('Reincidencia: las mismas instituciones caen una y otra vez', 'Repeat targets: the same institutions get hit again and again')}
						</h3>
						<p class="mt-1.5 max-w-2xl text-sm text-muted-foreground">
							{l.L(
								`${l.fmt(rs.repeat_victims)} de ${l.fmt(rs.unique_victims)} organizaciones (${pct(repeatShareOrg)}) sufrieron más de un incidente (${l.fmt(rs.victims_3_plus)} tres o más veces) y concentran ${pct(repeatShareInc)} de todo el registro.`,
								`${l.fmt(rs.repeat_victims)} of ${l.fmt(rs.unique_victims)} organizations (${pct(repeatShareOrg)}) suffered more than one incident (${l.fmt(rs.victims_3_plus)} three or more times), accounting for ${pct(repeatShareInc)} of the entire registry.`
							)}
						</p>
					</div>
					<a href={localizedPath('/victimas', l.lang)} class={textLink}>
						{l.L('Ver todas las organizaciones', 'All organizations')}
						<ArrowRight class="size-4 transition-transform group-hover:translate-x-0.5" />
					</a>
				</div>

				<div class="mt-8 grid grid-cols-1 gap-x-10 gap-y-4 sm:grid-cols-2">
					{#each topTargets as target (target.id)}
						<a
							href={localizedPath(`/victimas/${target.id}`, l.lang)}
							class="group flex min-w-0 items-center gap-3.5 rounded-lg border border-transparent px-2 py-2 outline-none transition-colors hover:border-border hover:bg-muted/30 focus-visible:ring-2 focus-visible:ring-ring"
						>
							<EntityMark name={target.name} src={target.logo_path} size="sm" />
							<div class="min-w-0 flex-1">
								<div class="flex items-baseline justify-between gap-2">
									<span class="truncate text-sm font-semibold text-foreground group-hover:text-brand">{target.name}</span>
									<span class="tnum shrink-0 text-sm font-bold text-foreground">{l.fmt(target.count)}</span>
								</div>
								<div class="mt-1 flex items-center justify-between gap-2">
									<span class="truncate text-xs text-muted-foreground">
										{sectorLabel(target.sector, l.lang)}{#if target.public_service} · {l.L('Servicio público', 'Public service')}{/if}
									</span>
									<span class="flex shrink-0 gap-1" aria-hidden="true">
										{#each Array.from({ length: maxTargetCount }, (_, i) => i) as i (i)}
											<span class="size-1.5 rounded-full {i < target.count ? 'bg-brand' : 'bg-border'}"></span>
										{/each}
									</span>
								</div>
							</div>
						</a>
					{/each}
				</div>
			</div>
		{/if}
	</div>
</section>

<style>
	.inner {
		padding-left: var(--rail-w);
	}
	.anchor {
		position: absolute;
		top: 0;
		left: 0;
		width: 0;
	}
	@media (hover: hover) and (pointer: fine) {
		.lane-node:hover {
			transform: translate(-50%, -50%) scale(1.18);
		}
	}
</style>
