<script lang="ts">
	import { page } from '$app/state';
	import { getContext } from 'svelte';

	import ChipList from '$lib/components/ChipList.svelte';
	import EntityMark from '$lib/components/EntityMark.svelte';
	import ExpandableText from '$lib/components/ExpandableText.svelte';
	import ProfileList from '$lib/components/ProfileList.svelte';
	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';
	import RecordShareMenu from '$lib/components/RecordShareMenu.svelte';
	import SeoHead from '$lib/components/SeoHead.svelte';
	import CounterpartList from '$lib/components/registry/CounterpartList.svelte';
	import EntityBody from '$lib/components/registry/EntityBody.svelte';
	import EntityFacts from '$lib/components/registry/EntityFacts.svelte';
	import { ListFilters } from '$lib/components/registry/filters.svelte';
	import { LINKED_FACETS, LINKED_SORTS } from '$lib/components/registry/LinkedIncidents.svelte';
	import RecordHero from '$lib/components/registry/RecordHero.svelte';
	import type { IncidentCardData } from '$lib/components/registry/types';
	import type { RecordCard } from '$lib/share/RecordShareCard.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import { actorFormLabel, actorTypeLabel, copy, motivationLabel, technicalDescriptorLabel } from '$lib/i18n';
	import {
		buildSeoTitle,
		compactText,
		createBreadcrumbJsonLd,
		localeFor,
		localizedUrl,
		schemaLanguageFor,
		type JsonLd,
		localizedPath
	} from '$lib/seo';

	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();

	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);
	const t = $derived(copy(lang));

	const record = $derived(data.record);
	const attacker = $derived(record.attacker);
	const summary = $derived(record.summary);
	const incidents = $derived(record.incidents);
	const uniqueIncidents = $derived.by(() => Array.from(new Map(incidents.map((incident) => [incident.id, incident])).values()));

	const descriptorLabel = (value: string | null | undefined, currentLang: typeof lang) =>
		technicalDescriptorLabel(value, currentLang) || t.incident.unknown;
	const filters = new ListFilters(LINKED_FACETS, LINKED_SORTS);

	const cards = $derived(
		uniqueIncidents.map(
			(i): IncidentCardData => ({
				id: i.id,
				title: i.title,
				description: i.short_description,
				type: i.incident_type,
				evidence: i.evidence_level,
				date: i.incident_date,
				sources: i.source_count,
				victim: { name: i.victim_name, logo: i.victim_logo_path, sector: i.victim_sector, more: i.victim_count - 1 }
			})
		)
	);

	const nf = $derived(new Intl.NumberFormat(lang === 'es' ? 'es-VE' : 'en-US'));
	const fmtNum = (value: number) => nf.format(value);
	const yearOf = (date: string | null | undefined) => date?.slice(0, 4) ?? null;
	// The full known-TTP arrays, not just the first element: dedupe case-insensitively
	// and render every recorded value as a chip so nothing is hidden behind [0].
	const dedupeList = (values: string[]) => {
		const out = new Map<string, string>();
		for (const value of values) {
			const trimmed = value?.trim();
			if (!trimmed) continue;
			const key = trimmed.toLocaleLowerCase();
			if (!out.has(key)) out.set(key, trimmed);
		}
		return [...out.values()];
	};
	const malwareChips = $derived(dedupeList([...attacker.malware_families, ...attacker.malware_types]));
	const vectorChips = $derived(dedupeList(attacker.attack_vectors));
	const variantChips = $derived(dedupeList(attacker.variants));
	const profileLabels = $derived({
		malware: lang === 'es' ? 'Malware conocido' : 'Known malware',
		vectors: lang === 'es' ? 'Vectores conocidos' : 'Known attack vectors',
		variants: lang === 'es' ? 'Variantes conocidas' : 'Known variants'
	});
	const activeRange = $derived.by(() => {
		const first = yearOf(summary.first_incident_date);
		const last = yearOf(summary.last_incident_date);
		if (first && last && first !== last) return `${first}-${last}`;
		return first ?? last ?? t.recent.undated;
	});
	const seoIncidentCount = $derived.by(() => {
		if (lang === 'es') {
			return summary.incident_count === 1
				? '1 incidente documentado'
				: `${fmtNum(summary.incident_count)} incidentes documentados`;
		}
		return summary.incident_count === 1
			? '1 documented incident'
			: `${fmtNum(summary.incident_count)} documented incidents`;
	});
	const seoTitle = $derived(buildSeoTitle(compactText(attacker.name, t.recent.unknownActor, 78)));
	const seoDescription = $derived(
		compactText(
			attacker.summary,
			lang === 'es'
				? `${attacker.name ?? t.recent.unknownActor} aparece en RegistroCiberVE con ${seoIncidentCount}${attacker.actor_type ? ` como ${actorTypeLabel(attacker.actor_type, lang).toLowerCase()}` : ''}.`
				: `${attacker.name ?? t.recent.unknownActor} appears in RegistroCiberVE with ${seoIncidentCount}${attacker.actor_type ? ` as ${actorTypeLabel(attacker.actor_type, lang).toLowerCase()}` : ''}.`
		)
	);
	const canonicalPath = $derived(`/atacantes/${encodeURIComponent(attacker.id)}`);
	const shareUrl = $derived(localizedUrl(canonicalPath, page.url.origin, lang));
	const shareTitle = $derived(attacker.name ?? t.recent.unknownActor);
	const shareLabels = $derived({
		actorForm: lang === 'es' ? 'Forma del actor' : 'Actor form',
		motivation: lang === 'es' ? 'Motivación' : 'Motivation',
		active: lang === 'es' ? 'Activo' : 'Active'
	});
	// A field nobody has established says nothing: only what is known is listed.
	const profile = $derived([
		...(attacker.actor_form && attacker.actor_form !== 'unknown' ? [{ label: shareLabels.actorForm, value: actorFormLabel(attacker.actor_form, lang) }] : []),
		...(attacker.motivation && attacker.motivation !== 'unknown' ? [{ label: shareLabels.motivation, value: motivationLabel(attacker.motivation, lang) }] : [])
	]);
	const known = $derived(
		[
			{ label: t.incident.aliases, items: attacker.aliases },
			{ label: profileLabels.malware, items: malwareChips.map((item) => descriptorLabel(item, lang)) },
			{ label: profileLabels.vectors, items: vectorChips.map((item) => descriptorLabel(item, lang)) },
			{ label: profileLabels.variants, items: variantChips.map((item) => descriptorLabel(item, lang)) }
		].filter((group) => group.items.length > 0)
	);
	const shareCounts = $derived(
		`${t.incident.statIncidents}: ${fmtNum(summary.incident_count)} / ${fmtNum(record.share_stats.registry_total)} · ${t.incident.confirmedCount}: ${fmtNum(summary.confirmed_count)}`
	);
	const shareFacts = $derived([
		[attacker.actor_type ? actorTypeLabel(attacker.actor_type, lang) : null, `${shareLabels.active} ${activeRange}`].filter(Boolean).join(' · '),
		shareCounts
	]);
	const shareCard = $derived<RecordCard>({
		kind: 'entity',
		name: shareTitle,
		logo: attacker.logo_path,
		label: [t.incident.threatActor, attacker.actor_type && attacker.actor_type !== 'unknown' ? actorTypeLabel(attacker.actor_type, lang) : null].filter(Boolean).join(' · '),
		incidents: cards,
		total: record.share_stats.registry_total,
		counterparts: { title: t.nav.targets, items: data.targets, brand: false }
	});
	const attackerStructuredData = $derived.by<JsonLd[]>(() => [
		createBreadcrumbJsonLd(page.url.origin, [
			{ name: 'RegistroCiberVE', path: '/' },
			{ name: t.nav.actors, path: '/atacantes' },
			{ name: attacker.name ?? t.recent.unknownActor, path: canonicalPath }
		]),
		{
			'@type': 'Thing',
			'@id': `${localizedUrl(canonicalPath, page.url.origin, lang)}#entity`,
			name: attacker.name ?? t.recent.unknownActor,
			alternateName: attacker.aliases,
			description: seoDescription,
			url: localizedUrl(canonicalPath, page.url.origin, lang),
			inLanguage: schemaLanguageFor(lang)
		}
	]);
</script>

<SeoHead
	title={seoTitle}
	description={seoDescription}
	canonicalPath={canonicalPath}
	type="profile"
	locale={localeFor(lang)}
	structuredData={attackerStructuredData}
/>

<main class="bg-background pb-24 text-foreground">
	<RecordHero tone="confirmed" back={{ href: localizedPath('/atacantes', lang), label: t.incident.backActors }}>
		{#snippet actions()}
			<RecordShareMenu {lang} title={shareTitle} text={seoDescription} url={shareUrl} facts={shareFacts} card={shareCard} />
		{/snippet}
		<div class="flex items-center gap-4 sm:gap-7">
			<EntityMark name={attacker.name} src={attacker.logo_path} size="2xl" tone="brand" loading="eager" class="max-sm:size-14 max-sm:text-base" />
			<div class="min-w-0">
				<p class="text-sm font-semibold text-brand">
					{t.incident.threatActor}{#if attacker.actor_type && attacker.actor_type !== 'unknown'}{' · '}<a href={localizedPath(`/atacantes?kind=${attacker.actor_type}`, lang)} class="tap rounded-sm outline-none hover:underline focus-visible:ring-2 focus-visible:ring-ring">{actorTypeLabel(attacker.actor_type, lang)}</a>{/if}
				</p>
				<h1 class="mt-1 text-[clamp(1.9rem,1rem+4.2vw,3.75rem)] leading-[1.04] font-bold tracking-[-0.045em] text-balance [overflow-wrap:anywhere]">
					{attacker.name ?? t.recent.unknownActor}
				</h1>
			</div>
		</div>
		{#if attacker.summary}
			<ExpandableText
				text={attacker.summary}
				lines={4}
				moreLabel={t.incident.showMore}
				lessLabel={t.incident.showLess}
				class="mt-5 max-w-[68ch] text-[15px] leading-relaxed text-pretty text-muted-foreground sm:mt-6 sm:text-[1.0625rem]"
			/>
		{/if}
		<EntityFacts incidents={cards} counterpart={{ label: t.nav.targets, count: data.targets.length, href: '#objetivos' }} />
	</RecordHero>

	<EntityBody incidents={cards} {filters} omit="actor" bare={cards.length <= 1 && !profile.length && !known.length}>
		{#if cards.length > 1 && data.targets.length}
			<section id="objetivos" class="scroll-mt-24">
				<h2 class="mb-2 text-lg font-bold tracking-[-0.025em]">{t.nav.targets}</h2>
				<CounterpartList items={data.targets} route="/victimas" />
			</section>
		{/if}
		{#if profile.length || known.length}
			<section>
				<h2 class="mb-1 text-lg font-bold tracking-[-0.025em]">{t.incident.actorProfile}</h2>
				<ProfileList max={4} moreLabel={t.incident.showMore} lessLabel={t.incident.showLess} rows={profile} />
				<!-- Every recorded value, not just the first of each list. -->
				{#each known as group (group.label)}
					<div class="mt-4">
						<h3 class="mb-2 text-sm text-muted-foreground">{group.label}</h3>
						<ChipList items={group.items} max={6} chipClass="max-w-full rounded-full bg-muted px-2.5 py-1 text-[13px] font-medium [overflow-wrap:anywhere]" moreLabel={t.incident.showMore} lessLabel={t.incident.showLess} />
					</div>
				{/each}
			</section>
		{/if}
		{#snippet report()}
			<RecordCorrectionDialog recordType="attacker" recordId={attacker.id} recordTitle={attacker.name} />
		{/snippet}
	</EntityBody>
</main>
