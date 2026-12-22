<script lang="ts">
	/**
	 * Record totals as four piles of dots on one shared scale (1 dot = 10), all
	 * standing on the same baseline so their heights compare at a glance.
	 */
	import { localizedPath } from '$lib/seo';
	import type { LandingData } from '$lib/landing/types';
	import { enter, monthIndex, pct } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import Section from './Section.svelte';

	let { data }: { data: LandingData } = $props();
	const l = useLocale();

	const UNIT = 10;
	const PER = 10;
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

	/** Rows of a pile from the top down; the partial row, if any, sits on top. */
	const rowsOf = (value: number) => {
		const n = Math.max(1, Math.round(value / UNIT));
		const rows = Math.ceil(n / PER);
		return Array.from({ length: rows }, (_, r) => (r === 0 && n % PER ? n % PER : PER));
	};
</script>

<Section title={l.L('Resumen del registro', 'Record summary')} lead={l.L('Todas las cifras a una misma escala para comparar volumen de incidentes, objetivos, actores y respaldo documental.', 'Every figure on one shared scale to compare incident volume, targets, actors and source coverage.')}>
	<p class="mt-10 flex items-center gap-2 text-xs text-muted-foreground sm:mt-12">
		<span class="size-[9px] rounded-full bg-brand"></span>
		{l.L(`1 punto = ${UNIT}`, `1 dot = ${UNIT}`)}
	</p>
	<ul class="piles mt-6" {@attach enter()}>
		{#each figures as f, i (f.key)}
			{@const rows = rowsOf(f.value)}
			<li class="min-w-0">
				<a href={localizedPath(f.href, l.lang)} class="pile" style="--c: {i}">
					<span class="block">
						<span class="figure-num tnum block text-[clamp(2.75rem,5.4vw,4.25rem)] font-bold text-foreground">{l.fmt(f.value)}</span>
						<span class="name mt-3 block text-sm font-semibold text-foreground">{f.label}</span>
						<span class="mt-0.5 block text-xs text-muted-foreground">{f.note}</span>
					</span>
					<span class="dots" aria-hidden="true">
						{#each rows as n, r (r)}
							<span class="row" style="--r: {rows.length - 1 - r}; --n: {n}"></span>
						{/each}
					</span>
				</a>
			</li>
		{/each}
	</ul>
</Section>

<style>
	.piles {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 3rem 1.5rem;
	}
	.pile {
		display: flex;
		height: 100%;
		flex-direction: column;
		justify-content: space-between;
		gap: 1.5rem;
		border-bottom: 1px solid var(--border);
		padding-bottom: 6px;
		outline: none;
		transition:
			border-color 150ms ease,
			transform 160ms var(--ease-out);
	}
	.pile:active {
		transform: scale(0.985);
	}
	.pile:focus-visible {
		border-color: var(--brand);
	}
	.dots {
		display: flex;
		flex-direction: column;
	}
	/* One element per row: the dots are a repeating gradient, cut at n of 10. */
	.row {
		width: calc(var(--n) * 10%);
		aspect-ratio: var(--n);
		background: radial-gradient(circle closest-side, var(--brand) 70%, transparent 80%) 0 0 / calc(100% / var(--n)) 100%;
		transition:
			opacity 320ms var(--ease-out),
			transform 520ms var(--ease-out);
		transition-delay: calc(var(--c) * 60ms + var(--r) * 38ms);
	}
	:global([data-enter='wait']) .row {
		opacity: 0;
		transform: translateY(-28px);
	}
	@media (min-width: 900px) {
		.piles {
			grid-template-columns: repeat(4, minmax(0, 1fr));
			gap: 2.25rem;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.pile:hover {
			border-color: var(--brand);
		}
		.name {
			transition: color 150ms ease;
		}
		.pile:hover .name {
			color: var(--brand);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		:global([data-enter='wait']) .row {
			transform: none;
		}
	}
</style>
