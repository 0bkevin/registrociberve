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
</script>

<script lang="ts">
	/**
	 * A cited source as a numbered exhibit. The number is the one the rest of the
	 * record cites; its tab is inked by where the evidence comes from: solid when
	 * the victim, an authority or an independent check speaks, outlined when the
	 * source only repeats a claim, hatched when the actor is the one talking.
	 */
	import { Archive, ArrowUpRight, ChevronDown, FileText, Landmark, Newspaper, ShieldCheck } from '@lucide/svelte';

	import SocialIcon, { resolvePlatform } from '$lib/components/SocialIcon.svelte';
	import { confidenceLabel, evidenceOriginLabel, evidenceRoleLabel, formatDate, sourceTypeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { safeExternalUrl } from '$lib/security/url';

	let { source, index, cited = false }: { source: RecordSource; index: number; cited?: boolean } = $props();
	const l = useLocale();

	const href = $derived(safeExternalUrl(source.url, { allowHttp: true }));
	const archived = $derived(safeExternalUrl(source.archived_url, { allowHttp: true }));
	const date = $derived(formatDate(source.published_at, l.lang) ?? source.published_at ?? source.published_at_raw);

	const HOSTS: Record<string, string> = {
		'x.com': 'x',
		'twitter.com': 'x',
		't.me': 'telegram',
		'facebook.com': 'facebook',
		'instagram.com': 'instagram',
		'youtube.com': 'youtube',
		'youtu.be': 'youtube',
		'linkedin.com': 'linkedin',
		'tiktok.com': 'tiktok',
		'github.com': 'github'
	};
	const host = $derived(href ? new URL(href).hostname.replace(/^(www|m|mobile)\./, '') : null);
	const platform = $derived(host && host in HOSTS ? resolvePlatform(HOSTS[host]) : null);
	const Icon = $derived(
		source.source_type === 'official_statement' || source.source_type === 'public_record'
			? Landmark
			: source.source_type === 'media_report'
				? Newspaper
				: source.source_type === 'security_research'
					? ShieldCheck
					: FileText
	);
	const trust = $derived({ high: 3, medium: 2, low: 1 }[source.certainty ?? ''] ?? 0);
	const origin = $derived(source.evidence_origin ?? 'unknown');
</script>

<article id="source-{source.id}" class="source" class:cited data-origin={origin}>
	<div class="tab">
		<span class="figure-num tnum text-[1.75rem] font-bold">{index}</span>
		{#if platform}<SocialIcon {platform} class="size-[18px]" />{:else}<Icon class="size-5" strokeWidth={1.75} aria-hidden="true" />{/if}
	</div>

	<div class="body">
		<p class="flex flex-wrap items-baseline gap-x-2 gap-y-0.5 text-[13px] text-muted-foreground">
			<span class="font-semibold text-foreground">{source.publisher_site ?? host ?? l.t.incident.unknown}</span>
			<span>{sourceTypeLabel(source.source_type, l.lang)}</span>
			{#if date}<span class="tnum">{date}</span>{/if}
		</p>
		<h3 class="mt-1.5 text-lg leading-[1.3] font-semibold tracking-[-0.02em] text-pretty text-foreground sm:text-xl">
			{#if href}
				<a {href} target="_blank" rel="noopener noreferrer" class="rounded-sm outline-none transition-colors hover:text-brand focus-visible:ring-2 focus-visible:ring-ring">{source.title ?? href}<ArrowUpRight class="ml-1 inline size-[0.9em] align-baseline text-brand" aria-hidden="true" /></a>
			{:else}
				{source.title ?? l.L('Fuente sin título', 'Untitled source')}
			{/if}
		</h3>
		<ul class="mt-3 flex flex-wrap items-center gap-x-4 gap-y-1.5 text-[13px]">
			<li class="origin">{evidenceOriginLabel(source.evidence_origin, l.lang)}</li>
			<li class="text-muted-foreground">{evidenceRoleLabel(source.evidence_role, l.lang)}</li>
			<li class="flex items-center gap-2 text-muted-foreground">
				<span class="flex gap-[3px]" aria-hidden="true">
					{#each { length: 3 }, i (i)}<i class="pip" class:on={i < trust}></i>{/each}
				</span>
				{l.L('Confianza de la fuente', 'Source confidence')}: {confidenceLabel(source.certainty, l.lang).toLowerCase()}
			</li>
		</ul>

		{#if source.supported_claims.length || source.uncertainty_explanation || source.relevance_explanation}
			<div class="notes">
				{#if source.supported_claims.length > 0}
					<div class="supports">
						<h4>{l.L('Qué respalda', 'What it supports')}</h4>
						<ul class="claims">
							{#each source.supported_claims as claim, i (i)}<li>{claim}</li>{/each}
						</ul>
					</div>
				{/if}
				{#if source.uncertainty_explanation || source.relevance_explanation}
					<details class="more">
						<summary>
							{source.uncertainty_explanation && source.relevance_explanation
								? l.L('Límites y relación con el caso', 'Limits and relevance to this case')
								: source.uncertainty_explanation
									? l.L('Límites de la evidencia', 'Evidence limits')
									: l.L('Relación con el caso', 'Relevance to this case')}
							<ChevronDown class="size-4" aria-hidden="true" />
						</summary>
						<div class="limits">
							{#if source.uncertainty_explanation}
								<div>
									{#if source.relevance_explanation}<h4>{l.L('Límites de la evidencia', 'Evidence limits')}</h4>{/if}
									<p>{source.uncertainty_explanation}</p>
								</div>
							{/if}
							{#if source.relevance_explanation}
								<div>
									{#if source.uncertainty_explanation}<h4>{l.L('Relación con el caso', 'Relevance to this case')}</h4>{/if}
									<p>{source.relevance_explanation}</p>
								</div>
							{/if}
						</div>
					</details>
				{/if}
			</div>
		{/if}

		{#if archived}
			<a href={archived} target="_blank" rel="noopener noreferrer" class="tap mt-4 inline-flex min-h-8 items-center gap-1.5 self-start text-[13px] font-semibold text-brand outline-none hover:underline focus-visible:underline">
				<Archive class="size-4" aria-hidden="true" />
				{l.L('Copia archivada', 'Archived copy')}
			</a>
		{/if}
	</div>
</article>

<style>
	.source {
		display: grid;
		grid-template-columns: 3.25rem minmax(0, 1fr);
		overflow: hidden;
		scroll-margin-top: 6rem;
		border: 1px solid var(--border);
		border-radius: 14px;
		background: var(--card);
		overflow-wrap: anywhere;
	}
	/* Reached from a citation elsewhere in the record. */
	.source:target,
	.cited {
		border-color: var(--brand);
		box-shadow: 0 0 0 1px var(--brand);
	}
	.tab {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: space-between;
		gap: 1rem;
		padding: 1.15rem 0 1.1rem;
		background: color-mix(in oklch, var(--brand) 8%, var(--card));
		color: var(--brand);
	}
	[data-origin='victim_or_authority'] .tab,
	[data-origin='independent'] .tab {
		background: linear-gradient(165deg, var(--hero-glow), var(--hero) 45%, var(--hero-deep));
		color: var(--hero-foreground);
	}
	[data-origin='actor'] .tab {
		background: repeating-linear-gradient(135deg, color-mix(in oklch, var(--brand) 17%, var(--card)) 0 5px, color-mix(in oklch, var(--brand) 6%, var(--card)) 5px 10px);
	}
	[data-origin='context'] .tab,
	[data-origin='unknown'] .tab {
		background: var(--muted);
		color: var(--muted-foreground);
	}
	.body {
		display: flex;
		min-width: 0;
		flex-direction: column;
		padding: 1.1rem 1.05rem 1.15rem;
	}
	.origin {
		border-radius: 999px;
		padding: 0.15rem 0.6rem;
		font-weight: 600;
		background: color-mix(in oklch, var(--brand) 11%, transparent);
		color: var(--foreground);
	}
	[data-origin='victim_or_authority'] .origin,
	[data-origin='independent'] .origin {
		background: var(--primary);
		color: var(--primary-foreground);
	}
	[data-origin='relay'] .origin,
	[data-origin='actor'] .origin {
		background: transparent;
		box-shadow: inset 0 0 0 1px color-mix(in oklch, var(--brand) 45%, transparent);
	}
	.pip {
		width: 7px;
		height: 7px;
		border-radius: 50%;
		box-shadow: inset 0 0 0 1px color-mix(in oklch, var(--brand) 60%, transparent);
	}
	.pip.on {
		background: var(--brand);
	}
	.notes {
		display: grid;
		gap: 0.6rem;
		margin-top: 1.1rem;
		border-top: 1px solid var(--border);
		padding-top: 1.1rem;
		font-size: 14px;
		line-height: 1.55;
	}
	h4 {
		margin-bottom: 0.35rem;
		font-size: 13px;
		font-weight: 600;
		color: var(--foreground);
	}
	.claims {
		display: grid;
		gap: 0.5rem;
	}
	.claims li {
		position: relative;
		padding-left: 1.05rem;
		color: color-mix(in oklch, var(--foreground) 88%, transparent);
	}
	.claims li::before {
		content: '';
		position: absolute;
		top: 0.5em;
		left: 0;
		width: 6px;
		height: 6px;
		border-radius: 50%;
		background: var(--brand);
	}
	/* The claims share one thread. */
	.claims li:not(:last-child)::after {
		content: '';
		position: absolute;
		top: 0.9em;
		bottom: -1em;
		left: 2.5px;
		width: 1px;
		background: color-mix(in oklch, var(--brand) 35%, transparent);
	}
	summary {
		display: inline-flex;
		min-height: 2.25rem;
		align-items: center;
		gap: 0.35rem;
		border-radius: 6px;
		font-size: 13px;
		font-weight: 600;
		color: var(--brand);
		cursor: pointer;
		list-style: none;
		outline: none;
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
	.limits {
		display: grid;
		gap: 1rem;
		margin-top: 0.5rem;
		white-space: pre-line;
		color: var(--muted-foreground);
	}
	@media (pointer: coarse) {
		summary {
			min-height: 2.75rem;
		}
	}
	@media (min-width: 640px) {
		.source {
			grid-template-columns: 4.25rem minmax(0, 1fr);
		}
		.body {
			padding: 1.3rem 1.5rem 1.35rem;
		}
	}
	@media (min-width: 768px) {
		.limits {
			grid-template-columns: repeat(2, minmax(0, 1fr));
			gap: 2rem;
		}
	}
</style>
