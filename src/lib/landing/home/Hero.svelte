<script lang="ts">
	/**
	 * Introductory full-viewport wine hero with the vertical dot spine.
	 */
	import { ArrowDown, ArrowRight } from '@lucide/svelte';

	import { localizedPath } from '$lib/seo';
	import { ctaOnWine } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import HeroBackdrop from './HeroBackdrop.svelte';

	let {
		firstYear,
		lastDate = null,
		dotted = false,
		wordEl = $bindable(null)
	}: {
		firstYear: string;
		lastDate?: string | null;
		dotted?: boolean;
		wordEl?: HTMLElement | null;
	} = $props();
	const l = useLocale();

	const head = $derived.by(() => {
		const h = l.t.hero.headline;
		const i = h.lastIndexOf(' ');
		return i > 0 ? { lead: h.slice(0, i), word: h.slice(i + 1) } : { lead: '', word: h };
	});

	let spineH = $state(0);
	const phone = $derived(spineH > 0 ? `--fs-m: ${spineH * 0.2185}px; --thick-m: ${spineH * 0.2185 * 0.86}px` : '');
</script>

<section class="hero relative isolate h-svh overflow-hidden bg-hero text-hero-foreground">
	<HeroBackdrop />

	<div class="frame relative mx-auto h-full w-full max-w-6xl px-5 sm:px-6" style={phone}>
		<div class="head rise min-w-0" style="--d: 120ms">
			<h1 class="title font-bold">
				{head.lead} <span class="text-hero-accent">{head.word}</span>
			</h1>
		</div>

		<div class="spine relative" aria-hidden="true" bind:clientHeight={spineH}>
			<span bind:this={wordEl} class="word" class:dotted>{head.word}</span>
		</div>

		<div class="foot rise flex min-w-0 flex-col" style="--d: 320ms">
			<div>
				<p class="lede text-hero-muted">
					{l.L(`Incidentes documentados desde ${firstYear}, cada uno con sus fuentes.`, `Incidents documented since ${firstYear}, each with its sources.`)}
				</p>
				{#if lastDate}
					<p class="mt-1.5 text-xs font-medium text-hero-muted/75">
						{l.L(`Actualizado ${lastDate}`, `Updated ${lastDate}`)}
					</p>
				{/if}
			</div>
			<div class="ctas mt-6 flex flex-col gap-3 md:mt-7 md:flex-row md:items-center md:gap-7">
				<a href={localizedPath('/incidentes', l.lang)} class="{ctaOnWine} whitespace-nowrap max-md:h-11 max-md:px-4">
					{l.t.hero.ctaPrimary}
					<ArrowRight class="size-4" />
				</a>
				<a
					href={localizedPath('/victimas', l.lang)}
					class="inline-flex min-h-[44px] items-center justify-center text-sm font-semibold whitespace-nowrap text-hero-foreground/85 underline-offset-4 outline-none transition-opacity duration-150 hover:underline active:opacity-75 focus-visible:underline max-md:text-[13px]"
				>
					{l.t.hero.ctaSecondary}
				</a>
				<span class="cue ml-auto hidden shrink-0 items-center gap-2 text-[12px] font-semibold text-hero-muted lg:inline-flex" aria-hidden="true">
					<ArrowDown class="size-3.5" />
					{l.L('Desplázate', 'Scroll')}
				</span>
			</div>
		</div>

		<span class="tail" aria-hidden="true"></span>
	</div>
</section>

<style>
	.frame {
		display: grid;
		grid-template-columns: var(--thick-m, calc((100svh - 22rem) * 0.188)) minmax(0, 1fr);
		grid-template-rows: auto minmax(0, 1fr);
		grid-template-areas: 'head head' 'spine foot';
		column-gap: 1rem;
		row-gap: 1.75rem;
		padding-top: var(--top);
		padding-bottom: var(--bottom);
	}
	.head {
		grid-area: head;
	}
	.spine {
		grid-area: spine;
	}
	.foot {
		grid-area: foot;
		justify-content: space-between;
	}
	@media (min-width: 768px) {
		.frame {
			grid-template-columns: var(--thick) minmax(0, 1fr);
			grid-template-rows: minmax(0, 1fr) auto;
			grid-template-areas: 'spine head' 'spine foot';
			column-gap: var(--gap-h);
			row-gap: 0;
		}
		.head {
			align-self: center;
		}
		.foot {
			justify-content: flex-end;
			padding-bottom: 0.75rem;
		}
	}

	.title {
		font-size: clamp(2.15rem, 10.2vw, 2.9rem);
		line-height: 0.98;
		letter-spacing: -0.04em;
		text-wrap: balance;
	}
	@media (min-width: 768px) {
		.title {
			font-size: clamp(2.5rem, min(7.2vw, 11.5svh), 7.5rem);
			line-height: 0.95;
			letter-spacing: -0.045em;
			max-width: 13ch;
		}
	}
	.lede {
		font-size: 14px;
		line-height: 1.5;
		max-width: 26rem;
	}
	@media (min-width: 768px) {
		.lede {
			font-size: 17px;
		}
	}

	.word {
		position: absolute;
		top: 50%;
		left: 50%;
		display: block;
		font-size: var(--fs-m, calc((100svh - 22rem) * 0.2185));
		font-weight: 700;
		line-height: 0.8;
		letter-spacing: -0.055em;
		padding-bottom: 0.06em;
		white-space: nowrap;
		color: var(--hero-accent);
		transform: translate(-50%, -50%) rotate(-90deg);
		transition: color 900ms ease 300ms;
	}
	@media (min-width: 768px) {
		.word {
			font-size: var(--fs);
		}
	}
	.word.dotted {
		color: transparent;
	}

	.tail {
		display: none;
	}
	@media (min-width: 768px) {
		.tail {
			display: block;
			position: absolute;
			bottom: 0;
			left: calc(var(--px) + var(--rail-x));
			width: 1px;
			height: calc(var(--bottom) - 0.5rem);
			background: linear-gradient(to bottom, transparent, color-mix(in oklch, var(--hero-foreground) 35%, transparent));
		}
	}

	@media (prefers-reduced-motion: no-preference) {
		.rise {
			animation: rise 900ms cubic-bezier(0.22, 1, 0.36, 1) both;
			animation-delay: var(--d);
		}
		.cue :global(svg) {
			animation: bob 2s ease-in-out infinite;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.word {
			transition: none;
		}
	}
	@keyframes rise {
		from {
			opacity: 0;
			transform: translateY(18px);
		}
	}
	@keyframes bob {
		0%,
		100% {
			transform: translateY(0);
		}
		50% {
			transform: translateY(3px);
		}
	}
</style>
