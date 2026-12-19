<script lang="ts">
	/**
	 * Record totals hanging from the thread, drawn as dot rows on one shared
	 * scale (1 dot = 10) paired with factual context notes.
	 */
	import { onMount } from 'svelte';
	import { ArrowRight } from '@lucide/svelte';

	import { localizedPath } from '$lib/seo';
	import type { LandingData } from '$lib/landing/types';
	import { monthIndex, pct } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import Node from './Node.svelte';

	let { data }: { data: LandingData } = $props();
	const l = useLocale();

	const UNIT = 10;
	const totalInc = $derived(data.incidents.length || 1);
	const recentFrom = $derived.by(() => {
		const m = data.byMonth.slice(-12)[0];
		return m ? m.year * 12 + m.month - 1 : Infinity;
	});
	const last12Count = $derived(data.incidents.filter((it) => (monthIndex(it.date) ?? -1) >= recentFrom).length);
	const sectorCount = $derived(
		new Set(data.incidents.map((it) => it.sector).filter((s) => s && s !== 'unknown' && s !== 'other')).size
	);
	const attributedShare = $derived(
		data.incidents.filter((it) => it.actor_id && it.actor_type !== 'unknown').length / totalInc
	);
	const medianSources = $derived.by(() => {
		const xs = data.incidents.map((i) => i.sources).sort((a, b) => a - b);
		return xs.length ? xs[Math.floor(xs.length / 2)] : 0;
	});
	const avgSources = $derived(
		(data.summary.sources / Math.max(1, data.summary.incidents)).toFixed(1).replace('.', l.lang === 'es' ? ',' : '.')
	);

	const figures = $derived([
		{
			key: 'inc',
			label: l.t.stats.incidents,
			value: data.summary.incidents,
			note: l.L(`${l.fmt(last12Count)} en los últimos 12 meses`, `${l.fmt(last12Count)} in the last 12 months`),
			href: '/incidentes'
		},
		{
			key: 'org',
			label: l.L('Organizaciones afectadas', 'Affected organizations'),
			value: data.summary.organizations,
			note: l.L(`distribuidas en ${sectorCount} sectores`, `across ${sectorCount} sectors`),
			href: '/victimas'
		},
		{
			key: 'act',
			label: l.t.stats.actors,
			value: data.summary.actors,
			note: l.L(`atribuidos en ${pct(attributedShare)} de los casos`, `attributed in ${pct(attributedShare)} of cases`),
			href: '/atacantes'
		},
		{
			key: 'src',
			label: l.L('Fuentes citadas', 'Cited sources'),
			value: data.summary.sources,
			note: l.L(`${avgSources} por incidente · mediana ${medianSources}`, `${avgSources} per incident · median ${medianSources}`),
			href: '/estadisticas'
		}
	]);

	let seen = $state<Record<string, boolean>>({});
	let listEl = $state<HTMLElement | null>(null);
	onMount(() => {
		if (!listEl) return;
		const io = new IntersectionObserver(
			(entries) => {
				for (const e of entries) {
					const k = (e.target as HTMLElement).dataset.key;
					if (e.isIntersecting && k) seen[k] = true;
				}
			},
			{ threshold: 0.25 }
		);
		listEl.querySelectorAll<HTMLElement>('[data-key]').forEach((n) => io.observe(n));
		return () => io.disconnect();
	});
</script>

<section class="mx-auto max-w-6xl px-5 pt-24 sm:px-6 sm:pt-32">
	<div class="inner">
		<header class="relative flex flex-wrap items-baseline justify-between gap-x-6 gap-y-2">
			<span class="anchor h-10 sm:h-12"><Node size="lg" on /></span>
			<div>
				<h2 class="text-3xl font-bold tracking-[-0.035em] text-foreground sm:text-5xl">{l.L('Resumen del registro', 'Record summary')}</h2>
				<p class="mt-2.5 max-w-xl text-sm leading-relaxed text-muted-foreground">
					{l.L('Todas las cifras a una misma escala para comparar volumen de incidentes, objetivos, actores y respaldo documental.', 'Every figure on one shared scale to compare incident volume, targets, actors and source coverage.')}
				</p>
			</div>
			<p class="flex items-center gap-2 text-xs text-muted-foreground">
				<span class="size-[7px] rounded-full bg-brand"></span>
				{l.L(`1 punto = ${UNIT}`, `1 dot = ${UNIT}`)}
			</p>
		</header>

		<ul bind:this={listEl} class="mt-12 space-y-10 sm:mt-14 sm:space-y-12">
			{#each figures as f (f.key)}
				{@const n = Math.max(1, Math.round(f.value / UNIT))}
				<li data-key={f.key} class="figure grid grid-cols-[minmax(0,1fr)] items-start gap-x-10 gap-y-4 md:grid-cols-[minmax(0,15rem)_minmax(0,1fr)]" class:seen={seen[f.key]}>
					<a href={localizedPath(f.href, l.lang)} class="group block outline-none focus-visible:ring-2 focus-visible:ring-ring">
						<span class="figure-num tnum block text-5xl leading-[0.9] font-bold tracking-[-0.04em] text-foreground sm:text-6xl">{l.fmt(f.value)}</span>
						<span class="mt-2 inline-flex items-center gap-1.5 text-sm font-semibold text-foreground group-hover:text-brand">
							{f.label}
							<ArrowRight class="size-3.5 opacity-0 transition-all group-hover:translate-x-0.5 group-hover:opacity-100" />
						</span>
						<span class="mt-1 block text-xs text-muted-foreground">{f.note}</span>
					</a>
					<div class="dots md:pt-2" role="img" aria-label="{l.fmt(f.value)} {f.label} · {n} {l.L('puntos', 'dots')}">
						{#each Array.from({ length: n }, (_, i) => i) as i (i)}
							<span class="dot" style="--i: {Math.min(i, 90)}"></span>
						{/each}
					</div>
				</li>
			{/each}
		</ul>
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
	.dots {
		--d: 8px;
		display: grid;
		grid-template-columns: repeat(auto-fill, var(--d));
		gap: 5px;
		max-width: calc(40 * (var(--d) + 5px));
	}
	@media (min-width: 640px) {
		.dots {
			--d: 10px;
			gap: 6px;
			max-width: calc(40 * (var(--d) + 6px));
		}
	}
	.dot {
		width: var(--d);
		height: var(--d);
		border-radius: 9999px;
		background: var(--brand);
	}
	@media (prefers-reduced-motion: no-preference) {
		.dot {
			scale: 0;
			transition: scale 420ms cubic-bezier(0.34, 1.56, 0.64, 1);
			transition-delay: calc(var(--i) * 9ms);
		}
		.seen .dot {
			scale: 1;
		}
	}
</style>
