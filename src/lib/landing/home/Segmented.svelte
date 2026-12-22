<script lang="ts" generics="K extends string">
	/**
	 * Segmented control. The selected look is a second copy of the labels,
	 * clipped to the active segment, so pill and text colour move as one.
	 */
	let {
		options,
		value = $bindable(),
		label
	}: { options: { key: K; label: string }[]; value: K; label: string } = $props();

	let els = $state<HTMLElement[]>([]);
	let width = $state(0);
	const index = $derived(options.findIndex((o) => o.key === value));
	const clip = $derived.by(() => {
		const el = els[index];
		if (!el || !width) return '';
		return `inset(3px ${width - el.offsetLeft - el.offsetWidth}px 3px ${el.offsetLeft}px round 999px)`;
	});
</script>

<div class="seg" role="group" aria-label={label} bind:clientWidth={width}>
	{#each options as o, i (o.key)}
		<button bind:this={els[i]} type="button" aria-pressed={value === o.key} onclick={() => (value = o.key)}>
			{o.label}
		</button>
	{/each}
	<div class="on" aria-hidden="true" style:clip-path={clip || undefined} class:ready={!!clip}>
		{#each options as o (o.key)}<span>{o.label}</span>{/each}
	</div>
</div>

<style>
	.seg {
		position: relative;
		display: inline-flex;
		max-width: 100%;
		padding: 3px;
		border-radius: 999px;
		background: var(--muted);
		font-size: 13px;
		font-weight: 600;
		white-space: nowrap;
	}
	button,
	span {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-height: 38px;
		padding-inline: 1rem;
		border-radius: 999px;
	}
	button {
		color: var(--muted-foreground);
		outline: none;
		transition:
			color 150ms ease,
			transform 160ms var(--ease-out);
	}
	button:active {
		transform: scale(0.97);
	}
	button:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.on {
		position: absolute;
		inset: 0;
		display: flex;
		padding: 3px;
		border-radius: 999px;
		background: var(--foreground);
		color: var(--background);
		pointer-events: none;
		opacity: 0;
		transition: clip-path 250ms var(--ease-in-out);
	}
	.on.ready {
		opacity: 1;
	}
	@media (max-width: 420px) {
		.seg {
			font-size: 12px;
		}
		button,
		span {
			padding-inline: 0.7rem;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		button:hover {
			color: var(--foreground);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.on {
			transition: none;
		}
	}
</style>
