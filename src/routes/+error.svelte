<script lang="ts">
	/**
	 * Shared error surface (404, 500, and anything a route load throws). SvelteKit
	 * renders the nearest `+error.svelte` inside the root layout, so this page keeps
	 * the app shell (Navbar + Footer) and the per-request theme/lang context.
	 *
	 * Deliberately spare: no cards, no boxes, no borders. Type hierarchy and
	 * whitespace carry it (DESIGN.md — borders-first, cards are the lazy answer).
	 * Calm and non-alarmist (PRODUCT.md), single wine accent, token-only, bilingual.
	 * Technical detail is shown in dev only, never leaked in prod.
	 */
	import { getContext } from 'svelte';
	import { browser, dev } from '$app/environment';
	import { page } from '$app/state';
	import { ArrowRight } from '@lucide/svelte';

	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { copy } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import { openSearch } from '$lib/search.svelte';

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui?.lang ?? 'es');
	const t = $derived(copy(lang));

	const status = $derived(page.status);
	const is404 = $derived(status === 404);
	const pathname = $derived(page.url.pathname);
	// Prod error messages are deliberately generic ("Internal Error"); only surface
	// the real thing in dev where it helps debugging. A 404 already says it on top.
	const detail = $derived(dev && !is404 ? (page.error?.message ?? '') : '');

	const title = $derived(is404 ? t.error.notFoundTitle : t.error.genericTitle);
	const body = $derived(is404 ? t.error.notFoundBody : t.error.genericBody);
	const label = $derived(is404 ? 'Not Found' : 'Error');

	function retry() {
		if (browser) location.reload();
	}
</script>

<svelte:head>
	<title>{status} · RegistroCiberVE</title>
	<meta name="robots" content="noindex, nofollow" />
</svelte:head>

<main class="bg-background text-foreground">
	<section class="mx-auto flex min-h-svh max-w-2xl flex-col justify-center px-6 py-24">
		<p class="text-xs font-semibold tracking-[0.22em] text-brand uppercase" lang="en">{label}</p>

		<p
			class="mt-2 -ml-[0.04em] text-[clamp(6rem,24vw,14rem)] leading-[0.85] font-bold tracking-tighter text-foreground tabular-nums"
		>
			{status}
		</p>

		<h1 class="mt-8 text-2xl font-bold tracking-tight text-balance sm:text-3xl">{title}</h1>

		<p class="mt-4 max-w-[54ch] text-lg leading-relaxed text-muted-foreground">{body}</p>

		{#if is404}
			<p class="mt-6 font-mono text-sm break-all text-muted-foreground">{pathname}</p>
		{/if}

		<div class="mt-7 flex flex-wrap items-center gap-x-5 text-sm font-medium">
			<a
				href={localizedPath('/', lang)}
				class="group tap inline-flex min-h-8 items-center gap-1.5 font-semibold text-brand transition-colors outline-none hover:text-brand/80 focus-visible:underline"
			>
				{t.error.home}
				<ArrowRight
					class="size-4 transition-transform duration-200 ease-out group-hover:translate-x-0.5"
					aria-hidden="true"
				/>
			</a>

			<span class="hidden text-border sm:inline" aria-hidden="true">·</span>

			{#if is404}
				<button
					type="button"
					onclick={openSearch}
					class="tap inline-flex min-h-8 items-center text-muted-foreground transition-colors outline-none hover:text-foreground focus-visible:text-foreground focus-visible:underline"
				>
					{t.error.search}
				</button>
			{:else}
				<button
					type="button"
					onclick={retry}
					class="tap inline-flex min-h-8 items-center text-muted-foreground transition-colors outline-none hover:text-foreground focus-visible:text-foreground focus-visible:underline"
				>
					{t.error.retry}
				</button>
			{/if}

			<span class="hidden text-border sm:inline" aria-hidden="true">·</span>

			<a
				href={localizedPath('/incidentes', lang)}
				class="tap inline-flex min-h-8 items-center text-muted-foreground transition-colors outline-none hover:text-foreground focus-visible:text-foreground focus-visible:underline"
			>
				{t.error.directory}
			</a>
		</div>

		{#if detail}
			<p class="mt-12 font-mono text-xs leading-relaxed text-muted-foreground">{detail}</p>
		{/if}
	</section>
</main>
