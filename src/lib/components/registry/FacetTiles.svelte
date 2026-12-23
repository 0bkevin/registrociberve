<script lang="ts">
	/**
	 * A facet shown whole, one dot per entity. The dots of every value stay, pale,
	 * and the ones in the current results are inked: filtering never resizes them.
	 */
	import { useLocale } from '$lib/landing/locale.svelte';

	let {
		title,
		options,
		selected,
		ontoggle
	}: {
		title: string;
		options: { value: string; label: string; count: number; total: number }[];
		selected: string[];
		ontoggle: (value: string) => void;
	} = $props();
	const l = useLocale();

	const ROWS = 3;
</script>

{#snippet dots(n: number)}
	{#if n >= ROWS}<span class="dots" style="--w: {Math.floor(n / ROWS)}; --h: {ROWS}"></span>{/if}
	{#if n % ROWS}<span class="dots" style="--w: 1; --h: {n % ROWS}"></span>{/if}
{/snippet}

<section aria-label={title}>
	<h2 class="sr-only">{title}</h2>
	<ul class="tiles" class:many={options.length > 6}>
		{#each options as option (option.value)}
			{@const on = selected.includes(option.value)}
			<li>
				<button type="button" class="tile" class:off={selected.length > 0 && !on} aria-pressed={on} onclick={() => ontoggle(option.value)}>
					<span class="flex items-baseline justify-between gap-2">
						<span class="label">{option.label}</span>
						<span class="count tnum">{l.fmt(option.count)}</span>
					</span>
					<span class="field" aria-hidden="true">
						{#if option.count < option.total}<span class="pale">{@render dots(option.total)}</span>{/if}
						<span class="inked">{@render dots(option.count)}</span>
					</span>
				</button>
			</li>
		{/each}
	</ul>
</section>

<style>
	.tiles {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(9rem, 1fr));
		gap: 0.25rem 0.5rem;
		margin: 0 -0.6rem;
	}
	.many {
		grid-template-columns: repeat(auto-fit, minmax(14rem, 1fr));
	}
	.tile {
		display: block;
		width: 100%;
		min-height: 2.75rem;
		border-radius: 8px;
		padding: 0.45rem 0.6rem 0.55rem;
		text-align: left;
		outline: none;
		transition: background-color 160ms ease;
	}
	.label {
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
		font-size: 13.5px;
		font-weight: 500;
		color: var(--foreground);
	}
	/* Two columns this narrow would cut the longest type. */
	@media (max-width: 359px) {
		.label {
			line-height: 1.25;
			white-space: normal;
		}
	}
	.count {
		font-size: 13px;
		font-weight: 600;
		color: var(--muted-foreground);
	}
	.field {
		--dot: 6.5px;
		position: relative;
		display: block;
		height: calc(var(--dot) * 3);
		margin-top: 0.4rem;
	}
	.pale,
	.inked {
		position: absolute;
		inset: 0;
		display: flex;
	}
	.pale {
		opacity: 0.25;
	}
	.dots {
		width: calc(var(--dot) * var(--w));
		height: calc(var(--dot) * var(--h));
		flex-shrink: 0;
		background: radial-gradient(circle closest-side, var(--brand) 72%, transparent 84%) 0 0 / var(--dot) var(--dot);
	}
	.off .label {
		color: var(--muted-foreground);
	}
	.off .field {
		opacity: 0.5;
	}
	.tile[aria-pressed='true'] {
		background: color-mix(in oklch, var(--brand) 11%, transparent);
	}
	.tile[aria-pressed='true'] .label,
	.tile[aria-pressed='true'] .count {
		color: var(--foreground);
	}
	.tile:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.tile:hover {
			background: color-mix(in oklch, var(--brand) 7%, transparent);
		}
	}
	@media (min-width: 1024px) and (max-width: 1199px) {
		.field {
			--dot: 5.6px;
		}
	}
	@media (max-width: 639px) {
		.tiles {
			grid-template-columns: repeat(2, minmax(0, 1fr));
		}
		/* Too many for the width: they scroll sideways, three to a column. */
		.many {
			grid-auto-columns: 14rem;
			grid-auto-flow: column;
			grid-template-columns: none;
			grid-template-rows: repeat(3, auto);
			gap: 0.1rem 0.25rem;
			margin-inline: -1.25rem;
			padding: 3px 0.65rem;
			overflow-x: auto;
			scrollbar-width: none;
		}
	}
</style>
