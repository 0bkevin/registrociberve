<script lang="ts">
	/**
	 * What is at stake. One field holds every incident in date order; each line
	 * of the list lights the incidents it counts. Pointing or focusing picks a
	 * line on desktop; on small screens the field stays pinned and the line
	 * being read lights itself.
	 */
	import { onMount } from 'svelte';

	import type { LandingData, RegistryIncident } from '$lib/landing/types';
	import { enter, pct, reveal } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import Figure from './Figure.svelte';
	import Section from './Section.svelte';

	let { data }: { data: LandingData } = $props();
	const l = useLocale();

	const items = $derived(data.incidents);
	const total = $derived(items.length || 1);

	type Line = { key: string; label: string; note?: string; whole?: boolean; test: (i: RegistryIncident) => unknown };
	const count = (test: Line['test']) => items.filter(test).length;
	const lines = $derived.by(() => {
		const publicService = count((i) => i.public_service === true);
		const isCritical: Line['test'] = (i) => i.criticality === 'critical' || i.criticality === 'essential';
		const isState: Line['test'] = (i) => i.org_type === 'government' || i.org_type === 'state_owned' || i.org_type === 'public';
		const critical = count((i) => i.criticality === 'critical');
		const privateOrg = count((i) => i.org_type === 'private');
		const defs: Line[] = [
			{
				key: 'public',
				label: l.L('Servicios públicos', 'Public services'),
				note: l.L(`${l.fmt(publicService)} de ${l.fmt(items.length)} incidentes golpearon entidades que prestan servicios al ciudadano.`, `${l.fmt(publicService)} of ${l.fmt(items.length)} incidents hit organizations providing public services.`),
				test: (i) => i.public_service
			},
			{
				key: 'critical',
				label: l.L('Entidades críticas o esenciales', 'Critical or essential orgs'),
				note: l.L(`${l.fmt(count(isCritical))} casos (${l.fmt(critical)} en infraestructura estrictamente crítica).`, `${l.fmt(count(isCritical))} cases (${l.fmt(critical)} in strictly critical infrastructure).`),
				test: isCritical
			},
			{
				key: 'national',
				label: l.L('Casos de alcance nacional', 'National-scope incidents'),
				note: l.L('Incidentes con impacto reportado sobre plataformas o redes de cobertura nacional.', 'Incidents with reported impact on nationwide platforms or networks.'),
				whole: true,
				test: (i) => i.affected_scope === 'national'
			},
			{
				key: 'state',
				label: l.L('Sector estatal y público', 'State & public sector'),
				note: l.L(`${l.fmt(count(isState))} en Estado/empresas públicas frente a ${l.fmt(privateOrg)} en sector privado.`, `${l.fmt(count(isState))} in state/public bodies versus ${l.fmt(privateOrg)} in the private sector.`),
				test: isState
			},
			{ key: 'data', label: l.L('Datos comprometidos', 'Data impacted'), test: (i) => i.data_impacted },
			{ key: 'systems', label: l.L('Sistemas afectados', 'Systems impacted'), test: (i) => i.systems_impacted },
			{ key: 'people', label: l.L('Personas afectadas', 'People impacted'), test: (i) => i.people_impacted },
			{ key: 'service', label: l.L('Servicio interrumpido', 'Service disrupted'), test: (i) => i.service_disrupted }
		];
		return defs.map((d) => {
			const lit = items.map((i) => !!d.test(i));
			return { ...d, lit, n: lit.filter(Boolean).length };
		});
	});

	let active = $state(0);
	const line = $derived(lines[active]);
	let rows = $state<HTMLElement[]>([]);

	onMount(() => {
		const narrow = window.matchMedia('(max-width: 1023px)');
		const io = new IntersectionObserver(
			(entries) => {
				if (!narrow.matches) return;
				for (const e of entries) if (e.isIntersecting) active = rows.indexOf(e.target as HTMLElement);
			},
			{ rootMargin: '-56% 0px -38% 0px' }
		);
		for (const r of rows) io.observe(r);
		return () => io.disconnect();
	});

	// ── Claimed exposure ─────────────────────────────────────────────────────
	const recordsCases = $derived(items.filter((i) => (i.records ?? 0) > 0));
	const recordsSum = $derived(recordsCases.reduce((s, i) => s + (i.records ?? 0), 0));
	const peopleCases = $derived(items.filter((i) => (i.people ?? 0) > 0));
	const peopleSum = $derived(peopleCases.reduce((s, i) => s + (i.people ?? 0), 0));
	const compact = (n: number) =>
		n >= 1e6 ? `${(n / 1e6).toFixed(1).replace('.', l.lang === 'es' ? ',' : '.')} M` : l.fmt(n);
	const exposed = $derived(data.exposedDataTypes.slice(0, 6));
</script>

<Section>
	<div class="layout">
		<div class="stage">
			<p class="share font-bold text-brand" aria-hidden="true">
				{#if line.whole}<Figure value={line.n} format={l.fmt} />{:else}<Figure value={Math.round((line.n / total) * 100)} format={(n) => `${n}%`} />{/if}
			</p>
			<div class="field" aria-hidden="true" {@attach enter()}>
				{#each items as it, i (it.id)}
					<span class:lit={line.lit[i]} style="--d: {((i * 7) % 20) * 7}ms"></span>
				{/each}
			</div>
		</div>

		<div class="list">
			{#each lines as r, i (r.key)}
				{#if r.key === 'data'}
					<h3 class="mt-12 mb-1 text-sm font-semibold text-muted-foreground">
						{l.L('Qué se compromete en los incidentes documentados', 'What is impacted in documented incidents')}
					</h3>
				{/if}
				<button
					bind:this={rows[i]}
					type="button"
					class="line"
					class:on={active === i}
					aria-pressed={active === i}
					onclick={() => (active = i)}
					onfocus={() => (active = i)}
					onpointerenter={(e) => {
						if (e.pointerType === 'mouse') active = i;
					}}
				>
					<span class="name min-w-0">
						<span class="block">{r.label}</span>
						{#if r.note}<span class="note">{r.note}</span>{/if}
					</span>
					<span class="tnum shrink-0">{#if r.note}{r.whole ? l.fmt(r.n) : pct(r.n / total)}{:else}<span class="count">{l.fmt(r.n)}{' · '}</span>{pct(r.n / total)}{/if}</span>
				</button>
			{/each}
		</div>
	</div>

	{#if recordsSum > 0}
		<div class="mt-20 grid gap-x-16 gap-y-12 border-t border-border pt-12 sm:mt-24 lg:grid-cols-[minmax(0,1.25fr)_minmax(0,1fr)]">
			<div {@attach reveal()}>
				<p class="text-sm font-semibold text-brand">{l.L('Volumen reclamado · No verificado', 'Claimed volume · Unverified')}</p>
				<p class="claimed mt-7 text-foreground">{compact(recordsSum)}</p>
				<p class="mt-9 max-w-[30rem] text-lg leading-snug font-semibold text-foreground">
					{l.L(
						`registros expuestos según lo declarado en ${l.fmt(recordsCases.length)} incidentes.`,
						`exposed records as claimed across ${l.fmt(recordsCases.length)} incidents.`
					)}
				</p>
				{#if peopleSum > 0}
					<p class="mt-3 max-w-[30rem] text-[15px] leading-relaxed text-foreground">
						<span class="tnum font-bold">{compact(peopleSum)}</span>
						{l.L(
							` personas potencialmente afectadas reclamadas en ${l.fmt(peopleCases.length)} casos.`,
							` potentially affected people claimed across ${l.fmt(peopleCases.length)} cases.`
						)}
					</p>
				{/if}
				<p class="mt-3 max-w-[30rem] text-sm leading-relaxed text-muted-foreground">
					{l.L(
						'Cifras declaradas por actores o fuentes públicas; no han sido auditadas ni verificadas de forma independiente.',
						'Figures claimed by actors or public sources; not independently audited or verified.'
					)}
				</p>
			</div>
			{#if exposed.length}
				<div {@attach reveal(70)}>
					<h3 class="text-sm font-semibold text-muted-foreground">{l.L('Tipos de datos más frecuentes en filtraciones documentadas', 'Most frequent data types reported in documented leaks')}</h3>
					<ul class="mt-4 space-y-3.5">
						{#each exposed as e (e.label)}
							<li>
								<p class="flex items-baseline justify-between gap-3 text-sm">
									<span class="min-w-0 truncate font-medium text-foreground">{e.label}</span>
									<span class="tnum text-muted-foreground">{l.fmt(e.count)}</span>
								</p>
								<span class="mt-1.5 flex gap-[3px]" aria-hidden="true">
									{#each { length: e.count } as _, k (k)}<span class="size-[7px] rounded-full bg-brand"></span>{/each}
								</span>
							</li>
						{/each}
					</ul>
				</div>
			{/if}
		</div>
	{/if}
</Section>

<style>
	.stage {
		position: sticky;
		top: var(--pin);
		transition: top 300ms var(--ease-out);
		z-index: 5;
		background: var(--background);
		padding-block: 1rem 1.1rem;
		border-bottom: 1px solid var(--border);
	}
	.share {
		font-size: clamp(3.25rem, 8.6vw, 7.75rem);
		line-height: 0.85;
	}
	.share :global(.figure-num) {
		letter-spacing: -0.06em;
	}
	.field {
		display: grid;
		grid-template-columns: repeat(30, minmax(0, 1fr));
		margin-top: 1rem;
	}
	.field span {
		aspect-ratio: 1;
		border-radius: 50%;
		background: var(--brand);
		opacity: 0.13;
		transform: scale(0.5);
		transition:
			opacity 260ms var(--ease-out) var(--d),
			transform 320ms var(--ease-out) var(--d);
	}
	.field .lit {
		opacity: 1;
		transform: scale(0.8);
	}
	.field:global([data-enter='wait']) span {
		opacity: 0;
	}
	.list {
		padding-top: 2rem;
	}
	.line {
		display: flex;
		width: 100%;
		min-height: 5.5rem;
		padding-block: 1rem;
		align-items: center;
		justify-content: space-between;
		gap: 1.25rem;
		border-bottom: 1px solid var(--border);
		text-align: left;
		font-size: clamp(1.2rem, 1.9vw, 1.5rem);
		font-weight: 600;
		line-height: 1.12;
		letter-spacing: -0.028em;
		color: var(--muted-foreground);
		outline: none;
		transition: color 180ms ease;
	}
	.note {
		display: block;
		margin-top: 0.35rem;
		max-width: 21rem;
		font-size: 13px;
		font-weight: 400;
		line-height: 1.45;
		letter-spacing: 0;
		color: var(--muted-foreground);
	}
	.count {
		font-weight: 400;
		color: var(--muted-foreground);
	}
	.name {
		transition: transform 240ms var(--ease-out);
	}
	.line.on {
		color: var(--foreground);
	}
	.line:focus-visible {
		box-shadow: inset 0 -2px 0 var(--ring);
	}
	.claimed {
		font-size: clamp(4.25rem, 11.5vw, 9rem);
		font-weight: 700;
		line-height: 0.8;
		letter-spacing: -0.065em;
		white-space: nowrap;
	}
	@media (min-width: 1024px) {
		.layout {
			display: grid;
			grid-template-columns: minmax(0, 1fr) minmax(0, 26rem);
			column-gap: 4.5rem;
			align-items: start;
		}
		.stage {
			order: 2;
			top: 5rem;
			border: 0;
			padding: 0;
		}
		.field {
			grid-template-columns: repeat(20, minmax(0, 1fr));
			margin-top: 1.75rem;
		}
		.list {
			padding-top: 0;
		}
		.line {
			min-height: 4rem;
		}
		.line.on .name {
			transform: translateX(10px);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.field span,
		.field .lit {
			transform: scale(0.72);
			transition: opacity 200ms ease;
		}
		.line.on .name {
			transform: none;
		}
	}
</style>
