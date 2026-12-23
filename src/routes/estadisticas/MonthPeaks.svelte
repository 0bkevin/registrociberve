<script lang="ts">
	/**
	 * The whole record month by month, so that what stands out does, and what
	 * filled each peak told underneath. The peaks are the buttons; the columns
	 * only answer to a pointer.
	 */
	import { ArrowRight } from '@lucide/svelte';

	import { typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { localizedPath } from '$lib/seo';
	import type { Statistics } from '$lib/server/statistics';
	import { monthsOf, peaksOf } from './findings';

	let { data, height, onpick }: { data: Statistics; height?: number; onpick: (from: string, to: string) => void } = $props();
	const l = useLocale();

	const months = $derived(monthsOf(data));
	const max = $derived(Math.max(1, ...months.map((m) => m.count)));
	// Told in the order they happened.
	const peaks = $derived(peaksOf(data).sort((a, b) => a.at - b.at));
	const years = $derived.by(() => {
		const starts = months.flatMap((m, i) => (i === 0 || m.month.endsWith('-01') ? { year: m.month.slice(0, 4), at: i } : []));
		// A first year of a few months has no room for its name before the next one's.
		return starts.length > 1 && starts[1].at / months.length < 0.045 ? starts.slice(1) : starts;
	});

	const long = $derived(new Intl.DateTimeFormat(l.locale, { month: 'long', year: 'numeric', timeZone: 'UTC' }));
	const name = (month: string) => {
		const text = long.format(new Date(`${month}-01T00:00:00Z`));
		return text.charAt(0).toLocaleUpperCase(l.locale) + text.slice(1);
	};
	const incidents = (n: number) => `${l.fmt(n)} ${n === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}`;
	const pick = (month: string) => onpick(`${month}-01`, `${month}-${new Date(Date.UTC(Number(month.slice(0, 4)), Number(month.slice(5, 7)), 0)).getUTCDate()}`);
	let focus = $state<string | null>(null);
	const at = $derived(months.find((m) => m.month === focus));
</script>

<p class="reading" data-screen>
	{#if at}<span class="font-semibold text-foreground">{name(at.month)}:</span> {incidents(at.count)}{/if}
</p>
<!-- svelte-ignore a11y_click_events_have_key_events, a11y_no_static_element_interactions -->
<div class="months" style:--n={months.length} style:height={height && `${height}px`} aria-hidden="true">
	{#each months as m, i (m.month)}
		{@const peak = peaks.findIndex((p) => p.month === m.month)}
		<span class={['month', { peak: peak >= 0, on: focus === m.month }]} style="--share: {m.count / max}" onpointerenter={() => (focus = m.month)} onpointerleave={() => (focus = null)} onclick={() => m.count && pick(m.month)}>
			{#if peak >= 0}<b class={{ end: i > months.length - 3 }}>{peak + 1}</b>{/if}
			<i></i>
		</span>
	{/each}
</div>
<div class="axis" aria-hidden="true">
	{#each years as { year, at }, i (year)}<span class={{ sparse: (years.length - 1 - i) % 3 !== 0 }} style="left: {(at / months.length) * 100}%"><span class="sm:hidden">{year.slice(2)}</span><span class="hidden sm:inline">{year}</span></span>{/each}
</div>
<ol class="peaks">
	{#each peaks as peak, i (peak.month)}
		<li>
			<span class="number" aria-hidden="true">{i + 1}</span>
			<div>
				<button type="button" onclick={() => pick(peak.month)} onpointerenter={() => (focus = peak.month)} onpointerleave={() => (focus = null)}>{name(peak.month)}</button>
				<p class="tnum">{incidents(peak.count)}{#if peak.actor}{l.L('; ', '; ')}{l.L(`${peak.actor.name} aparece en ${l.fmt(peak.actor.count)}`, `${peak.actor.name} appears in ${l.fmt(peak.actor.count)}`)}{/if}.<span data-screen>{' '}{l.L('Sobre todo', 'Mostly')} {typeLabel(peak.type, l.lang).toLocaleLowerCase(l.locale)}.</span></p>
				{#if peak.campaign}
					<a data-screen class="tap" href={localizedPath(`/campanas/${peak.campaign.id}`, l.lang)}>{l.L('Campaña', 'Campaign')}: {peak.campaign.name} <ArrowRight class="inline size-3.5" aria-hidden="true" /></a>
				{/if}
			</div>
		</li>
	{/each}
</ol>

<style>
	.reading {
		min-height: 1.4rem;
		font-size: 0.875rem;
		line-height: 1.4;
		color: var(--muted-foreground);
	}
	/* Touch has no pointer to read under: keep only the space above the figure. */
	@media (hover: none) {
		.reading {
			height: 0.75rem;
			min-height: 0;
			margin-bottom: 0;
			overflow: hidden;
			visibility: hidden;
		}
	}
	.months {
		display: grid;
		grid-template-columns: repeat(var(--n), minmax(0, 1fr));
		height: 12rem;
		border-bottom: 1px solid var(--border);
		padding-top: 1.75rem;
	}
	.month {
		position: relative;
		display: flex;
		flex-direction: column;
		justify-content: flex-end;
		align-items: center;
		cursor: pointer;
	}
	i {
		width: clamp(1.5px, 100% - 1px, 3rem);
		height: calc(var(--share) * 100%);
		border-radius: 2px 2px 0 0;
		background: color-mix(in oklch, var(--brand) 45%, var(--background));
		transition: background-color 150ms ease;
	}
	.peak i,
	.on i {
		background: var(--brand);
	}
	b,
	.number {
		display: grid;
		width: 1.25rem;
		height: 1.25rem;
		flex-shrink: 0;
		place-items: center;
		border-radius: 50%;
		background: var(--brand);
		font-size: 11px;
		font-weight: 700;
		font-variant-numeric: tabular-nums;
		color: var(--background);
	}
	b {
		position: absolute;
		bottom: calc(var(--share) * 100% + 4px);
	}
	b.end {
		right: 0;
	}
	.axis {
		position: relative;
		height: 1.5rem;
		font-size: 11px;
		font-variant-numeric: tabular-nums;
		color: var(--muted-foreground);
	}
	.axis > span {
		position: absolute;
		top: 0.4rem;
	}
	.peaks {
		display: grid;
		margin-top: 1.5rem;
		gap: 1.25rem 2.5rem;
	}
	.peaks li {
		display: flex;
		gap: 0.75rem;
	}
	.number {
		margin-top: 0.1rem;
	}
	.peaks button {
		min-height: 1.5rem;
		border-radius: 4px;
		font-size: 0.9375rem;
		font-weight: 600;
		outline: none;
		transition: color 150ms ease;
	}
	.peaks p {
		margin-top: 0.15rem;
		font-size: 0.875rem;
		line-height: 1.5;
		color: var(--muted-foreground);
		text-wrap: pretty;
	}
	.peaks a {
		display: inline-block;
		margin-top: 0.35rem;
		border-radius: 4px;
		font-size: 0.8125rem;
		font-weight: 600;
		line-height: 1.4;
		color: var(--brand);
		outline: none;
	}
	.peaks button:focus-visible,
	.peaks a:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (max-width: 767px) {
		.sparse {
			display: none;
		}
	}
	@media (min-width: 768px) {
		.months {
			height: 16rem;
		}
		.peaks {
			grid-template-columns: repeat(3, minmax(0, 1fr));
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.peaks button:hover {
			color: var(--brand);
		}
		.peaks a:hover {
			text-decoration: underline;
			text-underline-offset: 0.2em;
		}
	}
</style>
