<script lang="ts">
	import { getContext } from 'svelte';
	import { ArrowRight, Search } from '@lucide/svelte';

	import { Button } from '$lib/components/ui/button/index.js';
	import EmptyState from '$lib/components/registry/EmptyState.svelte';
	import PageHeader from '$lib/components/registry/PageHeader.svelte';
	import { textLink, ymd as parts } from '$lib/landing/helpers';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { registryCopy, registryReasonLabel } from '$lib/registry';
	import { copy } from '$lib/i18n';
	import { buildSeoTitle, localizedPath, localeFor } from '$lib/seo';
	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();
	const ui = getContext<UIState>(UI_CONTEXT);
	const t = $derived(registryCopy(ui.lang));
	const href = (change: Partial<Record<'status' | 'page', string>>) =>
		`/reclamos?${new URLSearchParams({ ...data.filters, ...change, lang: ui.lang })}`;
	const monthName = $derived(new Intl.DateTimeFormat(ui.lang === 'es' ? 'es-VE' : 'en-US', { month: 'short', timeZone: 'UTC' }));
	const statuses = $derived([
		{ key: 'all', label: t.all },
		{ key: 'pending_verification', label: t.pending_verification },
		{ key: 'excluded', label: t.excluded }
	]);
</script>

<SeoHead title={buildSeoTitle(t.title)} description={t.intro} canonicalPath="/reclamos" locale={localeFor(ui.lang)} robots="noindex, follow" />

<main class="bg-background pb-24 text-foreground">
	<PageHeader title={t.title} lead={t.intro}>
		<a class="{textLink} mt-3" href={localizedPath('/incidentes', ui.lang)}>
			{t.back}
			<ArrowRight class="size-4 transition-transform duration-150 group-hover:translate-x-0.5" aria-hidden="true" />
		</a>

		<form method="GET" class="mt-7 flex gap-2">
			<input type="hidden" name="lang" value={ui.lang} />
			<input type="hidden" name="status" value={data.filters.status} />
			<div class="relative min-w-0 flex-1">
				<Search class="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground" aria-hidden="true" />
				<input
					name="search"
					value={data.filters.search}
					maxlength="120"
					type="search"
					enterkeyhint="search"
					placeholder={t.search}
					aria-label={t.search}
					class="h-9 w-full rounded-lg border border-input bg-card pr-3 pl-9 text-base outline-none transition-[border-color,box-shadow] duration-150 placeholder:text-muted-foreground hover:border-muted-foreground/40 focus-visible:border-ring focus-visible:ring-2 focus-visible:ring-ring/30 sm:text-sm"
				/>
			</div>
			<Button type="submit" class="tap rounded-lg bg-clip-border px-4">{ui.lang === 'es' ? 'Buscar' : 'Search'}</Button>
		</form>
		<nav class="mt-3 -mx-5 flex gap-1 overflow-x-auto px-5 [scrollbar-width:none] sm:mx-0 sm:flex-wrap sm:gap-1.5 sm:px-0" aria-label={t.filter}>
			{#each statuses as option (option.key)}
				<a
					href={href({ status: option.key, page: '1' })}
					aria-current={data.filters.status === option.key ? 'true' : undefined}
					class={['tap inline-flex h-9 shrink-0 items-center rounded-full px-3.5 text-sm font-semibold outline-none transition-colors duration-150 focus-visible:ring-2 focus-visible:ring-ring', data.filters.status === option.key ? 'bg-foreground text-background' : 'text-muted-foreground hover:bg-muted hover:text-foreground']}
				>{option.label}</a>
			{/each}
		</nav>
	</PageHeader>

	<section class="mx-auto max-w-6xl px-5 pt-10 sm:px-6">
		<p class="tnum text-lg font-bold tracking-[-0.02em]" aria-live="polite">{t.count(data.total)}</p>
		{#if data.records.length}
			<ul class="mt-2 grid sm:mt-4 sm:gap-3.5">
				{#each data.records as record (record.id)}
					<li>
						<!-- Never the registry's ink: these records are outside it. -->
						<a href={localizedPath(`/incidentes/${encodeURIComponent(record.id)}`, ui.lang)} class="claim" data-status={record.registry_status}>
							<span class="cover">
								{#if parts(record.date)}
									{@const [y, m, d] = parts(record.date) ?? [0, 1, 1]}
									<time class="tnum" datetime={record.date?.slice(0, 10)}>
										<span class="day figure-num">{d}</span>
										<span class="month">{monthName.format(new Date(Date.UTC(y, m - 1, 1))).replace('.', '')} {y}</span>
									</time>
								{:else}
									<span class="month">{copy(ui.lang).recent.undated}</span>
								{/if}
							</span>
							<span class="body">
								<span class="status flex flex-wrap items-center justify-between gap-x-3 text-[13px]">
									<span class="sm:font-semibold">{t[record.registry_status]}</span>
									<span class="tnum text-muted-foreground max-sm:hidden">{t.sources(record.evidence_count)}</span>
								</span>
								<h2 class="title">{record.title}</h2>
								<span class="mt-1 block text-[13px] leading-snug max-sm:text-muted-foreground sm:mt-3 sm:text-sm sm:font-semibold">{registryReasonLabel(record.registry_reason_code, ui.lang)}</span>
								{#if record.registry_reason}<span class="reason">{record.registry_reason}</span>{/if}
							</span>
						</a>
					</li>
				{/each}
			</ul>
		{:else}
			<div class="mt-8">
				<EmptyState title={t.empty}>
					<Button href={localizedPath('/reclamos', ui.lang)} variant="outline" class="tap px-3.5">{ui.lang === 'es' ? 'Quitar filtros' : 'Clear filters'}</Button>
				</EmptyState>
			</div>
		{/if}
		{#if data.totalPages > 1}
			<nav class="mt-10 flex items-center justify-between gap-3 text-sm" aria-label={ui.lang === 'es' ? 'Paginación' : 'Pagination'}>
				{#if data.page > 1}<Button href={href({ page: String(data.page - 1) })} variant="ghost" class="tap px-3.5">{t.previous}</Button>{:else}<span></span>{/if}
				<span class="tnum text-muted-foreground">{t.page(data.page, data.totalPages)}</span>
				{#if data.page < data.totalPages}<Button href={href({ page: String(data.page + 1) })} variant="ghost" class="tap px-3.5">{t.next}</Button>{:else}<span></span>{/if}
			</nav>
		{/if}
	</section>
</main>

<style>
	.claim {
		display: grid;
		grid-template-columns: 4.25rem minmax(0, 1fr);
		overflow: hidden;
		border: 1px solid var(--border);
		border-radius: 12px;
		background: var(--card);
		outline: none;
		transition: border-color 180ms ease;
	}
	.claim[data-status='pending_verification'] {
		border: 1px dashed color-mix(in oklch, var(--muted-foreground) 60%, transparent);
	}
	.cover {
		padding: 0.7rem 0.4rem;
		text-align: center;
		background: color-mix(in oklch, var(--foreground) 4%, var(--card));
	}
	[data-status='excluded'] .cover {
		background: repeating-linear-gradient(135deg, color-mix(in oklch, var(--foreground) 7%, var(--card)) 0 6px, var(--card) 6px 12px);
	}
	.day,
	.month {
		display: block;
	}
	.day {
		font-size: 1.5rem;
		font-weight: 750;
		letter-spacing: -0.05em;
	}
	.month {
		margin-top: 0.15rem;
		font-size: 11px;
		font-weight: 600;
		color: var(--muted-foreground);
	}
	.body {
		min-width: 0;
		padding: 0.65rem 0.75rem 0.7rem;
	}
	/* On a phone the reason's name is enough; its explanation is in the record. */
	.reason {
		display: none;
		overflow: hidden;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 4;
		line-clamp: 4;
		margin-top: 0.15rem;
		max-width: 76ch;
		font-size: 14px;
		line-height: 1.6;
		text-wrap: pretty;
		color: var(--muted-foreground);
	}
	.title {
		display: -webkit-box;
		overflow: hidden;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 3;
		line-clamp: 3;
		margin-top: 0.3rem;
		max-width: 52ch;
		font-size: 15px;
		font-weight: 650;
		line-height: 1.28;
		letter-spacing: -0.024em;
		text-wrap: pretty;
		overflow-wrap: anywhere;
	}
	/* On a phone, a plain row like the registry's, without its motif. */
	@media (max-width: 639px) {
		.claim,
		.claim[data-status='pending_verification'] {
			grid-template-columns: minmax(0, 1fr);
			border: 0;
			border-radius: 8px;
			padding-block: 0.8rem;
			background: none;
		}
		.cover,
		[data-status='excluded'] .cover {
			grid-area: 1 / 1;
			justify-self: start;
			padding: 0;
			background: none;
		}
		time {
			display: flex;
			gap: 0.25rem;
		}
		.day,
		.month {
			margin: 0;
			font-size: 13px;
			font-weight: 500;
			line-height: 1.5;
			letter-spacing: 0;
			color: var(--muted-foreground);
		}
		.body {
			grid-area: 1 / 1;
			padding: 0;
		}
		.status {
			justify-content: flex-end;
		}
		.title {
			display: block;
			margin-top: 0.15rem;
			font-size: 1rem;
			line-height: 1.35;
			letter-spacing: -0.015em;
		}
	}
	.claim:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	@media (hover: hover) and (pointer: fine) {
		.claim:hover {
			border-color: var(--foreground);
		}
		.claim:hover .title {
			text-decoration: underline;
			text-decoration-thickness: 1px;
			text-underline-offset: 4px;
		}
	}
	@media (min-width: 640px) {
		.claim {
			grid-template-columns: 9.5rem minmax(0, 1fr);
			border-radius: 14px;
		}
		.cover {
			padding: 1.15rem;
			text-align: left;
		}
		.title {
			display: block;
			margin-top: 0.6rem;
			font-size: 1.1875rem;
		}
		.reason {
			display: -webkit-box;
		}
		.day {
			font-size: 2.4rem;
		}
		.month {
			margin-top: 0.4rem;
			font-size: 13px;
		}
		.body {
			padding: 1.15rem 1.4rem 1.3rem;
		}
	}
</style>
