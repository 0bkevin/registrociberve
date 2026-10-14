<script lang="ts">
	/**
	 * Date-range control for the statistics charts, folded into a single quiet
	 * trigger so chart headers and the filter row carry one element, not six.
	 * The popover lists the presets as rows (check marks the active one) and
	 * tucks the custom from/to pair behind a hairline, per the dataviz spec.
	 */
	import { Popover } from 'bits-ui';
	import { CalendarRange, Check, ChevronDown } from '@lucide/svelte';
	import { cn } from '$lib/utils';
	import type { Lang } from '$lib/ui';

	type Props = {
		from?: string;
		to?: string;
		lang: Lang;
		onchange: (from: string, to: string) => void;
		class?: string;
	};

	let { from = '', to = '', lang, onchange, class: className = '' }: Props = $props();

	const es = $derived(lang === 'es');
	let open = $state(false);

	function iso(d: Date) {
		return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
	}
	function daysAgo(n: number) {
		const d = new Date();
		d.setDate(d.getDate() - n);
		return iso(d);
	}

	const presets = $derived([
		{ key: 'all', label: es ? 'Todo el registro' : 'All time', from: '', to: '' },
		{ key: '12m', label: es ? 'Últimos 12 meses' : 'Last 12 months', from: daysAgo(365), to: iso(new Date()) },
		{ key: '90d', label: es ? 'Últimos 90 días' : 'Last 90 days', from: daysAgo(90), to: iso(new Date()) },
		{ key: '30d', label: es ? 'Últimos 30 días' : 'Last 30 days', from: daysAgo(30), to: iso(new Date()) }
	]);
	const active = $derived(presets.find((p) => p.from === from && p.to === to) ?? null);

	const df = $derived(
		new Intl.DateTimeFormat(es ? 'es-VE' : 'en-US', { day: 'numeric', month: 'short', year: 'numeric' })
	);
	const short = $derived((s: string) => (s ? df.format(new Date(`${s}T00:00:00`)) : ''));
	// Trigger label: the preset's name, or the custom bounds spelled out.
	const triggerLabel = $derived.by(() => {
		if (active) return active.label;
		if (from && to) return `${short(from)} – ${short(to)}`;
		if (from) return `${es ? 'Desde' : 'From'} ${short(from)}`;
		if (to) return `${es ? 'Hasta' : 'Until'} ${short(to)}`;
		return es ? 'Todo el registro' : 'All time';
	});

	function pick(f: string, t: string, close = false) {
		onchange(f, t);
		if (close) open = false;
	}
</script>

<Popover.Root bind:open>
	<Popover.Trigger
		class={cn(
			'inline-flex h-8 items-center gap-2 rounded-md border border-border px-2.5 text-xs font-medium text-muted-foreground transition-colors outline-none hover:bg-accent hover:text-accent-foreground focus-visible:ring-2 focus-visible:ring-ring/50',
			(from || to) && 'text-foreground',
			className
		)}
		aria-label={es ? 'Rango de fechas' : 'Date range'}
	>
		<CalendarRange class="size-3.5 shrink-0" />
		<span class="truncate">{triggerLabel}</span>
		<ChevronDown class={cn('size-3 shrink-0 transition-transform', open && 'rotate-180')} />
	</Popover.Trigger>
	<Popover.Portal>
		<Popover.Content
			sideOffset={6}
			align="start"
			class="z-[60] w-60 rounded-lg border border-border bg-popover p-1 text-popover-foreground shadow-lg"
		>
			{#each presets as p (p.key)}
				<button
					type="button"
					class="flex w-full items-center gap-2 rounded-md px-2.5 py-1.5 text-left text-[13px] transition-colors hover:bg-accent hover:text-accent-foreground"
					onclick={() => pick(p.from, p.to, true)}
				>
					<Check class={cn('size-4 shrink-0', active?.key === p.key ? 'text-brand' : 'opacity-0')} />
					<span class={active?.key === p.key ? 'font-semibold text-foreground' : ''}>{p.label}</span>
				</button>
			{/each}
			<div class="mt-1 border-t border-border px-2.5 pt-2.5 pb-1.5">
				<p class="mb-2 text-[11px] font-semibold tracking-[0.1em] text-muted-foreground uppercase">
					{es ? 'Personalizado' : 'Custom'}
				</p>
				<div class="grid grid-cols-[auto_1fr] items-center gap-x-2 gap-y-1.5 text-xs text-muted-foreground">
					<span>{es ? 'Desde' : 'From'}</span>
					<input
						type="date"
						aria-label={es ? 'Fecha inicial' : 'Start date'}
						{lang}
						class="tnum h-7 min-w-0 rounded-md border border-input bg-transparent px-1.5 text-xs text-foreground focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none"
						value={from}
						max={to || undefined}
						onchange={(e) => pick(e.currentTarget.value, to)}
					/>
					<span>{es ? 'Hasta' : 'To'}</span>
					<input
						type="date"
						aria-label={es ? 'Fecha final' : 'End date'}
						{lang}
						class="tnum h-7 min-w-0 rounded-md border border-input bg-transparent px-1.5 text-xs text-foreground focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none"
						value={to}
						min={from || undefined}
						onchange={(e) => pick(from, e.currentTarget.value)}
					/>
				</div>
			</div>
		</Popover.Content>
	</Popover.Portal>
</Popover.Root>
