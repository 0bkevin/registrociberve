<script lang="ts">
	/**
	 * One quiet share affordance per chart: a single icon trigger opening a
	 * two-row menu (copy link / copy image). The trigger swaps to a check for a
	 * beat after a successful copy, so figures don't carry inline feedback text.
	 */
	import { DropdownMenu } from 'bits-ui';
	import { Check, ImageDown, Link, Share2 } from '@lucide/svelte';
	import { cn } from '$lib/utils';
	import type { Lang } from '$lib/ui';

	type Props = {
		lang: Lang;
		onCopyLink: () => Promise<void> | void;
		/** Omit for charts that can't rasterize (the HTML heat grids). */
		onCopyImage?: () => Promise<void> | void;
		class?: string;
	};

	let { lang, onCopyLink, onCopyImage, class: className = '' }: Props = $props();

	const es = $derived(lang === 'es');
	let done = $state(false);
	let busy = $state(false);
	let timer: ReturnType<typeof setTimeout> | undefined;

	async function run(fn?: () => Promise<void> | void) {
		if (!fn || busy) return;
		busy = true;
		try {
			await fn();
			done = true;
			clearTimeout(timer);
			timer = setTimeout(() => (done = false), 2000);
		} catch (err) {
			console.error(err);
		} finally {
			busy = false;
		}
	}

	const itemClass =
		'flex w-full cursor-pointer items-center gap-2 rounded-md px-2.5 py-1.5 text-[13px] outline-none transition-colors data-highlighted:bg-accent data-highlighted:text-accent-foreground';
</script>

<DropdownMenu.Root>
	<DropdownMenu.Trigger
		class={cn(
			'rounded-md p-1 text-muted-foreground transition-colors hover:bg-accent hover:text-accent-foreground',
			className
		)}
		aria-label={es ? 'Compartir gráfico' : 'Share chart'}
		title={es ? 'Compartir gráfico' : 'Share chart'}
	>
		{#if done}
			<Check class="size-3.5 text-brand" />
		{:else}
			<Share2 class="size-3.5" />
		{/if}
	</DropdownMenu.Trigger>
	<DropdownMenu.Portal>
		<DropdownMenu.Content
			sideOffset={6}
			align="end"
			class="z-[70] w-44 rounded-lg border border-border bg-popover p-1 text-popover-foreground shadow-lg"
		>
			<DropdownMenu.Item class={itemClass} onSelect={() => run(onCopyLink)}>
				<Link class="size-3.5" />
				{es ? 'Copiar enlace' : 'Copy link'}
			</DropdownMenu.Item>
			{#if onCopyImage}
				<DropdownMenu.Item class={itemClass} onSelect={() => run(onCopyImage)}>
					<ImageDown class="size-3.5" />
					{es ? 'Copiar imagen' : 'Copy image'}
				</DropdownMenu.Item>
			{/if}
		</DropdownMenu.Content>
	</DropdownMenu.Portal>
</DropdownMenu.Root>
