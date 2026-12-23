<script lang="ts">
	/**
	 * A label/value field list for the target & actor profiles that stays compact:
	 * it shows the first `max` rows and folds the rest behind a "show more" toggle,
	 * so a record leads with the fields that matter and keeps the deeper reference
	 * detail one tap away. Rows render in the order passed, so the caller lists the
	 * most important fields first. A single overflow row is not worth a toggle, so
	 * the list only collapses when it would hide at least two.
	 */
	import { ChevronDown } from '@lucide/svelte';

	type Row = {
		label: string;
		value: string;
		mono?: boolean;
		capitalize?: boolean;
		num?: boolean;
		detail?: string | null;
	};

	let {
		rows,
		max = 4,
		moreLabel,
		lessLabel,
		class: className = ''
	}: {
		rows: Row[];
		max?: number;
		moreLabel: string;
		lessLabel: string;
		class?: string;
	} = $props();

	let expanded = $state(false);
	const shouldCollapse = $derived(rows.length - max >= 2);
	const shown = $derived(expanded || !shouldCollapse ? rows : rows.slice(0, max));
</script>

{#if rows.length > 0}
	<div class={className}>
		<dl class="text-sm">
			{#each shown as row (row.label)}
				<div class="grid grid-cols-[minmax(0,2fr)_minmax(0,3fr)] gap-x-4 border-b border-border py-2.5 last:border-b-0">
					<dt class="text-muted-foreground">{row.label}</dt>
					<dd class={['font-semibold text-pretty text-foreground', row.mono && 'font-mono', row.capitalize && 'first-letter:uppercase', row.num && 'tnum']}>
						{row.value}
						{#if row.detail}<span class="mt-0.5 block font-normal text-muted-foreground">{row.detail}</span>{/if}
					</dd>
				</div>
			{/each}
		</dl>

		{#if shouldCollapse}
			<button
				type="button"
				onclick={() => (expanded = !expanded)}
				aria-expanded={expanded}
				class="mt-1.5 inline-flex min-h-9 items-center gap-1 text-sm font-semibold text-brand outline-none transition-colors hover:text-brand/80 focus-visible:underline"
			>
				{expanded ? lessLabel : moreLabel}
				<ChevronDown class="size-4 transition-transform duration-200 {expanded ? 'rotate-180' : ''}" />
			</button>
		{/if}
	</div>
{/if}
