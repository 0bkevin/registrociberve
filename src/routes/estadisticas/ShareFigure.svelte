<script lang="ts">
	/** Shares one figure as it is seen: a link to it with its filters, its picture or its data. */
	import { getAllContexts } from 'svelte';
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

	async function picture() {
		// Only whoever shares a picture downloads what draws it.
		const [{ default: ShareCard }, { pictureOf }] = await Promise.all([import('./ShareCard.svelte'), import('$lib/share/picture')]);
		return pictureOf(ShareCard, { name, drawn, selection, view, link: link() }, context);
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
