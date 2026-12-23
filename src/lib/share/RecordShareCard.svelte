<script lang="ts" module>
	import type { IncidentCardData } from '$lib/components/registry/types';
	import type { Counterpart } from '$lib/server/entity-links';

	/** What the picture of a record draws. */
	export type RecordCard =
		| {
				kind: 'incident';
				/** Its date and its description may be missing; its title comes already written. */
				incident: IncidentCardData & { title: string };
				/** What was exposed, with who says so in its label. */
				figure: { value: string; label: string } | null;
				/** Why the main registry leaves it out. */
				outside: { status: string; reason: string; note: string } | null;
		  }
		| {
				kind: 'entity';
				name: string;
				logo: string | null;
				label: string;
				incidents: IncidentCardData[];
				/** Incidents in the whole registry. */
				total: number;
				counterparts: { title: string; items: Counterpart[]; brand: boolean };
		  };
</script>

<script lang="ts">
	/** An incident, an actor or a target as a picture to share, with the pieces its own page is made of. */
	import EntityMark from '$lib/components/EntityMark.svelte';
	import EvidenceDot from '$lib/components/registry/EvidenceDot.svelte';
	import EvidenceSwatch from '$lib/components/registry/EvidenceSwatch.svelte';
	import Footprint, { hasShape } from '$lib/components/registry/Footprint.svelte';
	import InkGlyph from '$lib/components/registry/InkGlyph.svelte';
	import TypeGlyph from '$lib/components/registry/TypeGlyph.svelte';
	import { EVIDENCE_LEVELS, evidenceLevelLabel, formatDate, typeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import ShareFrame from './ShareFrame.svelte';

	let { card, link }: { card: RecordCard; link: string } = $props();
	const l = useLocale();

	const toneOf = (level: string | null) => (level === 'confirmed' ? 'wine' : level === 'corroborated' ? level : level === 'disputed' ? undefined : 'claimed');
	const more = (n: number | undefined) => (n && n > 0 ? l.L(` y ${n} más`, ` and ${n} more`) : '');
	const levelsOf = (incidents: IncidentCardData[]) =>
		EVIDENCE_LEVELS.map((level) => ({ level, n: incidents.filter((i) => i.evidence === level).length })).filter(({ n }) => n > 0);

	/** The whole sentences that fit in three lines, or the first one up to a whole word. */
	function lead(text: string) {
		const kept = /^.{50,200}[.!?](?=\s|$)/s.exec(text) ?? /^.{50,230}?[.!?](?=\s|$)/s.exec(text);
		return kept?.[0] ?? (text.length > 210 ? `${text.slice(0, 205).replace(/[\s,;:(]*\S*$/, '')}…` : text);
	}

	const CASES = 3;
	/** The whole registry in dots, twenty-two to a row. */
	const [COLUMNS, STEP] = [22, 10];
	function dots(from: number, to: number) {
		let d = '';
		for (let i = from; i < to; i++) d += `M${(i % COLUMNS) * STEP + 1.4} ${Math.floor(i / COLUMNS) * STEP + 5}a3.6 3.6 0 1 0 7.2 0a3.6 3.6 0 1 0 -7.2 0z`;
		return d;
	}
</script>

{#snippet party(name: string | null | undefined, unknown: string, role: string, logo: string | null | undefined, brand: boolean, extra: number | undefined)}
	<div class="party">
		<EntityMark {name} src={logo} size="lg" tone={brand ? 'brand' : 'neutral'} />
		<div class="min-w-0">
			<p class="role">{role}</p>
			<p class="party-name">{name ?? unknown}{more(extra)}</p>
		</div>
	</div>
{/snippet}

{#if card.kind === 'incident'}
	{@const { incident, figure, outside } = card}
	<ShareFrame {link} tone={toneOf(incident.evidence)}>
		{#snippet aside()}
			<div class="motif">
				<TypeGlyph type={incident.type} outline={incident.evidence === 'claimed' || incident.evidence === 'disputed'} />
				<p>{typeLabel(incident.type, l.lang)}</p>
			</div>
		{/snippet}
		{#if outside}<p class="label">{outside.status}</p>{/if}
		<h1 class="headline">{incident.title}</h1>
		<div class="parties">
			{@render party(incident.actor?.name, l.L('Sin actor identificado', 'No identified actor'), incident.actor?.name ? l.L('Atribuido a', 'Attributed to') : l.L('Atribución', 'Attribution'), incident.actor?.logo, true, incident.actor?.more)}
			{@render party(incident.victim?.name, l.t.recent.unknownTarget, l.t.incident.target, incident.victim?.logo, false, incident.victim?.more)}
		</div>
		{#snippet foot()}
			{#if outside}
				<p class="text">{outside.reason}. {outside.note}.</p>
			{:else if figure}
				<p class="figure"><strong class="figure-num">{figure.value}</strong><span>{figure.label}</span></p>
			{:else if incident.description}
				<p class="text">{lead(incident.description)}</p>
			{/if}
			<div class="facts">
				<EvidenceSwatch level={incident.evidence ?? 'claimed'} class="size-9 text-base" />
				<span class="level">{evidenceLevelLabel(incident.evidence, l.lang)}</span>
				<span class="tnum">{formatDate(incident.date, l.lang) ?? l.t.recent.undated}</span>
				{#if incident.sources}<span class="tnum">{l.t.recent.sourceCount(incident.sources)}</span>{/if}
			</div>
		{/snippet}
	</ShareFrame>
{:else}
	{@const { name, logo, label, incidents, total, counterparts } = card}
	<!-- A few incidents say more by their name than as dots on a line. -->
	{@const drawn = incidents.length > CASES && hasShape(incidents)}
	<ShareFrame {link}>
		{#snippet aside()}
			<div class="share">
				<svg viewBox="0 0 {COLUMNS * STEP} {Math.ceil(total / COLUMNS) * STEP}" aria-hidden="true">
					<path d={dots(incidents.length, total)} class="rest" />
					<path d={dots(0, incidents.length)} />
				</svg>
				<p><strong class="figure-num">{l.fmt(incidents.length)}</strong> {l.L(`de ${l.fmt(total)} incidentes`, `of ${l.fmt(total)} incidents`)}</p>
			</div>
		{/snippet}
		<div class="entity">
			<EntityMark {name} src={logo} size="2xl" tone={counterparts.brand ? 'neutral' : 'brand'} />
			<div class="min-w-0">
				<p class="label">{label}</p>
				<h1 class="name">{name}</h1>
			</div>
		</div>
		{#snippet foot()}
			{#if drawn}
				<div class="print"><Footprint {incidents} /></div>
				<ul class="levels tnum">
					{#each levelsOf(incidents) as { level, n } (level)}<li><EvidenceDot {level} class="size-3" />{evidenceLevelLabel(level, l.lang)} <strong>{l.fmt(n)}</strong></li>{/each}
				</ul>
				{#if counterparts.items.length}
					<div class="others">
						<p class="role">{counterparts.title}</p>
						<ul>
							{#each counterparts.items.slice(0, 4) as item (item.id)}
								<li><EntityMark name={item.name} src={item.logo} size="sm" tone={counterparts.brand ? 'brand' : 'neutral'} /><span class="other">{item.name}</span><strong class="tnum">{l.fmt(item.count)}</strong></li>
							{/each}
						</ul>
					</div>
				{/if}
			{:else}
				<ul class="cases">
					{#each incidents.slice(0, CASES) as incident (incident.id)}
						<li>
							<InkGlyph type={incident.type} evidence={incident.evidence} class="size-14" />
							<div class="min-w-0">
								<p class="case">{incident.title ?? typeLabel(incident.type, l.lang)}</p>
								<p class="role tnum">{formatDate(incident.date, l.lang) ?? l.t.recent.undated} · {evidenceLevelLabel(incident.evidence, l.lang)}</p>
							</div>
						</li>
					{/each}
				</ul>
				{#if incidents.length === 1 && incidents[0].description}<p class="text only">{lead(incidents[0].description)}</p>{/if}
			{/if}
		{/snippet}
	</ShareFrame>
{/if}

<style>
	.motif,
	.share {
		padding-top: 2.5rem;
	}
	.motif {
		color: var(--brand);
	}
	.motif p {
		padding-top: 1.75rem;
		font-size: 1.75rem;
		font-weight: 700;
		line-height: 1.1;
		letter-spacing: -0.035em;
		color: var(--foreground);
		text-wrap: balance;
	}
	.share path {
		fill: var(--foreground);
	}
	.share .rest {
		fill: var(--brand);
		opacity: 0.3;
	}
	.share p {
		padding-top: 1.25rem;
		font-size: 1.0625rem;
	}
	.share strong {
		font-size: 2.25rem;
		font-weight: 700;
	}
	.label {
		font-size: 1.0625rem;
		font-weight: 600;
		color: var(--brand);
	}
	.headline {
		display: -webkit-box;
		overflow: hidden;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 4;
		line-clamp: 4;
		padding-bottom: 0.08em;
		font-size: 3.25rem;
		font-weight: 700;
		line-height: 1.06;
		letter-spacing: -0.045em;
		text-wrap: balance;
		overflow-wrap: anywhere;
	}
	.parties {
		display: flex;
		gap: 2.5rem;
		margin-top: 2.25rem;
	}
	.party {
		display: flex;
		min-width: min-content;
		align-items: center;
		gap: 0.9rem;
	}
	.role {
		font-size: 0.9375rem;
		color: var(--muted-foreground);
	}
	.party-name {
		font-size: 1.25rem;
		font-weight: 600;
		line-height: 1.25;
		letter-spacing: -0.02em;
		text-wrap: balance;
	}
	.figure {
		display: flex;
		align-items: baseline;
		gap: 1rem;
		font-size: 1.125rem;
		line-height: 1.35;
		color: var(--muted-foreground);
	}
	.figure strong {
		font-size: 4.25rem;
		font-weight: 700;
		line-height: 1;
		color: var(--brand);
	}
	.text {
		display: -webkit-box;
		overflow: hidden;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 3;
		line-clamp: 3;
		max-width: 46rem;
		font-size: 1.25rem;
		line-height: 1.45;
		color: var(--muted-foreground);
		text-wrap: pretty;
	}
	.only {
		margin-top: 1.25rem;
	}
	.facts,
	.levels {
		display: flex;
		align-items: center;
		gap: 0.4rem 1.5rem;
		font-size: 1.0625rem;
		color: var(--muted-foreground);
	}
	.facts {
		padding-top: 1.75rem;
	}
	.level {
		margin-left: -0.75rem;
		font-weight: 600;
		color: var(--foreground);
	}
	.entity {
		display: flex;
		align-items: flex-start;
		gap: 1.5rem;
	}
	.name {
		font-size: 3.25rem;
		font-weight: 700;
		line-height: 1.06;
		letter-spacing: -0.045em;
		text-wrap: balance;
		overflow-wrap: anywhere;
	}
	/* Its small print, at the size a picture is seen. */
	.print :global(figcaption) {
		font-size: 0.9375rem;
	}
	.print :global(.tick) {
		min-height: 2.75rem;
		font-size: 13px;
	}
	.levels {
		flex-wrap: wrap;
		margin-top: 0.9rem;
		font-size: 0.9375rem;
	}
	.levels li {
		display: flex;
		align-items: center;
		gap: 0.45rem;
	}
	.levels strong {
		color: var(--foreground);
	}
	.others {
		margin-top: 2rem;
	}
	.others ul {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 0.75rem 3rem;
		margin-top: 0.75rem;
	}
	.others li {
		display: flex;
		min-width: 0;
		align-items: center;
		gap: 0.75rem;
		font-size: 1.0625rem;
		font-weight: 500;
	}
	.other,
	.case {
		display: -webkit-box;
		overflow: hidden;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 2;
		line-clamp: 2;
	}
	.other {
		line-height: 1.25;
	}
	.others strong {
		margin-left: auto;
	}
	.cases {
		display: grid;
		gap: 1.5rem;
	}
	.cases li {
		display: flex;
		align-items: center;
		gap: 1.25rem;
	}
	.case {
		font-size: 1.5rem;
		font-weight: 600;
		line-height: 1.25;
		letter-spacing: -0.025em;
		text-wrap: balance;
	}
</style>
