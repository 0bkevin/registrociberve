<script lang="ts">
	/**
	 * Single-band Severity unit chart (extracted from Mosaico).
	 * One square per incident, ordered from most to least severe.
	 */
	import { severityLabel } from '$lib/i18n';
	import type { RegistryIncident } from '$lib/landing/types';
	import { pct } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';

	let { incidents }: { incidents: RegistryIncident[] } = $props();
	const l = useLocale();
	const uid = $props.id();

	const ORDER = ['emergency', 'severe', 'high', 'medium', 'low', 'baseline_minor', 'baseline_negligible', 'unknown'];
	const TONE: Record<string, string> = {
		emergency: 'color-mix(in oklch, var(--brand) 55%, var(--foreground))',
		severe: 'color-mix(in oklch, var(--brand) 78%, var(--foreground))',
		high: 'var(--brand)',
		medium: 'color-mix(in oklch, var(--brand) 58%, var(--background))',
		low: 'color-mix(in oklch, var(--brand) 30%, var(--background))',
		baseline_minor: 'color-mix(in oklch, var(--brand) 20%, var(--background))',
		baseline_negligible: 'color-mix(in oklch, var(--brand) 12%, var(--background))',
		unknown: 'color-mix(in oklch, var(--foreground) 16%, var(--background))'
	};

	const rows = $derived.by(() => {
		const m = new Map<string, number>();
		for (const it of incidents) {
			const k = it.severity && ORDER.includes(it.severity) ? it.severity : 'unknown';
			m.set(k, (m.get(k) ?? 0) + 1);
		}
		return ORDER.filter((k) => m.get(k)).map((k) => ({ key: k, n: m.get(k)!, fill: TONE[k] }));
	});
	const total = $derived(rows.reduce((s, r) => s + r.n, 0) || 1);
	const highPlus = $derived(
		rows.filter((r) => ['emergency', 'severe', 'high'].includes(r.key)).reduce((s, r) => s + r.n, 0)
	);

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
		<h3 class="text-sm font-semibold text-foreground">{l.L('Banda de severidad (1 cuadro = 1 incidente)', 'Severity band (1 square = 1 incident)')}</h3>
		<p class="mt-1 text-xs text-muted-foreground">
			{l.L('Ordenados del más grave al menos grave. Señala un nivel para aislarlo.', 'Ordered from most to least severe. Hover a level to isolate it.')}
		</p>

		<div bind:clientWidth={w} class="mt-4">
			{#if w > 0}
				<svg
					width={W}
					height={H}
					viewBox="0 0 {W} {H}"
					class="block max-w-full"
					role="img"
					aria-label={rows.map((r) => `${severityLabel(r.key, l.lang)}: ${r.n}`).join(', ')}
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

			<div class="mt-4 flex flex-wrap items-start justify-between gap-x-8 gap-y-4">
				<ul class="flex flex-wrap gap-x-4 gap-y-1.5">
					{#each rows as r (r.key)}
						<li>
							<button
								type="button"
								aria-pressed={pinned === r.key}
								class="flex min-h-[36px] items-center gap-2 rounded-md px-1.5 text-left text-xs outline-none transition-[transform,opacity,background-color] duration-150 ease-[var(--ease-out)] active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-ring sm:text-sm {pinned === r.key ? 'bg-muted/80' : ''} {active && active !== r.key ? 'opacity-40' : ''}"
								onclick={() => togglePin(r.key)}
								onmouseenter={() => (hovered = r.key)}
								onmouseleave={() => (hovered = null)}
								onfocus={() => (hovered = r.key)}
								onblur={() => (hovered = null)}
							>
								<span class="size-2.5 shrink-0 rounded-[2px]" style="background: {r.fill}"></span>
								<span class="text-foreground">{severityLabel(r.key, l.lang)}</span>
								<span class="tnum font-semibold text-foreground">{l.fmt(r.n)}</span>
							</button>
						</li>
					{/each}
				</ul>
				<p class="text-left sm:text-right" aria-live="polite">
					<span class="figure-num tnum block text-3xl leading-none font-bold tracking-tight text-foreground">{pct((shown?.n ?? highPlus) / total)}</span>
					<span class="mt-1 block text-xs text-muted-foreground">
						{shown ? severityLabel(shown.key, l.lang) : l.L('con gravedad alta o mayor', 'high severity or above')}
					</span>
				</p>
			</div>
		</div>
	</div>
{/if}
