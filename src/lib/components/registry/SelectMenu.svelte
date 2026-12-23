<script lang="ts" generics="K extends string">
	/** Single choice in a menu: sort order, page size. */
	import { DropdownMenu } from 'bits-ui';
	import { Check, ChevronDown } from '@lucide/svelte';

	let {
		label,
		options,
		value = $bindable(),
		onchange
	}: { label: string; options: { key: K; label: string }[]; value: K; onchange?: (key: K) => void } = $props();

	const current = $derived(options.find((o) => o.key === value)?.label ?? value);
</script>

<DropdownMenu.Root>
	<DropdownMenu.Trigger
		class="tap inline-flex h-9 items-center gap-1.5 rounded-lg px-2.5 text-sm outline-none transition-colors duration-150 hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring data-[state=open]:bg-muted"
		aria-label="{label}: {current}"
	>
		<span class="hidden text-muted-foreground sm:inline">{label}</span>
		<span class="font-semibold text-foreground">{current}</span>
		<ChevronDown class="size-3.5 opacity-60" aria-hidden="true" />
	</DropdownMenu.Trigger>
	<DropdownMenu.Portal>
		<DropdownMenu.Content
			preventScroll={false}
			sideOffset={6}
			align="end"
			collisionPadding={12}
			class="menu-pop z-[60] min-w-48 rounded-xl border border-border bg-popover p-1.5 text-popover-foreground shadow-xl outline-none"
		>
			<DropdownMenu.RadioGroup
				{value}
				onValueChange={(v) => {
					const next = options.find((o) => o.key === v);
					if (!next) return;
					value = next.key;
					onchange?.(next.key);
				}}
			>
				{#each options as o (o.key)}
					<DropdownMenu.RadioItem
						value={o.key}
						class="flex min-h-9 cursor-pointer items-center justify-between gap-6 rounded-lg px-2.5 text-sm outline-none data-highlighted:bg-muted pointer-coarse:min-h-10"
					>
						{#snippet children({ checked })}
							<span class={checked ? 'font-semibold' : ''}>{o.label}</span>
							<Check class={['size-4 text-brand', !checked && 'invisible']} aria-hidden="true" />
						{/snippet}
					</DropdownMenu.RadioItem>
				{/each}
			</DropdownMenu.RadioGroup>
		</DropdownMenu.Content>
	</DropdownMenu.Portal>
</DropdownMenu.Root>
