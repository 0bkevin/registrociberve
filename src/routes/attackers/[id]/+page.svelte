<script lang="ts">
	import { ArrowLeft, CalendarDays, Crosshair, Fingerprint, ShieldAlert, Skull, UserRound, Moon, Sun } from '@lucide/svelte';

	import RecordCorrectionDialog from '$lib/components/RecordCorrectionDialog.svelte';

	type Incident = {
		id: string;
		source_key: string;
		title: string | null;
		slug: string | null;
		short_description: string | null;
		incident_type: string | null;
		impact_level: string | null;
		verification_status: string | null;
		incident_date: string | null;
		victim_name: string | null;
		victim_sector: string | null;
		victim_country: string | null;
	};

	type AttackerRecord = {
		attacker: {
			id: string;
			name: string | null;
			aliases: string[];
			actor_type: string | null;
			summary: string | null;
			malware_type: string | null;
			malware_family: string | null;
			variant: string | null;
			attack_vector: string | null;
		};
		summary: {
			incident_count: number;
			first_incident_date: string | null;
			last_incident_date: string | null;
			high_impact_count: number;
		};
		incidents: Incident[];
	};

	let { data }: { data: { record: AttackerRecord } } = $props();

	const record = $derived(data.record);
	const attacker = $derived(record.attacker);
	const summary = $derived(record.summary);
	const incidents = $derived(record.incidents);
	const humanize = (value: string | null | undefined) => value?.replaceAll('_', ' ') ?? 'unknown';
	const incidentHref = (incident: Incident) => `/incidents/${encodeURIComponent(incident.slug ?? incident.source_key)}`;

	function toggleTheme() {
		document.documentElement.classList.toggle('dark');
	}
</script>

<svelte:head>
	<title>{attacker.name ?? 'Attacker'} | RegistroCiberVE</title>
	<meta name="description" content={`Attacker profile for ${attacker.name ?? 'an incident attacker'} in RegistroCiberVE.`} />
</svelte:head>

<main class="min-h-screen bg-[#Fcfcfc] text-black antialiased selection:bg-[#7a0016] selection:text-white transition-colors duration-300 dark:bg-[#09090b] dark:text-white">
	<div class="fixed right-6 top-6 z-50 flex gap-2">
		<a href="/attackers" class="inline-flex size-10 items-center justify-center rounded-full border border-black/10 bg-white/80 text-black/70 shadow-sm backdrop-blur-md transition hover:scale-105 hover:bg-white dark:border-white/10 dark:bg-black/80 dark:text-white/70 dark:hover:bg-black" aria-label="Back to attackers">
			<ArrowLeft class="size-5" />
		</a>
		<button onclick={toggleTheme} class="inline-flex size-10 items-center justify-center rounded-full border border-black/10 bg-white/80 text-black/70 shadow-sm backdrop-blur-md transition hover:scale-105 hover:bg-white dark:border-white/10 dark:bg-black/80 dark:text-white/70 dark:hover:bg-black" aria-label="Toggle theme">
			<span class="dark:hidden"><Moon class="size-5" /></span>
			<span class="hidden dark:inline-block"><Sun class="size-5" /></span>
		</button>
	</div>

	<div class="mx-auto max-w-6xl px-6 py-10 lg:py-16">
		<div class="mb-8">
			<a href="/attackers" class="mb-8 inline-flex items-center gap-2 text-sm font-bold text-black/50 transition hover:text-[#7a0016] dark:text-white/50 dark:hover:text-[#ff4d6d]">
				<ArrowLeft class="size-4" />
				All Threat Actors
			</a>

			<div class="mb-8 flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
				<div class="flex flex-wrap items-center gap-2">
					<div class="inline-flex items-center gap-1.5 rounded-md bg-[#7a0016] px-3 py-1 text-xs font-bold uppercase tracking-wider text-white shadow-sm dark:bg-[#ff4d6d] dark:text-black">
						<Skull class="size-3.5" />
						Threat Actor
					</div>
				</div>
			</div>

			<h1 class="mb-8 max-w-4xl text-4xl font-extrabold leading-[1.05] tracking-normal text-black dark:text-white sm:text-5xl lg:text-6xl">
				{attacker.name ?? 'Unknown Actor'}
			</h1>

			<div class="border-l-4 border-[#7a0016] pl-5 dark:border-[#ff4d6d]">
				<p class="max-w-3xl text-lg font-medium leading-relaxed text-black/70 dark:text-white/70 sm:text-xl">
					{attacker.summary ?? `${humanize(attacker.actor_type)} with ${humanize(attacker.attack_vector)} activity recorded in linked incidents.`}
				</p>
			</div>
		</div>

		<div class="mb-12 border-b border-black/10 py-6 dark:border-white/10">
			<div class="grid grid-cols-2 md:grid-cols-4 gap-8">
				<!-- Incidents -->
				<div>
					<div class="flex items-center gap-2 text-black/50 dark:text-white/50 mb-2">
						<ShieldAlert class="size-3.5" />
						<span class="text-[10px] font-bold uppercase tracking-widest">Incidents</span>
					</div>
					<div class="font-bold text-lg text-black dark:text-white">{summary.incident_count}</div>
				</div>
				
				<!-- High Impact -->
				<div class="md:pl-8 md:border-l border-black/10 dark:border-white/10">
					<div class="flex items-center gap-2 text-black/50 dark:text-white/50 mb-2">
						<Crosshair class="size-3.5" />
						<span class="text-[10px] font-bold uppercase tracking-widest">High Impact</span>
					</div>
					<div class="font-bold text-lg text-[#7a0016] dark:text-[#ff4d6d]">{summary.high_impact_count}</div>
				</div>

				<!-- First Seen -->
				<div class="md:pl-8 md:border-l border-black/10 dark:border-white/10">
					<div class="flex items-center gap-2 text-black/50 dark:text-white/50 mb-2">
						<CalendarDays class="size-3.5" />
						<span class="text-[10px] font-bold uppercase tracking-widest">First Seen</span>
					</div>
					<div class="font-bold text-lg text-black dark:text-white">{summary.first_incident_date ?? 'undated'}</div>
				</div>

				<!-- Latest Seen -->
				<div class="md:pl-8 md:border-l border-black/10 dark:border-white/10">
					<div class="flex items-center gap-2 text-black/50 dark:text-white/50 mb-2">
						<CalendarDays class="size-3.5" />
						<span class="text-[10px] font-bold uppercase tracking-widest">Latest Seen</span>
					</div>
					<div class="font-bold text-lg text-black dark:text-white">{summary.last_incident_date ?? 'undated'}</div>
				</div>
			</div>
		</div>

		<div class="grid grid-cols-1 items-start gap-12 lg:grid-cols-[1fr_320px] lg:gap-20">
			<!-- Linked Incidents Feed -->
			<div class="space-y-16">
				<section>
					<h2 class="mb-6 flex items-center gap-3 text-2xl font-extrabold text-black dark:text-white">
						<ShieldAlert class="size-6 text-[#7a0016] dark:text-[#ff4d6d]" />
						Linked Incidents
					</h2>

					{#if incidents.length > 0}
						<div class="space-y-6">
							{#each incidents as incident (incident.id)}
								<div class="rounded-xl border border-black/10 bg-black/[0.01] p-5 shadow-sm transition hover:border-[#7a0016]/30 hover:bg-black/[0.02] dark:border-white/10 dark:bg-white/[0.01] dark:hover:border-[#ff4d6d]/30 dark:hover:bg-white/[0.02]">
									<div class="flex flex-wrap items-center justify-between gap-4 mb-3">
										<a href={incidentHref(incident)} class="text-xl font-bold leading-tight text-black transition-colors hover:text-[#7a0016] dark:text-white dark:hover:text-[#ff4d6d]">
											{incident.title ?? incident.source_key}
										</a>
										
										<span class="rounded-md border border-black/10 bg-[#Fcfcfc] px-2.5 py-1 text-[10px] font-bold uppercase tracking-wider text-black/70 dark:border-white/10 dark:bg-[#09090b] dark:text-white/70">
											{incident.incident_date ?? 'undated'}
										</span>
									</div>
									
									<p class="text-sm leading-relaxed text-black/70 dark:text-white/70 mb-4">{incident.short_description ?? 'No short description recorded.'}</p>
									
									<div class="flex flex-wrap items-center justify-between gap-3 pt-3 border-t border-black/5 dark:border-white/5 text-sm">
										<div class="flex flex-wrap gap-2">
											<span class="inline-flex items-center gap-1.5 bg-black/5 dark:bg-white/5 border border-black/10 dark:border-white/10 px-2.5 py-1 rounded text-[10px] font-semibold text-black/70 dark:text-white/70 capitalize">
												Target: {incident.victim_name ?? 'Unknown Target'}
											</span>
											{#if incident.victim_sector}
												<span class="border border-black/10 dark:border-white/10 px-2.5 py-1 rounded text-[10px] font-semibold text-black/60 dark:text-white/60 capitalize">
													{humanize(incident.victim_sector)}
												</span>
											{/if}
										</div>
										
										<span class="inline-flex items-center gap-1.5 rounded-md border px-2.5 py-1 text-[10px] font-bold uppercase tracking-wider {incident.verification_status === 'partially_verified' ? 'border-[#c79324]/30 bg-[#c79324]/10 text-[#c79324]' : incident.verification_status === 'verified' ? 'border-[#237a4e]/30 bg-[#237a4e]/10 text-[#237a4e]' : 'border-[#7a0016]/30 bg-[#7a0016]/10 text-[#7a0016] dark:border-[#ff4d6d]/30 dark:bg-[#ff4d6d]/10 dark:text-[#ff4d6d]'}">
											{humanize(incident.verification_status)}
										</span>
									</div>
								</div>
							{/each}
						</div>
					{:else}
						<p class="text-black/60 dark:text-white/60">No linked incidents recorded.</p>
					{/if}
				</section>
			</div>

			<!-- Sidebar Profile Details -->
			<aside class="space-y-10 lg:sticky lg:top-24">
				<div class="flex flex-col gap-3">
					<RecordCorrectionDialog
						recordType="attacker"
						recordId={attacker.id}
						recordTitle={attacker.name}
						class="w-full justify-center"
					/>
				</div>

				<section>
					<div class="mb-4 flex items-center gap-2 text-black/50 dark:text-white/50">
						<UserRound class="size-4" />
						<h3 class="text-xs font-bold uppercase tracking-widest">Actor Profile</h3>
					</div>

					<dl class="space-y-4 text-sm">
						<div class="flex flex-col gap-1 border-b border-black/5 pb-3 dark:border-white/5">
							<dt class="font-medium text-black/50 dark:text-white/50">Actor Type</dt>
							<dd class="text-base font-bold capitalize text-black dark:text-white">{humanize(attacker.actor_type)}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-black/5 pb-3 dark:border-white/5">
							<dt class="font-medium text-black/50 dark:text-white/50">Malware Family</dt>
							<dd class="text-base font-bold capitalize text-black dark:text-white">{humanize(attacker.malware_family ?? attacker.malware_type)}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-black/5 pb-3 dark:border-white/5">
							<dt class="font-medium text-black/50 dark:text-white/50">Variant</dt>
							<dd class="text-base font-bold capitalize text-black dark:text-white">{humanize(attacker.variant)}</dd>
						</div>
						<div class="flex flex-col gap-1 border-b border-black/5 pb-3 dark:border-white/5">
							<dt class="font-medium text-black/50 dark:text-white/50">Attack Vector</dt>
							<dd class="text-base font-bold capitalize text-black dark:text-white">{humanize(attacker.attack_vector)}</dd>
						</div>
					</dl>
				</section>

				<section>
					<div class="mb-4 flex items-center gap-2 text-black/50 dark:text-white/50">
						<Fingerprint class="size-4" />
						<h3 class="text-xs font-bold uppercase tracking-widest">Aliases</h3>
					</div>
					
					{#if attacker.aliases.length > 0}
						<div class="flex flex-wrap gap-2">
							{#each attacker.aliases as alias (alias)}
								<span class="rounded-full border border-black/10 px-3 py-1.5 text-xs font-medium text-black/80 dark:border-white/10 dark:text-white/80">
									{alias}
								</span>
							{/each}
						</div>
					{:else}
						<p class="text-sm text-black/50 dark:text-white/50">No aliases recorded.</p>
					{/if}
				</section>
			</aside>
		</div>
	</div>
</main>
