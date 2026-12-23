<script lang="ts">
	/**
	 * The closing block of every page, on the same wine the homepage opens with.
	 * It doubles as a way back in: the eight incident types by their motif, then
	 * the site's sections. The wordmark at the foot is set in the hero's dots.
	 */
	import { getContext } from 'svelte';
	import { ArrowUpRight, Search } from '@lucide/svelte';

	import { copy, typeLabel } from '$lib/i18n';
	import { openSearch } from '$lib/search.svelte';
	import { localizedPath } from '$lib/seo';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import Brandmark from './Brandmark.svelte';
	import Preferences from './Preferences.svelte';
	import { TYPE_ORDER } from './registry/glyphs';
	import TypeGlyph from './registry/TypeGlyph.svelte';
	import Wordmark from './Wordmark.svelte';

	const ui = getContext<UIState>(UI_CONTEXT);
	const t = $derived(copy(ui.lang));
	const L = (es: string, en: string) => (ui.lang === 'es' ? es : en);
	const year = new Date().getFullYear();

	/**
	 * Some in-app browsers leave a strip of bare page under the footer to clear
	 * their own buttons. While the footer is in view that strip is wine as well.
	 */
	function carryOn(node: HTMLElement) {
		const root = document.documentElement;
		const observer = new IntersectionObserver(([entry]) => root.toggleAttribute('data-footer', entry.isIntersecting));
		observer.observe(node);
		return () => {
			observer.disconnect();
			root.removeAttribute('data-footer');
		};
	}

	const groups = $derived([
		{
			heading: L('Explorar', 'Explore'),
			items: [
				{ href: '/incidentes', label: t.nav.directory },
				{ href: '/estadisticas', label: t.nav.statistics },
				{ href: '/atacantes', label: t.nav.actors },
				{ href: '/campanas', label: t.campaigns.title },
				{ href: '/victimas', label: t.nav.targets }
			]
		},
		{
			heading: L('Proyecto', 'Project'),
			items: [
				{ href: '/acerca', label: t.nav.about },
				{ href: '/reclamos', label: t.nav.claims }
			]
		}
	]);
</script>

<footer class="wine-field relative overflow-hidden" data-wine {@attach carryOn}>
	<span class="hero-grain absolute inset-0" aria-hidden="true"></span>
	<div class="body relative mx-auto max-w-6xl px-5 pt-7 sm:px-6 sm:pt-20">
		<div class="contents sm:flex sm:flex-col sm:gap-12 lg:flex-row lg:justify-between lg:gap-16">
			<!-- On phones the footer is one screen tall, so the search sits beside the name. -->
			<div class="flex flex-wrap items-center justify-between gap-x-4 sm:block sm:max-w-md">
				<a href={localizedPath('/', ui.lang)} class="tap inline-flex items-center gap-2.5 rounded-md outline-none focus-visible:ring-2 focus-visible:ring-ring" aria-label="RegistroCiberVE">
					<Brandmark class="size-6" />
					<span class="text-[15px] font-bold tracking-tight">RegistroCiber<span class="text-brand">VE</span></span>
				</a>
				<p class="tagline order-last mt-3 basis-full text-[1.25rem] leading-[1.25] font-bold tracking-[-0.03em] text-balance sm:text-[1.75rem]">{t.footer.tagline}</p>
				<button
					type="button"
					aria-label={t.search.trigger}
					class="tap inline-flex h-9 sm:mt-6 items-center gap-2 rounded-md bg-hero-foreground px-3.5 text-[13px] font-bold text-hero outline-none transition-[transform,background-color] duration-150 ease-[var(--ease-out)] hover:bg-hero-foreground/90 active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-hero"
					onclick={openSearch}
				>
					<Search class="size-4" aria-hidden="true" />
					<span class="sm:hidden">{L('Buscar', 'Search')}</span>
					<span class="max-sm:hidden">{t.search.trigger}</span>
				</button>
			</div>

			<div class="mt-5 grid grid-cols-2 gap-x-3 sm:mt-0 sm:gap-x-16 sm:grid-cols-[auto_auto] sm:justify-start">
				{#each groups as group (group.heading)}
					<nav aria-label={group.heading}>
						<p class="text-[15px] font-semibold">{group.heading}</p>
						<ul class="mt-1.5 sm:mt-2">
							{#each group.items as item (item.href)}
								<li>
									<a href={localizedPath(item.href, ui.lang)} class="link inline-flex min-h-7 items-center rounded-sm text-sm text-muted-foreground outline-none transition-colors duration-150 hover:text-foreground focus-visible:text-foreground focus-visible:ring-2 focus-visible:ring-ring sm:min-h-8">{item.label}</a>
								</li>
							{/each}
						</ul>
					</nav>
				{/each}
			</div>
		</div>

		<nav class="mt-6 sm:mt-16" aria-label={L('Incidentes por tipo', 'Incidents by type')}>
			<ul class="types">
				{#each TYPE_ORDER as type (type)}
					<li>
						<a href={localizedPath(`/incidentes?type=${type}`, ui.lang)} class="type">
							<TypeGlyph {type} class="w-7 shrink-0 text-brand sm:w-9 lg:w-11" />
							<span>{typeLabel(type, ui.lang)}</span>
						</a>
					</li>
				{/each}
			</ul>
		</nav>

		<div class="mt-5 flex flex-wrap items-center justify-between gap-x-8 gap-y-3 sm:mt-12 sm:gap-y-6">
			<div class="text-sm leading-relaxed text-muted-foreground">
				<p>
					© {year}<span class="max-sm:hidden"> RegistroCiberVE</span>. {t.footer.madeBy}
					<a href="https://kevinbravo.com" target="_blank" rel="noopener noreferrer" class="font-semibold whitespace-nowrap text-foreground underline decoration-border underline-offset-4 outline-none hover:decoration-current focus-visible:decoration-current">Kevin Bravo<ArrowUpRight class="ml-0.5 inline size-3.5" aria-hidden="true" /></a>
				</p>
			</div>
			<Preferences />
		</div>

		<div class="sign"><Wordmark /></div>
	</div>
</footer>

<style>
	.types {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 0 0.75rem;
	}
	.type {
		display: flex;
		height: 100%;
		min-height: 2.5rem;
		align-items: center;
		gap: 0.65rem;
		border-radius: 10px;
		margin-inline: -0.35rem;
		padding: 0.15rem 0.35rem;
		font-size: 13px;
		font-weight: 500;
		line-height: 1.2;
		color: var(--muted-foreground);
		outline: none;
		transition: color 160ms ease;
	}
	/* The dots swell where they are: no box, so the neighbours keep their room. */
	.type :global(path) {
		stroke: currentColor;
		stroke-width: 0;
		transition: stroke-width 220ms var(--ease-out);
	}
	.type:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.type:hover {
			color: var(--foreground);
		}
		.type:hover :global(path) {
			stroke-width: 1.7;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.type :global(path) {
			transition: none;
		}
	}
	/* The shortest phones keep the links and leave out what only decorates. */
	/* One screen tall on phones: the room left over opens up between the parts. */
	@media (max-width: 639px) {
		.body {
			display: flex;
			min-height: 100svh;
			flex-direction: column;
			justify-content: space-between;
		}
		.sign {
			margin-top: -0.75rem;
		}
	}
	@media (max-width: 639px) and (min-height: 720px) {
		.body {
			padding-top: 2.5rem;
		}
		.link {
			min-height: 2rem;
		}
		.type {
			min-height: 2.875rem;
		}
	}
	@media (max-width: 639px) and (max-height: 659px) {
		.tagline,
		.sign {
			display: none;
		}
		.body {
			padding-bottom: 1rem;
		}
	}
	@media (min-width: 640px) {
		.types {
			row-gap: 0.25rem;
		}
		.type {
			min-height: 3.5rem;
			gap: 0.8rem;
			padding-block: 0.5rem;
			font-size: 13.5px;
			line-height: 1.3;
		}
	}
	@media (min-width: 768px) {
		.types {
			grid-template-columns: repeat(4, minmax(0, 1fr));
		}
	}
	@media (min-width: 1024px) {
		.types {
			grid-template-columns: repeat(8, minmax(0, 1fr));
		}
		.type {
			flex-direction: column;
			align-items: flex-start;
		}
	}
</style>
