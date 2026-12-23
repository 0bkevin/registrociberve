<script lang="ts">
	/** One actor's incidents on the years every row shares, or the years themselves. */
	import type { EntityMark } from '$lib/server/entity-links';

	let { years, marks }: { years: number[]; marks?: EntityMark[] } = $props();

	const verified = (mark: EntityMark) => mark.evidence === 'confirmed' || mark.evidence === 'corroborated';
	const cells = $derived(
		years.map((year) => {
			const own = marks?.filter((mark) => mark.date?.startsWith(String(year))) ?? [];
			return { year, sure: own.filter(verified).length, all: own.length };
		})
	);
</script>

<span class="axis" class:head={!marks} style="--n: {years.length}" aria-hidden="true">
	{#each cells as { year, sure, all } (year)}
		<span class="cell tnum">
			{#if !marks}’{String(year).slice(2)}{:else}{#each { length: all }, i (i)}<i class:sure={i < sure}></i>{/each}{/if}
		</span>
	{/each}
</span>

<style>
	.axis {
		display: grid;
		align-self: stretch;
		grid-template-columns: repeat(var(--n), minmax(0, 1fr));
	}
	/* Dots pile up from the middle line of the row outwards, five to a line. */
	.cell {
		display: flex;
		min-width: 0;
		flex-wrap: wrap-reverse;
		align-content: center;
		border-left: 1px solid color-mix(in oklch, var(--border) 55%, transparent);
		padding-left: 1px;
	}
	.head .cell {
		border-color: transparent;
		font-size: 12px;
		font-weight: 500;
		letter-spacing: -0.02em;
		color: var(--muted-foreground);
	}
	i {
		width: calc((100% - 1px) / 5);
		max-width: 6px;
		aspect-ratio: 1;
		border-radius: 50%;
		border: 0.5px solid transparent;
		background: color-mix(in oklch, var(--brand) 38%, var(--background)) padding-box;
	}
	.sure {
		background: var(--brand) padding-box;
	}
</style>
