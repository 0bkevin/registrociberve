<script lang="ts">
	/** Repeat targets: the organizations hit most often, on the same time axis. */
	import { sectorLabel } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import type { LandingData } from '$lib/landing/types';
	import { dayNumber, enter, pct } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import Lanes, { type Lane } from './Lanes.svelte';
	import Section from './Section.svelte';

	let { data }: { data: LandingData } = $props();
	const l = useLocale();

	const rs = $derived(data.repeatStats);
	const total = $derived(data.incidents.length || 1);
	const orgShare = $derived(rs.repeat_victims / Math.max(1, rs.unique_victims));
	const incShare = $derived(rs.incidents_on_repeat_victims / total);

	const byId = $derived(new Map(data.incidents.map((i) => [i.id, i])));
	const days = $derived(data.incidents.map((it) => dayNumber(it.date)).filter((d) => d != null));
	const to = $derived(Math.max(...days, 1));
	const from = $derived(Math.min(...days, to - 1));
	const lanes = $derived<Lane[]>(
		data.targets
			.filter((t) => t.count > 1)
			.slice(0, 8)
			.map((t) => ({
				id: t.id,
				href: `/victimas/${t.id}`,
				name: t.name,
				logo: t.logo_path,
				meta: `${sectorLabel(t.sector, l.lang)}${t.public_service ? ` · ${l.L('Servicio público', 'Public service')}` : ''}`,
				count: t.count,
				items: t.incident_ids.flatMap((id) => byId.get(id) ?? []).filter((i) => i.date)
			}))
	);
	const bars = $derived([
		{ key: 'org', share: orgShare, label: l.L('Organizaciones afectadas', 'Affected organizations'), note: `${l.fmt(rs.repeat_victims)} / ${l.fmt(rs.unique_victims)}` },
		{ key: 'inc', share: incShare, label: l.t.stats.incidents, note: `${l.fmt(rs.incidents_on_repeat_victims)} / ${l.fmt(total)}` }
	]);
</script>

{#if lanes.length}
	<Section
		sub
		title={l.L('Organizaciones con varios incidentes', 'Organizations with multiple incidents')}
		lead={l.L(
			`De las ${l.fmt(rs.repeat_victims)} organizaciones con más de un incidente, ${l.fmt(rs.victims_3_plus)} registraron tres o más.`,
			`Of the ${l.fmt(rs.repeat_victims)} organizations with multiple incidents, ${l.fmt(rs.victims_3_plus)} had three or more.`
		)}
		link={{ href: localizedPath('/victimas', l.lang), text: l.L('Ver todas las organizaciones', 'All organizations') }}
	>
		<div class="mt-12 space-y-5 sm:mt-14" {@attach enter()}>
			{#each bars as b, i (b.key)}
				<div class="grid grid-cols-[6.75rem_minmax(0,1fr)] items-center gap-x-4 sm:grid-cols-[10.5rem_minmax(0,1fr)]">
					<p class="figure-num tnum text-5xl font-bold sm:text-7xl {i ? 'text-brand' : 'text-foreground'}">{pct(b.share)}</p>
					<div>
						<p class="flex flex-wrap items-baseline justify-between gap-x-2 gap-y-1 text-[13px] leading-tight sm:text-[15px] font-semibold text-foreground">{b.label} <span class="tnum shrink-0 font-normal text-muted-foreground">{b.note}</span></p>
						<div class="mt-2 h-3 overflow-hidden rounded-full bg-muted">
							<div class="fill h-full rounded-full {i ? 'bg-brand' : 'bg-foreground'}" style="width: {b.share * 100}%; --d: {i * 90}ms"></div>
						</div>
					</div>
				</div>
			{/each}
		</div>
		<div class="mt-8">
			<Lanes {lanes} {from} {to} />
		</div>
	</Section>
{/if}

<style>
	.fill {
		transform-origin: left;
		transition: transform 800ms var(--ease-out) var(--d);
	}
	:global([data-enter='wait']) .fill {
		transform: translateX(-100%);
	}
	@media (prefers-reduced-motion: reduce) {
		:global([data-enter='wait']) .fill {
			transform: none;
		}
	}
</style>
