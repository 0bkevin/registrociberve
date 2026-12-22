<script lang="ts" module>
	import type { RegistryIncident } from '$lib/landing/types';
	export type Lane = {
		id: string;
		href: string;
		name: string;
		logo: string | null;
		meta: string;
		tone?: 'brand';
		items: RegistryIncident[];
	};
</script>

<script lang="ts">
	/**
	 * One lane per actor or organization on a shared time axis. Every incident
	 * is a dot; incidents too close to tell apart merge into a numbered node.
	 */
	import { formatDate } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import EntityMark from '$lib/components/EntityMark.svelte';
	import { dayNumber, enter, fromDayNumber } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';

	let { lanes, from, to, hint, months = false }: { lanes: Lane[]; from: number; to: number; hint?: { point: string; tap: string }; months?: boolean } = $props();
	const l = useLocale();

	let W = $state(0);
	type Cluster = { id: string; x: number; items: RegistryIncident[] };
	const cluster = (own: RegistryIncident[]): Cluster[] => {
		const gap = W > 0 ? 30 / W : 0.05;
		const out: Cluster[] = [];
		const pts = own
			.map((it) => ({ it, x: Math.min(1, Math.max(0, ((dayNumber(it.date) ?? from) - from) / Math.max(1, to - from))) }))
			.sort((a, b) => a.x - b.x);
		for (const p of pts) {
			const prev = out[out.length - 1];
			if (prev && p.x - prev.x < gap) {
				prev.items.push(p.it);
				prev.x += (p.x - prev.x) / prev.items.length;
			} else out.push({ id: p.it.id, x: p.x, items: [p.it] });
		}
		return out;
	};
	const rows = $derived(lanes.map((a) => ({ ...a, clusters: cluster(a.items) })));
	const size = (n: number) => (n <= 1 ? 11 : Math.min(38, Math.round(18 + Math.sqrt(n - 1) * 2.2)));

	const ticks = $derived.by(() => {
		const f = new Intl.DateTimeFormat(l.locale, months ? { month: 'short', year: '2-digit' } : { year: 'numeric' });
		return [0, 0.25, 0.5, 0.75, 1].map((x) => ({ x, label: f.format(fromDayNumber(Math.round(from + x * (to - from)))).replace('.', '') }));
	});

	let hot = $state<{ lane: string; name: string; c: Cluster } | null>(null);
</script>

<p class="mt-5 flex min-h-[2.75rem] items-center text-sm text-muted-foreground" aria-live="polite">
	{#if hot}
		{@const n = hot.c.items.length}
		{@const a = hot.c.items[0]}
		{@const z = hot.c.items[n - 1]}
		<span class="line-clamp-2">
			<span class="font-semibold text-foreground">{n > 1 ? `${n} ${l.L('incidentes', 'incidents')}` : a.title}</span>
			<span class="tnum">· {formatDate(a.date, l.lang)}{n > 1 && a.date !== z.date ? ` – ${formatDate(z.date, l.lang)}` : ''}</span>
			· {hot.name}
		</span>
	{:else if hint}
		<span class="hidden md:inline">{hint.point}</span>
		<span class="md:hidden">{hint.tap}</span>
	{/if}
</p>

<!-- A new span is a new axis: the lanes re-enter instead of sliding across it. -->
{#key from}
<ul class="lanes mt-2" {@attach enter()}>
	{#each rows as a, i (a.id)}
		<li class="lane" class:dim={hot && hot.lane !== a.id} style="--i: {i}">
			<a href={localizedPath(a.href, l.lang)} class="who group">
				<EntityMark name={a.name} src={a.logo} size="sm" tone={a.tone} />
				<span class="min-w-0 flex-1">
					<span class="flex items-baseline justify-between gap-3 text-sm font-semibold text-foreground">
						<span class="truncate transition-colors duration-150 group-hover:text-brand">{a.name}</span>
						<span class="tnum shrink-0 md:hidden">{a.items.length}</span>
					</span>
					<span class="block truncate text-xs text-muted-foreground">{a.meta}</span>
				</span>
				<span class="tnum hidden shrink-0 text-xl font-bold tracking-[-0.03em] text-foreground md:block">{a.items.length}</span>
			</a>
			<div class="track">
				<span class="axis" aria-hidden="true"></span>
				{#if a.clusters.length > 1}
					{@const x0 = a.clusters[0].x * 100}
					<span class="reach" aria-hidden="true" style="left: {x0}%; right: {100 - a.clusters[a.clusters.length - 1].x * 100}%"></span>
				{/if}
				{#each a.clusters as c (c.id)}
					{@const n = c.items.length}
					<a
						href={localizedPath(`/incidentes/${c.items[n - 1].id}`, l.lang)}
						class="node tnum"
						class:many={n > 1}
						style="left: {c.x * 100}%; --s: {size(n)}px"
						aria-label="{a.name}: {n > 1 ? `${n} ${l.L('incidentes', 'incidents')}` : c.items[0].title}"
						onpointerenter={() => (hot = { lane: a.id, name: a.name, c })}
						onpointerleave={() => (hot = null)}
						onfocus={() => (hot = { lane: a.id, name: a.name, c })}
						onblur={() => (hot = null)}>{n > 1 ? n : ''}</a
					>
				{/each}
			</div>
		</li>
	{/each}
</ul>
{/key}
<div class="lane foot" aria-hidden="true">
	<span class="hidden md:block"></span>
	<div class="track" bind:clientWidth={W}>
		{#each ticks as tick (tick.x)}
			<span class="tnum absolute top-2 text-[11px] whitespace-nowrap font-medium text-muted-foreground" style="left: {tick.x * 100}%; transform: translateX({tick.x === 0 ? '-0.5rem' : tick.x === 1 ? 'calc(-100% + 0.5rem)' : '-50%'})">{tick.label}</span>
		{/each}
	</div>
</div>

<style>
	.lane {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		gap: 0.25rem 1.75rem;
		align-items: center;
		padding-block: 0.7rem;
		transition: opacity 150ms ease;
	}
	.lane:not(.foot) {
		border-bottom: 1px solid var(--border);
	}
	.dim {
		opacity: 0.4;
	}
	.who {
		display: flex;
		min-width: 0;
		align-items: center;
		gap: 0.75rem;
		border-radius: 6px;
		outline: none;
	}
	.who:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.track {
		position: relative;
		height: 2.75rem;
		margin-inline: 1.1rem;
	}
	.foot {
		padding-block: 0;
	}
	.foot .track {
		height: 1.75rem;
	}
	.axis,
	.reach {
		position: absolute;
		top: 50%;
		height: 1px;
	}
	.axis {
		inset-inline: -1.1rem;
		background: var(--border);
	}
	.reach {
		background: color-mix(in oklch, var(--brand) 55%, transparent);
	}
	.node {
		position: absolute;
		top: calc(50% - var(--s) / 2);
		display: flex;
		width: var(--s);
		height: var(--s);
		align-items: center;
		justify-content: center;
		margin-left: calc(var(--s) / -2);
		border-radius: 50%;
		background: var(--brand);
		box-shadow: 0 0 0 2.5px var(--background);
		color: var(--background);
		font-size: 11px;
		font-weight: 700;
		outline: none;
		scale: 1;
		transition:
			scale 180ms var(--ease-out),
			opacity 260ms var(--ease-out);
		@starting-style {
			opacity: 0;
			scale: 0.9;
		}
	}
	/* Touch area larger than the dot itself. */
	.node::after {
		content: '';
		position: absolute;
		inset: -12px;
		border-radius: 50%;
	}
	.many {
		z-index: 1;
	}
	.node:active {
		scale: 0.94;
	}
	.node:focus-visible {
		box-shadow:
			0 0 0 2.5px var(--background),
			0 0 0 4.5px var(--ring);
	}
	.lanes:global([data-enter='in']) .node {
		transition-delay: 0ms;
	}
	.lanes:global([data-enter='wait']) .node {
		opacity: 0;
		scale: 0.9;
	}
	.lanes:global([data-enter='wait']) .reach {
		transform: scaleX(0);
	}
	.reach {
		transform-origin: left;
		transition: transform 500ms var(--ease-out) calc(var(--i) * 40ms);
		@starting-style {
			transform: scaleX(0);
		}
	}
	@media (min-width: 768px) {
		.lane {
			grid-template-columns: minmax(0, 19rem) minmax(0, 1fr);
			padding-block: 0.35rem;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		.node:hover {
			z-index: 2;
			scale: 1.16;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.lanes:global([data-enter='wait']) .reach {
			transform: none;
		}
		.node,
		.node:hover,
		.node:active {
			scale: 1;
		}
	}
</style>
