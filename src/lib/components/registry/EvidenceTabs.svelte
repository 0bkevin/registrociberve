<script lang="ts">
	/** The evidence scale as filters. Its inks are the ones of the covers below. */
	import { EVIDENCE_LEVELS, evidenceLevelLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import EvidenceSwatch from './EvidenceSwatch.svelte';

	let {
		counts,
		selected,
		ontoggle
	}: { counts: { value: string; count: number }[]; selected: string[]; ontoggle: (level: string) => void } = $props();
	const l = useLocale();
</script>

<ul class="levels" aria-label={l.t.directory.facets.evidence}>
	{#each EVIDENCE_LEVELS as level (level)}
		{@const on = selected.includes(level)}
		<li>
			<button type="button" class="tap" class:off={selected.length > 0 && !on} aria-pressed={on} onclick={() => ontoggle(level)}>
				<EvidenceSwatch {level} class="size-[22px] text-[12px]" />
				{evidenceLevelLabel(level, l.lang)}
				<span class="tnum min-w-[3ch] font-normal text-muted-foreground">{l.fmt(counts.find((row) => row.value === level)?.count ?? 0)}</span>
			</button>
		</li>
	{/each}
</ul>

<style>
	.levels {
		display: flex;
		gap: 0.4rem;
	}
	li {
		flex-shrink: 0;
	}
	button {
		display: flex;
		height: 2.25rem;
		align-items: center;
		gap: 0.5rem;
		border-radius: 10px;
		padding-inline: 0.45rem 0.6rem;
		font-size: 13.5px;
		font-weight: 500;
		white-space: nowrap;
		box-shadow: inset 0 0 0 1px var(--border);
		outline: none;
		transition:
			color 160ms ease,
			background-color 160ms ease,
			box-shadow 160ms ease;
	}
	.off {
		color: var(--muted-foreground);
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
			background: color-mix(in oklch, var(--brand) 9%, transparent);
		}
	}
	@media (max-width: 767px) {
		.levels {
			margin-inline: -1.25rem;
			padding: 3px 1.25rem;
			overflow-x: auto;
			scrollbar-width: none;
		}
	}
</style>
