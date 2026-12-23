<script lang="ts">
	/**
	 * Who attacks: the actor → category → sector flow, then the most active
	 * actors on a shared time axis.
	 */
	import { actorTypeLabel } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import type { LandingData, RegistryIncident } from '$lib/landing/types';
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
	const days = $derived(data.incidents.map((it) => dayNumber(it.date)).filter((d) => d != null));
	const to = $derived(Math.max(...days, 1));
	const from = $derived(span === 'all' ? Math.min(...days, to - 1) : to - 730);

	const logos = $derived(new Map(data.actors.map((a) => [a.id, a.logo_path])));
	const lanes = $derived.by<Lane[]>(() => {
		const by = new Map<string, RegistryIncident[]>();
		for (const it of data.incidents) {
			const d = dayNumber(it.date);
			if (!it.actor_id || it.actor_type === 'unknown' || d == null || d < from) continue;
			by.set(it.actor_id, [...(by.get(it.actor_id) ?? []), it]);
		}
		return [...by.entries()]
			.sort((a, b) => b[1].length - a[1].length)
			.slice(0, 6)
			.map(([id, items]) => ({
				id,
				items,
				href: `/atacantes/${id}`,
				name: items[0].actor ?? '—',
				logo: logos.get(id) ?? null,
				meta: actorTypeLabel(items[0].actor_type, l.lang),
				tone: 'brand'
			}));
	});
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
		hint={{
			point: l.L('Haz clic en un punto para abrir el caso más reciente del grupo.', 'Click a dot to open the latest case in the group.'),
			tap: l.L('Toca un punto para abrir el caso más reciente del grupo.', 'Tap a dot to open the latest case in the group.')
		}}
	/>
</Section>
