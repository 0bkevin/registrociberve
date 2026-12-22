<script lang="ts">
	/**
	 * Introductory full-viewport wine hero. The headline ends in one giant
	 * "Venezuela", which the story's canvas writes with a dot per incident. On
	 * upright phones the headline is plain type and the same dots form a fine
	 * grid that takes the height left between it and the buttons.
	 */
	import { MediaQuery } from 'svelte/reactivity';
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

	const upright = new MediaQuery('(max-width: 767px) and (orientation: portrait)', false);
	let inlineEl = $state<HTMLElement | null>(null);
	let fieldEl = $state<HTMLElement | null>(null);
	$effect(() => {
		wordEl = upright.current ? fieldEl : inlineEl;
	});

	const head = $derived.by(() => {
		const h = l.t.hero.headline;
		const i = h.lastIndexOf(' ');
		return i > 0 ? { lead: h.slice(0, i), word: h.slice(i + 1) } : { lead: '', word: h };
	});
</script>

<section data-wine class="hero relative isolate h-svh overflow-hidden bg-hero text-hero-foreground">
	<HeroBackdrop />

	<div class="frame relative mx-auto flex h-full w-full max-w-6xl flex-col px-5 sm:px-6">
		<h1 class="my-auto">
			<span class="lead rise" style="--d: 60ms">{head.lead}</span>
			<span bind:this={inlineEl} class="word"><span class="ink" class:dotted>{head.word}</span></span>
		</h1>
		<div bind:this={fieldEl} class="field" data-field aria-hidden="true"></div>

		<div class="foot rise" style="--d: 260ms">
			<div>
				<p class="lede text-hero-muted">
					{l.L(`Incidentes documentados desde ${firstYear}, cada uno con sus fuentes.`, `Incidents documented since ${firstYear}, each with its sources.`)}
				</p>
				{#if lastDate}
					<p class="mt-1.5 text-[13px] font-medium text-hero-muted/80">
						{l.L(`Actualizado ${lastDate}`, `Updated ${lastDate}`)}
					</p>
				{/if}
			</div>
			<div class="flex flex-col gap-1.5 md:flex-row-reverse md:items-center md:gap-7">
				<a href={localizedPath('/incidentes', l.lang)} class="{ctaOnWine} whitespace-nowrap">
					{l.t.hero.ctaPrimary}
					<ArrowRight class="size-4" />
				</a>
				<a
					href={localizedPath('/victimas', l.lang)}
					class="inline-flex min-h-[44px] items-center justify-center text-sm font-semibold whitespace-nowrap text-hero-foreground/90 underline-offset-4 outline-none transition-opacity duration-150 hover:underline active:opacity-75 focus-visible:underline"
				>
					{l.t.hero.ctaSecondary}
				</a>
			</div>
		</div>

		<span class="cue" aria-hidden="true">
			{l.L('Desplázate', 'Scroll')}
			<ArrowDown class="size-3.5" />
		</span>
		<span class="tail" aria-hidden="true"></span>
	</div>
</section>

<style>
	.frame {
		--measure: min(100vw - 2 * var(--px), 72rem - 2 * var(--px));
		/* "Venezuela" set in Inter Bold at -0.018em runs 4.86em wide. */
		--fs: min(var(--measure) / 4.88, 36svh);
		padding-top: var(--top);
		padding-bottom: var(--bottom);
	}
	.lead {
		display: block;
		max-width: 17ch;
		font-size: clamp(2.1rem, min(10vw, 6.4svh), 3rem);
		font-weight: 700;
		line-height: 1.03;
		letter-spacing: -0.042em;
	}
	.word {
		display: block;
		width: fit-content;
		margin-top: 0.16em;
		margin-left: -0.012em;
		font-size: var(--fs);
		font-weight: 700;
		line-height: 0.8;
		letter-spacing: -0.018em;
		padding-bottom: 0.06em;
		white-space: nowrap;
	}
	/* The letters give way from left to right as the dots land in them. */
	.ink {
		display: block;
		color: color-mix(in oklch, var(--hero-foreground) 80%, var(--hero));
		clip-path: inset(-20% -4% -20% -2%);
		transition: clip-path 640ms linear 90ms;
	}
	.ink.dotted {
		clip-path: inset(-20% -4% -20% 104%);
	}
	.foot {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}
	.lede {
		max-width: 26rem;
		font-size: 15px;
		line-height: 1.5;
		text-wrap: pretty;
	}
	.field,
	.cue {
		display: none;
	}
	@media (max-width: 767px) and (orientation: portrait) {
		.frame {
			--top: clamp(4.25rem, 12.5svh, 5.5rem);
			/* "ciberseguridad", the longest word, fills the line. */
			--fs: min(var(--measure) / 6.95, 7.8svh);
		}
		h1 {
			margin: 0;
			font-size: var(--fs);
			font-weight: 700;
			line-height: 1.04;
			letter-spacing: -0.045em;
			text-wrap: balance;
		}
		.lead,
		.word {
			display: inline;
			margin: 0;
			padding: 0;
			font-size: inherit;
			line-height: inherit;
			letter-spacing: inherit;
		}
		.ink,
		.ink.dotted {
			display: inline;
			color: inherit;
			clip-path: none;
			transition: none;
		}
		.field {
			display: block;
			flex: 1;
			min-height: 0;
			margin-block: clamp(1.125rem, 4svh, 2.25rem);
		}
	}
	@media (min-width: 768px) {
		.lead {
			max-width: 21ch;
			font-size: clamp(2.6rem, min(5.6vw, 9svh), 5rem);
			line-height: 1.02;
			letter-spacing: -0.045em;
		}
		.word {
			margin-top: 0.13em;
		}
		.foot {
			flex-direction: row;
			align-items: flex-end;
			justify-content: space-between;
			padding-bottom: 2.5rem;
		}
		.lede {
			font-size: 17px;
		}
		.cue {
			position: absolute;
			bottom: 1.4rem;
			left: calc(var(--px) + var(--rail-x) + 1.1rem);
			display: inline-flex;
			align-items: center;
			gap: 0.4rem;
			font-size: 12px;
			font-weight: 600;
			color: var(--hero-muted);
		}
	}

	.tail {
		position: absolute;
		bottom: 0;
		left: calc(var(--px) + var(--rail-x));
		width: 1px;
		height: calc(var(--bottom) - 0.5rem);
		background: linear-gradient(to bottom, transparent, color-mix(in oklch, var(--hero-foreground) 45%, transparent));
	}

	@media (prefers-reduced-motion: no-preference) {
		.rise {
			animation: rise 700ms var(--ease-out) both;
			animation-delay: var(--d);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.ink {
			transition: none;
		}
	}
	@keyframes rise {
		from {
			opacity: 0;
			transform: translateY(16px);
		}
	}
</style>
