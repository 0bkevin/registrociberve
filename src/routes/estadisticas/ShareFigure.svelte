<script lang="ts">
	/** Shares one figure as it is seen: a link to it with its filters, its image or its data. */
	import { page } from '$app/state';

	import { useLocale } from '$lib/landing/locale.svelte';
	import { drawFigure, readTokens } from './drawFigure';
	import { facetGroups } from './facets';
	import { csvOf, type Drawn } from './figures';
	import type { FigureName } from './names';
	import { chipsOf, paramsOf, periodOf, type Selection } from './selection';
	import { composeShareImage } from './shareImage';
	import ShareMenu from './ShareMenu.svelte';

	let { name, drawn, selection, view }: { name: FigureName; drawn: Drawn; selection: Selection; view: string } = $props();
	const l = useLocale();
	const figure = $derived(drawn.figures[name]);

	function link() {
		const params = paramsOf(selection, l.lang);
		params.set('chart', name);
		if (view) params.set('view', view);
		return `${page.url.origin}/estadisticas?${params}`;
	}
	async function copyImage() {
		const { title, imageTitle = title, finding, option } = figure;
		const tokens = readTokens();
		const blob = await composeShareImage({
			chartDataUrl: await drawFigure(option(tokens, view), l.lang),
			title: imageTitle,
			rangeLabel: periodOf(selection, l.lang),
			filters: chipsOf({ ...selection, from: '', to: '' }, facetGroups(drawn.data.filterOptions, l.lang), l.lang).map((chip) => chip.label),
			footnote: `${finding ? `${finding} ` : ''}${l.L('Incidentes de ciberseguridad en Venezuela.', 'Cybersecurity incidents in Venezuela.')}`,
			url: link(),
			tokens: { ...tokens, background: getComputedStyle(document.documentElement).getPropertyValue('--background').trim() }
		});
		// Clipboard first; if the browser refuses image writes, download instead.
		try {
			await navigator.clipboard.write([new ClipboardItem({ 'image/png': blob })]);
		} catch {
			save(blob, `registrociberve-${name}.png`);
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
	const saveData = () => save(new Blob(['\ufeff', csvOf(figure.table(view))], { type: 'text/csv;charset=utf-8' }), `registrociberve-${name}.csv`);
</script>

<ShareMenu lang={l.lang} onCopyLink={() => navigator.clipboard.writeText(link())} onCopyImage={copyImage} onDownload={saveData} />
