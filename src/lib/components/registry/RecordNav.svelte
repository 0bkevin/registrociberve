<script lang="ts">
	/** The parts of a long record and how much each one holds, within reach while it scrolls. */
	import { useLocale } from '$lib/landing/locale.svelte';

	let { sections }: { sections: { id: string; label: string; count?: number }[] } = $props();
	const l = useLocale();

	let current = $state('');
	let strip = $state<HTMLElement>();

	$effect(() => {
		const ids = sections.map((s) => s.id);
		const update = () => {
			const line = window.innerHeight * 0.35;
			const end = window.innerHeight + scrollY >= document.documentElement.scrollHeight - 2;
			current = (end ? ids.at(-1) : ids.findLast((id) => (document.getElementById(id)?.getBoundingClientRect().top ?? Infinity) <= line)) ?? '';
		};
		update();
		window.addEventListener('scroll', update, { passive: true });
		return () => window.removeEventListener('scroll', update);
	});
	// Keeps the active part visible when the strip itself scrolls.
	$effect(() => {
		const link = strip?.querySelector<HTMLElement>(`a[href="#${current}"]`);
		strip?.scrollTo({ left: link ? link.offsetLeft - strip.clientWidth / 2 + link.clientWidth / 2 : 0 });
	});
</script>

<div class="bar" data-record-nav>
	<nav bind:this={strip} class="strip" aria-label={l.L('Partes de la ficha', 'Parts of the record')}>
		{#each sections as s (s.id)}
			<a href="#{s.id}" aria-current={current === s.id ? 'true' : undefined}><span>{s.label}{#if s.count != null}<span class="tnum count">{l.fmt(s.count)}</span>{/if}</span></a>
		{/each}
	</nav>
</div>

<style>
	/* Anchored parts stop below this bar, not under it. */
	:global(html:has([data-record-nav])) {
		scroll-padding-top: 2.25rem;
	}
	.bar {
		position: sticky;
		top: 3.5rem;
		z-index: 30;
		border-bottom: 1px solid var(--border);
		background: var(--background);
	}
	.strip {
		position: relative;
		display: flex;
		max-width: 72rem;
		margin-inline: auto;
		padding-inline: 0.5rem;
		overflow-x: auto;
		scrollbar-width: none;
	}
	a {
		display: flex;
		height: 2.75rem;
		flex-shrink: 0;
		align-items: center;
		border-radius: 8px;
		padding-inline: 0.75rem;
		font-size: 14px;
		font-weight: 600;
		white-space: nowrap;
		color: var(--muted-foreground);
		outline: none;
		transition: color 150ms ease;
	}
	.count {
		margin-left: 0.4rem;
		font-size: 12.5px;
		font-weight: 500;
	}
	a[aria-current] {
		color: var(--brand);
	}
	a:focus-visible {
		box-shadow: inset 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		a:not([aria-current]):hover {
			color: var(--foreground);
		}
	}
	@media (min-width: 640px) {
		.strip {
			padding-inline: 0.75rem;
			gap: 0.5rem;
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
