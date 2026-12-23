<script lang="ts" module>
	import type { Row } from '$lib/components/charts/statsOptions';

	/** Ink of a segment: evidence levels keep theirs, the rest go from full to none. */
	export type ShareRow = Row & { ink: 'confirmed' | 'corroborated' | 'claimed' | 'disputed' | 'full' | 'soft' | 'open' };
</script>

<script lang="ts">
	/** A whole split into its parts, with the key doubling as the filter. */
	import EvidenceSwatch from '$lib/components/registry/EvidenceSwatch.svelte';
	import { useLocale } from '$lib/landing/locale.svelte';

	let { rows, isOn, onpick }: { rows: ShareRow[]; isOn: (row: Row) => boolean; onpick: (row: Row) => void } = $props();
	const l = useLocale();
	const total = $derived(rows.reduce((sum, row) => sum + row.value, 0) || 1);
	const LEVELS = ['confirmed', 'corroborated', 'claimed', 'disputed'];
	const pct = (n: number) => {
		const p = (n / total) * 100;
		return p > 0 && p < 1 ? '<1%' : `${Math.round(p)}%`;
	};
</script>

<div class="flex h-14 gap-[3px]" aria-hidden="true">
	{#each rows as row (row.label)}
		{#if row.value}
			<button type="button" tabindex="-1" aria-label={row.label} class="part" data-ink={row.ink} style="flex: {row.value} 1 0" onclick={() => onpick(row)}></button>
		{/if}
	{/each}
</div>
<ul class="-mx-2.5 mt-4">
	{#each rows as row (row.label)}
		<li>
			<button type="button" class="key" disabled={!row.value} aria-pressed={isOn(row)} onclick={() => onpick(row)}>
				{#if LEVELS.includes(row.ink)}<EvidenceSwatch level={row.ink} class="size-7 text-xs" />{:else}<span class="chip" data-ink={row.ink} aria-hidden="true"></span>{/if}
				<span class="min-w-0 flex-1 text-[14px] leading-snug font-medium text-foreground">{row.label}</span>
				<span class="tnum text-[13px] font-semibold text-foreground">{l.fmt(row.value)}<span class="ml-1.5 inline-block w-9 text-right font-normal text-muted-foreground">{pct(row.value)}</span></span>
			</button>
		</li>
	{/each}
</ul>

<style>
	.part {
		min-width: 5px;
		border-radius: 4px;
		transition: filter 150ms ease;
	}
	.part:first-child {
		border-radius: 10px 4px 4px 10px;
	}
	.part:last-child {
		border-radius: 4px 10px 10px 4px;
	}
	.part:only-child {
		border-radius: 10px;
	}
	[data-ink='confirmed'],
	[data-ink='full'] {
		background: linear-gradient(150deg, var(--hero-glow), var(--hero-deep));
	}
	[data-ink='corroborated'],
	[data-ink='soft'] {
		background: color-mix(in oklch, var(--brand) 40%, var(--card));
	}
	[data-ink='claimed'] {
		border: 1px dashed color-mix(in oklch, var(--brand) 55%, transparent);
		background: color-mix(in oklch, var(--brand) 9%, var(--card));
	}
	[data-ink='disputed'],
	[data-ink='open'] {
		border: 1px solid var(--border);
		background: repeating-linear-gradient(135deg, color-mix(in oklch, var(--foreground) 14%, var(--card)) 0 4px, var(--card) 4px 8px);
	}
	.chip {
		width: 1rem;
		height: 1rem;
		flex-shrink: 0;
		border-radius: 4px;
	}
	.key {
		display: flex;
		width: 100%;
		min-height: 2.75rem;
		align-items: center;
		gap: 0.75rem;
		border-radius: 8px;
		padding: 0.4rem 0.625rem;
		text-align: left;
		outline: none;
		transition: background-color 150ms ease;
	}
	.key[aria-pressed='true'] {
		background: color-mix(in oklch, var(--brand) 11%, transparent);
	}
	.key:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.key:not(:disabled):hover {
			background: color-mix(in oklch, var(--brand) 7%, transparent);
		}
		.part:hover {
			filter: brightness(1.12);
		}
	}
</style>
