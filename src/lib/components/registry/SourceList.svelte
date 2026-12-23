<script lang="ts" module>
	export type RecordSource = {
		id: string;
		url: string | null;
		title: string | null;
		publisher_site: string | null;
		archived_url: string | null;
		published_at: string | null;
		published_at_raw: string | null;
		source_type: string | null;
		evidence_role: string | null;
		evidence_origin: string | null;
		certainty: string | null;
		supported_claims: string[];
		uncertainty_explanation: string | null;
		relevance_explanation: string | null;
	};

	/** Strongest first: who can know, who checked, who claims, who repeats. */
	const ORIGINS = ['victim_or_authority', 'independent', 'actor', 'relay', 'context', 'unknown'];
	const originOf = (source: RecordSource) => (source.evidence_origin && ORIGINS.includes(source.evidence_origin) ? source.evidence_origin : 'unknown');

	/** The order the record numbers and cites its sources in. */
	export const byOrigin = (sources: RecordSource[]) =>
		sources.toSorted((a, b) => ORIGINS.indexOf(originOf(a)) - ORIGINS.indexOf(originOf(b)));
</script>

<script lang="ts">
	/**
	 * The sources of a record under the origin of their evidence, marked like in
	 * the header: solid when the victim, an authority or an independent check
	 * speaks, outlined otherwise. The number is the one the rest of the record
	 * cites. Each row opens on what the source supports and how far it goes; the
	 * arrow beside it leaves for the source itself.
	 */
	import { onMount, tick } from 'svelte';
	import { ArrowUpRight, ChevronDown } from '@lucide/svelte';

	import { Button } from '$lib/components/ui/button/index.js';
	import { confidenceLabel, evidenceOriginLabel, evidenceRoleLabel, formatDate, sourceTypeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { safeExternalUrl } from '$lib/security/url';

	/** Already in `byOrigin` order. */
	let { sources }: { sources: RecordSource[] } = $props();
	const l = useLocale();

	// Long lists open folded. A citation can point into the folded part, so
	// following one unfolds the list and brings its source into view.
	const FOLD = 7;
	let all = $state(false);
	let cited = $state('');
	const shown = $derived(all || sources.length <= FOLD + 1 ? sources : sources.slice(0, FOLD));
	const groups = $derived(
		ORIGINS.map((origin) => ({
			origin,
			total: sources.filter((source) => originOf(source) === origin).length,
			items: shown.map((source, i) => ({ source, n: i + 1 })).filter(({ source }) => originOf(source) === origin)
		})).filter(({ items }) => items.length > 0)
	);
	async function follow() {
		cited = location.hash.startsWith('#source-') ? decodeURIComponent(location.hash.slice(8)) : '';
		if (!sources.some((source) => source.id === cited)) return;
		all ||= !shown.some((source) => source.id === cited);
		await tick();
		document.getElementById(`source-${cited}`)?.scrollIntoView();
	}
	onMount(follow);

	const hostOf = (href: string | undefined) => (href ? new URL(href).hostname.replace(/^(www|m|mobile)\./, '') : null);
</script>

<svelte:window onhashchange={follow} />

{#snippet lines(text: string)}<p class="whitespace-pre-line">{text}</p>{/snippet}

{#each groups as group (group.origin)}
	<section class="group" data-origin={group.origin}>
		<h3><i class="mark" aria-hidden="true"></i>{evidenceOriginLabel(group.origin, l.lang)}<span class="tnum">{l.fmt(group.total)}</span></h3>
		<ol>
			{#each group.items as { source, n } (source.id)}
				{@const href = safeExternalUrl(source.url, { allowHttp: true })}
				{@const archived = safeExternalUrl(source.archived_url, { allowHttp: true })}
				{@const date = formatDate(source.published_at, l.lang) ?? source.published_at ?? source.published_at_raw}
				<li id="source-{source.id}" class:cited={cited === source.id}>
					<details open={cited === source.id}>
						<summary>
							<span class="n tnum">{n}</span>
							<span class="what">
								<span class="title">{source.title ?? href ?? l.L('Fuente sin título', 'Untitled source')}</span>
								<span class="meta">
									<span class="font-medium text-foreground">{source.publisher_site ?? hostOf(href) ?? l.t.incident.unknown}</span>
									<span class="max-sm:hidden">{sourceTypeLabel(source.source_type, l.lang)}</span>
									{#if date}<span class="tnum">{date}</span>{/if}
								</span>
							</span>
							<ChevronDown class="chevron size-4" aria-hidden="true" />
						</summary>
						<dl class="notes">
							{#if source.supported_claims.length > 0}
								<div>
									<dt>{l.L('Qué respalda', 'What it supports')}</dt>
									<dd class="claims">
										{#if source.supported_claims.length === 1}
											{@render lines(source.supported_claims[0])}
										{:else}
											<ul>{#each source.supported_claims as claim, i (i)}<li>{claim}</li>{/each}</ul>
										{/if}
									</dd>
								</div>
							{/if}
							{#if source.uncertainty_explanation}
								<div><dt>{l.L('Límites', 'Limits')}</dt><dd>{@render lines(source.uncertainty_explanation)}</dd></div>
							{/if}
							{#if source.relevance_explanation}
								<div><dt>{l.L('Relación con el caso', 'Relevance to the case')}</dt><dd>{@render lines(source.relevance_explanation)}</dd></div>
							{/if}
							<div>
								<dt>{l.L('Valoración', 'Assessment')}</dt>
								<dd>{evidenceRoleLabel(source.evidence_role, l.lang)} · {l.L('Confianza', 'Confidence')} {confidenceLabel(source.certainty, l.lang).toLowerCase()}</dd>
							</div>
							{#if archived}
								<div>
									<dt>{l.L('Copia archivada', 'Archived copy')}</dt>
									<dd><a href={archived} target="_blank" rel="noopener noreferrer" class="tap archive">{hostOf(archived)}</a></dd>
								</div>
							{/if}
						</dl>
					</details>
					{#if href}
						<a {href} target="_blank" rel="noopener noreferrer" class="tap leave" aria-label="{l.L('Abrir la fuente', 'Open source')} {n}: {source.title ?? hostOf(href)}" title={l.L('Abrir la fuente', 'Open the source')}><ArrowUpRight class="size-4" aria-hidden="true" /></a>
					{/if}
				</li>
			{/each}
		</ol>
	</section>
{/each}
{#if shown.length < sources.length}
	<Button variant="outline" class="tap mt-5 px-3.5" onclick={() => (all = true)}>{l.L(`Ver las ${sources.length} fuentes`, `See all ${sources.length} sources`)}</Button>
{/if}

<style>
	.group + .group {
		margin-top: 2.25rem;
	}
	h3 {
		display: flex;
		align-items: center;
		gap: 0.55rem;
		padding-bottom: 0.35rem;
		font-size: 14px;
		font-weight: 600;
	}
	h3 span {
		font-weight: 500;
		color: var(--muted-foreground);
	}
	.mark {
		width: 9px;
		height: 9px;
		border-radius: 50%;
		box-shadow: inset 0 0 0 1.25px var(--brand);
	}
	[data-origin='victim_or_authority'] .mark,
	[data-origin='independent'] .mark {
		background: var(--brand);
	}
	ol > li {
		position: relative;
		scroll-margin-top: 6rem;
		overflow-wrap: anywhere;
	}
	ol > li + li {
		border-top: 1px solid var(--border);
	}
	/* The whole row opens it; the arrow has its own room before the chevron. */
	summary {
		display: grid;
		grid-template-columns: 1.5rem minmax(0, 1fr) 1rem;
		column-gap: 0.75rem;
		border-radius: 8px;
		padding-block: 1rem;
		cursor: pointer;
		list-style: none;
		outline: none;
	}
	summary::-webkit-details-marker {
		display: none;
	}
	summary:focus-visible,
	.leave:focus-visible,
	.archive:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.n {
		font-size: 14px;
		font-weight: 500;
		line-height: 1.45;
		color: var(--muted-foreground);
	}
	.what {
		padding-right: 2.5rem;
	}
	.title {
		display: block;
		font-size: 15px;
		font-weight: 600;
		line-height: 1.35;
		letter-spacing: -0.012em;
		text-wrap: pretty;
		transition: color 150ms ease;
	}
	.meta {
		display: flex;
		flex-wrap: wrap;
		gap: 0 0.8rem;
		margin-top: 0.25rem;
		font-size: 13px;
		line-height: 1.5;
		color: var(--muted-foreground);
	}
	summary > :global(.chevron) {
		margin-top: 0.15rem;
		color: var(--muted-foreground);
		transition: transform 200ms var(--ease-out);
	}
	details[open] > summary > :global(.chevron) {
		transform: rotate(180deg);
	}
	.leave {
		position: absolute;
		top: 0.65rem;
		right: 1.75rem;
		display: flex;
		width: 2rem;
		height: 2rem;
		align-items: center;
		justify-content: center;
		border-radius: 8px;
		color: var(--brand);
		outline: none;
		transition: background-color 150ms ease;
	}
	/* Reached from a citation elsewhere in the record. */
	li:target .n,
	.cited .n {
		font-weight: 700;
		color: var(--brand);
	}
	/* What each line is at the left, what it says at the right. */
	.notes {
		display: grid;
		gap: 1rem;
		padding: 0.25rem 2.5rem 1.75rem 2.25rem;
		font-size: 14px;
		line-height: 1.6;
	}
	.notes > div {
		display: grid;
		gap: 0.1rem 1.5rem;
	}
	dt {
		font-size: 13px;
		line-height: 1.7;
		color: var(--muted-foreground);
	}
	dd {
		max-width: 62ch;
		color: color-mix(in oklch, var(--foreground) 82%, var(--background));
		text-wrap: pretty;
	}
	.claims {
		color: var(--foreground);
	}
	.claims ul {
		display: grid;
		gap: 0.5rem;
	}
	.claims li {
		position: relative;
		padding-left: 1rem;
	}
	.claims li::before {
		content: '';
		position: absolute;
		top: 0.66em;
		left: 0;
		width: 4px;
		height: 4px;
		border-radius: 50%;
		background: var(--muted-foreground);
	}
	.archive {
		border-radius: 3px;
		text-decoration: underline;
		text-decoration-color: color-mix(in oklch, var(--brand) 55%, transparent);
		text-underline-offset: 3px;
		outline: none;
	}
	@media (min-width: 640px) {
		.notes > div {
			grid-template-columns: 8.75rem minmax(0, 1fr);
		}
	}
	/* On a phone the arrow stands over the chevron, so the title keeps its width. */
	@media (max-width: 639px) {
		ol > li + li {
			border: 0;
		}
		.notes {
			padding-inline: 1.75rem 0;
		}
		summary {
			grid-template-columns: 1.25rem minmax(0, 1fr) 1.25rem;
			column-gap: 0.5rem;
			padding-block: 0.85rem;
		}
		.what {
			padding-right: 0.5rem;
		}
		summary > :global(.chevron) {
			align-self: end;
			margin: 0 0 0.1rem 0.2rem;
		}
		.leave {
			top: 0.45rem;
			right: -0.4rem;
		}
	}
	/* Opens and closes in place where the browser can measure it; elsewhere, at once. */
	@media (prefers-reduced-motion: no-preference) {
		details {
			interpolate-size: allow-keywords;
		}
		details::details-content {
			height: 0;
			overflow: clip;
			opacity: 0;
			transition:
				height 220ms var(--ease-out),
				opacity 160ms ease,
				content-visibility 220ms allow-discrete;
		}
		details[open]::details-content {
			height: auto;
			opacity: 1;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		summary:hover .title {
			color: var(--brand);
		}
		.leave:hover {
			background: color-mix(in oklch, var(--brand) 9%, transparent);
		}
	}
</style>
