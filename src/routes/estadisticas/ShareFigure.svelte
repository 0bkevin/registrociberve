<script lang="ts">
	/** Shares one figure as it is seen: a link to it with its filters, its picture or its data. */
	import { flushSync, getAllContexts, mount, unmount } from 'svelte';
	import { page } from '$app/state';

	import { useLocale } from '$lib/landing/locale.svelte';
	import { csvOf, type Drawn } from './figures';
	import type { FigureName } from './names';
	import { paramsOf, type Selection } from './selection';
	import ShareMenu from './ShareMenu.svelte';

	let { name, drawn, selection, view }: { name: FigureName; drawn: Drawn; selection: Selection; view: string } = $props();
	const l = useLocale();
	const context = getAllContexts();

	function link() {
		const params = paramsOf(selection, l.lang);
		params.set('chart', name);
		if (view) params.set('view', view);
		return `${page.url.origin}/estadisticas?${params}`;
	}

	/** Every picture is 2400 by 1350, the landscape a feed shows whole. */
	const [WIDTH, HEIGHT, SCALE] = [1280, 720, 1.875];
	async function picture() {
		// Only whoever shares a picture downloads what draws it.
		const [{ default: ShareCard }, { rasterize }] = await Promise.all([import('./ShareCard.svelte'), import('./rasterize')]);
		const target = document.createElement('div');
		const card = mount(ShareCard, { target, context, props: { name, drawn, selection, view, link: link(), site: page.url.host } });
		try {
			flushSync();
			const element = target.querySelector('article');
			if (!element) throw new Error('nothing to draw');
			return await rasterize(element, WIDTH, HEIGHT, SCALE);
		} finally {
			unmount(card);
		}
	}
	async function copyImage() {
		const image = picture();
		// Clipboard first; if the browser refuses image writes, download instead. It
		// takes the promise itself: Safari only lets it write within the press.
		try {
			await navigator.clipboard.write([new ClipboardItem({ 'image/png': image })]);
		} catch {
			save(await image, `registrociberve-${name}.png`);
		}
	}
	function save(blob: Blob, file: string) {
		const a = document.createElement('a');
		a.href = URL.createObjectURL(blob);
		a.download = file;
		a.click();
		URL.revokeObjectURL(a.href);
	}
	// The mark at the start tells spreadsheets that the accents are UTF-8.
	const saveData = () => save(new Blob(['\ufeff', csvOf(drawn.figures[name].table(view))], { type: 'text/csv;charset=utf-8' }), `registrociberve-${name}.csv`);
</script>

<ShareMenu lang={l.lang} onCopyLink={() => navigator.clipboard.writeText(link())} onCopyImage={copyImage} onDownload={saveData} />
