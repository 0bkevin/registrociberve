<script lang="ts">
	/** Techniques, each with its page at MITRE. A name filters. */
	import { ExternalLink } from '@lucide/svelte';

	import type { Row } from './rows';
	import { useLocale } from '$lib/landing/locale.svelte';
	import type { Statistics } from '$lib/server/statistics';
	import { attackTechniqueUrl } from '$lib/taxonomy/crosswalks';
	import { by } from './figures';
	import { firstRows, steadyRows } from './steady';

	type Technique = Statistics['topAttackTechniques'][number];

	let {
		rows,
		limit,
		isOn,
		onpick
	}: { rows: Technique[]; limit: number; isOn: (row: Row) => boolean; onpick: (row: Row) => void } = $props();
	const l = useLocale();

	const rowOf = (row: Technique): Row => ({ label: row.attack_name, value: row.count, filter: by('technique', row.attack_id) });
	const active = (row: Technique) => isOn(rowOf(row));
	const steady = steadyRows<Technique>((row) => row.attack_id, (row) => ({ ...row, count: 0 }));
	const list = $derived(firstRows(steady(rows, active).rows, limit, active));
</script>

<ul class="list">
	{#each list as row (row.attack_id)}
		{@const on = active(row)}
		<li class="flex items-center gap-1 border-b border-border">
			<button type="button" class={['technique', on && 'text-brand', !row.count && 'text-muted-foreground']} aria-pressed={on} onclick={() => onpick(rowOf(row))}>
				<span class="min-w-0 flex-1 text-[14px] leading-snug">{row.attack_name}</span>
				<span class="tnum text-right text-[13px] font-semibold">{l.fmt(row.count)}</span>
			</button>
			<a
				href={attackTechniqueUrl(row.attack_id)}
				target="_blank"
				rel="noopener noreferrer"
				class="tnum inline-flex min-h-11 w-28 shrink-0 items-center justify-end gap-1.5 rounded-md text-[13px] font-medium text-brand outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring"
			>
				{row.attack_id}<ExternalLink data-screen class="size-3.5 opacity-70" aria-hidden="true" /><span class="sr-only">({l.L('abre attack.mitre.org', 'opens attack.mitre.org')})</span>
			</a>
		</li>
	{/each}
</ul>

<style>
	:global([data-fill]) > .list {
		display: flex;
		flex: 1;
		flex-direction: column;
	}
	:global([data-fill]) > .list > li {
		max-height: 4.5rem;
		flex: 1 0 auto;
	}
	.technique {
		display: flex;
		min-width: 0;
		min-height: 2.75rem;
		flex: 1;
		align-items: center;
		gap: 0.75rem;
		border-radius: 8px;
		text-align: left;
		outline: none;
		transition: color 150ms ease;
	}
	.technique:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.technique:hover {
			color: var(--brand);
		}
	}
</style>
