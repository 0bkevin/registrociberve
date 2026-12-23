<script lang="ts">
	/**
	 * Three aligned CIA waffle grids (extracted from Mosaico).
	 * Cell k is the exact same incident across Confidentiality, Integrity and
	 * Availability, making overlaps immediately readable.
	 */
	import { formatDate } from '$lib/i18n';
	import type { RegistryIncident } from '$lib/landing/types';
	import { pct } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import FigureHead from '../FigureHead.svelte';

	let { incidents }: { incidents: RegistryIncident[] } = $props();
	const l = useLocale();

	type Dim = 'c' | 'i' | 'a';
	const ORDER = ['cia', 'ci', 'ca', 'ia', 'c', 'i', 'a', ''];
	const keyOf = (it: RegistryIncident) =>
		(it.confidentiality ? 'c' : '') + (it.integrity ? 'i' : '') + (it.availability ? 'a' : '');

	const cells = $derived(
		incidents
			.filter((it) => it.confidentiality != null || it.integrity != null || it.availability != null)
			.map((it) => ({ it, k: keyOf(it) }))
			.sort((a, b) => ORDER.indexOf(a.k) - ORDER.indexOf(b.k) || (a.it.date ?? '').localeCompare(b.it.date ?? ''))
	);
	const N = $derived(cells.length);
	const dims = $derived([
		{ key: 'c' as Dim, label: l.L('Confidencialidad', 'Confidentiality'), hint: l.L('Datos expuestos o filtrados', 'Data exposed or leaked') },
		{ key: 'i' as Dim, label: l.L('Integridad', 'Integrity'), hint: l.L('Contenido o sistemas alterados', 'Content or systems altered') },
		{ key: 'a' as Dim, label: l.L('Disponibilidad', 'Availability'), hint: l.L('Servicios caídos o degradados', 'Services down or degraded') }
	]);
	const sums = $derived({
		c: cells.filter((x) => x.k.includes('c')).length,
		i: cells.filter((x) => x.k.includes('i')).length,
		a: cells.filter((x) => x.k.includes('a')).length
	});
	const groups = $derived([
		{ key: 3, label: l.L('Las tres', 'All three'), n: cells.filter((x) => x.k.length === 3).length },
		{ key: 2, label: l.L('Dos', 'Two'), n: cells.filter((x) => x.k.length === 2).length },
		{ key: 1, label: l.L('Una', 'One'), n: cells.filter((x) => x.k.length === 1).length },
		{ key: 0, label: l.L('Ninguna', 'None'), n: cells.filter((x) => x.k.length === 0).length }
	]);

	const PITCH = 12;
	const GAP = 2;
	let w = $state(0);
	const row3 = $derived(w >= 760);
	const avail = $derived(Math.max(8, Math.floor((w + GAP) / PITCH)));
	const COLS = $derived(row3 ? Math.min(26, Math.max(10, Math.floor(((w - 80) / 3 + GAP) / PITCH))) : avail);
	const ROWS = $derived(Math.max(1, Math.ceil(N / COLS)));
	const cell = PITCH - GAP;
	const WW = $derived(COLS * PITCH - GAP);
	const WH = $derived(ROWS * PITCH - GAP);

	let hover = $state<number | null>(null);
	let hoverGroup = $state<number | null>(null);
	let pinnedGroup = $state<number | null>(null);
	const group = $derived(hoverGroup ?? pinnedGroup);
	let dimOn = $state<Dim | null>(null);
	const faded = (k: string) => group != null && k.length !== group;
	function locate(e: PointerEvent) {
		const r = (e.currentTarget as SVGElement).getBoundingClientRect();
		const c = Math.floor((e.clientX - r.left) / PITCH);
		const row = Math.floor((e.clientY - r.top) / PITCH);
		const i = row * COLS + c;
		hover = c >= 0 && c < COLS && row >= 0 && i < N ? i : null;
	}
	const tipItem = $derived(hover != null ? cells[hover] : null);
</script>

{#if N > 0}
	<div class="cia">
		<FigureHead
			title={l.L('Confidencialidad, integridad y disponibilidad', 'Confidentiality, integrity and availability')}
			note={l.L('Un incidente ocupa el mismo cuadro en las tres rejillas, así que las coincidencias se ven en la misma posición.', 'An incident takes the same square in all three grids, so overlaps show up in the same place.')}
		/>

		<div bind:clientWidth={w} class="mt-5">
			{#if w > 0}
				<div class="flex {row3 ? 'flex-row justify-between gap-8' : 'flex-col gap-8'}">
					{#each dims as d (d.key)}
						<div class="min-w-0">
							<!-- svelte-ignore a11y_no_static_element_interactions -->
							<div class="mb-3" onmouseenter={() => (dimOn = d.key)} onmouseleave={() => (dimOn = null)}>
								<p class="flex items-baseline gap-2">
									<span class="figure-num tnum text-[2rem] leading-none font-bold text-foreground">{l.fmt(sums[d.key])}</span>
									<span class="tnum text-[13px] text-muted-foreground">{pct(sums[d.key] / Math.max(1, N))}</span>
								</p>
								<p class="mt-1.5 text-sm font-semibold text-foreground">{d.label}</p>
								<p class="text-[13px] text-muted-foreground">{d.hint}</p>
							</div>
							<!-- svelte-ignore a11y_no_static_element_interactions -->
							<svg
								width={WW}
								height={WH}
								class="block max-w-full cursor-crosshair"
								role="img"
								aria-label="{d.label}: {sums[d.key]} / {N}"
								onpointermove={locate}
								onpointerdown={locate}
								onpointerleave={(e) => e.pointerType === 'mouse' && (hover = null)}
							>
								{#each cells as x, i (x.it.id)}
									{@const on = x.k.includes(d.key)}
									<rect
										x={(i % COLS) * PITCH}
										y={Math.floor(i / COLS) * PITCH}
										width={cell}
										height={cell}
										rx="2"
										class="w {on ? 'on' : ''} {hover === i ? 'h' : ''} {faded(x.k) || (dimOn && dimOn !== d.key) ? 'f' : ''}"
									/>
								{/each}
							</svg>
						</div>
					{/each}
				</div>

				<div class="mt-5 flex flex-wrap items-center gap-1.5 text-[13px]" role="group" aria-label={l.L('Cuántas dimensiones', 'How many dimensions')}>
					<span class="mr-1.5 text-muted-foreground">{l.L(`${N} incidentes evaluados · afectaron`, `${N} assessed incidents · affected`)}</span>
					{#each groups as g (g.key)}
						<button
							type="button"
							aria-pressed={pinnedGroup === g.key}
							class="tnum tap min-h-8 rounded-full px-3.5 font-medium outline-none transition-[transform,background-color,color] duration-150 ease-[var(--ease-out)] active:scale-[0.97] focus-visible:ring-2 focus-visible:ring-ring {group === g.key ? 'bg-primary text-primary-foreground' : 'bg-foreground/5 text-foreground hover:bg-brand/12'}"
							onclick={() => (pinnedGroup = pinnedGroup === g.key ? null : g.key)}
							onmouseenter={() => (hoverGroup = g.key)}
							onmouseleave={() => (hoverGroup = null)}
							onfocus={() => (hoverGroup = g.key)}
							onblur={() => (hoverGroup = null)}
						>
							{g.label} · {g.n}
						</button>
					{/each}
				</div>

				<div class="mt-3 min-h-10 text-sm" aria-live="polite">
					{#if tipItem}
						<p class="text-[13px] text-muted-foreground">
							{formatDate(tipItem.it.date, l.lang) ?? l.t.recent.undated} · {tipItem.k ? tipItem.k.toUpperCase().split('').join(' · ') : l.L('sin impacto registrado', 'no recorded impact')}
						</p>
						<p class="line-clamp-1 text-xs font-semibold text-foreground sm:text-sm">{tipItem.it.title}</p>
					{:else}
						<p class="text-[13px] text-muted-foreground">{l.L('Señala un cuadro para ver de qué incidente se trata.', 'Point at a square to see which incident it is.')}</p>
					{/if}
				</div>
			{/if}
		</div>
	</div>
{/if}

<style>
	.cia {
		--cell-empty: color-mix(in oklch, var(--foreground) 8%, var(--card));
	}
	.w {
		fill: var(--cell-empty);
		transition: opacity 140ms ease-out;
	}
	.w.on {
		fill: var(--brand);
	}
	.w.f {
		opacity: 0.22;
	}
	.w.h {
		fill: var(--foreground);
		opacity: 1;
	}
</style>
