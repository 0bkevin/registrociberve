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
	import ActivityMatrix, { worthCharting } from '$lib/components/registry/ActivityMatrix.svelte';
	import CounterpartList from '$lib/components/registry/CounterpartList.svelte';
	import EntityFacts from '$lib/components/registry/EntityFacts.svelte';
	import { ListFilters } from '$lib/components/registry/filters.svelte';
	import LinkedIncidents, { LINKED_FACETS, LINKED_SORTS } from '$lib/components/registry/LinkedIncidents.svelte';
	import RecordHero from '$lib/components/registry/RecordHero.svelte';
	import RecordSection from '$lib/components/registry/RecordSection.svelte';
	import type { IncidentCardData } from '$lib/components/registry/types';
	import { buildRecordSocialImagePath } from '$lib/share/recordShareContent';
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

	type Incident = PageData['record']['incidents'][number];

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
	function countByLabel<T>(items: T[], getLabel: (item: T) => string | null | undefined, limit = 5) {
		const counts = new Map<string, { label: string; value: number }>();
		for (const item of items) {
			const label = getLabel(item)?.trim();
			if (!label) continue;
			const key = label.toLocaleLowerCase();
			const current = counts.get(key);
			counts.set(key, { label: current?.label ?? label, value: (current?.value ?? 0) + 1 });
		}
		return [...counts.values()].sort((a, b) => b.value - a.value || a.label.localeCompare(b.label)).slice(0, limit);
	}
	function yearlyItems(items: Incident[]) {
		return countByLabel(items, (incident) => yearOf(incident.incident_date), 16).sort(
			(a, b) => Number(a.label) - Number(b.label)
		);
	}

	const lede = $derived(
		attacker.summary ?? (attacker.actor_type ? actorTypeLabel(attacker.actor_type, lang) : null)
	);
	const malware = $derived(attacker.malware_family ?? attacker.malware_type);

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
	const rankText = $derived(
		record.share_stats.rank
			? `#${fmtNum(record.share_stats.rank)} / ${fmtNum(record.share_stats.actor_total)}`
			: null
	);
	const actorYearItems = $derived(yearlyItems(uniqueIncidents));
	const topVictimItems = $derived(
		data.targets.slice(0, 5).map((target) => ({ label: target.name, value: target.count }))
	);
	// The yearly series of the share image. The year series is continuous and starts at the actor's first
	// active year (its first recorded incident), running through the last, so the
	// timeline begins when the actor first appears; quiet years in between are zero.
	const yearSeries = $derived.by(() => {
		if (actorYearItems.length === 0) return [];
		const counts = new Map(actorYearItems.map((item) => [Number(item.label), item.value]));
		const years = [...counts.keys()];
		const min = Math.min(...years);
		const max = Math.max(...years);
		const out: { label: string; count: number }[] = [];
		for (let year = min; year <= max; year++) out.push({ label: String(year), count: counts.get(year) ?? 0 });
		return out;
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
		incidents: t.incident.statIncidents,
		confirmed: t.incident.confirmedCount,
		rank: lang === 'es' ? 'Rango' : 'Rank',
		malware: 'Malware',
		actorForm: lang === 'es' ? 'Forma del actor' : 'Actor form',
		motivation: lang === 'es' ? 'Motivación' : 'Motivation',
		firstSeen: lang === 'es' ? 'Primer registro' : 'First seen',
		active: lang === 'es' ? 'Activo' : 'Active',
		yearly: lang === 'es' ? 'Incidentes por año' : 'Incidents by year',
		topTargets: lang === 'es' ? 'Objetivos principales' : 'Top targets'
	});
	// Malware family only earns a metric slot when it adds information: many groups
	// name their strain after themselves, so drop it when it just echoes the name.
	const shareMalware = $derived(
		malware && malware.toLocaleLowerCase() !== (attacker.name ?? '').toLocaleLowerCase()
			? malware
			: null
	);
	// Lollipop timeline points; the peak year is highlighted (latest on a tie) so the
	// eye lands on the actor's most active year. A single active year still shows, so
	// the feature zone is never half-empty.
	const shareTimeline = $derived.by(() => {
		if (yearSeries.length === 0) return null;
		let peak = -1;
		let peakVal = -1;
		yearSeries.forEach((point, index) => {
			if (point.count >= peakVal) {
				peakVal = point.count;
				peak = index;
			}
		});
		return {
			title: shareLabels.yearly,
			points: yearSeries.map((point, index) => ({
				year: point.label,
				value: point.count,
				highlight: index === peak && peakVal > 0
			}))
		};
	});
	const shareImage = $derived.by(() => ({
		lang,
		kind: lang === 'es' ? 'Actor de amenaza' : 'Threat actor',
		logo: attacker.logo_path,
		eyebrow: [
			attacker.actor_type ? actorTypeLabel(attacker.actor_type, lang) : null,
			`${shareLabels.active} ${activeRange}`
		]
			.filter(Boolean)
			.join(' · '),
		title: shareTitle,
		description: lede,
		metrics: [
			{
				label: shareLabels.incidents,
				value: `${fmtNum(summary.incident_count)} / ${fmtNum(record.share_stats.registry_total)}`,
				strong: true
			},
			{ label: shareLabels.confirmed, value: fmtNum(summary.confirmed_count) },
			{ label: shareLabels.rank, value: rankText },
			{ label: shareLabels.malware, value: shareMalware },
			{ label: shareLabels.firstSeen, value: yearOf(summary.first_incident_date) }
		].filter((metric) => metric.value != null && metric.value !== '').slice(0, 4),
		timeline: shareTimeline,
		ranked:
			topVictimItems.length > 0
				? {
						title: shareLabels.topTargets,
						items: topVictimItems.map((item, index) => ({
							label: item.label,
							value: item.value,
							highlight: index === 0
						}))
					}
				: null,
		footnote:
			lang === 'es'
				? `Perfil compilado desde ${fmtNum(summary.incident_count)} incidentes documentados y fuentes públicas.`
				: `Profile compiled from ${fmtNum(summary.incident_count)} documented incidents and public sources.`
	}));
	const socialImagePath = $derived(buildRecordSocialImagePath(shareImage));
	const socialImageAlt = $derived(
		lang === 'es'
			? `Imagen social del actor de amenaza: ${shareTitle}`
			: `Social image for threat actor: ${shareTitle}`
	);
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
	image={socialImagePath}
	imageAlt={socialImageAlt}
	locale={localeFor(lang)}
	structuredData={attackerStructuredData}
/>

<main class="bg-background pb-24 text-foreground">
	<RecordHero tone="confirmed" back={{ href: localizedPath('/atacantes', lang), label: t.incident.backActors }}>
		{#snippet actions()}
			<RecordShareMenu {lang} title={shareTitle} text={seoDescription} url={shareUrl} image={shareImage} />
		{/snippet}
		<div class="flex flex-col gap-5 sm:flex-row sm:items-center sm:gap-7">
			<EntityMark name={attacker.name} src={attacker.logo_path} size="2xl" tone="brand" loading="eager" />
			<div class="min-w-0">
				<p class="text-sm font-semibold text-brand">{t.incident.threatActor}{attacker.actor_type && attacker.actor_type !== 'unknown' ? ` · ${actorTypeLabel(attacker.actor_type, lang)}` : ''}</p>
				<h1 class="mt-1.5 text-[clamp(1.9rem,1rem+4.2vw,3.75rem)] leading-[1.04] font-bold tracking-[-0.045em] text-balance [overflow-wrap:anywhere]">
					{attacker.name ?? t.recent.unknownActor}
				</h1>
			</div>
		</div>
		{#if attacker.summary}
			<ExpandableText
				text={attacker.summary}
				lines={5}
				moreLabel={t.incident.showMore}
				lessLabel={t.incident.showLess}
				class="mt-6 max-w-[68ch] text-base leading-relaxed text-pretty text-muted-foreground sm:text-lg"
			/>
		{/if}
		<EntityFacts incidents={cards} counterpart={{ label: t.nav.targets, count: data.targets.length }} />
	</RecordHero>

	<div class="mx-auto max-w-6xl space-y-16 px-5 pt-12 sm:space-y-20 sm:px-6 sm:pt-16">
		<div class="grid grid-cols-1 items-start gap-14 lg:grid-cols-[minmax(0,1fr)_20rem] lg:gap-16">
			<div class="min-w-0 space-y-14 sm:space-y-16">
				{#if cards.length > 1}
					{#if worthCharting(cards)}<RecordSection title={lang === 'es' ? 'Actividad' : 'Activity'}>
						<ActivityMatrix incidents={cards} types={filters.list('type')} years={filters.list('year')} ontype={(v) => filters.toggle('type', v)} onyear={(v) => filters.toggle('year', v)} />
					</RecordSection>{/if}
					{#if data.targets.length}
						<RecordSection title={t.nav.targets}>
							<CounterpartList items={data.targets} route="/victimas" />
						</RecordSection>
					{/if}
				{:else}
					<LinkedIncidents incidents={cards} {filters} omit="actor" />
				{/if}
			</div>

			<aside class="space-y-9">
				<section class="rounded-[14px] border border-border bg-card p-5">
					<h2 class="mb-2 text-lg font-bold tracking-[-0.025em]">{t.incident.actorProfile}</h2>
					<ProfileList
						max={4}
						moreLabel={t.incident.showMore}
						lessLabel={t.incident.showLess}
						rows={[
							{ label: t.incident.actorType, value: actorTypeLabel(attacker.actor_type, lang) },
							...(attacker.actor_form ? [{ label: shareLabels.actorForm, value: actorFormLabel(attacker.actor_form, lang) }] : []),
							...(attacker.motivation ? [{ label: shareLabels.motivation, value: motivationLabel(attacker.motivation, lang) }] : [])
						]}
					/>
					<!-- Every recorded value, not just the first of each list. -->
					{#each [{ label: t.incident.aliases, items: attacker.aliases }, { label: profileLabels.malware, items: malwareChips.map((item) => descriptorLabel(item, lang)) }, { label: profileLabels.vectors, items: vectorChips.map((item) => descriptorLabel(item, lang)) }, { label: profileLabels.variants, items: variantChips.map((item) => descriptorLabel(item, lang)) }] as group (group.label)}
						{#if group.items.length}
							<div class="mt-5">
								<h3 class="mb-2.5 text-sm text-muted-foreground">{group.label}</h3>
								<ChipList items={group.items} max={6} chipClass="max-w-full rounded-full bg-muted px-3 py-1.5 text-[13px] font-medium [overflow-wrap:anywhere]" moreLabel={t.incident.showMore} lessLabel={t.incident.showLess} />
							</div>
						{/if}
					{/each}
				</section>
				<RecordCorrectionDialog recordType="attacker" recordId={attacker.id} recordTitle={attacker.name} class="w-full justify-center" />
			</aside>
		</div>

		{#if cards.length > 1}<LinkedIncidents incidents={cards} {filters} omit="actor" />{/if}
	</div>
</main>
