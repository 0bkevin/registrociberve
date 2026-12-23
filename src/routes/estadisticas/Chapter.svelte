<script lang="ts">
	/**
	 * One step of the page: a question, its answer in a sentence, and the figure
	 * that shows it. Beside the figure on wide screens, or above it when the
	 * figure needs the whole width.
	 */
	import type { Snippet } from 'svelte';

	let {
		id,
		question,
		answer = '',
		note = '',
		wide = false,
		children
	}: {
		id: string;
		question: string;
		answer?: string;
		/** What to keep in mind when reading the figure. */
		note?: string;
		wide?: boolean;
		children: Snippet;
	} = $props();
</script>

<section {id} class={['chapter', { wide }]}>
	<header>
		<h2>{question}</h2>
		<div>
			{#if answer}<p class="answer">{answer}</p>{/if}
			{#if note}<p class="note">{note}</p>{/if}
		</div>
	</header>
	<div class="figures">{@render children()}</div>
</section>

<style>
	.chapter {
		display: grid;
		gap: 2rem;
		padding-block: 2.5rem 3rem;
		scroll-margin-top: 6rem;
	}
	.chapter:first-child {
		padding-top: 1.5rem;
	}
	h2 {
		font-size: clamp(1.75rem, 3.4vw, 2.5rem);
		font-weight: 700;
		line-height: 1.05;
		letter-spacing: -0.04em;
		text-wrap: balance;
	}
	.answer {
		margin-top: 1rem;
		max-width: 60ch;
		font-size: 1.0625rem;
		line-height: 1.5;
		text-wrap: pretty;
	}
	.note {
		margin-top: 0.75rem;
		max-width: 60ch;
		font-size: 0.875rem;
		line-height: 1.55;
		color: var(--muted-foreground);
		text-wrap: pretty;
	}
	.figures {
		display: grid;
		min-width: 0;
		gap: 4rem;
	}
	@media (min-width: 1024px) {
		.chapter {
			grid-template-columns: 19rem minmax(0, 1fr);
			gap: 2.5rem 5rem;
			padding-block: 3.5rem 4rem;
		}
		.chapter:first-child {
			padding-top: 2rem;
		}
		.chapter:not(.wide) header {
			position: sticky;
			top: calc(var(--nav) + 5rem);
			transition: top 300ms var(--ease-out);
			align-self: start;
		}
		.wide {
			grid-template-columns: minmax(0, 1fr);
		}
		.wide header {
			display: grid;
			grid-template-columns: 19rem minmax(0, 1fr);
			gap: 5rem;
		}
		.wide .answer {
			margin-top: 0.35rem;
		}
	}
	/* Nothing sticks where it could not be read whole. */
	@media (max-height: 640px) {
		.chapter:not(.wide) header {
			position: static;
		}
	}
</style>
