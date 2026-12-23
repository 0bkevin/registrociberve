<script lang="ts">
	/**
	 * Who attacks: the actor → category → sector flow, then the most active
	 * actors on a shared time axis.
	 */
	import { actorTypeLabel } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import type { LandingData } from '$lib/landing/types';
	import { buildFlow, dayNumber } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import FlowDiagram from './FlowDiagram.svelte';
	import Lanes, { type Lane } from './Lanes.svelte';
	import Section from './Section.svelte';
	import Segmented from './Segmented.svelte';

	let { data }: { data: LandingData } = $props();
	const l = useLocale();
	const flow = $derived(buildFlow(data.incidents));

	let span = $state<'all' | '24m'>('all');
	const byId = $derived(new Map(data.incidents.map((i) => [i.id, i])));
	const days = $derived(data.incidents.map((it) => dayNumber(it.date)).filter((d) => d != null));
	const to = $derived(Math.max(...days, 1));
	const from = $derived(span === 'all' ? Math.min(...days, to - 1) : to - 730);

	const lanes = $derived.by<Lane[]>(() =>
		data.actors
			.filter((a) => a.actor_type && a.actor_type !== 'unknown')
			.map((a) => {
				const items = a.incident_ids
					.flatMap((id) => byId.get(id) ?? [])
					.filter((it) => {
						const d = dayNumber(it.date);
						return d != null && d >= from;
					});
				return {
					id: a.id,
					items,
					count: span === 'all' ? a.count : items.length,
					href: `/atacantes/${a.id}`,
					name: a.name,
					logo: a.logo_path,
					meta: actorTypeLabel(a.actor_type, l.lang),
					tone: 'brand' as const
				};
			})
			.filter((a) => a.items.length > 0)
			.sort((a, b) => (b.count ?? b.items.length) - (a.count ?? a.items.length) || a.name.localeCompare(b.name))
			.slice(0, 6)
	);
</script>

<Section
	title={l.L('Actores y sectores afectados', 'Threat actors and affected sectors')}
	link={{ href: localizedPath('/atacantes', l.lang), text: l.L('Ver actores', 'All actors') }}
>
	<div class="mt-12 sm:mt-14">
		<FlowDiagram {flow} />
	</div>

	<div class="mt-24 flex flex-wrap items-end justify-between gap-x-8 gap-y-5 sm:mt-28">
		<div>
			<h3 class="text-2xl font-bold tracking-[-0.035em] text-balance text-foreground sm:text-3xl">{l.L('Actores con más incidentes atribuidos', 'Actors with the most attributed incidents')}</h3>
			<p class="mt-2.5 max-w-[30rem] text-[15px] leading-relaxed text-muted-foreground">
				{l.L(
					'Los puntos numerados agrupan incidentes cercanos en el tiempo.',
					'Numbered dots group incidents close together in time.'
				)}
			</p>
		</div>
		<Segmented
			bind:value={span}
			label={l.L('Periodo', 'Time span')}
			options={[
				{ key: 'all', label: l.L('Todo el registro', 'All time') },
				{ key: '24m', label: l.L('Últimos 24 meses', 'Last 24 months') }
			]}
		/>
	</div>
	<Lanes
		{lanes}
		{from}
		{to}
		months={span === '24m'}
	/>
</Section>
