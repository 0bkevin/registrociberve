<script lang="ts">
	/** Ready-made reference for the record, with the date it was read. */
	import { Popover } from 'bits-ui';
	import { Check, Copy, Quote } from '@lucide/svelte';

	import { Button, buttonVariants } from '$lib/components/ui/button/index.js';
	import { useLocale } from '$lib/landing/locale.svelte';

	let { title, url }: { title: string; url: string } = $props();
	const l = useLocale();

	const today = $derived(
		new Intl.DateTimeFormat(l.locale, { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'America/Caracas' }).format(new Date())
	);
	const citation = $derived(
		l.L(
			`RegistroCiberVE. (s. f.). ${title}. Recuperado el ${today}, de ${url}`,
			`RegistroCiberVE. (n.d.). ${title}. Retrieved ${today}, from ${url}`
		)
	);
	let state = $state<'idle' | 'done' | 'failed'>('idle');
	let timer: ReturnType<typeof setTimeout> | undefined;

	async function copyText() {
		try {
			await navigator.clipboard.writeText(citation);
			state = 'done';
		} catch {
			state = 'failed';
		}
		clearTimeout(timer);
		timer = setTimeout(() => (state = 'idle'), 2200);
	}
</script>

<Popover.Root>
	<Popover.Trigger class={[buttonVariants({ variant: 'outline', size: 'sm' }), 'tap gap-1.5']} aria-label={l.L('Citar esta ficha', 'Cite this record')}>
		<Quote class="size-3.5 text-muted-foreground" aria-hidden="true" />
		<span class="max-[479px]:hidden">{l.L('Citar', 'Cite')}</span>
	</Popover.Trigger>
	<Popover.Portal>
		<Popover.Content
			sideOffset={8}
			align="end"
			collisionPadding={12}
			aria-label={l.L('Citar esta ficha', 'Cite this record')}
			class="menu-pop z-[70] w-[22rem] max-w-[calc(100vw-1.5rem)] rounded-xl border border-border bg-popover p-4 text-popover-foreground shadow-xl outline-none"
		>
			<p class="text-sm leading-relaxed wrap-anywhere select-all">{citation}</p>
			<!-- Wide enough for every state, so the button keeps its size. -->
			<Button variant="outline" size="sm" class="tap mt-3 w-40 gap-1.5" onclick={copyText}>
				{#if state === 'done'}<Check class="size-4" aria-hidden="true" />{:else}<Copy class="size-4" aria-hidden="true" />{/if}
				<span aria-live="polite">{state === 'done' ? l.L('Copiada', 'Copied') : state === 'failed' ? l.L('No se pudo copiar', 'Copy failed') : l.L('Copiar', 'Copy')}</span>
			</Button>
		</Popover.Content>
	</Popover.Portal>
</Popover.Root>
