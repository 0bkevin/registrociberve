<script lang="ts">
	/**
	 * RegistroCiberVE mark: a sealed record. A rounded register cover holding a
	 * ledger of entries, the last one short, so the glyph reads as a public record
	 * still being written. Strokes use currentColor, so `text-brand` drives it and
	 * it adapts to both themes. Size via a `class` like `size-5`.
	 *
	 * When the mark sits inside a hovered `.group` (the nav/footer logo), the faint
	 * lines brighten and the short last entry extends to full, as if the record's
	 * current line were being written. A quiet reward for hovering the logo;
	 * untouched anywhere there's no `.group` ancestor, and still under motion.
	 */
	let { class: className = '' }: { class?: string } = $props();
</script>

<svg
	class={className}
	viewBox="0 0 24 24"
	fill="none"
	xmlns="http://www.w3.org/2000/svg"
	aria-hidden="true"
>
	<rect
		x="3.25"
		y="2.75"
		width="17.5"
		height="18.5"
		rx="4.25"
		stroke="currentColor"
		stroke-width="1.75"
	/>
	<path d="M7 8h10" stroke="currentColor" stroke-width="2" stroke-linecap="round" />
	<path
		d="M7 12h10"
		stroke="currentColor"
		stroke-width="1.6"
		stroke-linecap="round"
		class="opacity-60 transition-opacity duration-300 ease-out group-hover:opacity-100"
	/>
	<path
		d="M7 16h6"
		stroke="currentColor"
		stroke-width="1.6"
		stroke-linecap="round"
		class="origin-left opacity-60 transition-[opacity,transform] duration-300 ease-out [transform-box:fill-box] group-hover:opacity-100 motion-safe:group-hover:scale-x-[1.62]"
	/>
</svg>
