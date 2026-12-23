<script lang="ts">
	/**
	 * Attribution Confidence Ladder × Attribution Basis cross-highlight
	 * (extracted from Índice). Hovering either side lights the corresponding
	 * slice across the other.
	 */
	import { attributionBasisLabel, confidenceLabel } from '$lib/i18n';
	import type { RegistryIncident } from '$lib/landing/types';
	import { pct } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';

	let { incidents }: { incidents: RegistryIncident[] } = $props();
	const l = useLocale();
	const total = $derived(incidents.length || 1);

	const LEVELS = ['high', 'medium', 'low', 'unknown', 'none'] as const;
	type Level = (typeof LEVELS)[number];
	const fill: Record<Level, string> = {
		high: 'var(--brand)',
		medium: 'color-mix(in oklch, var(--brand) 58%, var(--background))',
		low: 'color-mix(in oklch, var(--brand) 26%, var(--background))',
		unknown: 'color-mix(in oklch, var(--muted-foreground) 35%, var(--background))',
		none: 'transparent'
	};
	const levelOf = (c: string | null, hasActor: boolean): Level =>
		!hasActor ? 'none' : c === 'high' || c === 'medium' || c === 'low' ? c : 'unknown';
	const levelName = (k: Level) => (k === 'none' ? l.L('Sin actor', 'No actor') : confidenceLabel(k, l.lang));

	const rows = $derived(
		incidents.map((i) => ({
			level: levelOf(i.attribution_confidence, !!i.actor_id),
			basis: i.actor_id ? i.attribution_basis || 'unknown' : null
		}))
	);
	const ladder = $derived(
		LEVELS.map((k) => ({ k, count: rows.filter((r) => r.level === k).length })).filter((r) => r.count > 0)
	);
	const ladderMax = $derived(Math.max(1, ...ladder.map((r) => r.count)));

	const bases = $derived.by(() => {
		const map = new Map<string, Record<string, number>>();
		for (const r of rows) {
			if (!r.basis) continue;
			const row = map.get(r.basis) ?? {};
			row[r.level] = (row[r.level] ?? 0) + 1;
			map.set(r.basis, row);
		}
		return [...map.entries()]
			.map(([key, by]) => ({ key, by, count: Object.values(by).reduce((a, b) => a + b, 0) }))
			.sort((a, b) => (a.key === 'unknown' ? 1 : b.key === 'unknown' ? -1 : b.count - a.count));
	});
	const attributed = $derived(rows.filter((r) => r.basis).length || 1);
	const basisMax = $derived(Math.max(1, ...bases.map((b) => b.count)));

	let hoverLevel = $state<Level | null>(null);
	let hoverBasis = $state<string | null>(null);
	let pinnedLevel = $state<Level | null>(null);
	let pinnedBasis = $state<string | null>(null);
	const focusLevel = $derived(hoverLevel ?? pinnedLevel);
	const focusBasis = $derived(hoverBasis ?? pinnedBasis);
	const readout = $derived.by(() => {
		if (focusBasis && focusLevel) {
			const b = bases.find((x) => x.key === focusBasis);
			const c = b?.by[focusLevel] ?? 0;
			return `${attributionBasisLabel(focusBasis, l.lang)} · ${levelName(focusLevel).toLowerCase()} · ${l.fmt(c)}`;
		}
		if (focusBasis) {
			const b = bases.find((x) => x.key === focusBasis);
			return `${attributionBasisLabel(focusBasis, l.lang)} · ${l.fmt(b?.count ?? 0)} · ${pct((b?.count ?? 0) / attributed)} ${l.L('de las atribuciones', 'of attributions')}`;
		}
		if (focusLevel) {
			const r = ladder.find((x) => x.k === focusLevel);
			return `${levelName(focusLevel)} · ${l.fmt(r?.count ?? 0)} · ${pct((r?.count ?? 0) / total)}`;
		}
		return null;
	});
	const clearHover = () => {
		hoverLevel = null;
		hoverBasis = null;
	};
	const toggleLevel = (k: Level) => {
		pinnedBasis = null;
		pinnedLevel = pinnedLevel === k ? null : k;
	};
	const toggleBasisLevel = (bKey: string, k: Level) => {
		if (pinnedBasis === bKey && pinnedLevel === k) {
			pinnedBasis = null;
			pinnedLevel = null;
		} else {
			pinnedBasis = bKey;
			pinnedLevel = k;
		}
	};
</script>

{#if incidents.length > 0}
	<div class="grid gap-10 lg:grid-cols-2">
		<!-- Confidence ladder -->
		<div>
			<div class="flex items-baseline justify-between gap-3">
				<h3 class="text-sm font-semibold text-foreground">{l.L('Cruce interactivo: confianza de la atribución', 'Interactive cross-cut: attribution confidence')}</h3>
				<p class="text-xs text-muted-foreground">{l.L('Incidentes por nivel', 'Incidents by level')}</p>
			</div>
			<!-- svelte-ignore a11y_no_static_element_interactions -->
			<div class="relative mt-6 grid grid-cols-[6rem_minmax(0,1fr)_4.25rem] sm:grid-cols-[7.5rem_minmax(0,1fr)_4.5rem]" onmouseleave={clearHover}>
				<span class="rail absolute -top-2 -bottom-2 left-[6rem] w-[4px] rounded-full sm:left-[7.5rem]" aria-hidden="true"></span>
				<span class="rail absolute -top-2 -bottom-2 right-[4.25rem] w-[4px] rounded-full sm:right-[4.5rem]" aria-hidden="true"></span>
				{#each ladder as r (r.k)}
					{@const on = focusLevel === r.k}
					<button
						type="button"
						aria-pressed={pinnedLevel === r.k && !pinnedBasis}
						class="col-span-3 grid min-h-[44px] grid-cols-subgrid items-center py-2.5 text-left outline-none transition-transform duration-150 ease-[var(--ease-out)] active:scale-[0.99] focus-visible:ring-2 focus-visible:ring-ring"
						onclick={() => toggleLevel(r.k)}
						onmouseenter={() => ((hoverLevel = r.k), (hoverBasis = null))}
						onfocus={() => ((hoverLevel = r.k), (hoverBasis = null))}
						onblur={clearHover}
					>
						<span class="truncate pr-3 text-xs sm:text-sm transition-colors {on ? 'font-semibold text-brand' : focusLevel ? 'text-muted-foreground' : 'text-foreground'}">{levelName(r.k)}</span>
						<span class="relative mx-[4px] block h-3.5 overflow-hidden rounded-[3px] bg-muted/70">
							<span
								class="absolute inset-y-0 left-0 block transition-opacity duration-200 {r.k === 'none' ? 'border border-dashed border-muted-foreground/50' : ''}"
								style="width: {(r.count / ladderMax) * 100}%; background: {fill[r.k]}; opacity: {focusLevel && !on ? 0.28 : 1}"
							></span>
						</span>
						<span class="tnum pl-3 text-right text-xs font-semibold text-foreground sm:text-sm">
							{l.fmt(r.count)}<span class="block text-[10.5px] font-normal text-muted-foreground">{pct(r.count / total)}</span>
						</span>
					</button>
				{/each}
			</div>
		</div>

		<!-- Basis × confidence -->
		<div>
			<div class="flex flex-wrap items-baseline justify-between gap-2">
				<h3 class="text-sm font-semibold text-foreground">{l.L('En qué se apoya cada atribución', 'What each attribution rests on')}</h3>
				<p class="min-h-4 text-xs text-muted-foreground" aria-live="polite">
					{readout ?? l.L('Señala un nivel o barra para cruzar ambos ejes', 'Hover a level or bar to cross-highlight')}
				</p>
			</div>
			<ul class="mt-4 border-t border-border" onmouseleave={clearHover}>
				{#each bases as b (b.key)}
					<li class="grid grid-cols-[minmax(0,1fr)_auto] items-center gap-x-4 gap-y-1.5 border-b border-border py-2.5 sm:grid-cols-[11rem_minmax(0,1fr)_2.75rem]">
						<span class="col-start-1 row-start-1 min-w-0 truncate text-xs sm:text-sm transition-colors {focusBasis === b.key ? 'font-semibold text-brand' : 'text-foreground'}">{attributionBasisLabel(b.key, l.lang)}</span>
						<span class="tnum col-start-2 row-start-1 text-right text-xs font-semibold text-foreground sm:col-start-3 sm:text-sm">{l.fmt(b.count)}</span>
						<span class="col-span-2 row-start-2 flex h-4 gap-[2px] sm:col-span-1 sm:col-start-2 sm:row-start-1 sm:h-3.5" style="width: {Math.max(2, (b.count / basisMax) * 100)}%">
							{#each LEVELS as k (k)}
								{#if b.by[k]}
									{@const lit = (!focusLevel || focusLevel === k) && (!focusBasis || focusBasis === b.key)}
									<button
										type="button"
										aria-pressed={pinnedBasis === b.key && pinnedLevel === k}
										class="h-full min-w-[3px] rounded-[2px] outline-none transition-opacity duration-150 ease-[var(--ease-out)] focus-visible:ring-2 focus-visible:ring-ring"
										style="flex: {b.by[k]} 1 0; background: {fill[k]}; opacity: {lit ? 1 : 0.22}"
										aria-label="{attributionBasisLabel(b.key, l.lang)}, {levelName(k)}: {b.by[k]}"
										onclick={() => toggleBasisLevel(b.key, k)}
										onmouseenter={() => ((hoverBasis = b.key), (hoverLevel = k))}
										onfocus={() => ((hoverBasis = b.key), (hoverLevel = k))}
										onblur={clearHover}
									></button>
								{/if}
							{/each}
						</span>
					</li>
				{/each}
			</ul>
			<ul class="mt-3 flex flex-wrap gap-x-4 gap-y-1.5 text-xs text-muted-foreground">
				{#each LEVELS.slice(0, 4) as k (k)}
					<li class="flex items-center gap-1.5"><span class="size-2.5 rounded-[2px]" style="background: {fill[k]}"></span>{levelName(k)}</li>
				{/each}
			</ul>
		</div>
	</div>
{/if}

<style>
	.rail {
		background: color-mix(in oklch, var(--foreground) 15%, transparent);
	}
</style>
