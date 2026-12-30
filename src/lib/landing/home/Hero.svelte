<script lang="ts">
	/**
	 * Introductory full-viewport wine hero. The headline ends in one giant
	 * "Venezuela", which the story's canvas writes with a dot per incident. On
	 * upright phones the headline is plain type and the same dots form a fine
	 * grid that takes the height left between it and the buttons.
	 */
	import { MediaQuery } from 'svelte/reactivity';
	import { ArrowRight } from '@lucide/svelte';

	import { localizedPath } from '$lib/seo';
	import { ctaOnWine } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import HeroBackdrop from './HeroBackdrop.svelte';

	let {
		dotted = false,
		pointing = false,
		total,
		since,
		recent,
		confirmed,
		wordEl = $bindable(null)
	}: {
		dotted?: boolean;
		/** The pointer is on a dot, which opens its incident. */
		pointing?: boolean;
		total: number;
		/** Year of the earliest dated incident; not finite when there is none. */
		since: number;
		/** The last twelve months: the dots in the accent ink. */
		recent: number;
		confirmed: number;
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
	const facts = $derived([
		{ n: total, label: Number.isFinite(since) ? l.L(`incidentes desde ${since}`, `incidents since ${since}`) : l.L('incidentes', 'incidents') },
		{ n: recent, label: l.L('en los últimos 12 meses', 'in the last 12 months'), accent: true },
		{ n: confirmed, label: l.L('confirmados', 'confirmed') }
	]);
</script>

<section data-wine class="hero relative isolate h-svh overflow-hidden bg-hero text-hero-foreground">
	<HeroBackdrop />

	<div class="frame relative mx-auto flex h-full w-full max-w-6xl flex-col px-5 sm:px-6">
		<h1 class="my-auto">
			<span class="lead rise" style="--d: 60ms">{head.lead}</span>
			<span bind:this={inlineEl} class="word scroll-only:pointer-events-none" class:pointing><span class="ink" class:dotted>{head.word}</span></span>
		</h1>
		<div bind:this={fieldEl} class="field scroll-only:pointer-events-none" class:pointing data-field aria-hidden="true"></div>

		<div class="base rise" style="--d: 260ms">
			<dl class="facts">
				{#each facts as fact (fact.label)}
					<div class="flex flex-col-reverse justify-end">
						<dt class="mt-1 text-[12px] leading-tight text-balance text-hero-foreground/75 lg:text-[13px] lg:whitespace-nowrap">{fact.label}</dt>
						<dd class={['figure-num tnum text-[1.625rem] font-bold lg:text-[2rem]', fact.accent && 'text-hero-accent']}>{l.fmt(fact.n)}</dd>
					</div>
				{/each}
			</dl>
			<div class="actions flex w-full flex-col gap-1.5 md:w-auto md:flex-row-reverse md:items-center md:gap-7">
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

		<span class="tail" aria-hidden="true"></span>
	</div>
</section>

<style>
	.frame {
		--measure: min(100vw - 2 * var(--px), 72rem - 2 * var(--px));
		/* "Venezuela" set in Inter Bold at -0.018em runs 4.96em wide. */
		--fs: min(var(--measure) / 4.97, var(--word-limit, 36svh));
		padding-top: var(--top);
		padding-bottom: var(--bottom);
	}
	.lead {
		display: block;
		max-width: 21ch;
		text-wrap: balance;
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
	.word,
	.field {
		cursor: default;
	}
	.word.pointing,
	.field.pointing {
		cursor: pointer;
	}
	.field {
		display: none;
	}
	.base {
		display: flex;
		align-items: flex-end;
		justify-content: space-between;
		gap: 2.5rem;
	}
	.facts {
		display: flex;
		gap: 1.25rem;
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
			margin-block: clamp(1.125rem, 4svh, 2.25rem) clamp(0.875rem, 2.5svh, 1.5rem);
		}
		.base {
			flex-direction: column;
			align-items: stretch;
			gap: clamp(1rem, 3svh, 1.75rem);
		}
		.facts {
			display: grid;
			grid-template-columns: repeat(3, minmax(0, 1fr));
			gap: 0.75rem;
		}
	}
	@media (min-width: 1024px) {
		.facts {
			gap: 2.5rem;
		}
	}
	@media (min-width: 768px) {
		.lead {
			font-size: clamp(2.6rem, min(5.6vw, 9svh), 5rem);
			line-height: 1.02;
			letter-spacing: -0.045em;
		}
		.word {
			margin-top: 0.13em;
		}
	}
	@media (orientation: landscape) and (max-height: 520px) {
		.frame {
			--top: 4.25rem;
			--bottom: 1rem;
			--word-limit: 33svh;
		}
		.lead {
			font-size: min(8.5svh, 2.5rem);
		}
	}
	/* Phones on their side have no room for the figures; the summary below gives them. */
	@media (max-width: 767px) and (orientation: landscape) {
		.facts {
			display: none;
		}
	}
	@media (min-width: 440px) and (max-width: 767px) and (orientation: landscape) {
		.actions {
			flex-direction: row-reverse;
			align-items: center;
			justify-content: space-between;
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
	/*
	 * On phones the text is there from the first paint and only the dots enter:
	 * a page still loading would freeze a fade halfway.
	 */
	@media (max-width: 767px), (pointer: coarse) and (max-width: 1023px) {
		.rise {
			animation: none;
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
