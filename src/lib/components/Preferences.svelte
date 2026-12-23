<script lang="ts">
	/** Theme and language, the two choices a reader can make about the site. */
	import { getContext } from 'svelte';
	import { Moon, Sun } from '@lucide/svelte';

	import { copy } from '$lib/i18n';
	import { setLang, setTheme, UI_CONTEXT, type UIState } from '$lib/ui';

	const ui = getContext<UIState>(UI_CONTEXT);
	const t = $derived(copy(ui.lang));

	const option = (on: boolean) => [
		'tap inline-flex h-7 min-w-7 items-center justify-center rounded-full text-xs font-medium outline-none transition-[background-color,color,transform] duration-150 active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-ring',
		on ? 'bg-foreground text-background' : 'text-muted-foreground hover:text-foreground'
	];
</script>

<div class="flex flex-wrap items-center gap-2">
	<div role="group" aria-label={t.footer.appearance} class="inline-flex rounded-full border border-border p-0.5">
		<button type="button" class={option(ui.theme === 'light')} aria-pressed={ui.theme === 'light'} aria-label={t.footer.light} title={t.footer.light} onclick={() => setTheme(ui, 'light')}><Sun class="size-3.5" /></button>
		<button type="button" class={option(ui.theme === 'dark')} aria-pressed={ui.theme === 'dark'} aria-label={t.footer.dark} title={t.footer.dark} onclick={() => setTheme(ui, 'dark')}><Moon class="size-3.5" /></button>
	</div>
	<div role="group" aria-label={t.footer.language} class="inline-flex rounded-full border border-border p-0.5">
		<button type="button" lang="es" class={[option(ui.lang === 'es'), 'px-3']} aria-pressed={ui.lang === 'es'} onclick={() => setLang(ui, 'es')}>Español</button>
		<button type="button" lang="en" class={[option(ui.lang === 'en'), 'px-3']} aria-pressed={ui.lang === 'en'} onclick={() => setLang(ui, 'en')}>English</button>
	</div>
</div>
