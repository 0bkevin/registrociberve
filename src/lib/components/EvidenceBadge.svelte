<script lang="ts">
	import { evidenceLevelDescription, evidenceLevelLabel, evidenceLevelLetter } from '$lib/i18n';
	import type { Lang } from '$lib/ui';
	import { cn } from '$lib/utils';

	type Props = {
		level: string | null | undefined;
		lang: Lang;
		size?: 'sm' | 'md';
		class?: string;
	};

	let { level, lang, size = 'sm', class: className }: Props = $props();

	// Color reinforces, never carries, the meaning: the letter and label always show.
	const tone = $derived(
		{
			confirmed: 'border-success/40 bg-success/10 text-success',
			corroborated: 'border-foreground/25 bg-muted text-foreground',
			claimed: 'border-dashed border-muted-foreground/45 text-muted-foreground',
			disputed: 'border-destructive/40 bg-destructive/10 text-destructive'
		}[level ?? ''] ?? 'border-border text-muted-foreground'
	);
	const description = $derived(evidenceLevelDescription(level, lang));
</script>

{#if level}
	<span
		class={cn(
			'inline-flex shrink-0 items-center gap-1.5 rounded-full border font-medium whitespace-nowrap',
			size === 'sm' ? 'px-2 py-0.5 text-[11px]' : 'px-2.5 py-1 text-xs',
			tone,
			className
		)}
		title={description || undefined}
	>
		<span class="font-mono font-semibold" aria-hidden="true">{evidenceLevelLetter(level)}</span>
		<span>{evidenceLevelLabel(level, lang)}</span>
		{#if description}<span class="sr-only">: {description}</span>{/if}
	</span>
{/if}
