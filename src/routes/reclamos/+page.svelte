<script lang="ts">
	import { getContext } from 'svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { registryCopy, registryReasonLabel } from '$lib/registry';
	import { formatDate } from '$lib/i18n';
	import { buildSeoTitle, localizedPath, localeFor } from '$lib/seo';
	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();
	const ui = getContext<UIState>(UI_CONTEXT);
	const t = $derived(registryCopy(ui.lang));
	function pageHref(page: number) {
		return `/reclamos?${new URLSearchParams({ ...data.filters, page: String(page), lang: ui.lang })}`;
	}
</script>

<SeoHead title={buildSeoTitle(t.title)} description={t.intro} canonicalPath="/reclamos" locale={localeFor(ui.lang)} robots="noindex, follow" />

<main class="mx-auto max-w-5xl px-5 py-12 sm:px-6 sm:py-20">
	<a class="text-sm font-medium text-brand underline-offset-4 hover:underline focus-visible:underline" href={localizedPath('/incidentes', ui.lang)}>{t.back}</a>
	<h1 class="mt-5 text-3xl font-bold tracking-tight sm:text-4xl">{t.title}</h1>
	<p class="mt-4 max-w-prose text-base leading-relaxed text-muted-foreground">{t.intro}</p>
	<form method="GET" class="mt-8 flex flex-wrap items-end gap-3">
		<input type="hidden" name="lang" value={ui.lang} />
		<div class="min-w-0 flex-1 text-sm font-medium">
			<label for="claims-search">{t.search}</label>
			<input id="claims-search" name="search" value={data.filters.search} maxlength="120" type="search" class="mt-1 block h-11 w-full min-w-48 rounded-md border border-border bg-background px-3 outline-none focus-visible:ring-2 focus-visible:ring-ring" />
		</div>
		<div class="text-sm font-medium">
			<label for="claims-status">{t.filter}</label>
			<select id="claims-status" name="status" value={data.filters.status} class="mt-1 block h-11 max-w-full rounded-md border border-border bg-background px-3 outline-none focus-visible:ring-2 focus-visible:ring-ring">
				<option value="all">{t.all}</option>
				<option value="pending_verification">{t.pending_verification}</option>
				<option value="excluded">{t.excluded}</option>
			</select>
		</div>
		<button type="submit" class="h-11 rounded-md bg-primary px-4 text-sm font-medium text-primary-foreground hover:opacity-90 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring">{t.apply}</button>
	</form>
	<p class="mt-6 text-sm text-muted-foreground">{t.count(data.total)}</p>
	<ul class="mt-3 divide-y divide-border border-y border-border">
		{#each data.records as record (record.id)}
			<li class="py-6">
				<div class="flex flex-wrap items-center gap-2 text-xs text-muted-foreground">
					<span class="rounded-md border border-border bg-muted px-2 py-1 font-semibold text-foreground">{t[record.registry_status]}</span>
					{#if record.date}<time datetime={record.date}>{formatDate(record.date, ui.lang)}</time>{/if}
					<span>{record.evidence_count} {ui.lang === 'es' ? 'fuentes conservadas' : 'preserved sources'}</span>
				</div>
				<h2 class="mt-3 text-lg font-semibold leading-snug"><a class="underline-offset-4 hover:underline focus-visible:underline" href={localizedPath(`/incidentes/${encodeURIComponent(record.id)}`, ui.lang)}>{record.title}</a></h2>
				<p class="mt-2 text-sm font-medium">{registryReasonLabel(record.registry_reason_code, ui.lang)}</p>
				{#if record.registry_reason}<p class="mt-1 max-w-prose text-sm leading-relaxed text-muted-foreground">{record.registry_reason}</p>{/if}
			</li>
		{:else}
			<li class="py-8 text-muted-foreground">{t.empty}</li>
		{/each}
	</ul>
	{#if data.totalPages > 1}
		<nav class="mt-6 flex items-center justify-between gap-3 text-sm" aria-label={ui.lang === 'es' ? 'Paginación' : 'Pagination'}>
			{#if data.page > 1}<a class="text-brand underline" href={pageHref(data.page - 1)}>{t.previous}</a>{:else}<span></span>{/if}
			<span>{t.page(data.page, data.totalPages)}</span>
			{#if data.page < data.totalPages}<a class="text-brand underline" href={pageHref(data.page + 1)}>{t.next}</a>{:else}<span></span>{/if}
		</nav>
	{/if}
</main>
