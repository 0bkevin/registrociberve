<script lang="ts">
	/**
	 * Why this is happening and why it is critical:
	 * 1. The 2024 → 2025–2026 structural shift (hacktivism/outages → financially
	 *    motivated cybercrime, data leaks & ransomware).
	 * 2. What is at stake: public services, critical/essential organizations,
	 *    national-scope events, human-readable impacts, exposed data types, and
	 *    claimed exposure figures (with explicit non-verification caveat).
	 */
	import { ArrowRight } from '@lucide/svelte';

	import { localizedPath } from '$lib/seo';
	import type { LandingData } from '$lib/landing/types';
	import { pct, textLink, ymd } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import Node from './Node.svelte';

	let { data }: { data: LandingData } = $props();
	const l = useLocale();

	const items = $derived(data.incidents);
	const total = $derived(items.length || 1);

	// ── 1. Structural shift: 2024 vs 2025–2026 ───────────────────────────────
	const in2024 = $derived(items.filter((i) => ymd(i.date)?.[0] === 2024));
	const in2526 = $derived(items.filter((i) => (ymd(i.date)?.[0] ?? 0) >= 2025));
	const since2024 = $derived(in2024.length + in2526.length);

	const h24 = $derived(in2024.filter((i) => i.actor_type === 'hacktivist').length);
	const c24 = $derived(in2024.filter((i) => i.actor_type === 'criminal').length);
	const avail24 = $derived(in2024.filter((i) => i.category === 'availability').length);

	const c2526 = $derived(in2526.filter((i) => i.actor_type === 'criminal').length);
	const h2526 = $derived(in2526.filter((i) => i.actor_type === 'hacktivist').length);
	const leakOrRansom2526 = $derived(
		in2526.filter((i) => i.category === 'information_content_security' || i.category === 'malicious_code').length
	);
	const leaks2526 = $derived(in2526.filter((i) => i.category === 'information_content_security').length);
	const malware2526 = $derived(in2526.filter((i) => i.category === 'malicious_code').length);

	// ── 2. What is at stake: public services, criticality & scope ────────────
	const publicService = $derived(items.filter((i) => i.public_service === true).length);
	const criticalOrEssential = $derived(
		items.filter((i) => i.criticality === 'critical' || i.criticality === 'essential').length
	);
	const criticalOnly = $derived(items.filter((i) => i.criticality === 'critical').length);
	const nationalScope = $derived(items.filter((i) => i.affected_scope === 'national').length);
	const stateOrPublic = $derived(
		items.filter((i) => i.org_type === 'government' || i.org_type === 'state_owned' || i.org_type === 'public').length
	);
	const privateOrg = $derived(items.filter((i) => i.org_type === 'private').length);

	// ── 3. Human-readable consequences & claimed exposure ────────────────────
	const consequences = $derived([
		{ key: 'data', label: l.L('Datos comprometidos', 'Data impacted'), n: items.filter((i) => i.data_impacted).length },
		{ key: 'systems', label: l.L('Sistemas afectados', 'Systems impacted'), n: items.filter((i) => i.systems_impacted).length },
		{ key: 'people', label: l.L('Personas afectadas', 'People impacted'), n: items.filter((i) => i.people_impacted).length },
		{ key: 'service', label: l.L('Servicio interrumpido', 'Service disrupted'), n: items.filter((i) => i.service_disrupted).length }
	]);

	const recordsCases = $derived(items.filter((i) => (i.records ?? 0) > 0));
	const recordsSum = $derived(recordsCases.reduce((s, i) => s + (i.records ?? 0), 0));
	const peopleCases = $derived(items.filter((i) => (i.people ?? 0) > 0));
	const peopleSum = $derived(peopleCases.reduce((s, i) => s + (i.people ?? 0), 0));

	const fmtCompact = (n: number) =>
		n >= 1e6
			? `${(n / 1e6).toFixed(1).replace('.', l.lang === 'es' ? ',' : '.')} M`
			: n >= 1e3
				? `${Math.round(n / 1e3)} k`
				: l.fmt(n);

	const DOTS = 20;
	const dotsOf = (n: number, denom: number) => Math.max(n > 0 ? 1 : 0, Math.round((n / Math.max(1, denom)) * DOTS));
	const topExposed = $derived(data.exposedDataTypes.slice(0, 6));
</script>

<section class="mx-auto max-w-6xl px-5 pt-28 sm:px-6 sm:pt-36">
	<div class="inner">
		<header class="relative flex flex-wrap items-end justify-between gap-x-6 gap-y-3">
			<span class="anchor h-10 sm:h-12"><Node size="lg" on /></span>
			<div class="min-w-0">
				<h2 class="text-3xl font-bold tracking-[-0.035em] text-foreground sm:text-5xl">
					{l.L('Qué está cambiando y qué está en juego', 'What is shifting and what is at stake')}
				</h2>
				<p class="mt-2.5 max-w-2xl text-sm leading-relaxed text-muted-foreground">
					{l.L(
						`${pct(since2024 / total)} de toda la historia del registro (${l.fmt(since2024)} de ${l.fmt(items.length)} casos) ocurrió desde 2024 — y el tipo de amenaza dio un giro completo.`,
						`${pct(since2024 / total)} of the entire registry (${l.fmt(since2024)} of ${l.fmt(items.length)} cases) occurred since 2024 — and the threat profile shifted sharply.`
					)}
				</p>
			</div>
			<a href={localizedPath('/estadisticas', l.lang)} class={textLink}>
				{l.L('Ver estadísticas completas', 'Full statistics')}
				<ArrowRight class="size-4 transition-transform group-hover:translate-x-0.5" />
			</a>
		</header>

		<!-- 1. The 2024 → 2025–2026 structural shift -->
		<div class="mt-12 grid gap-6 lg:grid-cols-2">
			<article class="min-w-0 rounded-xl border border-border bg-card/60 p-4 sm:p-6">
				<div class="flex items-baseline justify-between gap-4">
					<p class="text-xs font-semibold tracking-[0.12em] text-muted-foreground uppercase">
						{l.L('2024 · Oleada hacktivista', '2024 · Hacktivist wave')}
					</p>
					<span class="tnum shrink-0 text-xs font-medium text-muted-foreground">{l.fmt(in2024.length)} {l.L('casos', 'cases')}</span>
				</div>
				<p class="mt-4 flex flex-wrap items-baseline gap-x-2.5 gap-y-1">
					<span class="figure-num tnum text-4xl leading-none font-bold tracking-[-0.04em] text-foreground sm:text-5xl">{pct(h24 / Math.max(1, in2024.length))}</span>
					<span class="text-sm font-medium text-muted-foreground">{l.L('actores hacktivistas', 'hacktivist actors')}</span>
				</p>
				<div class="mt-4 grid max-w-[17rem] grid-cols-20 gap-[3px] sm:gap-[4px]" aria-hidden="true">
					{#each Array.from({ length: DOTS }, (_, idx) => idx) as idx (idx)}
						<span class="aspect-square w-full rounded-full {idx < dotsOf(h24, in2024.length) ? 'bg-foreground/75' : 'bg-border'}"></span>
					{/each}
				</div>
				<p class="mt-4 text-sm leading-relaxed text-muted-foreground">
					{l.L(
						`Predominaron las caídas de servicio y bloqueos (${l.fmt(avail24)} casos de disponibilidad) con motivación política, frente a solo ${l.fmt(c24)} atribuidos a actores criminales.`,
						`Service outages and disruptions led (${l.fmt(avail24)} availability cases) with political motivation, versus just ${l.fmt(c24)} attributed to criminal actors.`
					)}
				</p>
			</article>

			<article class="min-w-0 rounded-xl border border-brand/30 bg-brand/[0.04] p-4 sm:p-6">
				<div class="flex items-baseline justify-between gap-4">
					<p class="text-xs font-semibold tracking-[0.12em] text-brand uppercase">
						{l.L('2025–2026 · Giro al cibercrimen', '2025–2026 · Shift to cybercrime')}
					</p>
					<span class="tnum shrink-0 text-xs font-medium text-muted-foreground">{l.fmt(in2526.length)} {l.L('casos', 'cases')}</span>
				</div>
				<p class="mt-4 flex flex-wrap items-baseline gap-x-2.5 gap-y-1">
					<span class="figure-num tnum text-4xl leading-none font-bold tracking-[-0.04em] text-brand sm:text-5xl">{pct(c2526 / Math.max(1, in2526.length))}</span>
					<span class="text-sm font-medium text-foreground">{l.L('actores criminales con fin financiero', 'financially motivated criminal actors')}</span>
				</p>
				<div class="mt-4 grid max-w-[17rem] grid-cols-20 gap-[3px] sm:gap-[4px]" aria-hidden="true">
					{#each Array.from({ length: DOTS }, (_, idx) => idx) as idx (idx)}
						<span class="aspect-square w-full rounded-full {idx < dotsOf(c2526, in2526.length) ? 'bg-brand' : 'bg-brand/15'}"></span>
					{/each}
				</div>
				<p class="mt-4 text-sm leading-relaxed text-muted-foreground">
					{l.L(
						`${pct(leakOrRansom2526 / Math.max(1, in2526.length))} son filtraciones de datos (${l.fmt(leaks2526)}) o secuestro/código malicioso (${l.fmt(malware2526)}), frente a solo ${l.fmt(h2526)} casos hacktivistas.`,
						`${pct(leakOrRansom2526 / Math.max(1, in2526.length))} are data leaks (${l.fmt(leaks2526)}) or ransomware/malicious code (${l.fmt(malware2526)}), versus only ${l.fmt(h2526)} hacktivist cases.`
					)}
				</p>
			</article>
		</div>

		<!-- 2. Public services, critical infrastructure & scope -->
		<div class="mt-12 grid gap-8 border-t border-border pt-10 sm:grid-cols-2 lg:grid-cols-4">
			<div>
				<p class="figure-num tnum text-4xl leading-none font-bold tracking-[-0.04em] text-brand sm:text-5xl">{pct(publicService / total)}</p>
				<p class="mt-2 text-sm font-semibold text-foreground">{l.L('Servicios públicos', 'Public services')}</p>
				<p class="mt-1 text-xs leading-relaxed text-muted-foreground">
					{l.L(`${l.fmt(publicService)} de ${l.fmt(items.length)} incidentes golpearon entidades que prestan servicios al ciudadano.`, `${l.fmt(publicService)} of ${l.fmt(items.length)} incidents hit organizations providing public services.`)}
				</p>
			</div>
			<div>
				<p class="figure-num tnum text-4xl leading-none font-bold tracking-[-0.04em] text-foreground sm:text-5xl">{pct(criticalOrEssential / total)}</p>
				<p class="mt-2 text-sm font-semibold text-foreground">{l.L('Entidades críticas o esenciales', 'Critical or essential orgs')}</p>
				<p class="mt-1 text-xs leading-relaxed text-muted-foreground">
					{l.L(`${l.fmt(criticalOrEssential)} casos (${l.fmt(criticalOnly)} en infraestructura estrictamente crítica).`, `${l.fmt(criticalOrEssential)} cases (${l.fmt(criticalOnly)} in strictly critical infrastructure).`)}
				</p>
			</div>
			<div>
				<p class="figure-num tnum text-4xl leading-none font-bold tracking-[-0.04em] text-foreground sm:text-5xl">{l.fmt(nationalScope)}</p>
				<p class="mt-2 text-sm font-semibold text-foreground">{l.L('Casos de alcance nacional', 'National-scope incidents')}</p>
				<p class="mt-1 text-xs leading-relaxed text-muted-foreground">
					{l.L('Incidentes con impacto reportado sobre plataformas o redes de cobertura nacional.', 'Incidents with reported impact on nationwide platforms or networks.')}
				</p>
			</div>
			<div>
				<p class="figure-num tnum text-4xl leading-none font-bold tracking-[-0.04em] text-foreground sm:text-5xl">{pct(stateOrPublic / total)}</p>
				<p class="mt-2 text-sm font-semibold text-foreground">{l.L('Sector estatal y público', 'State & public sector')}</p>
				<p class="mt-1 text-xs leading-relaxed text-muted-foreground">
					{l.L(`${l.fmt(stateOrPublic)} en Estado/empresas públicas frente a ${l.fmt(privateOrg)} en sector privado.`, `${l.fmt(stateOrPublic)} in state/public bodies versus ${l.fmt(privateOrg)} in the private sector.`)}
				</p>
			</div>
		</div>

		<!-- 3. Human-readable consequences, exposed data types & claimed records -->
		<div class="mt-12 grid gap-10 border-t border-border pt-10 lg:grid-cols-[minmax(0,1fr)_minmax(0,22rem)]">
			<div>
				<h3 class="text-xs font-semibold tracking-[0.12em] text-muted-foreground uppercase">
					{l.L('Qué se compromete en los incidentes documentados', 'What is impacted in documented incidents')}
				</h3>
				<div class="mt-5 grid gap-5 sm:grid-cols-2">
					{#each consequences as c (c.key)}
						{@const filled = dotsOf(c.n, total)}
						<div>
							<div class="flex items-baseline justify-between gap-2 text-sm">
								<span class="font-medium text-foreground">{c.label}</span>
								<span class="tnum text-muted-foreground">
									<span class="font-semibold text-foreground">{l.fmt(c.n)}</span> · {pct(c.n / total)}
								</span>
							</div>
							<div class="mt-2 grid w-full max-w-[17rem] grid-cols-20 gap-[3px] sm:gap-[4px]" aria-hidden="true">
								{#each Array.from({ length: DOTS }, (_, idx) => idx) as idx (idx)}
									<span class="aspect-square w-full rounded-full {idx < filled ? 'bg-brand' : 'bg-muted'}"></span>
								{/each}
							</div>
						</div>
					{/each}
				</div>

				{#if topExposed.length > 0}
					<div class="mt-7">
						<p class="text-xs font-medium text-muted-foreground">
							{l.L('Tipos de datos más frecuentes en filtraciones documentadas', 'Most frequent data types reported in documented leaks')}
						</p>
						<ul class="mt-2.5 flex flex-wrap gap-2">
							{#each topExposed as item (item.label)}
								<li class="inline-flex items-baseline gap-1.5 rounded-full border border-border bg-muted/40 px-3 py-1 text-xs">
									<span class="font-medium text-foreground">{item.label}</span>
									<span class="tnum text-muted-foreground">{l.fmt(item.count)}</span>
								</li>
							{/each}
						</ul>
					</div>
				{/if}
			</div>

			{#if recordsSum > 0}
				<div class="flex flex-col justify-between rounded-xl bg-hero p-6 text-hero-foreground">
					<div>
						<p class="text-[11px] font-semibold tracking-[0.12em] text-hero-accent uppercase">
							{l.L('Volumen reclamado · No verificado', 'Claimed volume · Unverified')}
						</p>
						<p class="figure-num tnum mt-3 text-5xl leading-none font-bold tracking-[-0.04em]">{fmtCompact(recordsSum)}</p>
						<p class="mt-2 text-xs leading-relaxed text-hero-muted">
							{l.L(
								`registros expuestos según lo declarado en ${l.fmt(recordsCases.length)} incidentes.`,
								`exposed records as claimed across ${l.fmt(recordsCases.length)} incidents.`
							)}
						</p>
						{#if peopleSum > 0}
							<p class="mt-4 border-t border-hero-line pt-3.5 text-xs leading-relaxed text-hero-muted">
								<span class="tnum font-bold text-hero-foreground">{fmtCompact(peopleSum)}</span>
								{l.L(
									` personas potencialmente afectadas reclamadas en ${l.fmt(peopleCases.length)} casos.`,
									` potentially affected people claimed across ${l.fmt(peopleCases.length)} cases.`
								)}
							</p>
						{/if}
					</div>
					<p class="mt-4 text-[11px] leading-relaxed text-hero-muted/80">
						{l.L(
							'Cifras declaradas por actores o fuentes públicas; no han sido auditadas ni verificadas de forma independiente.',
							'Figures claimed by actors or public sources; not independently audited or verified.'
						)}
					</p>
				</div>
			{/if}
		</div>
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
