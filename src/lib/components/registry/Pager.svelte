<script lang="ts">
	import { ChevronLeft, ChevronRight } from '@lucide/svelte';

	import { useLocale } from '$lib/landing/locale.svelte';

	let { page, pages, onpage }: { page: number; pages: number; onpage: (page: number) => void } = $props();
	const l = useLocale();

	/** 1 … current-1 current current+1 … N */
	const items = $derived.by<(number | 'gap-start' | 'gap-end')[]>(() => {
		if (pages <= 7) return Array.from({ length: pages }, (_, i) => i + 1);
		const from = Math.max(2, Math.min(page - 1, pages - 3));
		const to = Math.min(pages - 1, Math.max(page + 1, 4));
		return [
			1,
			...(from > 2 ? (['gap-start'] as const) : []),
			...Array.from({ length: to - from + 1 }, (_, i) => from + i),
			...(to < pages - 1 ? (['gap-end'] as const) : []),
			pages
		];
	});
	const step =
		'tap inline-flex h-9 items-center gap-1.5 rounded-lg px-3 text-sm font-semibold text-foreground outline-none transition-[background-color,transform] duration-150 hover:bg-muted active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-ring disabled:pointer-events-none disabled:text-muted-foreground/60';
</script>

{#if pages > 1}
	<nav class="flex items-center justify-between gap-2 border-t border-border pt-5" aria-label={l.t.common.pagination}>
		<button type="button" class={step} disabled={page <= 1} aria-label={l.t.directory.prevPage} onclick={() => onpage(page - 1)}>
			<ChevronLeft class="size-4" aria-hidden="true" />
			<span class="hidden sm:inline">{l.L('Anterior', 'Previous')}</span>
		</button>
		<p class="tnum text-sm text-muted-foreground sm:hidden">{l.t.directory.pageInfo(page, pages)}</p>
		<ol class="hidden items-center gap-1 sm:flex">
			{#each items as item (item)}
				<li>
					{#if typeof item === 'number'}
						<button
							type="button"
							class={['tnum tap inline-flex size-9 items-center justify-center rounded-full text-sm font-semibold outline-none transition-[background-color,color,transform] duration-150 active:scale-[0.95] focus-visible:ring-2 focus-visible:ring-ring', item === page ? 'bg-primary text-primary-foreground' : 'text-muted-foreground hover:bg-muted hover:text-foreground']}
							aria-current={item === page ? 'page' : undefined}
							aria-label="{l.L('Página', 'Page')} {item}"
							onclick={() => onpage(item)}>{item}</button
						>
					{:else}
						<span class="px-1 text-muted-foreground" aria-hidden="true">…</span>
					{/if}
				</li>
			{/each}
		</ol>
		<button type="button" class={step} disabled={page >= pages} aria-label={l.t.directory.nextPage} onclick={() => onpage(page + 1)}>
			<span class="hidden sm:inline">{l.L('Siguiente', 'Next')}</span>
			<ChevronRight class="size-4" aria-hidden="true" />
		</button>
	</nav>
{/if}
