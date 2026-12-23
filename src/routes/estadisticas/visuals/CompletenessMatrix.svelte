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
	import FigureHead from '../FigureHead.svelte';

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
		<FigureHead
			title={l.L('Qué se sabe de cada caso', 'What is known about each case')}
			note={l.L(
				'Cada columna es un incidente, del más antiguo al más reciente; cada franja, un dato clave. Los huecos son lo que ninguna fuente ha documentado.',
				'Each column is one incident, oldest to newest; each band, one key field. The gaps are what no source has documented.'
			)}
		>
			<p class="tnum mt-2 text-[13px] text-muted-foreground"><span class="font-semibold text-foreground">{pct(overall)}</span> {l.L('de los datos clave están documentados', 'of key fields are documented')}</p>
		</FigureHead>

		<div class="wine-field relative mt-5 overflow-hidden rounded-[14px]">
			<div class="grid grid-cols-[6rem_minmax(0,1fr)_2.5rem] gap-x-3 px-4 py-5 sm:grid-cols-[8rem_minmax(0,1fr)_3rem] sm:gap-x-4 sm:px-6 sm:py-6">
				{#each COMPLETENESS_FIELDS as f, r (f.key)}
					<!-- svelte-ignore a11y_no_static_element_interactions -->
					<div
						class="flex h-6 items-center truncate text-xs font-medium transition-opacity sm:h-7 sm:text-[13px]"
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
					<svg viewBox="0 0 {N} {COMPLETENESS_FIELDS.length * RH}" preserveAspectRatio="none" class="absolute inset-0 h-full w-full" aria-hidden="true">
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
						<span class="tick tnum absolute top-0 pl-1 text-xs font-medium" style="left: {(y.i / N) * 100}%">{y.y}</span>
					{/each}
				</div>
			</div>
		</div>

		<div class="mt-3 min-h-[6.75rem] text-sm sm:min-h-[4.25rem]" aria-live="polite">
			{#if current}
				<p class="flex flex-wrap items-baseline gap-x-3 gap-y-1">
					<span class="tnum text-xs text-muted-foreground">{formatDate(current.date, l.lang) ?? l.t.recent.undated}</span>
					<a href={localizedPath(`/incidentes/${current.id}`, l.lang)} class="min-w-0 truncate font-semibold text-foreground hover:text-brand">{current.title}</a>
				</p>
				<p class="mt-0.5 line-clamp-3 text-[13px] text-muted-foreground sm:line-clamp-2">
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
				<p class="text-[13px] text-muted-foreground">
					{l.L('Señala una columna para ver el incidente, o recórrelas con las flechas del teclado.', 'Point at a column to see the incident, or move across them with the arrow keys.')}
				</p>
			{/if}
		</div>
	</div>
{/if}

<style>
	.gap-cell {
		fill: oklch(1 0 0 / 0.08);
	}
	.known {
		fill: color-mix(in oklch, var(--hero-foreground) 88%, var(--hero));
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
		border-left: 1px solid var(--border);
		color: var(--muted-foreground);
	}
</style>
