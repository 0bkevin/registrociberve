<script lang="ts">
	import { DropdownMenu } from 'bits-ui';
	import { Check, Copy, Download, Link, Mail, Share2 } from '@lucide/svelte';

	import SocialIcon from '$lib/components/SocialIcon.svelte';
	import { buttonVariants } from '$lib/components/ui/button';
	import { cn } from '$lib/utils';
	import type { Lang } from '$lib/ui';
	import type { RecordShareImageInput, ShareImageTokens } from '$lib/share/recordShareImage';

	type ShareImageSpec = Omit<RecordShareImageInput, 'url' | 'tokens'>;
	type ShareTarget = {
		id: string;
		label: string;
		href: string;
		platform?: string;
		sameWindow?: boolean;
	};

	type Props = {
		lang: Lang;
		title: string;
		text?: string | null;
		url: string;
		image: ShareImageSpec;
		align?: 'start' | 'center' | 'end';
		class?: string;
	};
	type ShareImageModule = typeof import('$lib/share/recordShareImage');

	let { lang, title, text = null, url, image, align = 'end', class: className = '' }: Props = $props();

	const labels = {
		es: {
			trigger: 'Compartir',
			copyLink: 'Copiar enlace',
			image: 'Imagen',
			copyImage: 'Copiar imagen',
			downloadImage: 'Descargar imagen',
			social: 'Redes',
			copied: 'Copiado',
			ready: 'Listo',
			failed: 'No se pudo compartir',
			on: (name: string) => `Compartir en ${name}`,
			email: 'Enviar por correo'
		},
		en: {
			trigger: 'Share',
			copyLink: 'Copy link',
			image: 'Image',
			copyImage: 'Copy image',
			downloadImage: 'Download image',
			social: 'Social',
			copied: 'Copied',
			ready: 'Ready',
			failed: 'Unable to share',
			on: (name: string) => `Share on ${name}`,
			email: 'Send by email'
		}
	} as const;

	const c = $derived(labels[lang]);
	const shareText = $derived(cleanText(text) || cleanText(title));
	const fileName = $derived(`${slugify(title || 'registrociberve-record')}.png`);
	const socialTargets = $derived.by<ShareTarget[]>(() => buildShareTargets(c, title, shareText, url));

	let status = $state<'idle' | 'busy' | 'done' | 'error'>('idle');
	let timer: ReturnType<typeof setTimeout> | undefined;

	const itemClass =
		'flex w-full cursor-pointer items-center gap-2 rounded-md px-2.5 py-1.5 text-left text-[13px] outline-none transition-colors data-highlighted:bg-accent data-highlighted:text-accent-foreground';
	const sectionClass = 'px-2.5 pt-2 pb-1 text-[10px] font-bold tracking-widest text-muted-foreground uppercase';

	function cleanText(value: string | null | undefined) {
		return (value ?? '').replace(/\s+/g, ' ').trim();
	}

	function slugify(value: string) {
		const slug = value
			.normalize('NFD')
			.replace(/[\u0300-\u036f]/g, '')
			.toLowerCase()
			.replace(/[^a-z0-9]+/g, '-')
			.replace(/^-+|-+$/g, '')
			.slice(0, 72);

		return slug || 'registrociberve-record';
	}

	function token(styles: CSSStyleDeclaration, name: string, fallback: string) {
		return styles.getPropertyValue(name).trim() || fallback;
	}

	function readTokens(): ShareImageTokens {
		const styles = getComputedStyle(document.documentElement);
		return {
			background: token(styles, '--background', 'oklch(0.99 0.004 20)'),
			foreground: token(styles, '--foreground', 'oklch(0.21 0.012 20)'),
			muted: token(styles, '--muted-foreground', 'oklch(0.5 0.012 20)'),
			border: token(styles, '--border', 'oklch(0.9 0.006 20)'),
			brand: token(styles, '--brand', 'oklch(0.4 0.13 16)'),
			card: token(styles, '--card', 'oklch(0.995 0.004 20)'),
			primary: token(styles, '--primary', 'oklch(0.4 0.13 16)'),
			primaryForeground: token(styles, '--primary-foreground', 'oklch(0.99 0.004 20)')
		};
	}

	async function run(action: () => Promise<void> | void) {
		if (status === 'busy') return;
		status = 'busy';
		try {
			await action();
			status = 'done';
			clearTimeout(timer);
			timer = setTimeout(() => (status = 'idle'), 1800);
		} catch (error) {
			if (error instanceof DOMException && error.name === 'AbortError') {
				status = 'idle';
				return;
			}
			console.error(error);
			status = 'error';
			clearTimeout(timer);
			timer = setTimeout(() => (status = 'idle'), 2200);
		}
	}

	async function writeText(value: string) {
		if (navigator.clipboard?.writeText) {
			await navigator.clipboard.writeText(value);
			return;
		}

		const area = document.createElement('textarea');
		area.value = value;
		area.setAttribute('readonly', '');
		area.style.position = 'fixed';
		area.style.opacity = '0';
		document.body.append(area);
		area.select();
		document.execCommand('copy');
		area.remove();
	}

	function imageInput(): RecordShareImageInput {
		return { ...image, url, tokens: readTokens() };
	}

	async function loadShareImageModule(): Promise<ShareImageModule> {
		try {
			return await import('$lib/share/recordShareImage');
		} catch (error) {
			if (import.meta.env.DEV) {
				return await import(/* @vite-ignore */ `/src/lib/share/recordShareImage.ts?t=${Date.now()}`);
			}

			throw error;
		}
	}

	async function createImageBlob() {
		const { composeRecordShareImage } = await loadShareImageModule();
		return await composeRecordShareImage(imageInput());
	}

	function asPngBlob(blob: Blob) {
		return blob.type === 'image/png' ? blob : blob.slice(0, blob.size, 'image/png');
	}

	function canWritePngToClipboard(ClipboardItemCtor: typeof ClipboardItem) {
		return (
			!!navigator.clipboard?.write &&
			(!ClipboardItemCtor.supports || ClipboardItemCtor.supports('image/png'))
		);
	}

	function downloadBlob(blob: Blob) {
		const href = URL.createObjectURL(blob);
		const link = document.createElement('a');
		link.href = href;
		link.download = fileName;
		document.body.append(link);
		link.click();
		link.remove();
		setTimeout(() => URL.revokeObjectURL(href), 30_000);
	}

	async function copyLink() {
		await writeText(url);
	}

	async function copyImage() {
		const ClipboardItemCtor = globalThis.ClipboardItem;
		if (!ClipboardItemCtor || !canWritePngToClipboard(ClipboardItemCtor)) {
			downloadBlob(asPngBlob(await createImageBlob()));
			return;
		}

		let generatedBlob: Blob | null = null;
		const pngBlob = createImageBlob().then((blob) => {
			generatedBlob = asPngBlob(blob);
			return generatedBlob;
		});

		try {
			await navigator.clipboard.write([new ClipboardItemCtor({ 'image/png': pngBlob })]);
		} catch {
			downloadBlob(generatedBlob ?? (await pngBlob));
		}
	}

	async function downloadImage() {
		downloadBlob(await createImageBlob());
	}

	function openShareTarget(target: ShareTarget) {
		if (target.sameWindow) {
			window.location.href = target.href;
			return;
		}

		window.open(target.href, '_blank', 'noopener,noreferrer');
	}

	function buildShareTargets(
		copy: (typeof labels)[Lang],
		shareTitle: string,
		plainText: string,
		shareUrl: string
	): ShareTarget[] {
		const encodedUrl = encodeURIComponent(shareUrl);
		const encodedTitle = encodeURIComponent(shareTitle);
		const encodedText = encodeURIComponent(`${plainText} ${shareUrl}`.trim());

		return [
			{
				id: 'x',
				label: copy.on('X'),
				platform: 'x',
				href: `https://twitter.com/intent/tweet?url=${encodedUrl}&text=${encodedTitle}`
			},
			{
				id: 'facebook',
				label: copy.on('Facebook'),
				platform: 'facebook',
				href: `https://www.facebook.com/sharer/sharer.php?u=${encodedUrl}`
			},
			{
				id: 'linkedin',
				label: copy.on('LinkedIn'),
				platform: 'linkedin',
				href: `https://www.linkedin.com/sharing/share-offsite/?url=${encodedUrl}`
			},
			{
				id: 'whatsapp',
				label: copy.on('WhatsApp'),
				platform: 'whatsapp',
				href: `https://wa.me/?text=${encodedText}`
			},
			{
				id: 'telegram',
				label: copy.on('Telegram'),
				platform: 'telegram',
				href: `https://t.me/share/url?url=${encodedUrl}&text=${encodedTitle}`
			},
			{
				id: 'email',
				label: copy.email,
				href: `mailto:?subject=${encodedTitle}&body=${encodedText}`,
				sameWindow: true
			}
		];
	}
</script>

<DropdownMenu.Root>
	<DropdownMenu.Trigger
		class={cn(buttonVariants({ variant: 'outline', size: 'sm' }), 'gap-1.5', className)}
		aria-label={c.trigger}
		title={c.trigger}
	>
		{#if status === 'busy'}
			<span class="size-3.5 animate-spin rounded-full border-2 border-current border-t-transparent" aria-hidden="true"></span>
		{:else if status === 'done'}
			<Check class="size-3.5 text-brand" />
		{:else}
			<Share2 class="size-3.5" />
		{/if}
		<span>{status === 'done' ? c.ready : status === 'error' ? c.failed : c.trigger}</span>
		<span class="sr-only" aria-live="polite">{status === 'error' ? c.failed : status === 'done' ? c.copied : ''}</span>
	</DropdownMenu.Trigger>

	<DropdownMenu.Portal>
		<DropdownMenu.Content
			sideOffset={8}
			{align}
			class="z-[70] w-60 rounded-lg border border-border bg-popover p-1 text-popover-foreground shadow-lg"
		>
			<DropdownMenu.Item class={itemClass} onSelect={() => run(copyLink)}>
				<Link class="size-3.5" />
				{c.copyLink}
			</DropdownMenu.Item>

			<div class="my-1 h-px bg-border" role="separator"></div>
			<div class={sectionClass}>{c.image}</div>
			<DropdownMenu.Item class={itemClass} onSelect={() => run(copyImage)}>
				<Copy class="size-3.5" />
				{c.copyImage}
			</DropdownMenu.Item>
			<DropdownMenu.Item class={itemClass} onSelect={() => run(downloadImage)}>
				<Download class="size-3.5" />
				{c.downloadImage}
			</DropdownMenu.Item>

			<div class="my-1 h-px bg-border" role="separator"></div>
			<div class={sectionClass}>{c.social}</div>
			{#each socialTargets as target (target.id)}
				<DropdownMenu.Item class={itemClass} onSelect={() => openShareTarget(target)}>
					{#if target.platform}
						<SocialIcon platform={target.platform} class="size-3.5" />
					{:else}
						<Mail class="size-3.5" />
					{/if}
					{target.label}
				</DropdownMenu.Item>
			{/each}
		</DropdownMenu.Content>
	</DropdownMenu.Portal>
</DropdownMenu.Root>
