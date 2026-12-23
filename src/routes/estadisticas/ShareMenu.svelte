<script lang="ts">
	/**
	 * One quiet share affordance per chart: a single icon trigger opening a
	 * short menu (copy link, copy image, download the data). The trigger swaps to a check for a
	 * beat after a successful copy, so figures don't carry inline feedback text.
	 */
	import { DropdownMenu } from 'bits-ui';
	import { Check, ImageDown, Link, Share2, Table2 } from '@lucide/svelte';
	import { cn } from '$lib/utils';
	import type { Lang } from '$lib/ui';

	type Props = {
		lang: Lang;
		onCopyLink: () => Promise<void> | void;
		/** Omit for figures without an image. */
		onCopyImage?: () => Promise<void> | void;
		onDownload: () => void;
		class?: string;
	};

	let { lang, onCopyLink, onCopyImage, onDownload, class: className = '' }: Props = $props();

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
		'flex min-h-9 w-full cursor-pointer items-center gap-2.5 rounded-lg px-2.5 text-sm outline-none transition-colors data-highlighted:bg-muted pointer-coarse:min-h-10';
</script>

<DropdownMenu.Root>
	<DropdownMenu.Trigger
		class={cn(
			'tap flex size-8 items-center justify-center rounded-lg text-muted-foreground outline-none transition-colors hover:bg-muted hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring data-[state=open]:bg-muted',
			className
		)}
		aria-label={es ? 'Compartir gráfico' : 'Share chart'}
		title={es ? 'Compartir gráfico' : 'Share chart'}
	>
		{#if done}
			<Check class="size-4 text-brand" />
		{:else}
			<Share2 class="size-4" />
		{/if}
	</DropdownMenu.Trigger>
	<DropdownMenu.Portal>
		<DropdownMenu.Content
			preventScroll={false}
			sideOffset={6}
			align="end"
			class="menu-pop z-[70] w-56 rounded-xl border border-border bg-popover p-1.5 text-popover-foreground shadow-xl outline-none"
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
			<DropdownMenu.Item class={itemClass} onSelect={() => run(onDownload)}>
				<Table2 class="size-3.5" />
				{es ? 'Descargar datos (CSV)' : 'Download data (CSV)'}
			</DropdownMenu.Item>
		</DropdownMenu.Content>
	</DropdownMenu.Portal>
</DropdownMenu.Root>
