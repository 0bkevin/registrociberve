<script lang="ts" module>
	export type FilterChip = { key: string; label: string; remove: () => void };
</script>

<script lang="ts">
	/** Everything currently narrowing the list, each removable on its own. */
	import { X } from '@lucide/svelte';

	import { useLocale } from '$lib/landing/locale.svelte';

	let { chips, onclear, class: className = '' }: { chips: FilterChip[]; onclear: () => void; class?: string } = $props();
	const l = useLocale();
</script>

{#if chips.length}
	<ul class={['flex flex-wrap items-center gap-1.5', className]} aria-label={l.L('Filtros activos', 'Active filters')}>
		{#each chips as chip (chip.key)}
			<li class="min-w-0">
				<button
					type="button"
					class="group tap inline-flex h-7 max-w-[18rem] items-center gap-1.5 rounded-full bg-brand/10 pr-2 pl-3 text-[13px] font-medium text-foreground outline-none transition-colors hover:bg-brand/16 focus-visible:ring-2 focus-visible:ring-ring"
					aria-label="{l.L('Quitar filtro', 'Remove filter')}: {chip.label}"
					onclick={chip.remove}
				>
					<span class="truncate">{chip.label}</span>
					<X class="size-3.5 shrink-0 text-brand" aria-hidden="true" />
				</button>
			</li>
		{/each}
		<li>
			<button
				type="button"
				class="tap h-7 rounded-full px-2 text-[13px] font-semibold text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring"
				onclick={onclear}>{l.L('Limpiar todo', 'Clear all')}</button
			>
		</li>
	</ul>
{/if}
