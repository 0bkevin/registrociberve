<script lang="ts">
	/** What happened and when. Events of one day share its date; a long case opens on its first ones. */
	import ExpandableText from '$lib/components/ExpandableText.svelte';
	import { Button } from '$lib/components/ui/button/index.js';
	import { eventTypeLabel, formatDate } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';

	let { events }: { events: { date: string | null; type: string | null; description: string | null }[] } = $props();
	const l = useLocale();

	const FOLD = 5;
	let all = $state(false);
	const shown = $derived(all || events.length <= FOLD + 1 ? events : events.slice(0, FOLD));
	const days = $derived.by(() => {
		const out: { date: string | null; events: typeof events }[] = [];
		for (const event of shown) {
			const date = event.date?.slice(0, 10) ?? null;
			if (!out.length || out[out.length - 1].date !== date) out.push({ date, events: [] });
			out[out.length - 1].events.push(event);
		}
		return out;
	});
</script>

<ol>
	{#each days as day, i (i)}
		<li>
			<p class="when">
				<time class="tnum" datetime={day.date ?? undefined}>{formatDate(day.date, l.lang) ?? l.t.recent.undated}</time>
				{#if day.events.length === 1 && day.events[0].type}<span class="font-semibold text-brand sm:hidden">{eventTypeLabel(day.events[0].type, l.lang)}</span>{/if}
			</p>
			<div class="min-w-0 space-y-4">
				{#each day.events as event, j (j)}
					<div>
						{#if event.type}<p class={['text-[13px] font-semibold text-brand', day.events.length === 1 && 'max-sm:hidden']}>{eventTypeLabel(event.type, l.lang)}</p>{/if}
						<ExpandableText
							text={event.description ?? l.t.incident.noDescription}
							lines={4}
							moreLabel={l.t.incident.showMore}
							lessLabel={l.t.incident.showLess}
							class="mt-0.5 max-w-[68ch] text-[15px] leading-relaxed text-pretty text-foreground/90"
						/>
					</div>
				{/each}
			</div>
		</li>
	{/each}
</ol>
{#if shown.length < events.length}
	<Button variant="outline" class="tap mt-5 px-3.5" onclick={() => (all = true)}>{l.L(`Ver los ${events.length} hechos`, `See all ${events.length} events`)}</Button>
{/if}

<style>
	li {
		position: relative;
		display: grid;
		gap: 0.25rem;
		padding: 0 0 1.5rem 1.6rem;
	}
	li:last-child {
		padding-bottom: 0;
	}
	li::before {
		content: '';
		position: absolute;
		top: 0.35rem;
		left: 0;
		width: 11px;
		height: 11px;
		border-radius: 50%;
		background: var(--brand);
	}
	li:not(:last-child)::after {
		content: '';
		position: absolute;
		top: 1.35rem;
		bottom: 0;
		left: 5px;
		width: 1px;
		background: color-mix(in oklch, var(--brand) 32%, var(--border));
	}
	.when {
		display: flex;
		flex-wrap: wrap;
		gap: 0 0.75rem;
		font-size: 14px;
	}
	time {
		font-weight: 600;
		white-space: nowrap;
	}
	@media (min-width: 640px) {
		li {
			grid-template-columns: 6.75rem minmax(0, 1fr);
			gap: 1.25rem;
		}
	}
</style>
