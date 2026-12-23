<script lang="ts">
	/**
	 * Every actor of the registry as a column of its incidents, from the most to
	 * the least active: how much a few of them weigh is the first thing to see.
	 * Under a mouse each column names its actor and leads to it; the list below
	 * holds the same links.
	 */
	import { actorTypeLabel } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';
	import { localizedPath } from '$lib/seo';

	type Actor = { id: string; name: string | null; actor_type: string | null; incident_count: number };
	let { actors, shown }: { actors: Actor[]; shown: Actor[] } = $props();
	const l = useLocale();

	const columns = $derived(actors.toSorted((a, b) => b.incident_count - a.incident_count || (a.name ?? '').localeCompare(b.name ?? '')));
	const visible = $derived(new Set(shown.map((actor) => actor.id)));
	let pointed = $state.raw<Actor>();
	const read = $derived(pointed ?? columns.find((actor) => visible.has(actor.id)));
</script>

<div class="skyline" style="--n: {columns.length}; --max: {columns[0]?.incident_count ?? 1}" aria-hidden="true">
	<p class="read">
		{#if read}
			<span class="name">{read.name ?? l.t.recent.unknownActor}</span>
			<span class="tnum text-sm text-muted-foreground">{l.t.entity.incidents(read.incident_count)} · {actorTypeLabel(read.actor_type, l.lang)}</span>
		{/if}
	</p>
	<!-- svelte-ignore a11y_no_static_element_interactions -->
	<div class="columns" onpointerleave={() => (pointed = undefined)}>
		{#each columns as actor (actor.id)}
			<a
				href={localizedPath(`/atacantes/${encodeURIComponent(actor.id)}`, l.lang)}
				tabindex="-1"
				aria-label={actor.name ?? l.t.recent.unknownActor}
				class:out={!visible.has(actor.id)}
				class:read-now={read === actor}
				onpointerenter={() => (pointed = actor)}><span style="--h: {actor.incident_count}"></span></a
			>
		{/each}
	</div>
</div>

<style>
	.skyline {
		container-type: inline-size;
		position: relative;
	}
	/* The curve falls to the right, so its upper corner is free for the reading. */
	.read {
		position: absolute;
		top: 0;
		right: 0;
		width: 68%;
		text-align: right;
	}
	.name {
		display: block;
		overflow: hidden;
		font-size: 1.375rem;
		font-weight: 700;
		line-height: 1.25;
		letter-spacing: -0.035em;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.columns {
		--dot: calc(100cqw / var(--n));
		display: flex;
		height: calc(var(--dot) * var(--max));
		border-bottom: 1px solid var(--border);
	}
	a {
		display: flex;
		width: var(--dot);
		align-items: flex-end;
		outline: none;
		transition: opacity 160ms ease;
	}
	a span {
		width: 100%;
		height: calc(var(--dot) * var(--h));
		background: radial-gradient(circle closest-side, var(--brand) 76%, transparent 90%) 0 100% / var(--dot) var(--dot);
	}
	.read-now span {
		--brand: var(--foreground);
	}
	.out {
		opacity: 0.22;
	}
	@media (hover: none) {
		.columns {
			pointer-events: none;
		}
	}
	@media (min-width: 640px) {
		.name {
			font-size: 1.75rem;
		}
	}
</style>
