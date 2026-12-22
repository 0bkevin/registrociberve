<script lang="ts">
	/**
	 * Institutional silence, drawn as one: a flat line with a tick per incident
	 * in date order, broken only where the affected organization spoke publicly.
	 */
	import { formatDate } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import type { LandingData, RegistryIncident } from '$lib/landing/types';
	import { enter, pct, reveal, tierOf, ymd, type EvidenceTier } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import Section from './Section.svelte';

	let { data }: { data: LandingData } = $props();
	const l = useLocale();

	const items = $derived(data.incidents.filter((i) => i.date));
	const high = (i: RegistryIncident) => i.severity === 'high' || i.severity === 'severe' || i.severity === 'emergency';

	const total = $derived(data.incidents.length || 1);
	const official = (rows: RegistryIncident[]) => rows.filter((i) => i.official === true).length;
	const noOfficial = $derived(total - official(data.incidents));
	const pub = $derived(data.incidents.filter((i) => i.public_service === true));
	const grave = $derived(data.incidents.filter(high));

	type Scope = 'all' | 'public' | 'high';
	let scope = $state<Scope>('all');
	const inScope = $derived.by(() => {
		if (scope === 'public') return (i: RegistryIncident) => i.public_service === true;
		if (scope === 'high') return high;
		return () => true;
	});
	const readings = $derived<{ key: Scope; fig: string; label: string; note: string }[]>([
		{
			key: 'all',
			fig: pct(noOfficial / total),
			label: l.L('Sin comunicado oficial', 'No official statement'),
			note: l.L(
				`${l.fmt(noOfficial)} de ${l.fmt(total)} casos carecen de pronunciamiento público de la entidad afectada.`,
				`${l.fmt(noOfficial)} of ${l.fmt(total)} cases have no public statement from the affected entity.`
			)
		},
		{
			key: 'public',
			fig: pct(official(pub) / Math.max(1, pub.length)),
			label: l.L('Respuesta oficial en servicios públicos', 'Official response in public services'),
			note: l.L(
				`Solo ${l.fmt(official(pub))} de ${l.fmt(pub.length)} incidentes sobre servicios públicos tuvieron comunicado oficial.`,
				`Only ${l.fmt(official(pub))} of ${l.fmt(pub.length)} public-service incidents received an official statement.`
			)
		},
		{
			key: 'high',
			fig: pct(official(grave) / Math.max(1, grave.length)),
			label: l.L('Respuesta en casos de gravedad alta+', 'Response in high+ severity cases'),
			note: l.L(
				`Apenas ${l.fmt(official(grave))} de ${l.fmt(grave.length)} incidentes graves, severos o de emergencia fueron reconocidos públicamente.`,
				`Just ${l.fmt(official(grave))} of ${l.fmt(grave.length)} high, severe or emergency incidents were publicly acknowledged.`
			)
		}
	]);

	const tierCount = $derived.by(() => {
		const m: Record<EvidenceTier, number> = { official: 0, verified: 0, sourced: 0, none: 0 };
		for (const it of data.incidents) m[tierOf(it)]++;
		return m;
	});
	const tiers = $derived([
		{
			key: 'official',
			n: tierCount.official,
			tone: 'var(--brand)',
			label: l.L('Con comunicado oficial', 'With official statement'),
			desc: l.L('La organización afectada se pronunció públicamente.', 'The affected organization made a public statement.')
		},
		{
			key: 'verified',
			n: tierCount.verified,
			tone: 'color-mix(in oklch, var(--foreground) 62%, var(--background))',
			label: l.L('Revisado por el registro', 'Reviewed by the registry'),
			desc: l.L('Verificado contra fuentes públicas, sin comunicado oficial.', 'Cross-checked against public sources, no official statement.')
		},
		{
			key: 'sourced',
			n: tierCount.sourced,
			tone: 'color-mix(in oklch, var(--foreground) 24%, var(--background))',
			label: l.L('Solo fuentes públicas', 'Public sources only'),
			desc: l.L('Documentado con fuentes citadas, aún sin revisión editorial.', 'Documented with cited sources, pending editorial review.')
		}
	]);

	let W = $state(890);
	const H = 220;
	const BASE = H - 26;
	const gap = $derived(W / Math.max(1, items.length));
	const x = (i: number) => (i + 0.5) * gap;

	/** Spikes that would overlap step down through three heights. */
	const spikes = $derived.by(() => {
		let last = -99;
		let level = 0;
		return items.flatMap((it, i) => {
			if (it.official !== true) return [];
			level = x(i) - last < 11 ? (level + 1) % 4 : 0;
			last = x(i);
			return [{ it, i, h: (BASE - 12) * (1 - level * 0.21) }];
		});
	});
	const years = $derived.by(() => {
		const out: { y: number; x: number }[] = [];
		let seen = 0;
		items.forEach((it, i) => {
			const y = ymd(it.date)?.[0];
			if (!y || y === seen) return;
			seen = y;
			if (!out.length || x(i) - out[out.length - 1].x > 44) out.push({ y, x: x(i) });
		});
		return out;
	});

	let hot = $state<string | null>(null);
	const hotIt = $derived(spikes.find((s) => s.it.id === hot)?.it);
</script>

<Section
	wine
	title={l.L('Evidencia y silencio institucional', 'Evidence and institutional silence')}
	lead={l.L(
		'Cada entrada se construye con fuentes públicas trazables. La ausencia de respuesta oficial no demuestra que un incidente no ocurrió, pero sí expone la brecha de transparencia.',
		'Every entry relies on traceable public sources. The lack of an official response does not prove an incident did not happen, but it reveals a severe transparency gap.'
	)}
	link={{ href: localizedPath('/acerca', l.lang), text: l.L('Cómo se verifica', 'How we verify') }}
>
	<div class="readings mt-14 sm:mt-16">
		{#each readings as r (r.key)}
			<button
				type="button"
				class="reading"
				class:on={scope === r.key}
				aria-pressed={scope === r.key}
				onclick={() => (scope = r.key)}
				onpointerenter={(e) => {
					if (e.pointerType === 'mouse') scope = r.key;
				}}
			>
				<span class="share">{r.fig}</span>
				<span class="block text-[15px] leading-snug font-semibold text-foreground md:mt-5">{r.label}</span>
				<span class="mt-1.5 block text-[13px] leading-relaxed text-muted-foreground">{r.note}</span>
			</button>
		{/each}
	</div>

	<div class="mt-10" bind:clientWidth={W} {@attach enter()}>
		<svg width={W} height={H} viewBox="0 0 {W} {H}" class="wave block max-w-full overflow-visible">
			<g aria-hidden="true">
				{#each items as it, i (it.id)}
					<line x1={x(i)} x2={x(i)} y1={BASE - 8} y2={BASE} class="tick" class:off={!inScope(it)} stroke-width={Math.max(0.5, Math.min(1, gap * 0.42))} />
				{/each}
				{#each years as y (y.y)}<text x={y.x} y={H - 4} class="year tnum">{y.y}</text>{/each}
			</g>
			{#each spikes as s, k (s.it.id)}
				<a
					href={localizedPath(`/incidentes/${s.it.id}`, l.lang)}
					aria-label="{formatDate(s.it.date, l.lang) ?? ''}: {s.it.title}"
					class="spike"
					class:off={!inScope(s.it)}
					class:hot={hot === s.it.id}
					style="--d: {k * 26}ms"
					onpointerenter={() => (hot = s.it.id)}
					onpointerleave={() => (hot = null)}
					onfocus={() => (hot = s.it.id)}
					onblur={() => (hot = null)}
				>
					<rect x={x(s.i) - 5} y={BASE - s.h - 6} width="10" height={s.h + 6} fill="transparent" />
					<g class="stem">
						<line x1={x(s.i)} x2={x(s.i)} y1={BASE - s.h} y2={BASE} stroke="var(--brand)" stroke-width="1.5" />
						<circle cx={x(s.i)} cy={BASE - s.h} r="4.5" fill="var(--brand)" />
					</g>
				</a>
			{/each}
		</svg>
	</div>

	<p class="mt-4 min-h-[2.9rem] max-w-2xl text-sm leading-relaxed text-muted-foreground" aria-live="polite">
		{#if hotIt}
			<span class="tnum">{formatDate(hotIt.date, l.lang)}</span> · <span class="font-semibold text-foreground">{hotIt.title}</span>
		{/if}
	</p>

	<div class="mt-10 border-t border-border pt-10" {@attach reveal()}>
		<h3 class="text-sm font-semibold text-foreground">{l.L('Respaldo de cada incidente', 'Backing for each incident')}</h3>
		<div class="mt-4 flex h-3 gap-[3px]" aria-hidden="true">
			{#each tiers as row (row.key)}
				{#if row.n > 0}<span class="h-full rounded-full" style="flex: {row.n} 1 0; background: {row.tone}"></span>{/if}
			{/each}
		</div>
		<dl class="mt-7 grid gap-x-8 gap-y-7 sm:grid-cols-3">
			{#each tiers as row (row.key)}
				<div>
					<dt class="flex items-center gap-2 text-sm font-semibold text-foreground">
						<span class="size-2.5 shrink-0 rounded-full" style="background: {row.tone}"></span>
						{row.label}
					</dt>
					<dd class="mt-2.5 flex items-baseline gap-2">
						<span class="figure-num tnum text-4xl font-bold text-foreground">{pct(row.n / total)}</span>
						<span class="tnum text-sm text-muted-foreground">({l.fmt(row.n)})</span>
					</dd>
					<dd class="mt-2 text-[13px] leading-relaxed text-muted-foreground">{row.desc}</dd>
				</div>
			{/each}
		</dl>
	</div>

	<p class="mt-12 text-sm leading-relaxed text-muted-foreground">
		{l.L('¿Buscas el detalle por tipo de fuente, confianza de atribución, matriz de completitud o tiempos de reporte?', 'Looking for source breakdowns, attribution confidence, completeness matrix or reporting delays?')}
		<a href={localizedPath('/estadisticas', l.lang)} class="inline-flex min-h-[44px] items-center font-semibold text-brand outline-none hover:underline focus-visible:underline sm:min-h-0">
			{l.L('Explorar análisis metodológico en Estadísticas →', 'Explore methodological charts in Statistics →').replace(' →', '\u00a0→')}
		</a>
	</p>
</Section>

<style>
	.readings {
		display: grid;
		gap: 0 2rem;
	}
	.reading {
		display: grid;
		grid-template-columns: 6.4rem minmax(0, 1fr);
		column-gap: 1rem;
		align-content: start;
		border-top: 1px solid var(--border);
		padding-block: 1.4rem 1.6rem;
		text-align: left;
		outline: none;
		opacity: 0.62;
		transition:
			opacity 180ms ease,
			border-color 180ms ease;
	}
	.reading.on {
		border-color: var(--foreground);
		opacity: 1;
	}
	.reading:focus-visible {
		border-color: var(--ring);
		opacity: 1;
	}
	.share {
		display: block;
		grid-row: 1 / span 2;
		padding-top: 0.2rem;
		font-size: 3.1rem;
		font-weight: 700;
		line-height: 0.82;
		letter-spacing: -0.065em;
		font-variant-numeric: lining-nums tabular-nums;
		color: var(--foreground);
		transition: color 180ms ease;
	}
	.reading.on .share {
		color: var(--brand);
	}
	@media (min-width: 768px) {
		.readings {
			grid-template-columns: repeat(3, minmax(0, 1fr));
		}
		.reading {
			grid-template-columns: minmax(0, 1fr);
		}
		.share {
			grid-row: auto;
			padding-top: 0;
			font-size: clamp(4rem, 8.4vw, 7.25rem);
		}
	}
	.tick {
		stroke: var(--hero-foreground);
		opacity: 0.5;
		transition: opacity 200ms ease;
	}
	.tick.off {
		opacity: 0.1;
	}
	.year {
		fill: var(--hero-muted);
		font-size: 11px;
		font-weight: 600;
	}
	.spike {
		outline: none;
		transition: opacity 200ms ease;
	}
	.spike.off {
		opacity: 0.12;
	}
	.stem {
		transform-box: fill-box;
		transform-origin: bottom;
		transition:
			opacity 240ms var(--ease-out) var(--d),
			transform 640ms var(--ease-out) var(--d);
	}
	.spike circle,
	.spike line {
		transition:
			fill 150ms ease,
			stroke 150ms ease;
	}
	.spike.hot circle,
	.spike:focus-visible circle {
		fill: var(--hero-foreground);
	}
	.spike.hot line,
	.spike:focus-visible line {
		stroke: var(--hero-foreground);
	}
	:global([data-enter='wait']) .stem {
		opacity: 0;
		transform: scaleY(0.5);
	}
	@media (prefers-reduced-motion: reduce) {
		:global([data-enter='wait']) .stem {
			transform: none;
		}
	}
</style>
