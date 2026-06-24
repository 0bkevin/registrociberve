<script lang="ts">
	/**
	 * The app shell's footer: one closing block shared by every surface, the landing
	 * included. A modern product footer in the Vercel / Linear / Railway register but
	 * held inside our restrained wine-on-neutral system: a slightly raised surface
	 * (bg-muted) with a brand column + live status pill, grouped link columns, an
	 * oversized wordmark watermark bleeding off the bottom edge, and a utility bar
	 * carrying segmented theme + language switches (their only home), the copyright,
	 * and the author credit. Borders-first, token-only, bilingual, SSR-safe.
	 */
	import { getContext } from 'svelte';
	import { Moon, Sun } from '@lucide/svelte';

	import Brandmark from './Brandmark.svelte';
	import { UI_CONTEXT, type UIState, setTheme, setLang } from '$lib/ui';
	import { copy } from '$lib/i18n';

	const ui = getContext<UIState>(UI_CONTEXT);
	const t = $derived(copy(ui.lang));
	const es = $derived(ui.lang === 'es');
	const year = new Date().getFullYear();

	type Item = { href: string; label: string };
	const groups = $derived<{ heading: string; items: Item[] }[]>([
		{
			heading: es ? 'Explorar' : 'Explore',
			items: [
				{ href: '/incidents', label: t.nav.directory },
				{ href: '/statistics', label: t.nav.statistics },
				{ href: '/attackers', label: t.nav.actors },
				{ href: '/victims', label: t.nav.targets }
			]
		},
		{
			heading: es ? 'Proyecto' : 'Project',
			items: [{ href: '/about', label: t.nav.about }]
		}
	]);

	type SegOption = { label: string; icon?: typeof Sun; active: boolean; onclick: () => void };
</script>

{#snippet segmented(label: string, options: SegOption[], iconOnly = false)}
	<div
		role="group"
		aria-label={label}
		class="inline-flex items-center gap-0.5 rounded-full bg-foreground/[0.05] p-0.5"
	>
		{#each options as o (o.label)}
			{@const Icon = o.icon}
			<button
				type="button"
				onclick={o.onclick}
				aria-pressed={o.active}
				aria-label={iconOnly ? o.label : undefined}
				class={[
					'inline-flex items-center justify-center gap-1.5 rounded-full transition-colors duration-200 outline-none focus-visible:ring-2 focus-visible:ring-ring',
					iconOnly ? 'size-7' : 'px-3 py-1 text-xs font-medium',
					o.active
						? 'bg-background text-foreground shadow-xs'
						: 'text-muted-foreground hover:text-foreground'
				]}
			>
				{#if Icon}<Icon class="size-4" />{/if}{#if !iconOnly}{o.label}{/if}
			</button>
		{/each}
	</div>
{/snippet}

<footer class="border-t border-border bg-muted/30">
	<div class="mx-auto max-w-6xl px-6 pt-16 pb-8">
		<div class="flex flex-col gap-12 sm:flex-row sm:items-start sm:justify-between">
			<!-- Brand -->
			<div class="max-w-sm">
				<a href="/" class="group inline-flex items-center gap-2.5" aria-label="RegistroCiberVE">
					<Brandmark class="size-6 text-brand" />
					<span class="text-[15px] font-bold tracking-tight"
						>Ciberregistro<span class="text-brand">VE</span></span
					>
				</a>
				<p class="mt-4 text-sm leading-relaxed text-muted-foreground">{t.footer.tagline}</p>
			</div>

			<!-- Destinations -->
			<div class="flex gap-16 sm:gap-20">
				{#each groups as g (g.heading)}
					<nav aria-label={g.heading}>
						<h3 class="text-[11px] font-semibold tracking-[0.16em] text-muted-foreground uppercase">
							{g.heading}
						</h3>
						<ul class="mt-4 flex flex-col gap-3 text-sm">
							{#each g.items as l (l.href)}
								<li>
									<a
										href={l.href}
										class="text-muted-foreground transition-colors outline-none hover:text-foreground focus-visible:text-foreground"
									>
										{l.label}
									</a>
								</li>
							{/each}
						</ul>
					</nav>
				{/each}
			</div>
		</div>

		<!-- Utility bar -->
		<div
			class="mt-14 flex flex-col gap-6 border-t border-border pt-7 lg:flex-row lg:items-center lg:justify-between"
		>
			<div class="text-xs text-muted-foreground">
				<p>
					{t.footer.madeBy}
					<a
						href="https://kevinbravo.com"
						target="_blank"
						rel="noopener noreferrer"
						class="font-semibold text-foreground underline decoration-border underline-offset-2 transition-colors outline-none hover:text-brand hover:decoration-brand focus-visible:text-brand"
						>Kevin Bravo</a
					>
				</p>
			</div>

			<div class="flex flex-wrap items-center gap-3">
				{@render segmented(
					t.footer.appearance,
					[
						{ label: t.footer.light, icon: Sun, active: ui.theme === 'light', onclick: () => setTheme(ui, 'light') },
						{ label: t.footer.dark, icon: Moon, active: ui.theme === 'dark', onclick: () => setTheme(ui, 'dark') }
					],
					true
				)}
				{@render segmented(t.footer.language, [
					{ label: 'ES', active: ui.lang === 'es', onclick: () => setLang(ui, 'es') },
					{ label: 'EN', active: ui.lang === 'en', onclick: () => setLang(ui, 'en') }
				])}
			</div>
		</div>
	</div>
</footer>
