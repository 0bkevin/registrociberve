<script lang="ts">
	import type { Attachment } from 'svelte/attachments';

	import { cn } from '$lib/utils';
	import { sanitizeEntityLogoPath } from '$lib/share/entityLogoPath';

	type Size = 'xs' | 'sm' | 'md' | 'lg' | 'xl' | '2xl';
	type Tone = 'neutral' | 'brand';

	type Props = {
		name: string | null | undefined;
		src?: string | null;
		size?: Size;
		tone?: Tone;
		class?: string;
		loading?: 'eager' | 'lazy';
	};

	let {
		name,
		src = null,
		size = 'md',
		tone = 'neutral',
		class: className,
		loading = 'lazy'
	}: Props = $props();

	let failed = $state(false);

	// Bound after mount instead of with `onerror`, which the server would print as
	// an inline handler that the CSP blocks. Covers images that failed before it.
	const watchFailure: Attachment<HTMLImageElement> = (img) => {
		const fail = () => (failed = true);
		img.addEventListener('error', fail);
		if (img.complete && img.naturalWidth === 0) {
			// Either it failed already or it is lazy and pending: ask again.
			const probe = new Image();
			probe.onerror = fail;
			probe.src = img.src;
		}
		return () => img.removeEventListener('error', fail);
	};

	const imageSrc = $derived(src && !failed ? sanitizeEntityLogoPath(src) : null);
	const initials = $derived.by(() => {
		const clean = name?.replace(/\([^)]*\)/g, ' ').replace(/[^\p{L}\p{N}\s]/gu, ' ').trim();
		if (!clean) return '?';
		const parts = clean.split(/\s+/).filter(Boolean);
		const letters = parts.length === 1 ? parts[0].slice(0, 2) : `${parts[0][0] ?? ''}${parts.at(-1)?.[0] ?? ''}`;
		return letters.toLocaleUpperCase();
	});
	const sizeClass = $derived(
		({
			xs: 'size-6 text-[10px]',
			sm: 'size-8 text-[11px]',
			md: 'size-11 text-sm',
			lg: 'size-14 text-base',
			xl: 'size-16 text-lg',
			'2xl': 'size-20 text-xl'
		})[size]
	);
	const imageSize = $derived(
		({
			xs: 24,
			sm: 32,
			md: 44,
			lg: 56,
			xl: 64,
			'2xl': 80
		})[size]
	);
</script>

<span
	class={cn(
		'inline-flex shrink-0 items-center justify-center overflow-hidden rounded-lg select-none',
		// A present logo is its own art: seated edge-to-edge on the constant light
		// substrate, no border or tinted fill, so it reads as the logo, not a card.
		// A missing logo falls back to a monogram, which needs a defined chip.
		imageSrc
			? 'bg-logo-surface'
			: cn(
					'border font-bold tracking-wide',
					tone === 'brand'
						? 'border-brand/20 bg-brand/10 text-brand'
						: 'border-border bg-muted text-muted-foreground'
				),
		sizeClass,
		className
	)}
	aria-hidden="true"
>
	{#if imageSrc}
		<img
			src={imageSrc}
			alt=""
			width={imageSize}
			height={imageSize}
			{loading}
			decoding="async"
			draggable="false"
			class="size-full object-contain"
			{@attach watchFailure}
		/>
	{:else}
		<span class={cn('max-w-full truncate', size === 'xs' ? 'tracking-normal' : 'px-1')}>{initials}</span>
	{/if}
</span>
