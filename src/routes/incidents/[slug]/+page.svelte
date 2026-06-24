<script lang="ts">
	import {
		Activity,
		ArrowLeft,
		ArrowRight,
		CalendarDays,
		CheckCircle2,
		Clock,
		Database,
		ExternalLink,
		FileText,
		Globe,
		Info,
		Moon,
		ShieldAlert,
		Sun,
		User
	} from '@lucide/svelte';

	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';

	type RecordData = {
		record: {
			incident: {
				id: string;
				source_key: string;
				slug: string | null;
				title: string | null;
				short_description: string | null;
				detailed_description: string | null;
				incident_type: string | null;
				impact_level: string | null;
				verification_status: string | null;
			};
			victim: {
				name: string | null;
				website_url: string | null;
				domain: string | null;
				sector: string | null;
				industry: string | null;
				organization_type: string | null;
				country: string | null;
			};
			attacker: {
				name: string | null;
				aliases: string[];
				actor_type: string | null;
				summary: string | null;
				attack_vector: string | null;
				malware_family: string | null;
			};
			timeline: {
				best_estimated_incident_date: string | null;
				best_estimated_incident_date_confidence: string | null;
				first_public_report_date: string | null;
				actor_claim_date: string | null;
				events: {
					date: string | null;
					type: string | null;
					description: string | null;
				}[];
			};
			impact: {
				victim_risk_level: string | null;
				impact_summary: string | null;
				affected_systems: string[];
				compromised_information: string[];
				data_formats: string[];
				leaked_record_count: number | null;
				affected_people_count: number | null;
			};
			sources: {
				url: string | null;
				title: string | null;
				publisher_site: string | null;
				published_at: string | null;
				published_at_raw: string | null;
				source_type: string | null;
				evidence_role: string | null;
				certainty: string | null;
			}[];
			verification: {
				best_source_url: string | null;
				missing_evidence: string[];
				ambiguities_conflicts: string[];
				review_notes: string[];
				review_recommendation: string | null;
			};
		};
	};

	let { data }: { data: RecordData } = $props();

	const record = $derived(data.record);
	const humanize = (value: string | null | undefined) => value?.replaceAll('_', ' ') ?? 'unknown';
	const incidentDate = $derived(
		record.timeline.best_estimated_incident_date ??
			record.timeline.actor_claim_date ??
			record.timeline.first_public_report_date ??
			'undated'
	);
	const primaryEvidenceUrl = $derived(record.verification.best_source_url ?? record.sources.find((source) => source.url)?.url ?? null);
	const impactDetails = $derived([
		...record.impact.compromised_information,
		...record.impact.affected_systems,
		...record.impact.data_formats
	]);

	function toggleTheme() {
		document.documentElement.classList.toggle('dark');
	}
</script>

<svelte:head>
	<title>{record.incident.title ?? 'Incident'} | RegistroCiberVE</title>
	<meta name="description" content={record.incident.short_description ?? 'RegistroCiberVE incident record'} />
</svelte:head>

<main class="min-h-screen bg-[#Fcfcfc] text-black antialiased selection:bg-[#7a0016] selection:text-white transition-colors duration-300 dark:bg-[#09090b] dark:text-white">
	<div class="fixed right-6 top-6 z-50 flex gap-2">
		<a href="/incidents" class="inline-flex size-10 items-center justify-center rounded-full border border-black/10 bg-white/80 text-black/70 shadow-sm backdrop-blur-md transition hover:scale-105 hover:bg-white dark:border-white/10 dark:bg-black/80 dark:text-white/70 dark:hover:bg-black" aria-label="Back to incidents">
			<ArrowLeft class="size-5" />
		</a>
		<button onclick={toggleTheme} class="inline-flex size-10 items-center justify-center rounded-full border border-black/10 bg-white/80 text-black/70 shadow-sm backdrop-blur-md transition hover:scale-105 hover:bg-white dark:border-white/10 dark:bg-black/80 dark:text-white/70 dark:hover:bg-black" aria-label="Toggle theme">
			<span class="dark:hidden"><Moon class="size-5" /></span>
			<span class="hidden dark:inline-block"><Sun class="size-5" /></span>
		</button>
	</div>

	<div class="mx-auto max-w-6xl px-6 py-10 lg:py-16">
		<div class="mb-8">
			<a href="/incidents" class="mb-8 inline-flex items-center gap-2 text-sm font-bold text-black/50 transition hover:text-[#7a0016] dark:text-white/50 dark:hover:text-[#ff4d6d]">
				<ArrowLeft class="size-4" />
				All incidents
			</a>

			<div class="mb-8 flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
				<div class="flex flex-wrap items-center gap-2">
					<div class="inline-flex items-center gap-1.5 rounded-md bg-[#7a0016] px-3 py-1 text-xs font-bold uppercase tracking-wider text-white shadow-sm dark:bg-[#ff4d6d] dark:text-black">
						<ShieldAlert class="size-3.5" />
						{humanize(record.incident.incident_type)}
					</div>
					<div class="inline-flex items-center gap-1.5 rounded-md border border-black/10 bg-black/5 px-3 py-1 text-xs font-semibold uppercase tracking-wider text-black/70 dark:border-white/10 dark:bg-white/5 dark:text-white/70">
						<Clock class="size-3.5" />
						{incidentDate}
					</div>
				</div>
			</div>

			<h1 class="mb-8 max-w-4xl text-4xl font-extrabold leading-[1.05] tracking-normal text-black dark:text-white sm:text-5xl lg:text-6xl">
				{record.incident.title ?? 'Untitled incident'}
			</h1>

			<div class="border-l-4 border-[#7a0016] pl-5 dark:border-[#ff4d6d]">
				<p class="max-w-3xl text-lg font-medium leading-relaxed text-black/70 dark:text-white/70 sm:text-xl">
					{record.incident.short_description ?? 'No short description is available for this incident.'}
				</p>
			</div>
		</div>

		<div class="mb-12 border-b border-black/10 py-6 dark:border-white/10">
		<div class="grid grid-cols-2 md:grid-cols-4 gap-8">
				<!-- Target -->
				<div>
					<div class="flex items-center gap-2 text-black/50 dark:text-white/50 mb-2">
						<Globe class="size-3.5" />
						<span class="text-[10px] font-bold uppercase tracking-widest">Target</span>
					</div>
					<div class="font-bold text-lg text-black dark:text-white line-clamp-1" title={record.victim.name ?? ''}>{record.victim.name ?? 'Unknown target'}</div>
					<div class="text-sm text-black/50 dark:text-white/50 capitalize mt-1">{humanize(record.victim.sector)} Sector</div>
				</div>
				
				<!-- Actor -->
				<div class="md:pl-8 md:border-l border-black/10 dark:border-white/10">
					<div class="flex items-center gap-2 text-black/50 dark:text-white/50 mb-2">
						<User class="size-3.5" />
						<span class="text-[10px] font-bold uppercase tracking-widest">Threat Actor</span>
					</div>
					<div class="font-bold text-lg text-[#7a0016] dark:text-[#ff4d6d] line-clamp-1">{record.attacker.name ?? 'Unknown actor'}</div>
					<div class="text-sm text-black/50 dark:text-white/50 mt-1 capitalize">{humanize(record.attacker.actor_type)}</div>
				</div>

				<!-- Verification -->
				<div class="md:pl-8 md:border-l border-black/10 dark:border-white/10">
					<div class="flex items-center gap-2 text-black/50 dark:text-white/50 mb-2">
						<CheckCircle2 class="size-3.5" />
						<span class="text-[10px] font-bold uppercase tracking-widest">Status</span>
					</div>
					<div class="font-bold text-lg text-black dark:text-white capitalize">{humanize(record.incident.verification_status)}</div>
				</div>

				<!-- Impact -->
				<div class="md:pl-8 md:border-l border-black/10 dark:border-white/10">
					<div class="flex items-center gap-2 text-black/50 dark:text-white/50 mb-2">
						<Activity class="size-3.5" />
						<span class="text-[10px] font-bold uppercase tracking-widest">Known Impact</span>
					</div>
					<div class="font-bold text-lg text-black dark:text-white capitalize">{humanize(record.impact.victim_risk_level)}</div>
					<div class="text-sm text-black/50 dark:text-white/50 capitalize mt-1">{humanize(record.incident.impact_level)}</div>
				</div>
			</div>
		</div>

		<div class="grid grid-cols-1 items-start gap-12 lg:grid-cols-[1fr_320px] lg:gap-20">
			<div class="space-y-16">
				<section>
					<h2 class="mb-6 flex items-center gap-3 text-2xl font-extrabold text-black dark:text-white">
						<FileText class="size-6 text-[#7a0016] dark:text-[#ff4d6d]" />
						Incident Overview
					</h2>

					<div class="max-w-none text-lg leading-relaxed text-black/80 dark:text-white/80">
						<p>{record.incident.detailed_description ?? record.incident.short_description ?? 'No detailed description is available for this incident.'}</p>
					</div>

					{#if record.verification.review_recommendation || record.verification.missing_evidence.length > 0}
						<div class="mt-8 flex gap-4 border-l-4 border-[#7a0016] bg-[#7a0016]/5 p-5 dark:border-[#ff4d6d] dark:bg-[#ff4d6d]/10">
							<Info class="mt-0.5 size-5 shrink-0 text-[#7a0016] dark:text-[#ff4d6d]" />
							<div>
								<h4 class="mb-1 text-sm font-bold uppercase tracking-wider text-[#7a0016] dark:text-[#ff4d6d]">Verification Note</h4>
								<p class="text-base font-medium text-black/80 dark:text-white/80">
									{record.verification.review_recommendation ?? record.verification.missing_evidence[0]}
								</p>
							</div>
						</div>
					{/if}
				</section>

				{#if impactDetails.length > 0 || record.impact.impact_summary}
					<hr class="border-black/10 dark:border-white/10" />
					<section>
						<h2 class="mb-6 flex items-center gap-3 text-2xl font-extrabold text-black dark:text-white">
							<Activity class="size-6 text-[#7a0016] dark:text-[#ff4d6d]" />
							Impact Details
						</h2>
						{#if record.impact.impact_summary}
							<p class="mb-5 text-lg leading-relaxed text-black/75 dark:text-white/75">{record.impact.impact_summary}</p>
						{/if}
						<div class="flex flex-wrap gap-2">
							{#each impactDetails as detail (detail)}
								<span class="rounded-md border border-black/10 px-3 py-1.5 text-sm font-semibold capitalize text-black/70 dark:border-white/10 dark:text-white/70">{humanize(detail)}</span>
							{/each}
						</div>
					</section>
				{/if}

				<hr class="border-black/10 dark:border-white/10" />

				<section>
					<h2 class="mb-8 flex items-center gap-3 text-2xl font-extrabold text-black dark:text-white">
						<CalendarDays class="size-6 text-[#7a0016] dark:text-[#ff4d6d]" />
						Timeline of Events
					</h2>

					{#if record.timeline.events.length > 0}
						<div class="relative space-y-8 pl-8">
							<div class="absolute bottom-3 left-[15px] top-3 w-[2px] bg-gradient-to-b from-[#7a0016] via-black/10 to-transparent dark:from-[#ff4d6d] dark:via-white/10"></div>

							{#each record.timeline.events as event, i (event.description ?? `${event.date}-${i}`)}
								<div class="group relative flex items-start gap-6">
									<div class="absolute -left-[32px] top-2 z-10 size-4 rounded-full border-4 border-[#Fcfcfc] transition dark:border-[#09090b] {i === 0 ? 'bg-[#7a0016] shadow-[0_0_0_2px_rgba(122,0,22,0.2)] dark:bg-[#ff4d6d] dark:shadow-[0_0_0_2px_rgba(255,77,109,0.2)]' : 'bg-black/30 group-hover:bg-black/50 dark:bg-white/30 dark:group-hover:bg-white/50'}"></div>

									<div class="flex-1 rounded-xl border border-black/5 bg-black/[0.02] p-5 shadow-sm transition hover:border-black/10 hover:bg-black/[0.04] hover:shadow-md dark:border-white/5 dark:bg-white/[0.02] dark:hover:border-white/10 dark:hover:bg-white/[0.04]">
										<div class="mb-3 flex flex-wrap items-center gap-3">
											<time class="flex items-center gap-2 text-base font-bold text-black dark:text-white">
												<CalendarDays class="size-4 text-black/40 dark:text-white/40" />
												{event.date ?? 'undated'}
											</time>
											<span class="rounded-md border border-black/10 bg-[#Fcfcfc] px-2.5 py-1 text-[10px] font-bold uppercase tracking-wider text-black/70 dark:border-white/10 dark:bg-[#09090b] dark:text-white/70">
												{humanize(event.type)}
											</span>
										</div>
										<p class="text-base leading-relaxed text-black/80 dark:text-white/80">{event.description ?? 'No event description available.'}</p>
									</div>
								</div>
							{/each}
						</div>
					{:else}
						<p class="text-black/60 dark:text-white/60">No structured timeline events are available for this incident.</p>
					{/if}
				</section>

				<hr class="border-black/10 dark:border-white/10" />

				<section>
					<div class="mb-8 flex items-center justify-between">
						<h2 class="flex items-center gap-3 text-2xl font-extrabold text-black dark:text-white">
							<Database class="size-6 text-[#7a0016] dark:text-[#ff4d6d]" />
							Evidence & Sources
						</h2>
						<span class="text-sm font-semibold text-black/50 dark:text-white/50">{record.sources.length} items</span>
					</div>

					{#if record.sources.length > 0}
						<div class="space-y-4">
							{#each record.sources as source, index (source.url ?? `${source.title}-${index}`)}
								<a href={source.url ?? '#'} target={source.url ? '_blank' : undefined} rel="noreferrer" class="group flex flex-col justify-between gap-4 rounded-xl border border-black/10 p-5 transition hover:border-[#7a0016]/30 hover:bg-black/[0.02] dark:border-white/10 dark:hover:border-[#ff4d6d]/30 dark:hover:bg-white/[0.02] sm:flex-row sm:items-center">
									<div class="flex-1">
										<h3 class="mb-2 flex items-center gap-2 text-base font-bold leading-snug text-black transition group-hover:text-[#7a0016] dark:text-white dark:group-hover:text-[#ff4d6d]">
											{source.title ?? source.url ?? 'Untitled source'}
											{#if source.url}
												<ExternalLink class="size-4 shrink-0 text-black/30 group-hover:text-[#7a0016] dark:text-white/30 dark:group-hover:text-[#ff4d6d]" />
											{/if}
										</h3>

										<div class="flex flex-wrap items-center gap-x-4 gap-y-2 text-sm text-black/60 dark:text-white/60">
											<div class="flex items-center gap-1.5">
												<Globe class="size-3.5 opacity-70" />
												<span class="font-medium">{source.publisher_site ?? 'unknown source'}</span>
											</div>
											{#if source.published_at || source.published_at_raw}
												<div class="flex items-center gap-1.5">
													<CalendarDays class="size-3.5 opacity-70" />
													<span>{source.published_at ?? source.published_at_raw}</span>
												</div>
											{/if}
										</div>
									</div>

									<div class="flex items-center gap-2 sm:flex-col sm:items-end">
										<span class="rounded-md bg-black/5 px-2.5 py-1 text-[10px] font-bold uppercase tracking-wider text-black/70 dark:bg-white/10 dark:text-white/70">
											{humanize(source.evidence_role)}
										</span>
										<span class="rounded-md border border-black/10 px-2.5 py-1 text-[10px] font-bold uppercase tracking-wider text-black/60 dark:border-white/10 dark:text-white/60">
											{humanize(source.source_type)}
										</span>
									</div>
								</a>
							{/each}
						</div>
					{:else}
						<p class="text-black/60 dark:text-white/60">No evidence sources are currently attached to this incident.</p>
					{/if}
				</section>
			</div>

			<aside class="space-y-10 lg:sticky lg:top-24">
				<div class="flex flex-col gap-3">
					{#if primaryEvidenceUrl}
						<a href={primaryEvidenceUrl} target="_blank" rel="noreferrer" class="flex w-full items-center justify-center gap-2 rounded-lg bg-[#7a0016] px-4 py-3.5 text-sm font-bold text-white shadow-sm transition-colors hover:bg-[#90001a]">
							View Primary Evidence
							<ArrowRight class="size-4" />
						</a>
					{/if}
					{#if record.victim.website_url}
						<a href={record.victim.website_url} target="_blank" rel="noreferrer" class="flex w-full items-center justify-center gap-2 rounded-lg border border-black/20 bg-transparent px-4 py-3.5 text-sm font-bold text-black transition-colors hover:bg-black/5 dark:border-white/20 dark:text-white dark:hover:bg-white/5">
							<Globe class="size-4" />
							Inspect Target Website
						</a>
					{/if}
					<RecordCorrectionDialog
						recordType="incident"
						recordId={record.incident.id}
						recordTitle={record.incident.title}
						class="w-full justify-center"
					/>
				</div>

				<section>
					<div class="mb-4 flex items-center gap-2 text-black/50 dark:text-white/50">
						<Globe class="size-4" />
						<h3 class="text-xs font-bold uppercase tracking-widest">Target Profile</h3>
					</div>

					<p class="mb-1 text-xl font-bold text-black dark:text-white">{record.victim.name ?? 'Unknown target'}</p>
					<p class="mb-6 text-sm font-mono text-black/60 dark:text-white/60">{record.victim.domain ?? 'no domain recorded'}</p>

					<dl class="space-y-4 text-sm">
						<div class="flex flex-col gap-1 border-b border-black/5 pb-3 dark:border-white/5">
							<dt class="font-medium text-black/50 dark:text-white/50">Location</dt>
							<dd class="text-base font-bold text-black dark:text-white">{record.victim.country ?? 'Unknown'}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-black/5 pb-3 dark:border-white/5">
							<dt class="font-medium text-black/50 dark:text-white/50">Sector</dt>
							<dd class="text-base font-bold capitalize text-black dark:text-white">{humanize(record.victim.sector)}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-black/5 pb-3 dark:border-white/5">
							<dt class="font-medium text-black/50 dark:text-white/50">Organization Type</dt>
							<dd class="text-base font-bold capitalize text-black dark:text-white">{humanize(record.victim.organization_type)}</dd>
						</div>
					</dl>
				</section>

				<section>
					<div class="mb-4 flex items-center gap-2 text-black/50 dark:text-white/50">
						<User class="size-4" />
						<h3 class="text-xs font-bold uppercase tracking-widest">Attacker Profile</h3>
					</div>

					<p class="mb-3 text-xl font-bold text-[#7a0016] dark:text-[#ff4d6d]">{record.attacker.name ?? 'Unknown actor'}</p>
					{#if record.attacker.summary}
						<p class="mb-6 text-base leading-relaxed text-black/70 dark:text-white/70">
							{record.attacker.summary}
						</p>
					{/if}

					{#if record.attacker.aliases.length > 0}
						<div>
							<span class="mb-3 block text-xs font-bold uppercase tracking-widest text-black/50 dark:text-white/50">Known Aliases</span>
							<div class="flex flex-wrap gap-2">
								{#each record.attacker.aliases as alias (alias)}
									<span class="rounded-full border border-black/10 px-3 py-1.5 text-xs font-medium text-black/80 dark:border-white/10 dark:text-white/80">
										{alias}
									</span>
								{/each}
							</div>
						</div>
					{/if}
				</section>
			</aside>
		</div>
	</div>
</main>
