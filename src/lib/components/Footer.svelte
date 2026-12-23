<script lang="ts">
	/**
	 * The closing block of every page, on the same wine the homepage opens with.
	 * It doubles as a way back in: the eight incident types by their motif, then
	 * the site's sections. The wordmark at the foot is set in the hero's dots.
	 */
	import { getContext } from 'svelte';
	import { Spring } from 'svelte/motion';
	import { ArrowUpRight, Search } from '@lucide/svelte';

	import { copy, typeLabel } from '$lib/i18n';
	import { openSearch } from '$lib/search.svelte';
	import { localizedPath } from '$lib/seo';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import Brandmark from './Brandmark.svelte';
	import Preferences from './Preferences.svelte';
	import { TYPE_ORDER } from './registry/glyphs';
	import TypeGlyph from './registry/TypeGlyph.svelte';

	const ui = getContext<UIState>(UI_CONTEXT);
	const t = $derived(copy(ui.lang));
	const L = (es: string, en: string) => (ui.lang === 'es' ? es : en);
	const year = new Date().getFullYear();

	// The light over the wordmark trails the pointer. The defaults settle without a bounce.
	const light = new Spring({ x: 0, y: 0 });

	/** While the light is out it starts under the pointer; if it is still fading, it travels there. */
	function enterWordmark(event: PointerEvent & { currentTarget: HTMLElement }) {
		const out = getComputedStyle(event.currentTarget, '::after').opacity === '0';
		light.set({ x: event.offsetX, y: event.offsetY }, { instant: out });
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
				{ href: '/reclamos', label: L('Reclamos y registros excluidos', 'Claims and excluded records') }
			]
		}
	]);
</script>

<footer class="wine-field relative overflow-hidden" data-wine>
	<span class="hero-grain absolute inset-0" aria-hidden="true"></span>
	<div class="relative mx-auto max-w-6xl px-5 pt-14 sm:px-6 sm:pt-20">
		<div class="flex flex-col gap-12 lg:flex-row lg:justify-between lg:gap-16">
			<div class="max-w-md">
				<a href={localizedPath('/', ui.lang)} class="tap inline-flex items-center gap-2.5 rounded-md outline-none focus-visible:ring-2 focus-visible:ring-ring" aria-label="RegistroCiberVE">
					<Brandmark class="size-6" />
					<span class="text-[15px] font-bold tracking-tight">RegistroCiber<span class="text-brand">VE</span></span>
				</a>
				<p class="mt-4 text-[1.375rem] leading-[1.25] font-bold tracking-[-0.03em] text-balance sm:text-[1.75rem]">{t.footer.tagline}</p>
				<button
					type="button"
					class="tap mt-6 inline-flex h-9 items-center gap-2 rounded-md bg-hero-foreground px-3.5 text-[13px] font-bold text-hero outline-none transition-[transform,background-color] duration-150 ease-[var(--ease-out)] hover:bg-hero-foreground/90 active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-hero"
					onclick={openSearch}
				>
					<Search class="size-4" aria-hidden="true" />
					{t.search.trigger}
				</button>
			</div>

			<div class="grid gap-x-16 gap-y-10 sm:grid-cols-[auto_auto] sm:justify-start">
				{#each groups as group (group.heading)}
					<nav aria-label={group.heading}>
						<p class="text-sm text-muted-foreground">{group.heading}</p>
						<ul class={['mt-2 grid gap-x-6', group.items.length > 2 ? 'grid-cols-2 sm:grid-cols-1' : '']}>
							{#each group.items as item (item.href)}
								<li>
									<a href={localizedPath(item.href, ui.lang)} class="inline-flex min-h-9 items-center text-[15px] font-semibold underline-offset-4 outline-none transition-opacity duration-150 hover:underline focus-visible:underline">{item.label}</a>
								</li>
							{/each}
						</ul>
					</nav>
				{/each}
			</div>
		</div>

		<nav class="mt-14 border-t border-border pt-6 sm:mt-16" aria-label={L('Incidentes por tipo', 'Incidents by type')}>
			<ul class="types">
				{#each TYPE_ORDER as type (type)}
					<li>
						<a href={localizedPath(`/incidentes?type=${type}`, ui.lang)} class="type">
							<TypeGlyph {type} class="w-9 shrink-0 text-brand lg:w-11" />
							<span>{typeLabel(type, ui.lang)}</span>
						</a>
					</li>
				{/each}
			</ul>
		</nav>

		<div class="mt-10 flex flex-wrap items-center justify-between gap-x-8 gap-y-6 border-t border-border pt-6">
			<div class="text-sm leading-relaxed text-muted-foreground">
				<p>
					© {year} RegistroCiberVE. {t.footer.madeBy}
					<a href="https://kevinbravo.com" target="_blank" rel="noopener noreferrer" class="font-semibold whitespace-nowrap text-foreground underline decoration-border underline-offset-4 outline-none hover:decoration-current focus-visible:decoration-current">Kevin Bravo<ArrowUpRight class="ml-0.5 inline size-3.5" aria-hidden="true" /></a>
				</p>
			</div>
			<Preferences />
		</div>

		<p
			class="wordmark"
			aria-hidden="true"
			data-name="RegistroCiberVE"
			style:--x="{light.current.x}px"
			style:--y="{light.current.y}px"
			onpointerenter={enterWordmark}
			onpointermove={(event) => (light.target = { x: event.offsetX, y: event.offsetY })}
		>
			RegistroCiberVE
		</p>
	</div>
</footer>

<style>
	.types {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 0.25rem 0.75rem;
	}
	.type {
		display: flex;
		height: 100%;
		min-height: 3.5rem;
		align-items: center;
		gap: 0.8rem;
		border-radius: 10px;
		margin-inline: -0.5rem;
		padding: 0.5rem;
		font-size: 13.5px;
		font-weight: 500;
		line-height: 1.3;
		color: var(--muted-foreground);
		outline: none;
		transition:
			color 150ms ease,
			background-color 150ms ease;
	}
	.type:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	/* The name in the hero's dots, sinking below the edge of the page. */
	.wordmark {
		position: relative;
		height: 0.72em;
		margin-top: 2.25rem;
		overflow: visible;
		font-size: min((100vw - 2.5rem) / 7.4, 9.4rem);
		font-weight: 700;
		line-height: 0.95;
		letter-spacing: -0.055em;
		white-space: nowrap;
		color: transparent;
		background: radial-gradient(circle closest-side, color-mix(in oklch, var(--hero-accent) 62%, var(--hero)) 78%, transparent 92%) 0 0 / var(--d) var(--d);
		background-clip: text;
		-webkit-background-clip: text;
		user-select: none;
		--d: clamp(3.5px, 0.5vw, 6px);
	}
	/* The same dots, lit and a little larger, seen only around the pointer. */
	.wordmark::after {
		content: attr(data-name);
		position: absolute;
		inset: 0;
		display: none;
		background: radial-gradient(circle closest-side, var(--hero-foreground) 92%, transparent) 0 0 / var(--d) var(--d);
		background-clip: text;
		-webkit-background-clip: text;
		mask-image: radial-gradient(circle 1.5em at var(--x) var(--y), #000 10%, transparent);
		opacity: 0;
		pointer-events: none;
		transition: opacity 200ms ease;
	}
	@media (hover: hover) and (pointer: fine) {
		.type:hover {
			background: var(--muted);
			color: var(--foreground);
		}
		.wordmark::after {
			display: block;
		}
		.wordmark:hover::after {
			opacity: 1;
			transition-duration: 250ms;
		}
	}
	/* Nothing follows the pointer: the whole name brightens in place. */
	@media (prefers-reduced-motion: reduce) {
		.wordmark::after {
			mask-image: none;
		}
		.wordmark:hover::after {
			opacity: 0.5;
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
