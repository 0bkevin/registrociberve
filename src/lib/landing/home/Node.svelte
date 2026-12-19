<script lang="ts">
	/**
	 * A node on the thread. Place it inside a positioned element that starts
	 * where the content column starts; it sits on the thread's axis to the left.
	 */
	let { on = false, size = 'md' }: { on?: boolean; size?: 'sm' | 'md' | 'lg' } = $props();
</script>

<span class="node {size}" class:on aria-hidden="true"></span>

<style>
	.node {
		position: absolute;
		top: 50%;
		left: calc(var(--rail-x) - var(--rail-w));
		translate: -50% -50%;
		border-radius: 9999px;
		background: var(--background);
		border: 2px solid var(--brand);
		transition:
			background-color 300ms ease,
			scale 300ms cubic-bezier(0.22, 1, 0.36, 1);
	}
	.sm {
		width: 9px;
		height: 9px;
		border-width: 1.5px;
	}
	.md {
		width: 13px;
		height: 13px;
	}
	.lg {
		width: 19px;
		height: 19px;
		border-width: 2.5px;
	}
	.on {
		background: var(--brand);
		scale: 1.15;
	}
	@media (prefers-reduced-motion: reduce) {
		.node {
			transition: none;
		}
	}
</style>
