<script lang="ts">
	import { ArrowUpDown, ExternalLink, Filter, GitBranch, Search, ShieldAlert, UsersRound } from '@lucide/svelte';

	import SeoHead from '$lib/components/SeoHead.svelte';
	import { buildSeoTitle } from '$lib/seo';

	type Campaign = {
		attacker_id: string;
		attacker_name: string | null;
		actor_type: string | null;
		attack_vector: string | null;
		malware_family: string | null;
		incident_count: number;
		victim_count: number;
		sector_count: number;
		first_incident_date: string | null;
		last_incident_date: string | null;
		top_sectors: string[];
		top_attack_types: string[];
		latest_incident_slug: string | null;
		latest_incident_source_key: string | null;
		latest_incident_title: string | null;
	};

	type CampaignsPageData = {
		campaigns: Campaign[];
		summary: {
			total: number;
			multi_incident: number;
			sectors: number;
			linked_incidents: number;
		};
	};

	let { data }: { data: CampaignsPageData } = $props();
	const seoTitle = buildSeoTitle('Campaigns');
	const seoDescription =
		'Campaign and attacker group view for RegistroCiberVE incidents, grouped by linked activity, sectors, and attack types.';

	let search = $state('');
	let sectorFilter = $state('all');
	let sortBy = $state('incidents_desc');

	const humanize = (value: string | null | undefined) => value?.replaceAll('_', ' ') ?? 'unknown';
	const attackerHref = (campaign: Campaign) => `/attackers/${encodeURIComponent(campaign.attacker_id)}`;
	const incidentHref = (campaign: Campaign) =>
		campaign.latest_incident_slug || campaign.latest_incident_source_key
			? `/incidents/${encodeURIComponent(campaign.latest_incident_slug ?? campaign.latest_incident_source_key ?? '')}`
			: null;

	const sectorOptions = $derived(
		[...new Set(data.campaigns.flatMap((campaign) => campaign.top_sectors).filter(Boolean))].sort()
	);

	const filteredCampaigns = $derived.by(() => {
		const query = search.trim().toLowerCase();

		return data.campaigns
			.filter((campaign) => {
				const matchesSearch =
					query.length === 0 ||
					[
						campaign.attacker_name,
						campaign.actor_type,
						campaign.attack_vector,
						campaign.malware_family,
						campaign.latest_incident_title,
						...campaign.top_sectors,
						...campaign.top_attack_types
					]
						.filter(Boolean)
						.join(' ')
						.toLowerCase()
						.includes(query);
				const matchesSector = sectorFilter === 'all' || campaign.top_sectors.includes(sectorFilter);

				return matchesSearch && matchesSector;
			})
			.sort((left, right) => {
				if (sortBy === 'latest_desc') return (right.last_incident_date ?? '').localeCompare(left.last_incident_date ?? '');
				if (sortBy === 'sectors_desc') return right.sector_count - left.sector_count || right.incident_count - left.incident_count;
				return right.incident_count - left.incident_count || (left.attacker_name ?? '').localeCompare(right.attacker_name ?? '');
			});
	});

	function resetFilters() {
		search = '';
		sectorFilter = 'all';
		sortBy = 'incidents_desc';
	}
</script>

<SeoHead
	title={seoTitle}
	description={seoDescription}
	canonicalPath="/campaigns"
/>

<main class="min-h-screen bg-[#f7f6f1] text-[#15110d] antialiased">
	<section class="border-b border-[#15110d]/15 bg-[#15110d] text-[#f7f6f1]">
		<div class="mx-auto grid max-w-7xl gap-8 px-5 py-8 sm:px-8 lg:grid-cols-[1fr_auto] lg:items-end lg:py-10">
			<div>
				<div class="mb-5 inline-flex items-center gap-2 border border-[#f7f6f1]/20 bg-[#f7f6f1]/5 px-3 py-1.5 text-xs font-bold uppercase tracking-[0.18em] text-[#f0c85a]">
					<GitBranch class="size-3.5" />
					Grouped activity
				</div>
				<h1 class="max-w-4xl text-4xl font-black leading-[0.95] tracking-normal sm:text-6xl">Campaigns</h1>
			</div>

			<div class="grid grid-cols-2 gap-px overflow-hidden border border-[#f7f6f1]/20 bg-[#f7f6f1]/20 sm:grid-cols-4 lg:min-w-[580px]">
				<div class="bg-[#15110d] p-4">
					<p class="text-xs font-bold uppercase tracking-[0.16em] text-[#f7f6f1]/50">Groups</p>
					<p class="mt-1 text-3xl font-black">{data.summary.multi_incident}</p>
				</div>
				<div class="bg-[#15110d] p-4">
					<p class="text-xs font-bold uppercase tracking-[0.16em] text-[#f7f6f1]/50">Attackers</p>
					<p class="mt-1 text-3xl font-black text-[#f0c85a]">{data.summary.total}</p>
				</div>
				<div class="bg-[#15110d] p-4">
					<p class="text-xs font-bold uppercase tracking-[0.16em] text-[#f7f6f1]/50">Sectors</p>
					<p class="mt-1 text-3xl font-black">{data.summary.sectors}</p>
				</div>
				<div class="bg-[#15110d] p-4">
					<p class="text-xs font-bold uppercase tracking-[0.16em] text-[#f7f6f1]/50">Links</p>
					<p class="mt-1 text-3xl font-black text-[#ff6b57]">{data.summary.linked_incidents}</p>
				</div>
			</div>
		</div>
	</section>

	<section class="sticky top-0 z-20 border-b border-[#15110d]/15 bg-[#f7f6f1]/95 backdrop-blur">
		<div class="mx-auto grid max-w-7xl gap-3 px-5 py-4 sm:px-8 lg:grid-cols-[minmax(260px,1fr)_220px_170px_auto]">
			<label class="relative block">
				<Search class="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-[#15110d]/45" />
				<input
					bind:value={search}
					class="h-11 w-full border border-[#15110d]/20 bg-white px-10 text-sm font-semibold outline-none transition focus:border-[#9a1c22] focus:ring-2 focus:ring-[#9a1c22]/15"
					placeholder="Search actor, sector, tactic"
				/>
			</label>

			<label class="relative block">
				<Filter class="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-[#15110d]/45" />
				<select
					bind:value={sectorFilter}
					class="h-11 w-full appearance-none border border-[#15110d]/20 bg-white px-10 text-sm font-bold capitalize outline-none transition focus:border-[#9a1c22] focus:ring-2 focus:ring-[#9a1c22]/15"
				>
					<option value="all">All sectors</option>
					{#each sectorOptions as sector (sector)}
						<option value={sector}>{humanize(sector)}</option>
					{/each}
				</select>
			</label>

			<label class="relative block">
				<ArrowUpDown class="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-[#15110d]/45" />
				<select
					bind:value={sortBy}
					class="h-11 w-full appearance-none border border-[#15110d]/20 bg-white px-10 text-sm font-bold outline-none transition focus:border-[#9a1c22] focus:ring-2 focus:ring-[#9a1c22]/15"
				>
					<option value="incidents_desc">Most incidents</option>
					<option value="latest_desc">Latest activity</option>
					<option value="sectors_desc">Most sectors</option>
				</select>
			</label>

			<button class="h-11 border border-[#15110d]/20 px-4 text-sm font-black uppercase tracking-[0.12em] text-[#15110d]/70 transition hover:border-[#9a1c22] hover:text-[#9a1c22]" onclick={resetFilters}>
				Reset
			</button>
		</div>
	</section>

	<section class="mx-auto max-w-7xl px-5 py-6 sm:px-8">
		<div class="mb-4 flex flex-wrap items-center justify-between gap-3">
			<p class="text-sm font-bold uppercase tracking-[0.16em] text-[#15110d]/55">
				Showing {filteredCampaigns.length} of {data.summary.multi_incident}
			</p>
			<div class="h-px flex-1 bg-[#15110d]/10"></div>
			<a href="/statistics" class="text-sm font-black uppercase tracking-[0.12em] text-[#9a1c22]">Statistics</a>
		</div>

		<div class="overflow-hidden border border-[#15110d]/15 bg-white">
			<div class="hidden grid-cols-[minmax(260px,1fr)_220px_220px_130px_150px] border-b border-[#15110d]/15 bg-[#ede8dc] px-4 py-3 text-xs font-black uppercase tracking-[0.14em] text-[#15110d]/60 lg:grid">
				<div>Group</div>
				<div>Attribution</div>
				<div>Tactics / sectors</div>
				<div>Span</div>
				<div class="text-right">Links</div>
			</div>

			{#if filteredCampaigns.length > 0}
				<div class="divide-y divide-[#15110d]/10">
					{#each filteredCampaigns as campaign (campaign.attacker_id)}
						<article class="grid gap-4 px-4 py-5 transition hover:bg-[#fffaf0] lg:grid-cols-[minmax(260px,1fr)_220px_220px_130px_150px] lg:items-center">
							<div class="min-w-0">
								<a href={attackerHref(campaign)} class="text-lg font-black leading-tight text-[#15110d] transition hover:text-[#9a1c22]">{campaign.attacker_name ?? 'Unknown attacker'}</a>
								<p class="mt-2 line-clamp-1 text-sm text-[#15110d]/60">{campaign.latest_incident_title ?? 'No latest incident title recorded.'}</p>
							</div>

							<div>
								<span class="inline-flex items-center gap-1.5 bg-[#15110d] px-2 py-1 text-[10px] font-black uppercase tracking-[0.14em] text-[#f0c85a]">
									<UsersRound class="size-3" />
									{humanize(campaign.actor_type)}
								</span>
								<p class="mt-2 text-sm capitalize text-[#15110d]/60">{humanize(campaign.attack_vector ?? campaign.malware_family)}</p>
							</div>

							<div>
								<div class="flex flex-wrap gap-1.5">
									{#each campaign.top_attack_types as type (type)}
										<span class="border border-[#15110d]/15 px-2 py-1 text-[10px] font-bold uppercase tracking-[0.1em] text-[#15110d]/65">{humanize(type)}</span>
									{/each}
								</div>
								<div class="mt-2 flex flex-wrap gap-1.5">
									{#each campaign.top_sectors as sector (sector)}
										<span class="bg-[#ede8dc] px-2 py-1 text-[10px] font-bold uppercase tracking-[0.1em] text-[#15110d]/65">{humanize(sector)}</span>
									{/each}
								</div>
							</div>

							<div>
								<p class="text-3xl font-black">{campaign.incident_count}</p>
								<p class="text-xs font-bold uppercase tracking-[0.12em] text-[#15110d]/45">{campaign.first_incident_date ?? 'undated'} - {campaign.last_incident_date ?? 'undated'}</p>
							</div>

							<div class="flex justify-between gap-3 lg:justify-end">
								<a href={attackerHref(campaign)} class="inline-flex h-10 items-center justify-center border border-[#15110d]/20 px-3 text-xs font-black uppercase tracking-[0.12em] text-[#15110d] transition hover:border-[#9a1c22] hover:bg-[#9a1c22] hover:text-white">Group</a>
								{#if incidentHref(campaign)}
									<a href={incidentHref(campaign)!} class="inline-flex h-10 items-center justify-center border border-[#15110d]/20 px-3 text-xs font-black uppercase tracking-[0.12em] text-[#15110d] transition hover:border-[#9a1c22] hover:bg-[#9a1c22] hover:text-white">Latest</a>
								{/if}
								<a href={attackerHref(campaign)} class="inline-flex size-10 items-center justify-center border border-[#15110d]/20 text-[#15110d] transition hover:border-[#9a1c22] hover:bg-[#9a1c22] hover:text-white" aria-label="Open attacker group">
									<ExternalLink class="size-4" />
								</a>
							</div>
						</article>
					{/each}
				</div>
			{:else}
				<div class="px-6 py-14 text-center">
					<p class="text-lg font-black">No multi-incident campaigns match the current filters.</p>
					<button class="mt-4 border border-[#15110d]/20 px-4 py-2 text-sm font-black" onclick={resetFilters}>Clear filters</button>
				</div>
			{/if}
		</div>
	</section>
</main>
