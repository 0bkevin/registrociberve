<script lang="ts">
	import { Popover } from 'bits-ui';
	import { Check, ChevronDown, Search, X } from '@lucide/svelte';

	import { cn } from '$lib/utils';

	type FacetOption = {
		value: string;
		label: string;
	};

	type Props = {
		label: string;
		options: FacetOption[];
		selected: string[];
		onchange: (values: string[]) => void;
		clearLabel: string;
		searchPlaceholder: string;
		emptyLabel: string;
		searchable?: boolean;
		class?: string;
	};

	let {
		label,
		options,
		selected,
		onchange,
		clearLabel,
		searchPlaceholder,
		emptyLabel,
		searchable = false,
		class: className = ''
	}: Props = $props();

	let open = $state(false);
	let query = $state('');

	const selectedSet = $derived(new Set(selected));
	const firstSelected = $derived(options.find((option) => option.value === selected[0])?.label ?? selected[0]);
	const triggerLabel = $derived(
		selected.length === 0 ? label : selected.length === 1 ? firstSelected : `${label} (${selected.length})`
	);
	const visibleOptions = $derived.by(() => {
		const q = query.trim().toLowerCase();
		if (!q) return options;
		return options.filter(
			(option) => option.label.toLowerCase().includes(q) || option.value.toLowerCase().includes(q)
		);
	});

	function toggle(value: string) {
		onchange(selectedSet.has(value) ? selected.filter((item) => item !== value) : [...selected, value]);
	}

	function clear() {
		onchange([]);
		query = '';
	}
</script>

<Popover.Root bind:open>
	<Popover.Trigger
		class={cn(
			'inline-flex h-8 max-w-full items-center gap-2 rounded-md border border-border px-2.5 text-xs font-medium text-muted-foreground transition-colors outline-none hover:bg-accent hover:text-accent-foreground focus-visible:ring-2 focus-visible:ring-ring/50',
			selected.length && 'border-brand/30 text-foreground',
			className
		)}
		aria-label={label}
	>
		<span class="truncate">{triggerLabel}</span>
		<ChevronDown class={cn('size-3 shrink-0 transition-transform', open && 'rotate-180')} />
	</Popover.Trigger>
	<Popover.Portal>
		<Popover.Content
			sideOffset={6}
			align="start"
			class="z-[60] w-64 rounded-lg border border-border bg-popover p-1.5 text-popover-foreground shadow-lg"
		>
			{#if searchable || options.length > 10}
				<label class="relative mb-1 block">
					<Search
						class="pointer-events-none absolute top-1/2 left-2.5 size-3.5 -translate-y-1/2 text-muted-foreground"
					/>
					<input
						bind:value={query}
						type="search"
						class="h-8 w-full rounded-md border border-border bg-card pr-2.5 pl-8 text-sm text-foreground outline-none placeholder:text-muted-foreground focus-visible:border-ring focus-visible:ring-2 focus-visible:ring-ring/30"
						placeholder={searchPlaceholder}
						aria-label={label}
					/>
				</label>
			{/if}

			<div class="max-h-64 overflow-y-auto">
				{#each visibleOptions as option (option.value)}
					{@const checked = selectedSet.has(option.value)}
					<button
						type="button"
						role="menuitemcheckbox"
						aria-checked={checked}
						class="flex w-full items-center gap-2.5 rounded-md px-2.5 py-1.5 text-left text-sm text-foreground transition-colors outline-none hover:bg-muted focus-visible:bg-muted"
						onclick={() => toggle(option.value)}
					>
						<span
							class={[
								'flex size-4 shrink-0 items-center justify-center rounded-[4px] border transition-colors',
								checked ? 'border-brand bg-brand text-primary-foreground' : 'border-muted-foreground/40'
							]}
						>
							{#if checked}<Check class="size-3" />{/if}
						</span>
						<span class="min-w-0 flex-1 truncate">{option.label}</span>
					</button>
				{:else}
					<p class="px-2.5 py-3 text-center text-xs text-muted-foreground">{emptyLabel}</p>
				{/each}
			</div>

			{#if selected.length}
				<div class="mt-1 border-t border-border pt-1">
					<button
						type="button"
						class="flex w-full items-center gap-2 rounded-md px-2.5 py-1.5 text-left text-sm text-muted-foreground transition-colors outline-none hover:bg-muted hover:text-foreground focus-visible:bg-muted"
						onclick={clear}
					>
						<X class="size-4" />
						<span>{clearLabel}</span>
					</button>
				</div>
			{/if}
		</Popover.Content>
	</Popover.Portal>
</Popover.Root>
