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
	 * The sources of a record under the origin of their evidence. The number is the
	 * one the rest of the record cites, inked like the evidence it brings: solid
	 * when the victim, an authority or an independent check speaks, hatched when it
	 * is the actor, outlined when it only repeats. Each opens on what it supports.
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

{#each groups as group (group.origin)}
	<section class="group" data-origin={group.origin}>
		<h3>{evidenceOriginLabel(group.origin, l.lang)}<span class="tnum">{l.fmt(group.total)}</span></h3>
		<ol>
			{#each group.items as { source, n } (source.id)}
				{@const href = safeExternalUrl(source.url, { allowHttp: true })}
				{@const archived = safeExternalUrl(source.archived_url, { allowHttp: true })}
				{@const date = formatDate(source.published_at, l.lang) ?? source.published_at ?? source.published_at_raw}
				<li id="source-{source.id}" class:cited={cited === source.id}>
					<span class="n tnum">{n}</span>
					<div class="what">
						<h4>
							{#if href}
								<a {href} target="_blank" rel="noopener noreferrer">{source.title ?? href}<ArrowUpRight class="ml-0.5 inline size-[0.95em] align-[-0.1em] text-brand" aria-hidden="true" /></a>
							{:else}
								{source.title ?? l.L('Fuente sin título', 'Untitled source')}
							{/if}
						</h4>
						<p class="meta">
							<span class="font-semibold text-foreground">{source.publisher_site ?? hostOf(href) ?? l.t.incident.unknown}</span>
							<span>{sourceTypeLabel(source.source_type, l.lang)}</span>
							{#if date}<span class="tnum">{date}</span>{/if}
							{#if archived}<a href={archived} target="_blank" rel="noopener noreferrer" class="tap">{l.L('Copia archivada', 'Archived copy')}</a>{/if}
						</p>
					</div>
					<details open={cited === source.id}>
						<summary class="tap" aria-label="{l.L('Qué respalda la fuente', 'What source')} {n}{l.L('', ' supports')}">
							<span class="max-sm:hidden">{l.L('Qué respalda', 'What it supports')}</span><ChevronDown class="size-4" aria-hidden="true" />
						</summary>
						<div class="notes">
							{#if source.supported_claims.length > 0}
								<ul>
									{#each source.supported_claims as claim, i (i)}<li>{claim}</li>{/each}
								</ul>
							{/if}
							{#if source.uncertainty_explanation}
								<h5>{l.L('Límites de la evidencia', 'Evidence limits')}</h5>
								<p>{source.uncertainty_explanation}</p>
							{/if}
							{#if source.relevance_explanation}
								<h5>{l.L('Relación con el caso', 'Relevance to this case')}</h5>
								<p>{source.relevance_explanation}</p>
							{/if}
							<p class="grade">{evidenceRoleLabel(source.evidence_role, l.lang)} · {l.L('Confianza de la fuente', 'Source confidence')}: {confidenceLabel(source.certainty, l.lang).toLowerCase()}</p>
						</div>
					</details>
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
		margin-top: 1.75rem;
	}
	h3 {
		display: flex;
		align-items: baseline;
		gap: 0.45rem;
		border-bottom: 1px solid var(--border);
		padding-bottom: 0.55rem;
		font-size: 14px;
		font-weight: 600;
	}
	h3 span {
		font-weight: 500;
		color: var(--muted-foreground);
	}
	ol > li {
		position: relative;
		display: grid;
		grid-template-columns: 2rem minmax(0, 1fr);
		gap: 0 0.9rem;
		scroll-margin-top: 6rem;
		border-bottom: 1px solid var(--border);
		padding-block: 0.85rem;
		overflow-wrap: anywhere;
	}
	.n {
		display: flex;
		width: 2rem;
		height: 2rem;
		align-items: center;
		justify-content: center;
		border-radius: 8px;
		font-size: 13px;
		font-weight: 700;
		color: var(--brand);
		box-shadow: inset 0 0 0 1px color-mix(in oklch, var(--brand) 45%, transparent);
	}
	[data-origin='victim_or_authority'] .n,
	[data-origin='independent'] .n {
		background: linear-gradient(150deg, var(--hero-glow), var(--hero-deep));
		color: var(--hero-foreground);
		box-shadow: none;
	}
	[data-origin='actor'] .n {
		background: repeating-linear-gradient(135deg, color-mix(in oklch, var(--brand) 17%, var(--card)) 0 3px, color-mix(in oklch, var(--brand) 5%, var(--card)) 3px 6px);
		color: var(--foreground);
	}
	[data-origin='context'] .n,
	[data-origin='unknown'] .n {
		background: var(--muted);
		color: var(--muted-foreground);
		box-shadow: none;
	}
	/* Reached from a citation elsewhere in the record. */
	li:target .n,
	.cited .n {
		box-shadow:
			0 0 0 2px var(--background),
			0 0 0 4px var(--ring);
	}
	.what {
		padding-right: 2.5rem;
	}
	h4 {
		font-size: 15px;
		font-weight: 600;
		line-height: 1.35;
		letter-spacing: -0.012em;
		text-wrap: pretty;
	}
	h4 a {
		border-radius: 3px;
		outline: none;
		transition: color 150ms ease;
	}
	.meta {
		display: flex;
		flex-wrap: wrap;
		gap: 0 0.7rem;
		margin-top: 0.2rem;
		font-size: 13px;
		line-height: 1.5;
		color: var(--muted-foreground);
	}
	.meta a {
		border-radius: 3px;
		color: var(--brand);
		text-decoration: underline;
		text-decoration-color: color-mix(in oklch, var(--brand) 35%, transparent);
		text-underline-offset: 3px;
		outline: none;
	}
	h4 a:focus-visible,
	.meta a:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	details {
		grid-column: 2;
	}
	/* Beside the title, so a closed source is only its title and its origin. */
	summary {
		position: absolute;
		top: 0.7rem;
		right: -0.5rem;
		display: flex;
		height: 2rem;
		align-items: center;
		gap: 0.3rem;
		border-radius: 8px;
		padding-inline: 0.5rem;
		font-size: 13px;
		font-weight: 600;
		color: var(--brand);
		cursor: pointer;
		list-style: none;
		outline: none;
		transition: background-color 150ms ease;
	}
	summary::-webkit-details-marker {
		display: none;
	}
	summary :global(svg) {
		transition: transform 160ms var(--ease-out);
	}
	details[open] summary :global(svg) {
		transform: rotate(180deg);
	}
	summary:focus-visible {
		box-shadow: 0 0 0 2px var(--ring);
	}
	.notes {
		max-width: 68ch;
		padding-block: 0.75rem 0.35rem;
		font-size: 14px;
		line-height: 1.6;
		white-space: pre-line;
		color: var(--muted-foreground);
	}
	.notes ul {
		display: grid;
		gap: 0.35rem;
		white-space: normal;
	}
	.notes li {
		position: relative;
		padding-left: 1rem;
		color: var(--foreground);
	}
	.notes li::before {
		content: '';
		position: absolute;
		top: 0.6em;
		left: 0;
		width: 6px;
		height: 6px;
		border-radius: 50%;
		background: var(--brand);
	}
	h5 {
		margin-top: 0.85rem;
		font-size: 13px;
		font-weight: 600;
		color: var(--foreground);
	}
	.grade {
		margin-top: 0.85rem;
		font-size: 13px;
	}
	@media (min-width: 640px) {
		.what {
			padding-right: 9rem;
		}
	}
	@media (hover: hover) and (pointer: fine) {
		h4 a:hover {
			color: var(--brand);
		}
		summary:hover {
			background: color-mix(in oklch, var(--brand) 9%, transparent);
		}
	}
</style>
