<script lang="ts">
	/**
	 * What is at stake. One field holds every incident in date order; each line
	 * of the list lights the incidents it counts. Pointing or focusing picks a
	 * line on desktop; on small screens the field stays pinned and the line
	 * being read lights itself.
	 */
	import { onMount } from 'svelte';

	import { amountText, exposureTotals, roundAmount } from '$lib/exposure';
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
		const isState: Line['test'] = (i) => i.org_types.some((o) => o === 'government' || o === 'state_owned' || o === 'public');
		const critical = count((i) => i.criticality === 'critical');
		const privateOrg = count((i) => i.org_types.includes('private'));
		const defs: Line[] = [
			{
				key: 'public',
				label: l.L('Servicios públicos', 'Public services'),
				note: l.L(`${l.fmt(publicService)} de ${l.fmt(items.length)} incidentes.`, `${l.fmt(publicService)} of ${l.fmt(items.length)} incidents.`),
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

	// ── How much data, by who gives the amount ───────────────────────────────
	const volume = $derived(exposureTotals(items));
	const cases = (n: number) => `${l.fmt(n)} ${n === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}`;
	const compact = (n: number) => (n >= 1e6 ? `${l.fmt(Math.round(n / 1e6))} M` : l.fmt(n));
	const bases = $derived([
		{ label: l.L('Reclamados, con posibles repeticiones', 'Claimed, with possible repeats'), of: volume.claimed },
		{ label: l.L('Contados por un tercero que tuvo los datos', 'Counted by a third party that had the data'), of: volume.counted },
		{ label: l.L('Confirmados por el afectado o una autoridad', 'Confirmed by the affected party or an authority'), of: volume.confirmed }
	]);
</script>

<Section title={l.L('Impacto de los incidentes', 'Incident impact')}>
	<div class="layout mt-10 sm:mt-12">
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
					<p class="mt-12 mb-1 text-sm text-muted-foreground">
						{l.L('Un incidente puede tener varios efectos.', 'An incident can have multiple effects.')}
					</p>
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

	{#if volume.claimed.incidents}
		<div class="mt-20 grid grid-cols-1 gap-x-16 gap-y-12 border-t border-border pt-12 sm:mt-24 lg:grid-cols-[minmax(0,1.25fr)_minmax(0,1fr)]">
			<div {@attach reveal()}>
				<p class="text-sm font-semibold text-brand">{l.L('Cuántos datos se dicen robados', 'How much data is said to be stolen')}</p>
				<p class="claimed mt-7 text-foreground">{compact(volume.claimed.distinct)}</p>
				<p class="mt-9 max-w-[30rem] text-lg leading-snug font-semibold text-foreground">
					{l.L(
						`registros reclamados en ${cases(volume.claimed.incidents)}, sin confirmar.`,
						`records claimed in ${cases(volume.claimed.incidents)}, unconfirmed.`
					)}
				</p>
				<p class="mt-3 max-w-[30rem] text-sm leading-relaxed text-muted-foreground">
					{l.L('Un registro es una fila de datos, no una persona.', 'A record is a row of data, not a person.')}
					{#if volume.claimed.distinct < volume.claimed.total}{l.L('Los reclamos que podrían repetir los mismos datos cuentan una sola vez.', 'Claims that may repeat the same data count only once.')}{/if}
					{#if volume.claimed.incidents > 1}{l.L(
							`Sin el mayor reclamo, de ${roundAmount(volume.claimed.largest, l.lang)}, quedan ${roundAmount(volume.claimed.withoutLargest, l.lang)}.`,
							`Without the largest claim, of ${roundAmount(volume.claimed.largest, l.lang)}, ${roundAmount(volume.claimed.withoutLargest, l.lang)} remain.`
						)}{/if}
				</p>
			</div>
			<div {@attach reveal(70)}>
				<h3 class="text-sm font-semibold text-muted-foreground">{l.L('Todas las cifras, según quién las da', 'Every amount, by who gives it')}</h3>
				<dl class="mt-3">
					{#each bases as { label, of } (label)}
						<div class="flex items-baseline justify-between gap-6 border-b border-border py-4 last:border-b-0">
							<dt class="min-w-0 text-[15px] leading-snug text-foreground">{label}</dt>
							<dd class="tnum shrink-0 text-right">
								<span class="block text-xl font-bold tracking-[-0.03em] text-foreground">{of.unit === 'records' ? roundAmount(of.total, l.lang) : amountText(of.total, of.unit, l.lang)}</span>
								<span class="block text-[13px] text-muted-foreground">{cases(of.incidents)}</span>
							</dd>
						</div>
					{/each}
				</dl>
			</div>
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
