<script lang="ts">
	/** A facet shown whole: each value with its count and a bar on one scale. */
	import { useLocale } from '$lib/landing/locale.svelte';

	let {
		title,
		note = '',
		options,
		selected,
		ontoggle
	}: {
		title: string;
		note?: string;
		options: { value: string; label: string; count: number }[];
		selected: string[];
		ontoggle: (value: string) => void;
	} = $props();
	const l = useLocale();
	const max = $derived(Math.max(1, ...options.map((o) => o.count)));
</script>

<section aria-label={title}>
	<div class="flex items-baseline justify-between gap-4">
		<h2 class="text-sm font-semibold text-foreground">{title}</h2>
		{#if note}<p class="text-xs text-muted-foreground">{note}</p>{/if}
	</div>
	<ul class="tiles">
		{#each options as option (option.value)}
			{@const on = selected.includes(option.value)}
			<li>
				<button type="button" class="tile" class:off={selected.length > 0 && !on} aria-pressed={on} onclick={() => ontoggle(option.value)}>
					<span class="flex items-baseline justify-between gap-2">
						<span class="label">{option.label}</span>
						<span class="count tnum">{l.fmt(option.count)}</span>
					</span>
					<span class="bar" style="--share: {option.count / max}" aria-hidden="true"></span>
				</button>
			</li>
		{/each}
	</ul>
</section>

<style>
	.tiles {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(13rem, 1fr));
		gap: 0.25rem 1.5rem;
		margin: 0.6rem -0.6rem 0;
	}
	.tile {
		display: block;
		width: 100%;
		min-height: 2.75rem;
		border-radius: 8px;
		padding: 0.45rem 0.6rem 0.55rem;
		text-align: left;
		outline: none;
		transition:
			opacity 160ms ease,
			background-color 160ms ease;
	}
	.label {
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
		font-size: 13.5px;
		font-weight: 500;
		color: var(--foreground);
	}
	.count {
		font-size: 13px;
		font-weight: 600;
		color: var(--muted-foreground);
	}
	/* The bar is a row of dots cut to length, never fewer than one. */
	.bar {
		display: block;
		width: max(7px, round(down, calc(var(--share) * 100%), 7px));
		height: 7px;
		margin-top: 0.35rem;
		background: radial-gradient(circle closest-side, var(--brand) 76%, transparent 88%) 0 0 / 7px 7px;
	}
	.off {
		opacity: 0.55;
	}
	.tile[aria-pressed='true'] {
		background: color-mix(in oklch, var(--brand) 11%, transparent);
	}
	.tile[aria-pressed='true'] .label,
	.tile[aria-pressed='true'] .count {
		font-weight: 700;
		color: var(--foreground);
	}
	.tile:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.tile:hover {
			opacity: 1;
			background: color-mix(in oklch, var(--brand) 7%, transparent);
		}
	}
	@media (max-width: 639px) {
		.tiles {
			display: grid;
			grid-auto-columns: 11.5rem;
			grid-auto-flow: column;
			grid-template-columns: none;
			grid-template-rows: repeat(3, auto);
			gap: 0.1rem 0.75rem;
			margin-inline: -1.25rem;
			padding: 3px 0.65rem;
			overflow-x: auto;
			scrollbar-width: none;
		}
	}
</style>
