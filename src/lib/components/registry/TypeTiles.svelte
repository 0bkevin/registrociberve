<script lang="ts">
	/** The incident types as filters, each by its motif and how many there are. */
	import { typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import TypeGlyph from './TypeGlyph.svelte';

	let {
		options,
		selected,
		ontoggle
	}: { options: { value: string; count: number }[]; selected: string[]; ontoggle: (type: string) => void } = $props();
	const l = useLocale();
</script>

<ul class="types" class:all={options.length > 6} aria-label={l.t.directory.facets.type}>
	{#each options as { value, count } (value)}
		{@const on = selected.includes(value)}
		<li>
			<button type="button" class:off={selected.length > 0 && !on} aria-pressed={on} onclick={() => ontoggle(value)}>
				<span class="top"><TypeGlyph type={value} class="w-7 shrink-0" /><span class="n tnum">{l.fmt(count)}</span></span>
				<span class="label">{typeLabel(value, l.lang)}</span>
			</button>
		</li>
	{/each}
</ul>

<style>
	.types {
		display: flex;
		gap: 0.4rem;
	}
	li {
		width: 9.25rem;
		flex-shrink: 0;
	}
	button {
		display: flex;
		width: 100%;
		height: 100%;
		flex-direction: column;
		gap: 0.5rem;
		border-radius: 10px;
		padding: 0.65rem 0.7rem 0.6rem;
		text-align: left;
		color: var(--brand);
		background: color-mix(in oklch, var(--brand) 5%, transparent);
		box-shadow: inset 0 0 0 1px transparent;
		outline: none;
		transition:
			background-color 160ms ease,
			box-shadow 160ms ease;
	}
	.top {
		display: flex;
		align-items: center;
		justify-content: space-between;
	}
	.n {
		font-size: 15px;
		font-weight: 700;
		color: var(--foreground);
	}
	.label {
		font-size: 12.5px;
		font-weight: 500;
		line-height: 1.25;
		color: var(--foreground);
	}
	/* What is left out goes quiet without losing its contrast. */
	.off .n,
	.off .label {
		color: var(--muted-foreground);
	}
	.off .top > :global(svg) {
		opacity: 0.55;
	}
	button[aria-pressed='true'] {
		background: color-mix(in oklch, var(--brand) 14%, transparent);
		box-shadow: inset 0 0 0 1px var(--brand);
	}
	button:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		button:hover {
			background: color-mix(in oklch, var(--brand) 11%, transparent);
		}
	}
	/* Narrow screens swipe through them. */
	@media (max-width: 1023px) {
		.types {
			margin-inline: -1.25rem;
			padding: 3px 1.25rem;
			overflow-x: auto;
			scroll-padding-inline: 1.25rem;
			scroll-snap-type: x proximity;
			scrollbar-width: none;
		}
		li {
			width: 8.25rem;
			scroll-snap-align: start;
		}
	}
	@media (min-width: 1024px) {
		li {
			min-width: 0;
			flex-shrink: 1;
		}
		.all {
			display: grid;
			grid-auto-columns: minmax(0, 1fr);
			grid-auto-flow: column;
		}
		.all li {
			width: auto;
		}
	}
</style>
