<script lang="ts">
	import { criticalServiceImpactLabel } from '$lib/i18n';
	import type { RegistryIncident } from '$lib/landing/types';
	import { SERVICE_IMPACTS, hasServiceImpact, pct } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import FigureHead from '../FigureHead.svelte';

	let { incidents }: { incidents: RegistryIncident[] } = $props();
	const l = useLocale();
	const uid = $props.id();

	const TONE: Record<string, string> = {
		loss_of_control: 'color-mix(in oklch, var(--brand) 55%, var(--foreground))',
		disrupted: 'color-mix(in oklch, var(--brand) 78%, var(--foreground))',
		degraded: 'var(--brand)',
		potential: 'color-mix(in oklch, var(--brand) 58%, var(--card))',
		none: 'color-mix(in oklch, var(--brand) 30%, var(--card))',
		unknown: 'color-mix(in oklch, var(--foreground) 16%, var(--card))'
	};

	const rows = $derived.by(() => {
		const m = new Map<string, number>();
		for (const it of incidents) {
			const k = it.critical_service_impact ?? 'unknown';
			m.set(k, (m.get(k) ?? 0) + 1);
		}
		return SERVICE_IMPACTS.filter((k) => m.get(k)).map((k) => ({ key: k, n: m.get(k)!, fill: TONE[k] }));
	});
	const total = $derived(rows.reduce((s, r) => s + r.n, 0) || 1);
	const impacted = $derived(incidents.filter(hasServiceImpact).length);

	const PITCH = 12;
	const GAP = 2;
	type Run = { x: number; y: number; w: number; h: number };
	function runs(start: number, n: number, cols: number): Run[] {
		if (n <= 0) return [];
		const end = start + n;
		const r0 = Math.floor(start / cols);
		const c0 = start % cols;
		const r1 = Math.floor((end - 1) / cols);
		const c1 = (end - 1) % cols;
		if (r0 === r1) return [{ x: c0, y: r0, w: c1 - c0 + 1, h: 1 }];
		const out: Run[] = [{ x: c0, y: r0, w: cols - c0, h: 1 }];
		if (r1 - r0 > 1) out.push({ x: 0, y: r0 + 1, w: cols, h: r1 - r0 - 1 });
		out.push({ x: 0, y: r1, w: c1 + 1, h: 1 });
		return out;
	}

	let w = $state(0);
	const cols = $derived(Math.max(12, Math.floor((w + GAP) / PITCH)));
	const rowCount = $derived(Math.max(1, Math.ceil(total / cols)));
	const W = $derived(cols * PITCH - GAP);
	const H = $derived(rowCount * PITCH - GAP);
	const cell = PITCH - GAP;

	const segs = $derived.by(() => {
		let at = 0;
		return rows.map((g) => {
			const rs = runs(at, g.n, cols);
			at += g.n;
			return { ...g, rs };
		});
	});

	let hovered = $state<string | null>(null);
	let pinned = $state<string | null>(null);
	const active = $derived(hovered ?? pinned);
	const shown = $derived(rows.find((r) => r.key === active));
	const togglePin = (key: string) => (pinned = pinned === key ? null : key);
</script>

{#if incidents.length > 0}
	<div>
		<FigureHead title={l.L('Impacto en servicios críticos', 'Critical service impact')} note={l.L('Un cuadro, un incidente.', 'One square, one incident.')} />

		<div bind:clientWidth={w} class="mt-4">
			{#if w > 0}
				<svg
					width={W}
					height={H}
					viewBox="0 0 {W} {H}"
					class="block max-w-full"
					role="img"
					aria-label={rows.map((r) => `${criticalServiceImpactLabel(r.key, l.lang)}: ${r.n}`).join(', ')}
				>
					<defs>
						{#each segs as g, i (g.key)}
							<pattern id="{uid}-{i}" width={PITCH} height={PITCH} patternUnits="userSpaceOnUse">
								<rect width={cell} height={cell} rx="2" style="fill: {g.fill}" />
							</pattern>
						{/each}
					</defs>
					{#each segs as g, i (g.key)}
						<!-- svelte-ignore a11y_click_events_have_key_events, a11y_no_static_element_interactions -->
						<g
							class="cursor-pointer transition-opacity duration-150 ease-[var(--ease-out)]"
							style="opacity: {active && active !== g.key ? 0.25 : 1}"
							onclick={() => togglePin(g.key)}
							onmouseenter={() => (hovered = g.key)}
							onmouseleave={() => (hovered = null)}
						>
							{#each g.rs as r, k (k)}
								<rect x={r.x * PITCH} y={r.y * PITCH} width={r.w * PITCH} height={r.h * PITCH} fill="url(#{uid}-{i})" />
							{/each}
						</g>
					{/each}
				</svg>
			{/if}

			<div class="mt-4 flex flex-wrap items-start justify-between gap-x-8 gap-y-4 sm:flex-nowrap">
				<ul class="flex flex-wrap gap-x-4 gap-y-1.5">
					{#each rows as r (r.key)}
						<li>
							<button
								type="button"
								aria-pressed={pinned === r.key}
								class="flex tap min-h-8 items-center gap-2 rounded-md px-1.5 text-left text-[13px] outline-none transition-[opacity,background-color] duration-150 ease-[var(--ease-out)] focus-visible:ring-2 focus-visible:ring-ring sm:text-sm {pinned === r.key ? 'bg-muted/80' : ''} {active && active !== r.key ? 'opacity-40' : ''}"
								onclick={() => togglePin(r.key)}
								onmouseenter={() => (hovered = r.key)}
								onmouseleave={() => (hovered = null)}
								onfocus={() => (hovered = r.key)}
								onblur={() => (hovered = null)}
							>
								<span class="size-2.5 shrink-0 rounded-[2px]" style="background: {r.fill}"></span>
								<span class="text-foreground">{criticalServiceImpactLabel(r.key, l.lang)}</span>
								<span class="tnum font-semibold text-foreground">{l.fmt(r.n)}</span>
							</button>
						</li>
					{/each}
				</ul>
				<p class="min-h-[4.6rem] text-left sm:min-h-0 sm:w-72 sm:shrink-0 sm:text-right" aria-live="polite">
					<span class="figure-num tnum block text-[2rem] leading-none font-bold text-foreground">{pct((shown?.n ?? impacted) / total)}</span>
					<span class="mt-1 block text-[13px] text-muted-foreground">
						{shown ? criticalServiceImpactLabel(shown.key, l.lang) : l.L('Degradación, interrupción o pérdida de control', 'Degradation, disruption or loss of control')}
					</span>
				</p>
			</div>
		</div>
	</div>
{/if}
