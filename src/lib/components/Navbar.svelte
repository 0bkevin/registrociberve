<script lang="ts">
	/**
	 * The app shell's top bar: one nav shared across the app (DESIGN.md — a
	 * single shell, no page invents its own chrome). A dual-tone bar that floats
	 * over the wine hero on the landing and reads on the neutral body everywhere
	 * else. It auto-hides on a downward scroll and slides back the instant the user
	 * scrolls up, solidifies once past the fold, and marks the active section with a
	 * quiet pill. The search reads as a field but opens the global command palette
	 * (CommandSearch); the ⌘K / Ctrl+K / "/" shortcuts are bound there. Token-only
	 * and bilingual.
	 *
	 * `overHero` is the landing's mode: position fixed, floating over the wine with
	 * hero-tone text. Off (the default), the bar is sticky. `wine` says that the
	 * page opens on a wine field, so the first paint already has the hero's tones.
	 * In both modes the bar takes those tones over any `data-wine` band.
	 */
	import { getContext } from 'svelte';
	import { fade, fly } from 'svelte/transition';
	import { expoOut } from 'svelte/easing';
	import { navigating, page } from '$app/state';
	import { afterNavigate } from '$app/navigation';
	import { Menu, Search, X, FileStack, ChartColumn, Users, Building2, Info, Flag } from '@lucide/svelte';

	import Brandmark from './Brandmark.svelte';
	import Preferences from './Preferences.svelte';
	import { trapFocus } from '$lib/focus';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { copy } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import { openSearch } from '$lib/search.svelte';

	let { overHero = false, wine = overHero }: { overHero?: boolean; wine?: boolean } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const t = $derived(copy(ui.lang));

	const links = $derived<{ href: string; label: string; icon: typeof FileStack }[]>([
		{ href: '/incidentes', label: t.nav.directory, icon: FileStack },
		{ href: '/estadisticas', label: t.nav.statistics, icon: ChartColumn },
		{ href: '/atacantes', label: t.nav.actors, icon: Users },
		{ href: '/victimas', label: t.nav.targets, icon: Building2 },
		{ href: '/acerca', label: t.nav.about, icon: Info }
	]);
	// The sheet has room for campaigns; on the bar they hang from the actors.
	const sheetLinks = $derived([
		...links.slice(0, 3),
		{ href: '/campanas', label: t.campaigns.title, icon: Flag },
		...links.slice(3)
	]);

	// `/incidentes` should stay lit on `/incidentes/<id>`, hence the prefix match.
	const under = (href: string) => page.url.pathname === href || page.url.pathname.startsWith(href + '/');
	const isActive = (href: string) => under(href);
	const isBarActive = (href: string) => under(href) || (href === '/atacantes' && under('/campanas'));
	const isPending = (href: string) =>
		navigating.to?.url.pathname === href || navigating.to?.url.pathname.startsWith(href + '/');

	let scrolled = $state(false);
	let hidden = $state(false);
	let menuOpen = $state(false);
	// Follows the page until the scroll position says otherwise.
	let onWine = $derived(wine);
	let isMac = $state(true);

	const shortcut = $derived(isMac ? '⌘K' : 'Ctrl K');
	// Hero tones apply while the bar floats over wine; anywhere else it reads in
	// solid neutral tones.
	const solid = $derived(!onWine);

	// The bar floats transparent, then solidifies once scrolled past the fold. It
	// auto-hides on a downward scroll and slides back the instant the user scrolls
	// up, so it never sits over the record while reading but is always one flick
	// away. Always shown near the top and while the mobile sheet is open.
	const readWine = () => {
		onWine = [...document.querySelectorAll('[data-wine]')].some((el) => {
			const r = el.getBoundingClientRect();
			return r.top <= 32 && r.bottom > 32;
		});
	};

	$effect(() => {
		isMac = /mac|iphone|ipad|ipod/i.test(navigator.platform || navigator.userAgent);
		let lastY = window.scrollY;
		let ticking = false;
		const update = () => {
			const y = window.scrollY;
			scrolled = y > 8;
			const delta = y - lastY;
			if (menuOpen || y < 80) hidden = false;
			else if (delta > 6) hidden = true;
			else if (delta < -6) hidden = false;
			lastY = y;
			readWine();
			if (overHero) {
				// Lets pinned charts on small screens make room for the bar.
				document.documentElement.dataset.nav = hidden || y < 80 ? 'hidden' : 'shown';
			}
			ticking = false;
		};
		const onScroll = () => {
			if (!ticking) {
				ticking = true;
				requestAnimationFrame(update);
			}
		};
		update();
		window.addEventListener('scroll', onScroll, { passive: true });
		return () => {
			window.removeEventListener('scroll', onScroll);
			delete document.documentElement.dataset.nav;
		};
	});

	// The sheet is a transient overlay: close it the moment navigation lands.
	afterNavigate(() => {
		menuOpen = false;
		readWine();
	});
</script>

<svelte:window onkeydown={(e) => e.key === 'Escape' && (menuOpen = false)} />

<header
	class={[
		overHero ? 'fixed' : 'sticky',
		'inset-x-0 top-0 z-50 pt-[env(safe-area-inset-top)] transition-[translate,background-color,border-color] duration-300 ease-[var(--ease-out)] will-change-transform motion-reduce:transition-none',
		hidden && !menuOpen ? '-translate-y-full' : 'translate-y-0',
		!scrolled
			? 'border-b border-transparent'
			: solid
				? 'border-b border-border bg-background/92 backdrop-blur-md'
				: 'border-b border-hero-line bg-hero/88 backdrop-blur-md'
	]}
>
	<div class="mx-auto flex h-14 max-w-6xl items-center justify-between gap-3 px-5 sm:px-6 md:h-16">
		<a
			href={localizedPath('/', ui.lang)}
			class={[
				'group inline-flex tap shrink-0 items-center gap-2.5 rounded-md outline-none focus-visible:ring-2 focus-visible:ring-offset-2',
				solid
					? 'text-foreground focus-visible:ring-ring focus-visible:ring-offset-background'
					: 'text-hero-foreground focus-visible:ring-hero-foreground focus-visible:ring-offset-[var(--hero)]'
			]}
			aria-label="RegistroCiberVE"
		>
			<Brandmark class="size-6 {solid ? 'text-brand' : 'text-hero-foreground'}" />
			<span class="text-[15px] font-bold tracking-tight whitespace-nowrap">
				RegistroCiber<span class={solid ? 'text-brand' : ''} style={solid ? '' : 'color: var(--hero-accent)'}
					>VE</span
				>
			</span>
		</a>

		<nav class="hidden items-center gap-0.5 md:flex lg:gap-1" aria-label={t.nav.menu}>
			{#each links as l (l.href)}
				{@const active = isBarActive(l.href)}
				{@const pending = isPending(l.href)}
				<a
					href={localizedPath(l.href, ui.lang)}
					aria-current={under(l.href) ? 'page' : undefined}
					aria-busy={pending ? 'true' : undefined}
					class={[
						'relative rounded-md px-2.5 py-2 text-[13px] tracking-tight whitespace-nowrap transition-colors outline-none focus-visible:ring-2 lg:px-3',
						solid
							? active || pending
								? 'font-semibold text-foreground focus-visible:ring-ring'
								: 'font-semibold text-muted-foreground hover:text-foreground focus-visible:ring-ring'
							: active || pending
								? 'font-semibold text-hero-foreground focus-visible:ring-hero-foreground'
								: 'font-semibold text-hero-muted hover:text-hero-foreground focus-visible:ring-hero-foreground'
					]}
				>
					{l.label}
					<span
						class={[
							'absolute bottom-0 left-1/2 size-[5px] -translate-x-1/2 rounded-full transition-[scale] duration-200 ease-[var(--ease-out)]',
							solid ? 'bg-brand' : 'bg-hero-accent',
							active || pending ? 'scale-100' : 'scale-0'
						]}
						aria-hidden="true"
					></span>
				</a>
			{/each}
		</nav>

		<div class="flex flex-1 items-center justify-end gap-1.5 md:flex-none">
			<!-- Search trigger: full field pill at lg+ (1024px+), compact button below
			     so 768px tablets never overflow or wrap Spanish nav labels. -->
			<button
				type="button"
				onclick={openSearch}
				aria-label={t.search.open}
				class={[
					'hidden h-9 min-w-0 max-w-xs flex-1 items-center gap-2 rounded-md border pr-1.5 pl-2.5 text-left transition-[transform,background-color,border-color] duration-150 ease-[var(--ease-out)] outline-none active:scale-[0.98] focus-visible:ring-2 sm:flex md:hidden lg:flex lg:max-w-56 lg:flex-none',
					solid
						? 'border-border bg-muted/40 text-muted-foreground hover:bg-muted/70 focus-visible:ring-ring'
						: 'border-hero-line bg-hero-panel text-hero-muted hover:border-hero-foreground/40 focus-visible:ring-hero-foreground'
				]}
			>
				<Search class="size-4 shrink-0" />
				<span class="hidden flex-1 truncate text-[13px] sm:inline">{t.search.placeholder}</span>
				<kbd
					class={[
						'shrink-0 rounded border px-1.5 py-0.5 font-sans text-[11px] font-medium tracking-tight',
						solid ? 'border-border bg-background/60' : 'border-hero-line bg-hero/30'
					]}
				>
					{shortcut}
				</kbd>
			</button>

			<button
				type="button"
				onclick={openSearch}
				aria-label={t.search.open}
				class={[
					'tap inline-flex size-10 items-center justify-center rounded-md transition-[transform,background-color,color] duration-150 ease-[var(--ease-out)] outline-none active:scale-[0.96] focus-visible:ring-2 sm:hidden md:inline-flex lg:hidden',
					solid
						? 'text-muted-foreground hover:bg-muted hover:text-foreground focus-visible:ring-ring'
						: 'text-hero-foreground hover:bg-hero-panel focus-visible:ring-hero-foreground'
				]}
			>
				<Search class="size-5" />
			</button>

			<button
				type="button"
				onclick={() => (menuOpen = !menuOpen)}
				aria-label={t.nav.menu}
				aria-expanded={menuOpen}
				class={[
					'tap inline-flex size-10 items-center justify-center rounded-md transition-[transform,background-color,color] duration-150 ease-[var(--ease-out)] outline-none active:scale-[0.96] focus-visible:ring-2 md:hidden',
					solid
						? 'text-muted-foreground hover:bg-muted hover:text-foreground focus-visible:ring-ring'
						: 'text-hero-foreground hover:bg-hero-panel focus-visible:ring-hero-foreground'
				]}
			>
				{#if menuOpen}<X class="size-5" />{:else}<Menu class="size-5" />{/if}
			</button>
		</div>
	</div>
</header>

<!-- Mobile sheet -->
{#if menuOpen}
	<div
		class="fixed inset-0 z-50 bg-black/40 backdrop-blur-xs md:hidden"
		onclick={() => (menuOpen = false)}
		role="presentation"
		transition:fade={{ duration: 180 }}
	></div>
	<div
		class="fixed top-0 right-0 z-50 flex h-dvh w-80 max-w-[86vw] flex-col overflow-y-auto overscroll-contain border-l border-border bg-background pt-[env(safe-area-inset-top)] pb-[env(safe-area-inset-bottom)] shadow-2xl md:hidden"
		role="dialog"
		aria-modal="true"
		aria-label={t.nav.menu}
		{@attach trapFocus}
		transition:fly={{ x: 320, duration: 280, easing: expoOut }}
	>
		<div class="flex h-14 shrink-0 items-center justify-between pr-2 pl-6">
			<a href={localizedPath('/', ui.lang)} class="inline-flex items-center gap-2" onclick={() => (menuOpen = false)}>
				<Brandmark class="size-[18px] text-brand" />
				<span class="text-sm font-bold tracking-tight">
					RegistroCiber<span class="text-brand">VE</span>
				</span>
			</a>
			<button
				type="button"
				onclick={() => (menuOpen = false)}
				class="tap -mr-1 inline-flex size-10 items-center justify-center rounded-lg text-muted-foreground transition-[transform,background-color,color] duration-150 ease-[var(--ease-out)] hover:bg-muted hover:text-foreground active:scale-[0.95]"
				aria-label={t.nav.closeMenu}
			>
				<X class="size-[18px]" />
			</button>
		</div>

		<nav class="flex flex-1 flex-col gap-0.5 px-3 pt-1" aria-label={t.nav.menu}>
			{#each sheetLinks as l, i (l.href)}
				{@const Icon = l.icon}
				{@const active = isActive(l.href)}
				{@const pending = isPending(l.href)}
				<a
					href={localizedPath(l.href, ui.lang)}
					aria-current={active ? 'page' : undefined}
					aria-busy={pending ? 'true' : undefined}
					onclick={() => (menuOpen = false)}
					in:fly|global={{ y: 8, duration: 220, delay: 40 + i * 35, easing: expoOut }}
					class={[
						'flex min-h-11 items-center gap-3 rounded-lg px-3 py-2.5 text-base tracking-[-0.015em] transition-[transform,background-color,color] duration-150 ease-[var(--ease-out)] active:scale-[0.98]',
						active || pending
							? 'bg-brand/10 font-semibold text-brand'
							: 'font-medium text-muted-foreground hover:bg-muted hover:text-foreground'
					]}
				>
					<Icon class="size-[18px] shrink-0" />
					{l.label}
				</a>
			{/each}
		</nav>
		<div class="border-t border-border p-4"><Preferences /></div>
	</div>
{/if}
