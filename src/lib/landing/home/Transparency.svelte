<script lang="ts">
	/**
	 * Evidence coverage & institutional silence:
	 * Explains how cases are verified and highlights the transparency gap
	 * (87% without an official statement; only 5% on public services).
	 * Deep source, attribution & completeness matrices live on /estadisticas.
	 */
	import { ArrowRight } from '@lucide/svelte';

	import { localizedPath } from '$lib/seo';
	import type { LandingData } from '$lib/landing/types';
	import { pct, textLink, tierOf, type EvidenceTier } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import Node from './Node.svelte';

	let { data }: { data: LandingData } = $props();
	const l = useLocale();

	const items = $derived(data.incidents);
	const total = $derived(items.length || 1);

	const tierCount = $derived.by(() => {
		const m: Record<EvidenceTier, number> = { official: 0, verified: 0, sourced: 0, none: 0 };
		for (const it of items) m[tierOf(it)]++;
		return m;
	});

	const tiers = $derived([
		{
			key: 'official' as const,
			n: tierCount.official,
			tone: 'var(--brand)',
			label: l.L('Con comunicado oficial', 'With official statement'),
			desc: l.L('La organización afectada se pronunció públicamente.', 'The affected organization made a public statement.')
		},
		{
			key: 'verified' as const,
			n: tierCount.verified,
			tone: 'color-mix(in oklch, var(--brand) 52%, var(--background))',
			label: l.L('Revisado por el registro', 'Reviewed by the registry'),
			desc: l.L('Verificado contra fuentes públicas, sin comunicado oficial.', 'Cross-checked against public sources, no official statement.')
		},
		{
			key: 'sourced' as const,
			n: tierCount.sourced,
			tone: 'color-mix(in oklch, var(--brand) 22%, var(--background))',
			label: l.L('Solo fuentes públicas', 'Public sources only'),
			desc: l.L('Documentado con fuentes citadas, aún sin revisión editorial.', 'Documented with cited sources, pending editorial review.')
		}
	]);

	// Institutional silence cross-cuts
	const noOfficial = $derived(items.filter((i) => i.official !== true).length);
	const pubTotal = $derived(items.filter((i) => i.public_service === true).length);
	const pubOfficial = $derived(items.filter((i) => i.public_service === true && i.official === true).length);
	const highTotal = $derived(
		items.filter((i) => i.severity === 'high' || i.severity === 'severe' || i.severity === 'emergency').length
	);
	const highOfficial = $derived(
		items.filter(
			(i) => (i.severity === 'high' || i.severity === 'severe' || i.severity === 'emergency') && i.official === true
		).length
	);
</script>

<section class="mx-auto max-w-6xl px-5 pt-28 sm:px-6 sm:pt-36">
	<div class="inner">
		<header class="relative flex flex-wrap items-end justify-between gap-x-6 gap-y-3">
			<span class="anchor h-10 sm:h-12"><Node size="lg" on /></span>
			<div class="min-w-0">
				<h2 class="text-3xl font-bold tracking-[-0.035em] text-foreground sm:text-5xl">
					{l.L('Evidencia y silencio institucional', 'Evidence and institutional silence')}
				</h2>
				<p class="mt-2.5 max-w-2xl text-sm leading-relaxed text-muted-foreground">
					{l.L(
						'Cada entrada se construye con fuentes públicas trazables. La ausencia de respuesta oficial no demuestra que un incidente no ocurrió, pero sí expone la brecha de transparencia.',
						'Every entry relies on traceable public sources. The lack of an official response does not prove an incident did not happen, but it reveals a severe transparency gap.'
					)}
				</p>
			</div>
			<a href={localizedPath('/acerca', l.lang)} class={textLink}>
				{l.L('Cómo se verifica', 'How we verify')}
				<ArrowRight class="size-4 transition-transform group-hover:translate-x-0.5" />
			</a>
		</header>

		<!-- 1. Evidence tiers proportional bar -->
		<div class="mt-10">
			<p class="text-xs font-semibold tracking-[0.12em] text-muted-foreground uppercase">
				{l.L('Respaldo de cada incidente', 'Backing for each incident')}
			</p>
			<div class="mt-3 flex h-7 w-full overflow-hidden rounded-md border border-border">
				{#each tiers as row (row.key)}
					{#if row.n > 0}
						<div class="h-full transition-[width] duration-300" style="width: {(row.n / total) * 100}%; background: {row.tone}"></div>
					{/if}
				{/each}
			</div>
			<dl class="mt-5 grid gap-5 sm:grid-cols-3">
				{#each tiers as row (row.key)}
					<div>
						<dt class="flex items-center gap-2 text-xs font-semibold text-foreground">
							<span class="size-2.5 shrink-0 rounded-full" style="background: {row.tone}"></span>
							{row.label}
						</dt>
						<dd class="mt-1.5 flex items-baseline gap-2">
							<span class="figure-num tnum text-3xl font-bold tracking-tight text-foreground">{pct(row.n / total)}</span>
							<span class="tnum text-xs text-muted-foreground">({l.fmt(row.n)})</span>
						</dd>
						<dd class="mt-1 text-xs leading-relaxed text-muted-foreground">{row.desc}</dd>
					</div>
				{/each}
			</dl>
		</div>

		<!-- 2. Institutional silence callouts -->
		<div class="mt-12 grid gap-6 border-t border-border pt-10 md:grid-cols-3">
			<div class="rounded-xl border border-border bg-card/60 p-5">
				<p class="figure-num tnum text-4xl leading-none font-bold tracking-[-0.04em] text-foreground">{pct(noOfficial / total)}</p>
				<p class="mt-2 text-sm font-semibold text-foreground">
					{l.L('Sin comunicado oficial', 'No official statement')}
				</p>
				<p class="mt-1 text-xs leading-relaxed text-muted-foreground">
					{l.L(
						`${l.fmt(noOfficial)} de ${l.fmt(items.length)} casos carecen de pronunciamiento público de la entidad afectada.`,
						`${l.fmt(noOfficial)} of ${l.fmt(items.length)} cases have no public statement from the affected entity.`
					)}
				</p>
			</div>

			<div class="rounded-xl border border-brand/25 bg-brand/[0.04] p-5">
				<p class="figure-num tnum text-4xl leading-none font-bold tracking-[-0.04em] text-brand">
					{pct(pubOfficial / Math.max(1, pubTotal))}
				</p>
				<p class="mt-2 text-sm font-semibold text-foreground">
					{l.L('Respuesta oficial en servicios públicos', 'Official response in public services')}
				</p>
				<p class="mt-1 text-xs leading-relaxed text-muted-foreground">
					{l.L(
						`Solo ${l.fmt(pubOfficial)} de ${l.fmt(pubTotal)} incidentes sobre servicios públicos tuvieron comunicado oficial.`,
						`Only ${l.fmt(pubOfficial)} of ${l.fmt(pubTotal)} public-service incidents received an official statement.`
					)}
				</p>
			</div>

			<div class="rounded-xl border border-border bg-card/60 p-5">
				<p class="figure-num tnum text-4xl leading-none font-bold tracking-[-0.04em] text-foreground">
					{pct(highOfficial / Math.max(1, highTotal))}
				</p>
				<p class="mt-2 text-sm font-semibold text-foreground">
					{l.L('Respuesta en casos de gravedad alta+', 'Response in high+ severity cases')}
				</p>
				<p class="mt-1 text-xs leading-relaxed text-muted-foreground">
					{l.L(
						`Apenas ${l.fmt(highOfficial)} de ${l.fmt(highTotal)} incidentes graves, severos o de emergencia fueron reconocidos públicamente.`,
						`Just ${l.fmt(highOfficial)} of ${l.fmt(highTotal)} high, severe or emergency incidents were publicly acknowledged.`
					)}
				</p>
			</div>
		</div>

		<p class="mt-6 text-xs leading-relaxed text-muted-foreground">
			{l.L('¿Buscas el detalle por tipo de fuente, confianza de atribución, matriz de completitud o tiempos de reporte?', 'Looking for source breakdowns, attribution confidence, completeness matrix or reporting delays?')}
			<a href={localizedPath('/estadisticas', l.lang)} class="mt-1.5 inline-flex min-h-[36px] items-center font-semibold text-brand hover:underline sm:mt-0 sm:ml-1.5 sm:inline">
				{l.L('Explorar análisis metodológico en Estadísticas →', 'Explore methodological charts in Statistics →')}
			</a>
		</p>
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
</style>
