<script lang="ts">
	/**
	 * Record Completeness Matrix (extracted from Índice).
	 * One column per incident (oldest left), one row per key field.
	 * Move pointer or use arrow keys across the barcode to inspect every case.
	 */
	import { formatDate } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import type { RegistryIncident } from '$lib/landing/types';
	import { COMPLETENESS_FIELDS, pct, type FieldKey } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';

	let { incidents }: { incidents: RegistryIncident[] } = $props();
	const l = useLocale();

	const N = $derived(incidents.length || 1);
	const grid = $derived(COMPLETENESS_FIELDS.map((f) => incidents.map((it) => f.known(it))));
	const rowShare = $derived(grid.map((row) => row.filter(Boolean).length / N));
	const overall = $derived(rowShare.reduce((a, b) => a + b, 0) / (COMPLETENESS_FIELDS.length || 1));
	const RH = 12;

	const paths = $derived(
		grid.map((row, r) => {
			let d = '';
			for (let c = 0; c < row.length; c++) if (row[c]) d += `M${c},${r * RH + 1}h1v${RH - 2}h-1Z`;
			return d;
		})
	);

	let barW = $state(0);
	const yearMarks = $derived.by(() => {
		const seen = new Set<string>();
		const all: { i: number; y: string }[] = [];
		for (let i = 0; i < incidents.length; i++) {
			const y = incidents[i].date?.slice(0, 4);
			if (y && !seen.has(y)) {
				seen.add(y);
				all.push({ i, y });
			}
		}
		const minPx = 46;
		const rightPadPx = 32;
		const out: { i: number; y: string }[] = [];
		for (const v of all) {
			if (barW > 0) {
				const px = (v.i / N) * barW;
				if (barW - px < rightPadPx) continue;
				const prev = out[out.length - 1];
				if (!prev || px - (prev.i / N) * barW >= minPx) out.push(v);
			} else {
				const prev = out[out.length - 1];
				if (!prev || (v.i - prev.i) / N > 0.18) out.push(v);
			}
		}
		return out;
	});

	let col = $state<number | null>(null);
	let row = $state<FieldKey | null>(null);
	let box = $state<HTMLElement | null>(null);
	const pick = (e: PointerEvent) => {
		if (!box) return;
		const r = box.getBoundingClientRect();
		col = Math.max(0, Math.min(N - 1, Math.floor(((e.clientX - r.left) / r.width) * N)));
	};
	const onKey = (e: KeyboardEvent) => {
		if (e.key === 'ArrowRight') col = Math.min(N - 1, (col ?? -1) + 1);
		else if (e.key === 'ArrowLeft') col = Math.max(0, (col ?? N) - 1);
		else return;
		e.preventDefault();
	};
	const current = $derived(col == null ? null : incidents[col]);
	const missing = $derived(current ? COMPLETENESS_FIELDS.filter((f) => !f.known(current)) : []);
</script>

{#if incidents.length > 0}
	<div>
		<div class="flex flex-wrap items-baseline justify-between gap-3">
			<div>
				<h3 class="text-sm font-semibold text-foreground">{l.L('Completitud del registro por campo', 'Record completeness by field')}</h3>
				<p class="mt-1 max-w-2xl text-xs text-muted-foreground">
					{l.L(
						'Cada columna es un incidente (del más antiguo al más reciente); cada franja es un campo clave. Permite ver qué sabemos —y qué falta— en cada caso.',
						'Each column is one incident (oldest to newest); each band is one key field. Shows what is documented — and what is missing — per case.'
					)}
				</p>
			</div>
			<p class="tnum text-xs text-muted-foreground">
				<span class="text-lg font-bold text-foreground">{pct(overall)}</span> {l.L('de campos clave documentados', 'of key fields documented')}
			</p>
		</div>

		<div class="band mt-4 overflow-hidden rounded-lg">
			<div class="grid grid-cols-[6rem_minmax(0,1fr)_2.5rem] gap-x-3 px-4 py-5 sm:grid-cols-[8rem_minmax(0,1fr)_3rem] sm:gap-x-4 sm:px-6 sm:py-6">
				{#each COMPLETENESS_FIELDS as f, r (f.key)}
					<!-- svelte-ignore a11y_no_static_element_interactions -->
					<div
						class="flex h-6 items-center truncate text-xs transition-opacity sm:h-7 sm:text-[13px] {row === f.key ? 'font-semibold' : ''}"
						style="grid-column: 1; grid-row: {r + 1}; opacity: {row && row !== f.key ? 0.45 : 1}"
						onmouseenter={() => (row = f.key)}
						onmouseleave={() => (row = null)}
					>
						{l.L(f.es, f.en)}
					</div>
					<div
						class="tnum flex items-center justify-end text-xs font-semibold sm:text-sm {row === f.key ? 'accent' : ''}"
						style="grid-column: 3; grid-row: {r + 1}"
					>
						{pct(rowShare[r])}
					</div>
				{/each}

				<div
					bind:this={box}
					bind:clientWidth={barW}
					class="relative outline-none focus-visible:ring-2 focus-visible:ring-[var(--hero-accent)]"
					style="grid-column: 2; grid-row: 1 / span {COMPLETENESS_FIELDS.length}"
					role="slider"
					tabindex="0"
					aria-label={l.L('Incidente seleccionado', 'Selected incident')}
					aria-valuemin={1}
					aria-valuemax={N}
					aria-valuenow={(col ?? 0) + 1}
					aria-valuetext={current ? current.title : undefined}
					onpointermove={pick}
					onpointerdown={pick}
					onpointerleave={(e) => e.pointerType === 'mouse' && (col = null)}
					onkeydown={onKey}
					onblur={() => (col = null)}
				>
					<svg viewBox="0 0 {N} {COMPLETENESS_FIELDS.length * RH}" preserveAspectRatio="none" class="block h-full w-full" aria-hidden="true">
						{#each COMPLETENESS_FIELDS as f, r (f.key)}
							<rect x="0" y={r * RH + 1.5} width={N} height={RH - 3} class="gap-cell" />
							<path d={paths[r]} class="known {row === f.key ? 'lit' : ''}" opacity={row && row !== f.key ? 0.25 : 1} />
						{/each}
						{#if col != null}
							<rect x={col - 0.5} y="0" width={Math.max(1.5, N / 180)} height={COMPLETENESS_FIELDS.length * RH} class="cursor" />
						{/if}
					</svg>
				</div>

				<div class="relative mt-2.5 h-4" style="grid-column: 2; grid-row: {COMPLETENESS_FIELDS.length + 1}" aria-hidden="true">
					{#each yearMarks as y (y.i)}
						<span class="tick tnum absolute top-0 pl-1 text-[10px] font-semibold" style="left: {(y.i / N) * 100}%">{y.y}</span>
					{/each}
				</div>
			</div>
		</div>

		<div class="mt-3 min-h-11 border-b border-border pb-3 text-sm" aria-live="polite">
			{#if current}
				<p class="flex flex-wrap items-baseline gap-x-3 gap-y-1">
					<span class="tnum text-xs text-muted-foreground">{formatDate(current.date, l.lang) ?? l.t.recent.undated}</span>
					<a href={localizedPath(`/incidentes/${current.id}`, l.lang)} class="min-w-0 truncate font-semibold text-foreground hover:text-brand">{current.title}</a>
				</p>
				<p class="mt-0.5 text-xs text-muted-foreground">
					{#if missing.length}
						{l.L('Falta', 'Missing')}: {missing.map((f) => l.L(f.es, f.en).toLowerCase()).join(', ')}
					{:else}
						{l.L('Todos los campos clave documentados', 'All key fields documented')}
					{/if}
				</p>
			{:else if row}
				{@const f = COMPLETENESS_FIELDS.find((x) => x.key === row)}
				{@const k = COMPLETENESS_FIELDS.findIndex((x) => x.key === row)}
				<p class="text-xs">
					<span class="font-semibold text-foreground">{f ? l.L(f.es, f.en) : ''}</span>
					<span class="text-muted-foreground">· {l.L('conocido en', 'known for')} {l.fmt(Math.round(rowShare[k] * N))} {l.L('de', 'of')} {l.fmt(N)} {l.L('incidentes', 'incidents')}</span>
				</p>
			{:else}
				<p class="text-xs text-muted-foreground">
					{l.L('Pasa el cursor por la matriz para inspeccionar cada incidente, o usa las flechas del teclado.', 'Move across the matrix to inspect each incident, or use the arrow keys.')}
				</p>
			{/if}
		</div>
	</div>
{/if}

<style>
	.band {
		background: var(--foreground);
		color: var(--background);
	}
	.gap-cell {
		fill: color-mix(in oklch, var(--background) 8%, transparent);
	}
	.known {
		fill: color-mix(in oklch, var(--background) 82%, var(--foreground));
		transition: opacity 180ms ease-out;
	}
	.known.lit {
		fill: var(--hero-accent);
	}
	.cursor {
		fill: var(--hero-accent);
	}
	.accent {
		color: var(--hero-accent);
	}
	.tick {
		border-left: 1px solid color-mix(in oklch, var(--background) 35%, transparent);
		color: color-mix(in oklch, var(--background) 68%, transparent);
	}
</style>
