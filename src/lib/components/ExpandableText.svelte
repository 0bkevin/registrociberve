<script lang="ts">
	/**
	 * Long free-text paragraph that stays readable on phones: it clamps to a few
	 * lines below the `sm` breakpoint and reveals the rest behind a "show more"
	 * toggle. From `sm` up the clamp is lifted entirely (CSS), so desktop reading
	 * is untouched and the toggle never appears. The clamp itself is pure CSS, so
	 * the server already renders the shortened view with no layout shift. Until we
	 * can measure whether the text overflows, its length says if the toggle is
	 * likely needed, so that hydration does not push the page down.
	 * `always` keeps the clamp on every width, for text that supports another.
	 */
	import { ChevronDown } from '@lucide/svelte';

	let {
		text,
		lines = 6,
		always = false,
		perLine = 80,
		moreLabel,
		lessLabel,
		class: className = ''
	}: {
		text: string;
		lines?: number;
		always?: boolean;
		/** Characters that fit in a line from `sm` up, for the first guess. */
		perLine?: number;
		moreLabel: string;
		lessLabel: string;
		class?: string;
	} = $props();

	let expanded = $state(false);
	let overflowing = $state<boolean>();
	let el = $state<HTMLParagraphElement>();

	const PER_LINE_ON_PHONES = 45;
	const likelyOnPhones = $derived(overflowing ?? text.length > lines * PER_LINE_ON_PHONES);
	const likelyFromSm = $derived(always && (overflowing ?? text.length > lines * perLine));

	// Only worth a toggle when the clamped view actually hides something, and only
	// on phones (the clamp is lifted at `sm`). Measured while collapsed; once we
	// know it overflows we keep the control so the reader can collapse it again.
	function measure() {
		if (!el || expanded) return;
		const clamped = always || window.matchMedia('(max-width: 639px)').matches;
		overflowing = clamped && el.scrollHeight - el.clientHeight > 2;
	}

	$effect(() => {
		void text;
		void lines;
		const raf = requestAnimationFrame(measure);
		// Re-measure once web fonts settle: a font swap can change the line count.
		document.fonts?.ready.then(measure).catch(() => {});
		window.addEventListener('resize', measure);
		return () => {
			cancelAnimationFrame(raf);
			window.removeEventListener('resize', measure);
		};
	});
</script>

<p bind:this={el} class="clamp {className}" class:is-expanded={expanded} class:always style="--clamp: {lines}">
	{text}
</p>

{#if likelyOnPhones || likelyFromSm}
	<button
		type="button"
		onclick={() => (expanded = !expanded)}
		aria-expanded={expanded}
		class={['mt-1 inline-flex tap min-h-8 items-center gap-1 text-sm font-semibold text-brand outline-none transition-colors hover:text-brand/80 focus-visible:underline', !likelyOnPhones && 'max-sm:hidden', !likelyFromSm && 'sm:hidden']}
	>
		{expanded ? lessLabel : moreLabel}
		<ChevronDown class="size-4 transition-transform duration-200 {expanded ? 'rotate-180' : ''}" />
	</button>
{/if}

<style>
	.clamp {
		display: -webkit-box;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: var(--clamp, 6);
		line-clamp: var(--clamp, 6);
		overflow: hidden;
	}
	.clamp.is-expanded {
		-webkit-line-clamp: unset;
		line-clamp: unset;
		display: block;
		overflow: visible;
	}
	/* From the small breakpoint up, never clamp: desktop reading is unchanged. */
	@media (min-width: 640px) {
		.clamp:not(.always) {
			-webkit-line-clamp: unset;
			line-clamp: unset;
			display: block;
			overflow: visible;
		}
	}
</style>
