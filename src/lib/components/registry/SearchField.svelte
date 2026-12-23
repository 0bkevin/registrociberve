<script lang="ts">
	import { Search, X } from '@lucide/svelte';
	import type { ClassValue } from 'svelte/elements';

	import { useLocale } from '$lib/landing/locale.svelte';

	let {
		value = $bindable(''),
		label,
		class: className
	}: { value?: string; label: string; class?: ClassValue } = $props();
	const l = useLocale();
	let input = $state<HTMLInputElement>();
</script>

<div class={['relative min-w-0', className]}>
	<Search class="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground" aria-hidden="true" />
	<input
		bind:this={input}
		bind:value
		type="search"
		class="h-9 w-full rounded-lg border border-input bg-card pr-10 pl-9 text-base text-ellipsis text-foreground outline-none transition-[border-color,box-shadow] duration-150 placeholder:text-muted-foreground hover:border-muted-foreground/40 focus-visible:border-ring focus-visible:ring-2 focus-visible:ring-ring/30 sm:text-sm [&::-webkit-search-cancel-button]:hidden"
		placeholder={label}
		aria-label={label}
		enterkeyhint="search"
		autocomplete="off"
	/>
	{#if value}
		<button
			type="button"
			class="absolute top-1/2 right-0.5 flex size-8 -translate-y-1/2 items-center justify-center rounded-lg text-muted-foreground outline-none transition-colors hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
			aria-label={l.L('Borrar la búsqueda', 'Clear search')}
			onclick={() => ((value = ''), input?.focus())}
		>
			<X class="size-4" />
		</button>
	{/if}
</div>
