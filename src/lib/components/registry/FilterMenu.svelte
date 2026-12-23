<script lang="ts" module>
	export type FilterOption = { value: string; label: string; count?: number };
</script>

<script lang="ts">
	/** Multi-select facet in a popover. Long lists get their own search box. */
	import { Popover } from 'bits-ui';
	import { Check, ChevronDown, Search, X } from '@lucide/svelte';

	import { useLocale } from '$lib/landing/locale.svelte';

	let {
		label,
		options,
		selected,
		onchange,
		size = 'md'
	}: {
		label: string;
		options: FilterOption[];
		selected: string[];
		onchange: (values: string[]) => void;
		size?: 'sm' | 'md';
	} = $props();
	const l = useLocale();

	let open = $state(false);
	let query = $state('');

	const chosen = $derived(new Set(selected));
	const summary = $derived(
		selected.length === 1
			? (options.find((o) => o.value === selected[0])?.label ?? selected[0])
			: `${label} · ${selected.length}`
	);
	const fold = (s: string) => s.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase();
	const visible = $derived.by(() => {
		const q = fold(query.trim());
		return q ? options.filter((o) => fold(o.label).includes(q)) : options;
	});
	const toggle = (value: string) =>
		onchange(chosen.has(value) ? selected.filter((v) => v !== value) : [...selected, value]);
</script>

<Popover.Root bind:open onOpenChange={(v) => !v && (query = '')}>
	<Popover.Trigger
		class={[
			'tap inline-flex max-w-full items-center gap-1.5 rounded-lg border font-medium outline-none transition-colors duration-150 hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring data-[state=open]:bg-muted',
			size === 'sm' ? 'h-8 px-2.5 text-[13px]' : 'h-9 px-3 text-sm',
			selected.length ? 'border-brand/50 bg-brand/8 text-foreground' : 'border-input text-foreground/85'
		]}
		aria-label={selected.length ? `${label}: ${selected.length === 1 ? summary : l.L(`${selected.length} seleccionados`, `${selected.length} selected`)}` : label}
	>
		<!-- Same width with or without a selection, so nothing moves under the open menu. -->
		<span class="truncate">{label}</span>
		<span class="flex size-[18px] shrink-0 items-center justify-center" aria-hidden="true">
			{#if selected.length}
				<span class="tnum flex size-full items-center justify-center rounded-full bg-primary text-[11px] font-semibold text-primary-foreground">{selected.length}</span>
			{:else}
				<ChevronDown class={['size-3.5 opacity-60 transition-transform duration-150', open && 'rotate-180']} />
			{/if}
		</span>
	</Popover.Trigger>
	<Popover.Portal>
		<Popover.Content
			sideOffset={6}
			align="start"
			collisionPadding={12}
			class={[
				'menu-pop z-[60] flex max-h-[min(26rem,var(--bits-popover-content-available-height))] w-72 max-w-[calc(100vw-1.5rem)] flex-col rounded-xl border border-border bg-popover p-1.5 text-popover-foreground shadow-xl outline-none',
				// A searchable list keeps its height while it is being narrowed.
				options.length > 10 && 'h-[26rem]'
			]}
		>
			{#if options.length > 10}
				<label class="relative mb-1 block shrink-0">
					<Search class="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground" aria-hidden="true" />
					<input
						bind:value={query}
						type="search"
						class="h-9 w-full rounded-lg bg-muted/70 pr-3 pl-9 text-base text-foreground sm:text-sm outline-none placeholder:text-muted-foreground focus-visible:ring-2 focus-visible:ring-ring/50"
						placeholder={l.L('Buscar en la lista', 'Search the list')}
						aria-label="{l.L('Buscar en', 'Search in')} {label.toLowerCase()}"
					/>
				</label>
			{/if}
			<div class="min-h-0 flex-1 overflow-y-auto overscroll-contain" role="group" aria-label={label}>
				{#each visible as option (option.value)}
					{@const on = chosen.has(option.value)}
					<button
						type="button"
						role="checkbox"
						aria-checked={on}
						class="flex min-h-9 w-full items-center gap-2.5 rounded-lg px-2.5 py-1.5 text-left text-sm outline-none transition-colors hover:bg-muted focus-visible:bg-muted pointer-coarse:min-h-10"
						onclick={() => toggle(option.value)}
					>
						<span class={['flex size-[18px] shrink-0 items-center justify-center rounded-[5px] border transition-colors', on ? 'border-primary bg-primary text-primary-foreground' : 'border-muted-foreground/50']}>
							{#if on}<Check class="size-3" strokeWidth={3} />{/if}
						</span>
						<span class="min-w-0 flex-1 leading-snug">{option.label}</span>
						{#if option.count != null}<span class="tnum shrink-0 text-xs text-muted-foreground">{l.fmt(option.count)}</span>{/if}
					</button>
				{:else}
					<p class="px-3 py-6 text-center text-sm text-muted-foreground">{l.L('Nada coincide con la búsqueda', 'Nothing matches the search')}</p>
				{/each}
			</div>
			{#if selected.length}
				<button
					type="button"
					class="mt-1 flex min-h-9 w-full shrink-0 items-center gap-2 rounded-lg border-t border-border px-2.5 text-left text-sm font-medium text-muted-foreground outline-none transition-colors hover:bg-muted hover:text-foreground focus-visible:bg-muted"
					onclick={() => onchange([])}
				>
					<X class="size-4" aria-hidden="true" />
					{l.L('Quitar este filtro', 'Clear this filter')}
				</button>
			{/if}
		</Popover.Content>
	</Popover.Portal>
</Popover.Root>
