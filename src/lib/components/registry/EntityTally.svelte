<script lang="ts">
	/** The figure at the end of an entity's row on a phone: the one the list is ordered by. */
	import { formatDate } from '$lib/i18n';
	import { useLocale } from '$lib/landing/locale.svelte';

	let { incidents, latest }: { incidents: number; latest: string | null } = $props();
	const l = useLocale();
</script>

<span class="tally tnum">
	<span class="count">{l.fmt(incidents)}<span class="sr-only"> {incidents === 1 ? l.L('incidente', 'incident') : l.L('incidentes', 'incidents')}</span></span>
	<span class="latest">{formatDate(latest, l.lang) ?? l.t.recent.undated}</span>
</span>

<style>
	.tally {
		grid-column: 3;
		grid-row: 1;
		text-align: right;
		white-space: nowrap;
	}
	.count {
		font-size: 1.0625rem;
		font-weight: 700;
		letter-spacing: -0.02em;
	}
	.latest {
		display: none;
		font-size: 13px;
		color: var(--muted-foreground);
	}
	:global([data-sort='latest_desc']) .count {
		display: none;
	}
	:global([data-sort='latest_desc']) .latest {
		display: block;
	}
	@media (min-width: 640px) {
		.tally {
			display: none;
		}
	}
</style>
