<script lang="ts">
	/**
	 * A wrap of chips that stays compact: it shows the first `max` items and folds
	 * the rest behind a "+N" control that expands the full set (and collapses it
	 * again). Keeps dense tag groups (compromised data, known TTPs, aliases) from
	 * dominating a record on any screen, while every value stays one tap away.
	 * The full list is always in the DOM order the caller passes, so the most
	 * important items should come first.
	 */
	let {
		items,
		max = 6,
		chipClass = '',
		round = 'full',
		moreLabel,
		lessLabel,
		class: className = ''
	}: {
		items: string[];
		max?: number;
		chipClass?: string;
		round?: 'full' | 'md';
		/** Accessible name for the collapsed "+N" control. */
		moreLabel: string;
		lessLabel: string;
		class?: string;
	} = $props();

	let expanded = $state(false);
	const hiddenCount = $derived(Math.max(0, items.length - max));
	const shown = $derived(expanded || hiddenCount === 0 ? items : items.slice(0, max));
	const toggleRadius = $derived(round === 'md' ? 'rounded-md' : 'rounded-full');
</script>

<div class="flex flex-wrap gap-2 {className}">
	{#each shown as item, i (i + item)}
		<span class={chipClass}>{item}</span>
	{/each}
	{#if hiddenCount > 0}
		<button
			type="button"
			onclick={() => (expanded = !expanded)}
			aria-expanded={expanded}
			aria-label={expanded ? lessLabel : `${moreLabel}: +${hiddenCount}`}
			class="inline-flex items-center px-3 py-1.5 text-xs font-semibold text-brand outline-none transition-colors hover:text-brand/80 focus-visible:ring-2 focus-visible:ring-ring/30 {toggleRadius} border border-border hover:border-brand/40"
		>
			{expanded ? lessLabel : `+${hiddenCount}`}
		</button>
	{/if}
</div>
