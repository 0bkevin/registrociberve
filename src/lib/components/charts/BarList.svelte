<script lang="ts">
	/**
	 * A clean, token-based horizontal bar list for the landing's data section.
	 * Each row is a label, its count, and a wine bar scaled to the largest value
	 * in the set. Pure HTML/CSS so it reads CSS tokens directly (theme-aware for
	 * free), renders identically on the server, and shifts no layout — no canvas,
	 * no second palette. An optional per-row `tone` carries verification colours.
	 */
	type Row = { label: string; count: number; tone?: string };

	let {
		rows,
		format = (n: number) => String(n),
		max = 6,
		class: className = ''
	}: {
		rows: Row[];
		format?: (n: number) => string;
		max?: number;
		class?: string;
	} = $props();

	const shown = $derived(rows.slice(0, max));
	const peak = $derived(Math.max(1, ...shown.map((r) => r.count)));
</script>

<dl class={className}>
	{#each shown as row (row.label)}
		<div class="grid grid-cols-[minmax(0,1fr)_auto] items-baseline gap-x-3 border-b border-border/50 py-2.5 last:border-0">
			<dt class="truncate text-sm font-medium text-foreground">{row.label}</dt>
			<dd class="tnum text-sm font-semibold text-foreground">{format(row.count)}</dd>
			<div class="col-span-2 mt-1.5 h-1.5 overflow-hidden rounded-full bg-muted" aria-hidden="true">
				<div
					class="h-full rounded-full"
					style="width: {(row.count / peak) * 100}%; background: {row.tone ?? 'var(--brand)'}"
				></div>
			</div>
		</div>
	{:else}
		<p class="py-2 text-sm text-muted-foreground">—</p>
	{/each}
</dl>
