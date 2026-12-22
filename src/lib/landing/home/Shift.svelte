<script lang="ts">
	/**
	 * The turn since 2024: every incident as a dot on a monthly axis, hacktivists
	 * stacked upwards and criminal actors downwards. The space each group leaves
	 * empty holds the sentence about the other one. Phones bin by quarter.
	 */
	import { actorTypeLabel, monthLabel } from '$lib/i18n';
	import { localizedPath } from '$lib/seo';
	import type { LandingData } from '$lib/landing/types';
	import { OTHER, UNKNOWN, enter, flowNameOf, monthIndex, pct, ymd } from '$lib/landing/helpers';
	import { useLocale } from '$lib/landing/locale.svelte';
	import Section from './Section.svelte';

	let { data }: { data: LandingData } = $props();
	const l = useLocale();

	const FROM = 2024 * 12;
	const items = $derived(data.incidents);
	const share = (n: number, of: number) => pct(n / Math.max(1, of));

	const in2024 = $derived(items.filter((i) => ymd(i.date)?.[0] === 2024));
	const after = $derived(items.filter((i) => (ymd(i.date)?.[0] ?? 0) >= 2025));
	const total = $derived(items.length || 1);
	const since2024 = $derived(in2024.length + after.length);
	const h24 = $derived(in2024.filter((i) => i.actor_type === 'hacktivist').length);
	const c24 = $derived(in2024.filter((i) => i.actor_type === 'criminal').length);
	const avail24 = $derived(in2024.filter((i) => i.category === 'availability').length);
	const hAfter = $derived(after.filter((i) => i.actor_type === 'hacktivist').length);
	const cAfter = $derived(after.filter((i) => i.actor_type === 'criminal').length);
	const leaks = $derived(after.filter((i) => i.category === 'information_content_security').length);
	const malware = $derived(after.filter((i) => i.category === 'malicious_code').length);

	const text = $derived({
		t24: l.L('2024 · Oleada hacktivista', '2024 · Hacktivist wave'),
		l24: l.L('actores hacktivistas', 'hacktivist actors'),
		t26: l.L('2025–2026 · Giro al cibercrimen', '2025–2026 · Shift to cybercrime'),
		l26: l.L('actores criminales con fin financiero', 'financially motivated criminal actors')
	});

	let W = $state(890);
	const phone = $derived(W < 560);
	const step = $derived(phone ? 3 : 1);
	const per = $derived(phone ? 5 : 3);

	type Bin = { start: number; up: number; down: number; rest: number };
	const bins = $derived.by<Bin[]>(() => {
		const end = Math.max(FROM, ...items.map((i) => monthIndex(i.date) ?? 0));
		const out = Array.from({ length: Math.floor((end - FROM) / step) + 1 }, (_, k) => ({ start: FROM + k * step, up: 0, down: 0, rest: 0 }));
		for (const it of items) {
			const m = monthIndex(it.date);
			if (m == null || m < FROM) continue;
			const b = out[Math.floor((m - FROM) / step)];
			if (it.actor_type === 'hacktivist') b.up++;
			else if (it.actor_type === 'criminal') b.down++;
			else b.rest++;
		}
		return out;
	});

	const colW = $derived(W / bins.length);
	const p = $derived((colW * 0.92) / per);
	const upH = $derived(Math.max(phone ? 176 : 250, Math.ceil(Math.max(...bins.map((b) => b.up)) / per) * p + 22));
	const downH = $derived(Math.ceil(Math.max(...bins.map((b) => b.down + b.rest)) / per) * p + 6);
	const AXIS = 34;
	const H = $derived(upH + AXIS + downH);
	const at = (k: number) => ({ x: ((k % per) + 0.5) * p, row: (Math.floor(k / per) + 0.5) * p });
	const peak = $derived(bins.reduce((a, b, i) => (b.up > bins[a].up ? i : a), 0));
	const splitAt = $derived((Math.ceil(12 / step) / bins.length) * 100);

	const binName = (b: Bin) => {
		const name = (m: number) => monthLabel(Math.floor(m / 12), (m % 12) + 1, l.lang);
		return step === 1 ? name(b.start) : `${name(b.start)} – ${name(b.start + step - 1)}`;
	};

	let hot = $state<number | null>(null);
	function point(e: PointerEvent & { currentTarget: HTMLElement }) {
		const r = e.currentTarget.getBoundingClientRect();
		const i = Math.floor(((e.clientX - r.left) / r.width) * bins.length);
		hot = i >= 0 && i < bins.length ? i : null;
	}
	const hotBin = $derived(hot == null ? null : bins[hot]);
</script>

<Section
	wine
	title={l.L('Qué está cambiando y qué está en juego', 'What is shifting and what is at stake')}
	lead={l.L(
		`${pct(since2024 / total)} de toda la historia del registro (${l.fmt(since2024)} de ${l.fmt(items.length)} casos) ocurrió desde 2024 — y el tipo de amenaza dio un giro completo.`,
		`${pct(since2024 / total)} of the entire registry (${l.fmt(since2024)} of ${l.fmt(items.length)} cases) occurred since 2024 — and the threat profile shifted sharply.`
	)}
	link={{ href: localizedPath('/estadisticas', l.lang), text: l.L('Ver estadísticas completas', 'Full statistics') }}
>
	<ul class="mt-12 flex flex-wrap items-center gap-x-6 gap-y-2 text-[13px] font-medium text-foreground sm:mt-14">
		<li class="flex items-center gap-2"><span class="key up"></span>{actorTypeLabel('hacktivist', l.lang)}</li>
		<li class="flex items-center gap-2"><span class="key down"></span>{actorTypeLabel('criminal', l.lang)}</li>
		<li class="flex items-center gap-2"><span class="key rest"></span>{flowNameOf('actor', OTHER, l.lang)} · {flowNameOf('actor', UNKNOWN, l.lang)}</li>
	</ul>

	<div
		class="plot relative mt-6"
		role="img"
		aria-label="{text.t24}: {share(h24, in2024.length)} {text.l24}. {text.t26}: {share(cAfter, after.length)} {text.l26}."
		bind:clientWidth={W}
		onpointermove={point}
		onpointerdown={point}
		onpointerleave={(e) => {
			if (e.pointerType === 'mouse') hot = null;
		}}
		{@attach enter()}
	>
		<div class="claim early" style="width: {(peak / bins.length) * 100}%; height: {upH - 14}px" aria-hidden="true">
			<p class="mid text-foreground">{share(h24, in2024.length)}</p>
			<p class="text-[15px] leading-snug font-semibold text-foreground">{text.l24}</p>
		</div>
		<div class="claim after" style="left: {splitAt}%; height: {upH - 14}px" aria-hidden="true">
			<p class="big text-brand">{share(cAfter, after.length)}</p>
			<p class="text-[15px] leading-snug font-semibold text-foreground sm:text-xl">{text.l26}</p>
		</div>

		<svg width={W} height={H} viewBox="0 0 {W} {H}" class="block max-w-full" aria-hidden="true">
			{#each bins as b, i (b.start)}
				<g class="col" class:dim={hot != null && hot !== i} transform="translate({i * colW + (colW - per * p) / 2} 0)">
					<g class="up" style="--d: {i * 22}ms">
						{#each { length: b.up } as _, k (k)}
							{@const c = at(k)}
							<circle cx={c.x} cy={upH - c.row} r={p * 0.38} />
						{/each}
					</g>
					<g class="down" style="--d: {i * 22}ms">
						{#each { length: b.down + b.rest } as _, k (k)}
							{@const c = at(k)}
							<circle cx={c.x} cy={upH + AXIS + c.row} r={k < b.down ? p * 0.38 : p * 0.3} class:rest={k >= b.down} />
						{/each}
					</g>
				</g>
				{#if b.start % 12 === 0}
					<line x1={i * colW} x2={i * colW} y1={upH + 7} y2={upH + AXIS - 7} stroke="var(--border)" />
					<text x={i * colW + 7} y={upH + AXIS / 2 + 4.5} class="tick tnum">{b.start / 12}</text>
				{/if}
			{/each}
		</svg>
		{#if hotBin}
			<p class="tip tnum" style="left: clamp(6.5rem, {((hot! + 0.5) / bins.length) * 100}%, calc(100% - 6.5rem)); top: {upH + AXIS / 2}px">
				<span class="font-semibold">{binName(hotBin)}</span>
				<span>{l.fmt(hotBin.up)} ↑ · {l.fmt(hotBin.down)} ↓{hotBin.rest ? ` · ${l.fmt(hotBin.rest)} ○` : ''}</span>
			</p>
		{:else}
			<p class="note tnum" style="left: {((peak + 0.5) / bins.length) * 100}%; top: {upH - Math.ceil(bins[peak].up / per) * p - 20}px">{W < 720 ? '' : `${binName(bins[peak])} · `}{l.fmt(bins[peak].up)}</p>
		{/if}
	</div>

	<div class="mt-10 grid gap-x-12 gap-y-9 md:grid-cols-2">
		<div class="border-t border-foreground/45 pt-4">
			<p class="flex items-baseline justify-between gap-4 text-[15px] font-semibold text-foreground">
				{text.t24}
				<span class="tnum shrink-0 text-sm font-normal text-muted-foreground">{l.fmt(in2024.length)} {l.L('casos', 'cases')}</span>
			</p>
			<p class="phone mt-4 items-end gap-3">
				<span class="mid text-foreground">{share(h24, in2024.length)}</span>
				<span class="text-[15px] leading-tight font-semibold text-foreground">{text.l24}</span>
			</p>
			<p class="mt-3 text-sm leading-relaxed text-pretty text-muted-foreground">
				{l.L(
					`Predominaron las caídas de servicio y bloqueos (${l.fmt(avail24)} casos de disponibilidad) con motivación política, frente a solo ${l.fmt(c24)} atribuidos a actores criminales.`,
					`Service outages and disruptions led (${l.fmt(avail24)} availability cases) with political motivation, versus just ${l.fmt(c24)} attributed to criminal actors.`
				)}
			</p>
		</div>
		<div class="border-t border-brand pt-4">
			<p class="flex items-baseline justify-between gap-4 text-[15px] font-semibold text-brand">
				{text.t26}
				<span class="tnum shrink-0 text-sm font-normal text-muted-foreground">{l.fmt(after.length)} {l.L('casos', 'cases')}</span>
			</p>
			<p class="mt-3 text-sm leading-relaxed text-pretty text-muted-foreground">
				{l.L(
					`${share(leaks + malware, after.length)} son filtraciones de datos (${l.fmt(leaks)}) o secuestro/código malicioso (${l.fmt(malware)}), frente a solo ${l.fmt(hAfter)} casos hacktivistas.`,
					`${share(leaks + malware, after.length)} are data leaks (${l.fmt(leaks)}) or ransomware/malicious code (${l.fmt(malware)}), versus only ${l.fmt(hAfter)} hacktivist cases.`
				)}
			</p>
		</div>
	</div>
</Section>

<style>
	.plot {
		touch-action: pan-y;
	}
	.key {
		width: 9px;
		height: 9px;
		border-radius: 50%;
	}
	.key.up {
		background: var(--hero-foreground);
	}
	.key.down {
		background: var(--hero-accent);
	}
	.key.rest {
		border: 1.5px solid var(--hero-muted);
	}
	.up {
		fill: var(--hero-foreground);
	}
	.down {
		fill: var(--hero-accent);
	}
	.rest {
		fill: none;
		stroke: var(--hero-muted);
		stroke-width: 1;
	}
	.col {
		transition: opacity 150ms ease;
	}
	.dim {
		opacity: 0.32;
	}
	.up,
	.down {
		transition:
			opacity 320ms var(--ease-out) var(--d),
			transform 620ms var(--ease-out) var(--d);
	}
	:global([data-enter='wait']) :is(.up, .down) {
		opacity: 0;
	}
	:global([data-enter='wait']) .up {
		transform: translateY(26px);
	}
	:global([data-enter='wait']) .down {
		transform: translateY(-26px);
	}
	.tick {
		fill: var(--hero-muted);
		font-size: 12px;
		font-weight: 600;
	}
	.tip,
	.note {
		position: absolute;
		transform: translate(-50%, -50%);
		pointer-events: none;
		white-space: nowrap;
	}
	.tip {
		display: flex;
		gap: 0.6rem;
		border-radius: 999px;
		background: var(--hero-foreground);
		padding: 0.35rem 0.8rem;
		color: var(--hero);
		font-size: 12px;
	}
	.note {
		transform: translateX(-50%);
		color: var(--hero-foreground);
		font-size: 12px;
		font-weight: 600;
	}
	.big {
		font-size: clamp(4rem, 14vw, 10.5rem);
		font-weight: 700;
		line-height: 0.8;
		letter-spacing: -0.065em;
		font-variant-numeric: lining-nums tabular-nums;
	}
	.after {
		position: absolute;
		top: 0;
		right: 0;
		display: flex;
		flex-direction: column;
		justify-content: center;
		gap: 1.4rem;
		padding-left: clamp(1rem, 3vw, 2.5rem);
		pointer-events: none;
	}
	.early {
		display: none;
	}
	.phone {
		display: flex;
	}
	@media (min-width: 640px) {
		.phone {
			display: none;
		}
		.early {
			position: absolute;
			top: 0;
			left: 0;
			display: flex;
			flex-direction: column;
			justify-content: center;
			gap: 1rem;
			padding-right: 0.75rem;
			padding-bottom: 1.5rem;
			pointer-events: none;
		}
	}
	.mid {
		font-size: clamp(3rem, 5.4vw, 5rem);
		font-weight: 700;
		line-height: 0.8;
		letter-spacing: -0.06em;
		font-variant-numeric: lining-nums tabular-nums;
	}
	@media (prefers-reduced-motion: reduce) {
		:global([data-enter='wait']) :is(.up, .down) {
			transform: none;
		}
	}
</style>
