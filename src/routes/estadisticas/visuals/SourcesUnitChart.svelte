<script lang="ts">
	/**
	 * Cited sources unit chart ("Cada cuadro, una fuente citada") + scaled
	 * publisher mastheads (extracted from Índice).
	 */
	import { confidenceLabel, sourceTypeLabel } from '$lib/i18n';
	import type { RegistryEvidence, RegistryPublisher } from '$lib/landing/types';
	import { pct } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';

	let {
		evidence,
		publishers
	}: {
		evidence: RegistryEvidence[];
		publishers: RegistryPublisher[];
	} = $props();
	const l = useLocale();

	const CONF = ['high', 'medium', 'low', 'unknown'] as const;
	const confFill: Record<string, string> = {
		high: 'var(--brand)',
		medium: 'color-mix(in oklch, var(--brand) 52%, var(--background))',
		low: 'color-mix(in oklch, var(--brand) 26%, var(--background))',
		unknown: 'var(--muted)'
	};
	const confKey = (c: string) => ((CONF as readonly string[]).includes(c) ? c : 'unknown');

	const totalSources = $derived(evidence.reduce((s, r) => s + r.count, 0) || 1);
	const highShare = $derived(
		evidence.filter((r) => r.confidence === 'high').reduce((s, r) => s + r.count, 0) / totalSources
	);

	const bands = $derived.by(() => {
		const map = new Map<string, Record<string, number>>();
		for (const r of evidence) {
			const row = map.get(r.category) ?? {};
			const k = confKey(r.confidence);
			row[k] = (row[k] ?? 0) + r.count;
			map.set(r.category, row);
		}
		return [...map.entries()]
			.map(([key, byConf]) => {
				const count = Object.values(byConf).reduce((a, b) => a + b, 0);
				const cells = CONF.flatMap((k) => Array.from({ length: byConf[k] ?? 0 }, () => k));
				return { key, byConf, count, cells };
			})
			.sort((a, b) => b.count - a.count);
	});

	const CELL = 12;
	const GAP = 3;
	const shapes = [
		{ key: 'wide', cls: 'hidden sm:block', cols: 56 },
		{ key: 'narrow', cls: 'sm:hidden', cols: 28 }
	];

	let picked = $state<string | null>(null);
	let hovered = $state<string | null>(null);
	const active = $derived(hovered ?? picked);

	const topPublishers = $derived(publishers.slice(0, 12));
	const pubMax = $derived(Math.max(1, ...topPublishers.map((p) => p.count)));
</script>

{#if bands.length > 0}
	<div class="space-y-10">
		<div>
			<div class="flex flex-wrap items-baseline justify-between gap-3">
				<div>
					<h3 class="text-sm font-semibold text-foreground">{l.L('Cada cuadro, una fuente citada', 'Each square, one cited source')}</h3>
					<p class="mt-1 text-xs text-muted-foreground">
						{l.L(
							`${l.fmt(totalSources)} fuentes agrupadas por tipo y sombreadas por confianza (${pct(highShare)} alta). Señala un tipo para aislarlo; clic para fijarlo.`,
							`${l.fmt(totalSources)} sources grouped by kind and shaded by confidence (${pct(highShare)} high). Hover a kind to isolate it; click to pin.`
						)}
					</p>
				</div>
				<ul class="flex flex-wrap gap-3.5 text-xs text-muted-foreground">
					{#each CONF.slice(0, 3) as k (k)}
						<li class="flex items-center gap-1.5">
							<span class="size-2.5 rounded-[2px]" style="background: {confFill[k]}"></span>
							{l.L('Confianza', 'Confidence')} {confidenceLabel(k, l.lang).toLowerCase()}
						</li>
					{/each}
				</ul>
			</div>

			<!-- svelte-ignore a11y_no_static_element_interactions -->
			<ol class="mt-4 border-t border-border" onmouseleave={() => (hovered = null)}>
				{#each bands as b (b.key)}
					{@const on = active === b.key}
					{@const dim = active && !on}
					<li class="border-b border-border transition-opacity duration-200" style="opacity: {dim ? 0.24 : 1}" onmouseenter={() => (hovered = b.key)}>
						<button
							type="button"
							aria-pressed={picked === b.key}
							class="grid w-full gap-x-6 gap-y-2 py-3 text-left outline-none transition-transform duration-150 ease-[var(--ease-out)] active:scale-[0.99] focus-visible:bg-muted/60 sm:grid-cols-[11.5rem_minmax(0,1fr)] sm:py-3.5"
							onclick={() => (picked = picked === b.key ? null : b.key)}
							onfocus={() => (hovered = b.key)}
							onblur={() => (hovered = null)}
						>
							<span class="flex items-baseline justify-between gap-3 sm:block">
								<span class="block text-sm font-semibold transition-colors {on ? 'text-brand' : 'text-foreground'}">{sourceTypeLabel(b.key, l.lang)}</span>
								<span class="tnum mt-0.5 block text-xs text-muted-foreground">
									<span class="font-semibold text-foreground">{l.fmt(b.count)}</span> · {pct(b.count / totalSources)}
									<span class="{on ? 'inline' : 'hidden'} sm:inline"> · {pct((b.byConf.high ?? 0) / b.count)} {l.L('alta', 'high')}</span>
								</span>
							</span>
							{#each shapes as s (s.key)}
								{@const rows = Math.ceil(b.cells.length / s.cols)}
								<svg viewBox="0 0 {s.cols * CELL} {rows * CELL}" class="w-full self-center {s.cls}" aria-label="{sourceTypeLabel(b.key, l.lang)}: {b.count}" role="img">
									{#each b.cells as c, i (i)}
										<rect
											x={(i % s.cols) * CELL}
											y={Math.floor(i / s.cols) * CELL}
											width={CELL - GAP}
											height={CELL - GAP}
											rx="2"
											fill={confFill[c]}
										/>
									{/each}
								</svg>
							{/each}
						</button>
					</li>
				{/each}
			</ol>
			{#if picked}
				<button type="button" class="mt-2.5 text-xs font-semibold text-brand hover:underline" onclick={() => (picked = null)}>
					{l.L('Mostrar todas las fuentes', 'Show all source kinds')}
				</button>
			{/if}
		</div>

		{#if topPublishers.length > 0}
			<div>
				<h3 class="text-sm font-semibold text-foreground">{l.L('Medios y plataformas más citados', 'Most cited publishers & platforms')}</h3>
				<p class="mt-1 text-xs text-muted-foreground">{l.L('El tamaño tipográfico sigue al número de citas dentro del filtro activo.', 'Type scale reflects citation count within the active filter.')}</p>
				<p class="mt-4 flex flex-wrap items-baseline gap-x-5 gap-y-2 leading-none">
					{#each topPublishers as p, i (p.name)}
						<span
							class="inline-flex max-w-full items-baseline gap-1 font-bold tracking-[-0.03em] break-all {i === 0 ? 'text-brand' : 'text-foreground/85'}"
							style="font-size: clamp(0.9rem, {0.85 + Math.sqrt(p.count / pubMax) * 1.35}rem, 2.2rem)"
							title="{p.name} · {p.count}"
						>
							{p.name}<sup class="tnum font-semibold tracking-normal text-muted-foreground" style="font-size: max(0.65rem, 0.34em)">{p.count}</sup>
						</span>
					{/each}
				</p>
			</div>
		{/if}
	</div>
{/if}
