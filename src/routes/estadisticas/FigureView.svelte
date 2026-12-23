<script lang="ts" module>
	/** The rows a picture has room for. */
	export const PRINTED = 6;
</script>

<script lang="ts">
	/**
	 * One of the page's figures, by name: what it says, what it draws and its
	 * actions. The page shows all of them and the expanded view one on its own,
	 * larger and with every row, each with whatever it is filtered by. Printed, it
	 * is what a shared picture shows.
	 */
	import { Maximize2 } from '@lucide/svelte';

	import { useLocale } from '$lib/landing/locale.svelte';
	import EvidenceBars from './EvidenceBars.svelte';
	import FigureHead from './FigureHead.svelte';
	import { flowLabel, type Drawn } from './figures';
	import { STATE_ORGS } from './findings';
	import FlowBands from './FlowBands.svelte';
	import LevelYears from './LevelYears.svelte';
	import MonthField from './MonthField.svelte';
	import MonthPeaks from './MonthPeaks.svelte';
	import type { FigureName } from './names';
	import RankBars from './RankBars.svelte';
	import type { ChartFilterMeta, Row } from './rows';
	import { isOn as isRowOn, listOf, withFilter, withRow, type Selection } from './selection';
	import ShareFigure from './ShareFigure.svelte';
	import SourceLines from './SourceLines.svelte';
	import SplitBars from './SplitBars.svelte';
	import TechniqueList from './TechniqueList.svelte';
	import TheftClaims from './TheftClaims.svelte';
	import Timelines from './Timelines.svelte';
	import YearGrid from './YearGrid.svelte';
	import YearTurn from './YearTurn.svelte';

	let {
		name,
		drawn,
		selection,
		finding,
		view = $bindable(''),
		onselect,
		onexpand,
		room = 0,
		use = onexpand ? 'page' : 'expanded'
	}: {
		name: FigureName;
		drawn: Drawn;
		selection: Selection;
		/** Instead of its own, or none when what surrounds it says it already. */
		finding?: string;
		/** The view chosen in the figure itself, when it has several. */
		view?: string;
		onselect: (selection: Selection) => void;
		onexpand?: (view: string) => void;
		/** The height of the window it is expanded in. */
		room?: number;
		use?: 'page' | 'expanded' | 'print';
	} = $props();
	const l = useLocale();

	const expanded = $derived(use === 'expanded');
	const print = $derived(use === 'print');
	const figure = $derived(drawn.figures[name]);
	const { data, findings, rows, volumeRows, split, sides, trend } = $derived(drawn);
	const total = $derived(data.summary.total_incidents);

	const isOn = (row: Row) => isRowOn(selection, row);
	const pick = (filter: ChartFilterMeta) => onselect(withFilter(selection, filter));
	const pickRow = (row: Row) => onselect(withRow(selection, row));
	const pickRange = (from: string, to: string) => pick({ range: { from, to } });

	/** Fills the window it is expanded in, less what goes around the drawing, without being stretched or squeezed. */
	const tall = (height: number, around: number, printed: number) => (print ? printed : expanded ? Math.min(height * 2.4, Math.max(height * 0.6, room - 290 - around)) : height);
	const limit = (rows: number) => (expanded ? Infinity : print ? PRINTED : rows);
</script>

{#snippet actions()}
	{#if onexpand}
		<div class="flex shrink-0 items-center">
			<ShareFigure {name} {drawn} {selection} {view} />
			<button
				type="button"
				class="tap flex size-8 items-center justify-center rounded-lg text-muted-foreground outline-none transition-colors hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
				aria-haspopup="dialog"
				aria-label="{l.L('Ampliar', 'Expand')}: {figure.title}"
				title={l.L('Ampliar gráfico', 'Expand chart')}
				onclick={() => onexpand(view)}
			>
				<Maximize2 class="size-4" aria-hidden="true" />
			</button>
		</div>
	{/if}
{/snippet}

<figure id={use === 'page' ? `figura-${name}` : undefined} class={{ beside: name === 'sides' && use === 'page' }} data-fill={expanded || undefined} data-frame>
	{#if name === 'activity'}
		<MonthField incidents={data.incidents} {use} {actions} bind:view onpick={pickRange} />
	{:else if name === 'theft'}
		<TheftClaims {...findings.theft()} {use} {actions} />
	{:else}
		{#if use === 'page'}
			<div class="mb-5"><FigureHead title={figure.title} finding={finding ?? figure.finding} note={figure.note} {actions} /></div>
		{/if}
		{#if name === 'peaks'}
			<MonthPeaks {data} height={use === 'page' ? undefined : tall(256, 200, 330)} onpick={pickRange} />
		{:else if name === 'types'}
			<YearGrid rows={rows.types} param="type" {total} active={listOf(selection, 'type')} onpick={pick} />
		{:else if name === 'sectors'}
			<YearGrid rows={rows.sectors} param="sector" {total} limit={print ? PRINTED : Infinity} active={listOf(selection, 'sector')} onpick={pick} />
		{:else if name === 'sides'}
			<SplitBars
				split={sides}
				heads={{
					left: { name: l.L('Estado', 'State'), hint: l.L('Organismos y empresas públicas', 'Public bodies and companies'), filter: { param: 'org', values: STATE_ORGS } },
					right: { name: l.L('Empresas', 'Companies'), hint: l.L('Privadas', 'Private'), filter: { param: 'org', values: ['private'] } }
				}}
				{isOn}
				onpick={pickRow}
			/>
		{:else if name === 'victims' || name === 'actors'}
			<Timelines rows={rows[name]} limit={limit(8)} {isOn} onpick={pickRow} />
		{:else if name === 'sankey'}
			<FlowBands {data} {use} height={tall(560, 80, 540)} label={(dim, key, by) => flowLabel(dim, key, by, l.lang)} bind:view onpick={pick} />
		{:else if name === 'turn'}
			<YearTurn {data} height={tall(300, 90, 470)} onpick={pick} />
		{:else if name === 'actorTypes'}
			<SplitBars
				{split}
				heads={{
					left: { name: l.L('Criminales', 'Criminals'), hint: l.L('Buscan dinero', 'After money'), filter: { param: 'actor_type', values: ['criminal'] } },
					right: { name: l.L('Hacktivistas', 'Hacktivists'), hint: l.L('Defienden una causa', 'Defending a cause'), filter: { param: 'actor_type', values: ['hacktivist'] } }
				}}
				{isOn}
				onpick={pickRow}
			/>
		{:else if name === 'evidenceLevels'}
			<EvidenceBars {data} {isOn} onpick={pick} />
		{:else if name === 'levelYears'}
			<LevelYears {data} height={tall(240, 120, 440)} onpick={pickRange} />
		{:else if name === 'volume'}
			<RankBars rows={volumeRows} {isOn} onpick={pickRow} />
		{:else if name === 'responseTypes'}
			<RankBars rows={rows.officialByType} {isOn} onpick={pickRow} />
		{:else if name === 'response'}
			<RankBars rows={rows.officialBySector} {isOn} onpick={pickRow} />
		{:else if name === 'sourceMix'}
			<RankBars rows={rows.sources} total={data.summary.total_sources} {isOn} onpick={pickRow} />
		{:else if name === 'sourceYears'}
			<SourceLines {trend} height={tall(288, 90, 440)} />
		{:else if name === 'assets'}
			<RankBars rows={rows.assets} {total} limit={limit(6)} {isOn} onpick={pickRow} />
		{:else if name === 'techniques'}
			<TechniqueList rows={data.topAttackTechniques} limit={limit(8)} {isOn} onpick={pickRow} />
		{/if}
	{/if}
</figure>

<style>
	figure {
		min-width: 0;
		scroll-margin-top: 5rem;
	}
	/* Expanded, it takes the height its window has; each figure shares it out among its marks. */
	figure[data-fill] {
		display: flex;
		flex: 1 0 auto;
		flex-direction: column;
	}
	/* The words on the left and the figure on the right, when there is room. */
	@media (min-width: 1024px) {
		.beside {
			display: grid;
			grid-template-columns: 19rem minmax(0, 1fr);
			gap: 5rem;
		}
	}
</style>
