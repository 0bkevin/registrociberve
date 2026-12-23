<script lang="ts" module>
	import type { IncidentCardData } from './types';

	const month = (date: string) => Number(date.slice(0, 4)) * 12 + Number(date.slice(5, 7)) - 1;

	/** Months, quarters or years, whichever draws the whole record in few enough columns. */
	function scaleOf(dates: string[]) {
		const months = dates.map(month);
		const from = Math.min(...months);
		const to = Math.max(...months);
		const step = to - from < 24 ? 1 : to - from < 72 ? 3 : 12;
		const first = Math.floor(from / step);
		return { step, first, length: Math.floor(to / step) - first + 1 };
	}

	/** With every incident in one stretch of time there is no shape to see. */
	export const hasShape = (incidents: IncidentCardData[]) => {
		const dates = incidents.map((i) => i.date).filter((d): d is string => !!d);
		return dates.length > 1 && scaleOf(dates).length > 1;
	};
</script>

<script lang="ts">
	/**
	 * An entity's whole record on its own span of time: one dot per incident,
	 * inked by its evidence. Each dot opens its incident under a mouse; the list
	 * below holds the same links for everyone else.
	 */
	import { EVIDENCE_LEVELS, evidenceLevelLabel, formatDate, typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { localizedPath } from '$lib/seo';
	import EvidenceDot from './EvidenceDot.svelte';

	let { incidents }: { incidents: IncidentCardData[] } = $props();
	const l = useLocale();

	/** Rows of dots in the tallest column. */
	const ROWS = 7;
	const dated = $derived(
		incidents.filter((i): i is IncidentCardData & { date: string } => !!i.date).toSorted((a, b) => a.date.localeCompare(b.date))
	);
	const rank = (i: IncidentCardData) => EVIDENCE_LEVELS.findIndex((level) => level === i.evidence);
	const bins = $derived.by(() => {
		const { step, first, length } = scaleOf(dated.map((i) => i.date));
		return Array.from({ length }, (_, n) => {
			const at = (first + n) * step;
			return {
				at,
				year: String(Math.floor(at / 12)),
				label: step === 1 ? new Intl.DateTimeFormat(l.locale, { month: 'short', timeZone: 'UTC' }).format(new Date(Date.UTC(0, at % 12, 1))).replace('.', '') : '',
				opens: n === 0 || (step < 12 && at % 12 === 0),
				items: dated.filter((i) => Math.floor(month(i.date) / step) === first + n).sort((a, b) => rank(a) - rank(b))
			};
		});
	});
	const wide = $derived(Math.max(1, Math.ceil(Math.max(...bins.map((b) => b.items.length)) / ROWS)));
	const yearly = $derived(bins.length > 1 && bins[1].at - bins[0].at === 12);
	const range = $derived([...new Set([dated[0].date, dated[dated.length - 1].date].map((d) => formatDate(d, l.lang)))].join(' – '));

	let pointed = $state<IncidentCardData>();
</script>

<figure class="footprint" style="--n: {bins.length}; --wide: {wide}">
	<figcaption class="tnum" class:pointed={!!pointed}>
		{#if pointed}{formatDate(pointed.date, l.lang)} · {pointed.title ?? typeLabel(pointed.type, l.lang)}{:else}{range}{/if}
	</figcaption>
	<!-- svelte-ignore a11y_no_static_element_interactions -->
	<div class="bins" aria-hidden="true" onpointerleave={() => (pointed = undefined)}>
		{#each bins as bin (bin.at)}
			<div class="bin">
				<div class="pile">
					{#each bin.items as incident (incident.id)}
						<a
							href={localizedPath(`/incidentes/${encodeURIComponent(incident.id)}`, l.lang)}
							tabindex="-1"
							title={evidenceLevelLabel(incident.evidence, l.lang)}
							onpointerenter={() => (pointed = incident)}><EvidenceDot level={incident.evidence} class="size-full" /></a
						>
					{/each}
				</div>
				<div class="tick tnum" class:opens={bin.opens} class:quiet={yearly && !bin.items.length}>
					{#if yearly}<span class="full">{bin.year}</span><span class="short">’{bin.year.slice(2)}</span>{:else}{#if bin.label}<span class="month">{bin.label}</span>{/if}{#if bin.opens}<span class="year">{bin.year}</span>{/if}{/if}
				</div>
			</div>
		{/each}
	</div>
</figure>

<style>
	.footprint {
		container-type: inline-size;
		min-width: 0;
	}
	/* One line, so pointing at a dot never moves the figure. */
	figcaption {
		overflow: hidden;
		font-size: 13px;
		line-height: 1.4;
		text-overflow: ellipsis;
		white-space: nowrap;
		color: var(--muted-foreground);
	}
	.pointed {
		color: var(--foreground);
	}
	.bins {
		--pitch: clamp(5px, calc(100cqw / var(--n) / (var(--wide) + 0.6)), 17px);
		display: grid;
		grid-template-columns: repeat(var(--n), minmax(0, 1fr));
		margin-top: 0.9rem;
	}
	.bin {
		display: flex;
		min-width: 0;
		flex-direction: column;
		justify-content: flex-end;
	}
	.pile {
		display: flex;
		width: calc(var(--pitch) * var(--wide));
		flex-wrap: wrap-reverse;
		align-content: flex-start;
		padding-bottom: 0.45rem;
	}
	a {
		display: block;
		width: var(--pitch);
		height: var(--pitch);
		padding: calc(var(--pitch) * 0.09);
		outline: none;
	}
	.tick {
		display: flex;
		min-height: 2.35rem;
		flex-direction: column;
		padding-top: 0.45rem;
		border-top: 1px solid var(--border);
		font-size: 11.5px;
		font-weight: 600;
		line-height: 1.3;
		white-space: nowrap;
	}
	.quiet,
	.month {
		font-weight: 500;
		color: var(--muted-foreground);
	}
	.year {
		margin-top: auto;
	}
	.short {
		display: none;
	}
	@container (max-width: 520px) {
		.full {
			display: none;
		}
		.short {
			display: inline;
		}
	}
	/* A finger covers several dots. The list is the way in. */
	@media (hover: none) {
		.bins {
			pointer-events: none;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.bins:hover a:not(:hover) {
			opacity: 0.45;
		}
	}
</style>
