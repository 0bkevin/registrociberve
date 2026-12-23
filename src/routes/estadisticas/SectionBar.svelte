<script lang="ts">
	/** Sections of the page and its filters, within reach while it scrolls. */
	import type { Snippet } from 'svelte';
	import { useLocale } from '$lib/landing/locale.svelte';

	let { sections, children }: { sections: { id: string; label: string }[]; children: Snippet } = $props();
	const l = useLocale();

	let current = $state('');
	let strip = $state<HTMLElement>();

	$effect(() => {
		const ids = sections.map((s) => s.id);
		const update = () => {
			const line = window.innerHeight * 0.35;
			current = ids.findLast((id) => (document.getElementById(id)?.getBoundingClientRect().top ?? Infinity) <= line) ?? '';
		};
		update();
		window.addEventListener('scroll', update, { passive: true });
		return () => window.removeEventListener('scroll', update);
	});
	// Keeps the active section visible when the strip itself scrolls.
	$effect(() => {
		const link = strip?.querySelector<HTMLElement>(`a[href="#${current}"]`);
		strip?.scrollTo({ left: link ? link.offsetLeft - strip.clientWidth / 2 + link.clientWidth / 2 : 0 });
	});
</script>

<div class="bar" data-section-bar>
	<div class="mx-auto flex h-14 max-w-6xl items-center gap-2 px-5 sm:px-6">
		<nav bind:this={strip} class="strip" aria-label={l.L('Secciones de la página', 'Page sections')}>
			{#each sections as s (s.id)}
				<a href="#{s.id}" aria-current={current === s.id ? 'true' : undefined}>{s.label}</a>
			{/each}
		</nav>
		<div class="flex shrink-0 items-center gap-2">{@render children()}</div>
	</div>
</div>

<style>
	/* Anchored sections stop below this bar, not under it. */
	:global(html:has([data-section-bar])) {
		scroll-padding-top: 3.25rem;
	}
	.bar {
		position: sticky;
		top: 3.5rem;
		z-index: 30;
		border-block: 1px solid var(--border);
		background: var(--background);
	}
	.strip {
		position: relative;
		display: flex;
		min-width: 0;
		flex: 1;
		gap: 0.125rem;
		margin-left: -0.75rem;
		overflow-x: auto;
		scrollbar-width: none;
		mask-image: linear-gradient(to right, black calc(100% - 1.5rem), transparent);
	}
	a {
		display: flex;
		height: 2.75rem;
		flex-shrink: 0;
		align-items: center;
		border-radius: 8px;
		padding-inline: 0.75rem;
		font-size: 14px;
		font-weight: 500;
		white-space: nowrap;
		color: var(--muted-foreground);
		outline: none;
		transition: color 150ms ease;
	}
	a:last-child {
		margin-right: 1.5rem;
	}
	a[aria-current] {
		font-weight: 700;
		color: var(--brand);
	}
	a:focus-visible {
		box-shadow: inset 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		a:hover {
			color: var(--foreground);
		}
	}
	@media (min-width: 768px) {
		.bar {
			top: 4rem;
		}
	}
	/* A phone on its side has no height to spare. */
	@media (max-height: 500px) {
		.bar {
			position: static;
		}
	}
</style>
