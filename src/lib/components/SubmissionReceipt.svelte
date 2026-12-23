<script lang="ts">
	/** What a sent form becomes: the confirmation, and the way out. */
	import { Check } from '@lucide/svelte';
	import type { Attachment } from 'svelte/attachments';

	import { Button } from '$lib/components/ui/button/index.js';

	let { message, closeLabel, againLabel, onclose, onagain }: { message: string; closeLabel: string; againLabel: string; onclose: () => void; onagain: () => void } = $props();
	// The form that held the focus is gone, so the message takes it.
	const takeFocus: Attachment<HTMLElement> = (node) => node.focus();
</script>

<div class="py-4 sm:py-6">
	<span class="flex size-10 items-center justify-center rounded-full bg-success text-success-foreground"><Check class="size-5" strokeWidth={2.5} aria-hidden="true" /></span>
	<p class="mt-5 max-w-[34ch] text-xl leading-snug font-bold tracking-[-0.025em] text-balance text-foreground outline-none" role="status" tabindex="-1" {@attach takeFocus}>{message}</p>
	<div class="mt-7 flex flex-col-reverse gap-2 sm:flex-row">
		<Button type="button" variant="outline" class="tap px-3.5" onclick={onagain}>{againLabel}</Button>
		<Button type="button" class="tap px-3.5" onclick={onclose}>{closeLabel}</Button>
	</div>
</div>
