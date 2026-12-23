<script lang="ts">
	/**
	 * An actor's record drawn as one dot per incident, in columns of four and
	 * grouped by the years they happened in. Filled dots are confirmed or
	 * corroborated; rings are claims.
	 */
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { EntityMark } from '$lib/server/entity-links';

	let { marks }: { marks: EntityMark[] } = $props();
	const l = useLocale();

	const verified = (mark: EntityMark) => mark.evidence === 'confirmed' || mark.evidence === 'corroborated';
	const years = $derived.by(() => {
		const by = new Map<string, EntityMark[]>();
		for (const mark of marks) {
			const year = mark.date?.slice(0, 4) ?? '';
			by.set(year, [...(by.get(year) ?? []), mark]);
		}
		return [...by]
			.sort(([a], [b]) => (a || '9999').localeCompare(b || '9999'))
			.map(([year, items]) => ({ year, dots: items.map(verified).sort((a, b) => Number(b) - Number(a)) }));
	});
</script>

<span class="field" aria-hidden="true">
	{#each years as { year, dots } (year)}
		<span class="year">
			<span class="dots">
				{#each dots as solid, i (i)}<i class:solid></i>{/each}
			</span>
			<span class="label tnum">{!year ? l.L('s. f.', 'n.d.') : years.length > 5 ? `’${year.slice(2)}` : year}</span>
		</span>
	{/each}
</span>

<style>
	.field {
		display: flex;
		align-items: flex-end;
		gap: 0.55rem;
	}
	.year {
		display: block;
	}
	.dots {
		display: grid;
		grid-auto-columns: 14px;
		grid-auto-flow: column;
		grid-template-rows: repeat(4, 14px);
		align-items: center;
		justify-items: center;
		direction: ltr;
	}
	i {
		width: 11px;
		height: 11px;
		border-radius: 50%;
		background: color-mix(in oklch, var(--brand) 12%, transparent);
		box-shadow: inset 0 0 0 1.25px color-mix(in oklch, var(--brand) 75%, transparent);
	}
	.solid {
		background: var(--brand);
		box-shadow: none;
	}
	.label {
		display: block;
		margin-top: 0.35rem;
		font-size: 11.5px;
		font-weight: 600;
		line-height: 1;
		color: var(--muted-foreground);
	}
</style>
