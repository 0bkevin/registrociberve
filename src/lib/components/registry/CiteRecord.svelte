<script lang="ts">
	/** Ready-made reference for the record, with the date it was read. */
	import { Check, Copy } from '@lucide/svelte';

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

<section class="rounded-[14px] border border-border p-4">
	<div class="flex items-center justify-between gap-3">
		<h2 class="text-sm font-semibold text-foreground">{l.L('Citar esta ficha', 'Cite this record')}</h2>
		<button
			type="button"
			class="tap -my-1 -mr-1.5 inline-flex h-8 items-center gap-1.5 rounded-lg px-2.5 text-[13px] font-semibold text-brand outline-none transition-[background-color,transform] duration-150 hover:bg-brand/10 active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-ring pointer-coarse:h-11"
			onclick={copyText}
		>
			{#if state === 'done'}<Check class="size-4" aria-hidden="true" />{:else}<Copy class="size-4" aria-hidden="true" />{/if}
			<span aria-live="polite">{state === 'done' ? l.L('Copiada', 'Copied') : state === 'failed' ? l.L('No se pudo copiar', 'Copy failed') : l.L('Copiar', 'Copy')}</span>
		</button>
	</div>
	<p class="mt-2 text-[13px] leading-relaxed wrap-anywhere text-muted-foreground select-all">{citation}</p>
</section>
