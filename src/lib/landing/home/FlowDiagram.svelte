<script lang="ts">
	/**
	 * Actor type → category → sector alluvial flow.
	 * Hover previews connections; click pins a group. Small screens list one
	 * dimension at a time, linked through the pinned group.
	 */
	import {
		DIM_TITLE,
		DIMS,
		SK,
		actorTone,
		flowNameOf,
		inview,
		layoutSankey,
		pct,
		type Dim,
		type Flow,
		type FlowPath
	} from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import Segmented from './Segmented.svelte';

	let { flow }: { flow: Flow } = $props();
	const l = useLocale();
	const uid = $props.id();
	let listed = $state<Dim>('actor');

	type Sel = { kind: 'node'; dim: Dim; key: string } | { kind: 'path'; id: string } | null;
	let hover = $state<Sel>(null);
	let pinned = $state<Sel>(null);
	const sel = $derived<Sel>(hover ?? pinned);

	const geo = $derived(layoutSankey(flow));
	const actorOrder = $derived(flow.nodes.actor.map((n) => n.key));

	const onPath = (p: FlowPath & { id?: string }, s: Sel) =>
		!s ? true : s.kind === 'node' ? p[s.dim] === s.key : `${p.actor}|${p.category}|${p.sector}` === s.id;

	const selPaths = $derived(flow.paths.filter((p) => onPath(p, sel)));
	const selCount = $derived(selPaths.reduce((s, p) => s + p.count, 0));

	const breakdown = $derived.by(() => {
		if (!sel || sel.kind !== 'node') return [];
		return DIMS.filter((d) => d !== sel.dim).map((d) => {
			const m = new Map<string, number>();
			for (const p of selPaths) m.set(p[d], (m.get(p[d]) ?? 0) + p.count);
			const top = [...m.entries()].sort((a, b) => b[1] - a[1]).slice(0, 2);
			return { dim: d, top };
		});
	});
	const selPath = $derived(
		sel?.kind === 'path' ? flow.paths.find((p) => `${p.actor}|${p.category}|${p.sector}` === sel.id) : null
	);

	const nodeOn = (d: Dim, key: string) => !sel || selPaths.some((p) => p[d] === key);
	const isSel = (d: Dim, key: string) => sel?.kind === 'node' && sel.dim === d && sel.key === key;
	const togglePin = (d: Dim, key: string) =>
		(pinned = pinned?.kind === 'node' && pinned.dim === d && pinned.key === key ? null : { kind: 'node', dim: d, key });

	const countIn = (d: Dim, key: string) => selPaths.filter((p) => p[d] === key).reduce((s, p) => s + p.count, 0);
	const maxOf = (d: Dim) => Math.max(1, ...flow.nodes[d].map((n) => n.count));
	const gradId = (key: string) => `${uid}-${actorOrder.indexOf(key)}`;
</script>

<div class="flex min-h-[4.25rem] flex-wrap items-center gap-x-8 gap-y-3" aria-live="polite">
	<p class="flex items-baseline gap-2.5">
		<span class="figure-num tnum text-4xl font-bold tracking-tight text-foreground sm:text-5xl">
			{l.fmt(sel ? (selPath ? selPath.count : selCount) : flow.total)}
		</span>
		<span class="text-sm text-muted-foreground">
			{l.L('incidentes', 'incidents')}{#if sel && flow.total}{' · '}{pct((selPath ? selPath.count : selCount) / flow.total)}{/if}
		</span>
	</p>
	{#if sel?.kind === 'node'}
		<span class="inline-flex items-center gap-2 rounded-full py-1 pr-1.5 pl-3 text-sm font-semibold {pinned ? 'bg-foreground text-background' : 'bg-muted text-foreground'}">
			<span class="size-2 rounded-full" style="background: {sel.dim === 'actor' ? actorTone(sel.key, actorOrder) : 'var(--brand)'}"></span>
			{flowNameOf(sel.dim, sel.key, l.lang)}
			{#if pinned}
				<button
					type="button"
					class="inline-flex size-7 items-center justify-center rounded-full text-xs opacity-80 outline-none transition-transform duration-150 ease-[var(--ease-out)] active:scale-90 hover:opacity-100 focus-visible:ring-2 focus-visible:ring-ring"
					aria-label={l.L('Quitar selección', 'Clear selection')}
					onclick={() => (pinned = null)}
				>✕</button>
			{:else}
				<span class="pr-1.5 text-xs font-normal text-muted-foreground">{l.L('clic para fijar', 'click to pin')}</span>
			{/if}
		</span>
		{#each breakdown as b (b.dim)}
			<p class="text-sm text-muted-foreground">
				<span class="text-xs font-semibold tracking-[0.12em] uppercase">{DIM_TITLE[l.lang][b.dim]}</span>
				{#each b.top as [k, n], i (k)}{i ? ' · ' : ' '}<span class="text-foreground">{flowNameOf(b.dim, k, l.lang)}</span> <span class="tnum font-semibold text-foreground">{n}</span>{/each}
			</p>
		{/each}
	{:else if selPath}
		<p class="text-sm font-semibold text-foreground">
			{flowNameOf('actor', selPath.actor, l.lang)} <span class="text-brand">→</span> {flowNameOf('category', selPath.category, l.lang)} <span class="text-brand">→</span> {flowNameOf('sector', selPath.sector, l.lang)}
		</p>
	{:else}
		<p class="text-sm text-muted-foreground">
			<span class="hidden lg:inline">{l.L('Pasa el cursor por un grupo para seguir sus conexiones; haz clic para fijarlo.', 'Point at a group to follow its connections; click to pin it.')}</span>
			<span class="lg:hidden">{l.L('Toca un grupo para filtrar y seguir sus conexiones entre actor, categoría y sector.', 'Tap a group to filter and follow its connections across actor, category and sector.')}</span>
		</p>
	{/if}
</div>

<div class="flowbox mt-6 hidden lg:block" {@attach inview(0.15)}>
	<div class="grid grid-cols-3 pb-3 text-xs font-medium text-muted-foreground">
		<span class="font-semibold tracking-[0.12em] uppercase">{DIM_TITLE[l.lang].actor}</span>
		<span class="text-center font-semibold tracking-[0.12em] uppercase">{DIM_TITLE[l.lang].category}</span>
		<span class="text-right font-semibold tracking-[0.12em] uppercase">{DIM_TITLE[l.lang].sector}</span>
	</div>
	<div class="relative w-full" style="aspect-ratio: {SK.W} / {SK.H}">
		<svg viewBox="0 0 {SK.W} {SK.H}" preserveAspectRatio="none" class="absolute inset-0 h-full w-full overflow-visible" aria-hidden="true">
			<defs>
				{#each actorOrder as key (key)}
					<linearGradient id={gradId(key)} gradientUnits="userSpaceOnUse" x1="0" y1="0" x2={SK.W} y2="0">
						<stop offset="0" stop-color={actorTone(key, actorOrder)} />
						<stop offset="0.5" stop-color="color-mix(in oklch, {actorTone(key, actorOrder)} 72%, var(--background))" />
						<stop offset="1" stop-color="color-mix(in oklch, {actorTone(key, actorOrder)} 45%, var(--background))" />
					</linearGradient>
				{/each}
			</defs>
			{#each [0, 1] as seg (seg)}
				<g class="seg seg-{seg}">
					{#each geo.ribbons.filter((r) => r.seg === seg) as r (r.id + seg)}
						{@const on = onPath(r, sel)}
						<!-- svelte-ignore a11y_no_static_element_interactions -->
						<path
							d={r.d}
							class="ribbon"
							fill="url(#{gradId(r.actor)})"
							style="opacity: {sel ? (on ? 0.85 : 0.05) : 0.42}"
							onmouseenter={() => (hover = { kind: 'path', id: r.id })}
							onmouseleave={() => (hover = null)}
						/>
					{/each}
				</g>
			{/each}
			<g class="nodes-g">
				{#each DIMS as d (d)}
					{#each geo.boxes[d] as b (b.key)}
						<rect
							x={b.x}
							y={b.y}
							width={SK.NODE}
							height={Math.max(1.5, b.h)}
							rx="3"
							class="node transition-opacity duration-200"
							fill={d === 'actor' ? actorTone(b.key, actorOrder) : isSel(d, b.key) ? 'var(--brand)' : 'color-mix(in oklch, var(--foreground) 62%, var(--background))'}
							style="opacity: {nodeOn(d, b.key) ? 1 : 0.18}"
						/>
					{/each}
				{/each}
			</g>
		</svg>
		<div class="labels pointer-events-none absolute inset-0">
			{#each DIMS as d, c (d)}
				{#each geo.boxes[d] as b (b.key)}
					<button
						type="button"
						class="pointer-events-auto absolute flex -translate-y-1/2 items-baseline gap-1.5 rounded-md px-1.5 py-0.5 text-[13px] whitespace-nowrap outline-none transition-[opacity,background-color,transform] duration-150 ease-[var(--ease-out)] active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-ring chip {isSel(d, b.key) ? 'font-semibold text-foreground' : 'text-foreground/85 hover:text-foreground'} {pinned?.kind === 'node' && pinned.dim === d && pinned.key === b.key ? 'pinned' : ''}"
						style="top: {((b.y + b.h / 2) / SK.H) * 100}%; {c === 0 ? 'left: 1.6%' : c === 1 ? 'left: calc(50% + 0.9%)' : 'right: 1.6%'}; opacity: {nodeOn(d, b.key) ? 1 : 0.35}"
						aria-pressed={pinned?.kind === 'node' && pinned.dim === d && pinned.key === b.key}
						onmouseenter={() => (hover = { kind: 'node', dim: d, key: b.key })}
						onmouseleave={() => (hover = null)}
						onfocus={() => (hover = { kind: 'node', dim: d, key: b.key })}
						onblur={() => (hover = null)}
						onclick={() => togglePin(d, b.key)}
					>
						<span>{flowNameOf(d, b.key, l.lang)}</span>
						<span class="tnum text-xs text-muted-foreground">{sel && !isSel(d, b.key) && nodeOn(d, b.key) ? `${countIn(d, b.key)}/` : ''}{b.count}</span>
					</button>
				{/each}
			{/each}
		</div>
	</div>
</div>

<div class="mt-4 space-y-4 lg:hidden">
	<Segmented bind:value={listed} label={DIMS.map((d) => DIM_TITLE[l.lang][d]).join(' · ')} options={DIMS.map((d) => ({ key: d, label: DIM_TITLE[l.lang][d] }))} />
	{#each [listed] as d (d)}
		<div>
			<ul class="fade -mx-2 space-y-1">
				{#each flow.nodes[d] as n (n.key)}
					{@const inSel = sel ? countIn(d, n.key) : n.count}
					<li>
						<button
							type="button"
							class="block min-h-[44px] w-full rounded-lg px-2 py-2 text-left outline-none transition-[transform,background-color] duration-150 ease-[var(--ease-out)] active:scale-[0.99] focus-visible:ring-2 focus-visible:ring-ring {isSel(d, n.key) ? 'bg-muted' : 'hover:bg-muted/60'}"
							aria-pressed={isSel(d, n.key)}
							onclick={() => togglePin(d, n.key)}
						>
							<span class="flex items-baseline justify-between gap-3 text-sm">
								<span class="min-w-0 truncate {isSel(d, n.key) ? 'font-semibold text-foreground' : 'text-foreground'}">{flowNameOf(d, n.key, l.lang)}</span>
								<span class="tnum shrink-0 text-muted-foreground">{#if sel && !isSel(d, n.key)}<span class="font-semibold text-foreground">{inSel}</span> / {/if}{n.count}</span>
							</span>
							<span class="relative mt-1.5 block h-1.5 overflow-hidden rounded-full bg-muted">
								<span class="absolute inset-y-0 left-0 rounded-full bg-brand/25" style="width: {(n.count / maxOf(d)) * 100}%"></span>
								<span class="absolute inset-0 origin-left rounded-full transition-transform duration-300 ease-[var(--ease-out)]" style="transform: scaleX({inSel / maxOf(d)}); background: {d === 'actor' ? actorTone(n.key, actorOrder) : 'var(--brand)'}"></span>
							</span>
						</button>
					</li>
				{/each}
			</ul>
		</div>
	{/each}
</div>

<style>
	.chip {
		background: color-mix(in oklch, var(--surface, var(--background)) 86%, transparent);
		backdrop-filter: blur(2px);
	}
	.pinned {
		box-shadow:
			0 0 0 1.5px var(--brand),
			0 6px 18px -8px color-mix(in oklch, var(--brand) 60%, transparent);
	}
	.fade {
		transition: opacity 200ms var(--ease-out);
		@starting-style {
			opacity: 0;
		}
	}
	.ribbon {
		transition: opacity 200ms ease;
		cursor: pointer;
	}
	@media (prefers-reduced-motion: no-preference) {
		.flowbox:not(:global([data-in])) .seg {
			clip-path: inset(-2% 100% -2% 0);
		}
		.flowbox:not(:global([data-in])) .nodes-g,
		.flowbox:not(:global([data-in])) .labels {
			opacity: 0;
		}
		.flowbox:global([data-in]) .seg {
			animation: draw 900ms var(--ease-in-out) both;
		}
		.flowbox:global([data-in]) .seg-1 {
			animation-delay: 380ms;
		}
		.flowbox:global([data-in]) .nodes-g {
			animation: rise 400ms var(--ease-out) both;
		}
		.flowbox:global([data-in]) .labels {
			animation: rise 400ms var(--ease-out) 300ms both;
		}
	}
	@keyframes draw {
		from {
			clip-path: inset(-2% 100% -2% 0);
		}
		to {
			clip-path: inset(-2% 0 -2% 0);
		}
	}
	@keyframes rise {
		from {
			opacity: 0;
		}
		to {
			opacity: 1;
		}
	}
</style>
