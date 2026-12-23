<script lang="ts">
	import './layout.css';
	import { onMount, setContext, untrack } from 'svelte';
	import { page } from '$app/state';

	import Navbar from '$lib/components/Navbar.svelte';
	import Footer from '$lib/components/Footer.svelte';
	import CommandSearch from '$lib/components/CommandSearch.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';

	let { children, data } = $props();

	// Per-request reactive UI state (theme + language), seeded from the server so
	// SSR and the first client paint agree. Shared with the shell + pages via context.
	const ui: UIState = $state(untrack(() => ({ theme: data.theme, lang: data.lang })));
	setContext(UI_CONTEXT, ui);

	$effect(() => {
		ui.lang = data.lang;
		document.documentElement.lang = data.lang;
	});

	// The landing (`/`) renders bare because it carries its own bespoke
	// brand-forward shell. Every other surface uses the shared Navbar + Footer below.
	const bareShell = $derived(page.url.pathname === '/');

	// Pages that open on a wine field, where the bar floats as it does on the
	// landing. An incident's field is wine only when the incident is confirmed.
	const opensOnWine = $derived(
		!page.error &&
			(['/incidentes', '/atacantes', '/victimas', '/atacantes/[id]', '/victimas/[id]', '/campanas/[id]'].includes(page.route.id ?? '') ||
				(page.route.id === '/incidentes/[id]' && page.data.record?.incident.evidence_level === 'confirmed'))
	);

	// When no theme cookie is set, app.html resolves the theme from the OS
	// preference before paint, so the applied <html> class can differ from the
	// server-seeded value. Reconcile the reactive state to what's actually on the
	// page (without persisting) so the toggle reflects reality. With an explicit
	// choice the two already match, so this is a no-op then.
	onMount(() => {
		const applied = document.documentElement.classList.contains('dark') ? 'dark' : 'light';
		if (untrack(() => ui.theme) !== applied) ui.theme = applied;
	});

	// A quiet note for anyone who opens the console: this is an open, sourced
	// record. No tricks, no tracking theatre, just where the evidence lives.
	onMount(() => {
		try {
			console.log(
				'%cRegistroCiberVE',
				'font:600 15px/1.5 ui-sans-serif,system-ui;color:#9B1B34'
			);
			console.log(
				'%cA public, evidence-first record of cybersecurity incidents in Venezuela. Every entry cites its sources.',
				'color:#8A6B73'
			);
		} catch {
			// console styling is a flourish; never let it break a render.
		}
	});
</script>

<svelte:head>
	<link rel="icon" href="/favicon.ico" sizes="48x48" />
	<link rel="icon" href="/brand/favicon.svg" type="image/svg+xml" />
	<link rel="apple-touch-icon" href="/brand/apple-touch-icon.png" />
	<meta name="application-name" content="RegistroCiberVE" />
	<meta name="color-scheme" content="light dark" />
	<meta name="format-detection" content="telephone=no" />
	<meta name="referrer" content="strict-origin-when-cross-origin" />
	<meta name="theme-color" content="#fdfcfc" media="(prefers-color-scheme: light)" />
	<meta name="theme-color" content="#0c0a0b" media="(prefers-color-scheme: dark)" />
</svelte:head>

{#if bareShell}
	{@render children()}
{:else}
	<div class="flex min-h-screen flex-col bg-background">
		<Navbar wine={opensOnWine} />
		<div class="flex-1">
			{@render children()}
		</div>
		<Footer />
	</div>
{/if}

<CommandSearch />
