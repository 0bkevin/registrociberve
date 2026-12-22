<script lang="ts">
	/**
	 * A home section hanging from the thread: node, heading, one lead line and an
	 * optional link. `wine` paints the hero's field across the full width and
	 * remaps the theme tokens inside it, so every child works on both surfaces.
	 */
	import type { Snippet } from 'svelte';
	import { ArrowRight } from '@lucide/svelte';

	import { reveal, textLink } from '$lib/landing/helpers';
	import Node from './Node.svelte';

	let {
		title = '',
		lead = '',
		sub = false,
		link,
		wine = false,
		children
	}: {
		/** Without a title the section continues the previous one. */
		title?: string;
		lead?: string;
		/** A block inside the current topic: h3 at a smaller scale. */
		sub?: boolean;
		link?: { href: string; text: string };
		wine?: boolean;
		children: Snippet;
	} = $props();
</script>

<section class="section" class:wine data-wine={wine ? '' : undefined}>
	{#if wine}<span class="hero-grain absolute inset-0" aria-hidden="true"></span>{/if}
	<div class="relative mx-auto max-w-6xl px-5 sm:px-6">
		<div class="inner">
			{#if title}
			<header class="relative" {@attach reveal()}>
				<span class="anchor" class:sub><Node size={sub ? 'md' : 'lg'} on /></span>
				<svelte:element this={sub ? 'h3' : 'h2'} class="title text-foreground" class:sub>{title}</svelte:element>
				{#if lead || link}
					<div class="mt-5 flex flex-wrap items-end justify-between gap-x-10 gap-y-3 sm:mt-6">
						{#if lead}<p class="max-w-[38rem] text-[15px] leading-relaxed text-pretty text-muted-foreground sm:text-base">{lead}</p>{/if}
						{#if link}
							<a href={link.href} class={textLink}>
								{link.text}
								<ArrowRight class="size-4 transition-transform duration-150 ease-[var(--ease-out)] group-hover:translate-x-0.5" />
							</a>
						{/if}
					</div>
				{/if}
			</header>
			{/if}
			{@render children()}
		</div>
	</div>
</section>

<style>
	.section {
		position: relative;
		padding-top: clamp(6rem, 12vw, 10rem);
	}
	.inner {
		padding-left: var(--rail-w);
	}
	.title {
		font-size: clamp(2.25rem, 5.6vw, 4.5rem);
		font-weight: 700;
		line-height: 1;
		letter-spacing: -0.045em;
		max-width: 18ch;
		text-wrap: balance;
	}
	.title.sub {
		font-size: clamp(1.75rem, 3.6vw, 2.9rem);
		line-height: 1.04;
		letter-spacing: -0.04em;
		max-width: 24ch;
	}
	.anchor {
		position: absolute;
		top: 0;
		left: 0;
		width: 0;
		height: clamp(2.25rem, 5.6vw, 4.5rem);
	}
	.anchor.sub {
		height: clamp(1.75rem, 3.6vw, 2.9rem);
	}

	.wine {
		--background: var(--hero);
		--foreground: var(--hero-foreground);
		--muted-foreground: var(--hero-muted);
		--brand: var(--hero-accent);
		--border: var(--hero-line);
		--muted: oklch(1 0 0 / 0.08);
		--ring: var(--hero-foreground);
		margin-top: clamp(6rem, 12vw, 10rem);
		padding-block: clamp(5rem, 9vw, 7rem);
		background:
			radial-gradient(60rem 40rem at 88% 0%, var(--hero-glow), transparent 70%),
			linear-gradient(to bottom, var(--hero), var(--hero-deep));
	}
	/* The band covers the page's thread, so it carries its own stretch of it. */
	.wine::before {
		content: '';
		position: absolute;
		inset-block: 0;
		left: calc(max(0px, (100% - 72rem) / 2) + var(--px) + var(--rail-x));
		width: 1px;
		background: color-mix(in oklch, var(--hero-accent) 55%, transparent);
	}
</style>
