/**
 * Turns markup into a PNG with the browser's own renderer: the page's styles
 * and the markup travel together inside an SVG image. That image is a document
 * of its own, so its media queries read its width and a phone produces the same
 * picture as a desktop. It cannot load anything either: fonts and images go in
 * as data.
 */
import { flushSync, mount, unmount, type Component } from 'svelte';

/** Every picture is 2400 by 1350, the landscape a feed shows whole. */
const [WIDTH, HEIGHT, SCALE] = [1280, 720, 1.875];

const asData = async (url: string) => {
	const response = await fetch(url);
	if (!response.ok) throw new Error(`${url} ${response.status}`);
	const blob = await response.blob();
	return new Promise<string>((resolve, reject) => {
		const reader = new FileReader();
		reader.onload = () => resolve(String(reader.result));
		reader.onerror = () => reject(reader.error);
		reader.readAsDataURL(blob);
	});
};

type Styles = {
	/** For a document that may load files. */
	linked: string;
	/** For one that may not. */
	embedded: string;
};
let styles: Promise<Styles> | undefined;

/** Safari leaves rem out of a zoom. A name that contains one, as in `.w-\[2rem\]`, stays. */
const inPixels = (css: string) => css.replace(/(\d*\.?\d+)rem(?![\w\\])/g, (_, n: string) => `${Number(n) * 16}px`);

async function readStyles(): Promise<Styles> {
	const rules: string[] = [];
	const faces: { css: string; file: string; url: string }[] = [];
	for (const sheet of document.styleSheets) {
		const base = sheet.href ?? document.baseURI;
		let own: CSSRuleList;
		try {
			own = sheet.cssRules;
		} catch {
			continue; // Another origin's, such as one an extension adds.
		}
		for (const rule of own) {
			if (!(rule instanceof CSSFontFaceRule)) {
				rules.push(inPixels(rule.cssText));
				continue;
			}
			// The alphabets the registry is written in.
			const range = rule.style.getPropertyValue('unicode-range');
			const file = /url\(["']?([^"')]+)["']?\)/.exec(rule.cssText)?.[1];
			if (file && (!range || /U\+0{0,4}-0{0,2}FF\b|U\+0?100-/i.test(range))) faces.push({ css: rule.cssText, file, url: new URL(file, base).href });
		}
	}
	const fonts = (read: (url: string) => string) => faces.map(({ css, file, url }) => css.replace(file, () => read(url)));
	const data = new Map(await Promise.all(faces.map(async ({ url }) => [url, await asData(url)] as const)));
	return {
		linked: [...fonts((url) => url), ...rules].join('\n'),
		embedded: [...fonts((url) => data.get(url) ?? url), ...rules].join('\n')
	};
}

function loaded(src: string) {
	return new Promise<HTMLImageElement>((resolve, reject) => {
		const image = new Image();
		image.onload = () => resolve(image);
		image.onerror = () => reject(new Error('the picture could not be drawn'));
		image.src = src;
	});
}

/**
 * As large as its room allows, up to the size it asks for in `data-fit`: smaller
 * text beats a cut figure. Zooming also gives it a different width to lay out in,
 * so each size is tried instead of worked out.
 */
function fit(part: HTMLElement) {
	const room = part.parentElement;
	if (!room) return;
	for (let zoom = Number(part.dataset.fit); zoom >= 0.5; zoom -= 0.025) {
		part.style.setProperty('zoom', zoom.toFixed(3));
		if (room.scrollHeight <= room.clientHeight && room.scrollWidth <= room.clientWidth) return;
	}
}

/** A component built on `ShareFrame`, as a PNG. */
export async function pictureOf<Props extends Record<string, unknown>>(component: Component<Props>, props: Props, context: Map<unknown, unknown>) {
	const target = document.createElement('div');
	const card = mount(component, { target, context, props });
	try {
		flushSync();
		const element = target.querySelector('article');
		if (!element) throw new Error('nothing to draw');
		return await rasterize(element);
	} finally {
		unmount(card);
	}
}

async function rasterize(element: HTMLElement): Promise<Blob> {
	styles ??= readStyles();
	const { linked, embedded } = await styles.catch((error) => {
		styles = undefined;
		throw error;
	});

	// Zoomed instead of stretched afterwards, so that edges and dots fall on whole
	// pixels of the picture. Laid out first in a document of its size.
	const [w, h] = [WIDTH * SCALE, HEIGHT * SCALE];
	const frame = document.createElement('iframe');
	frame.setAttribute('aria-hidden', 'true');
	frame.tabIndex = -1;
	frame.style.cssText = `position:fixed;left:-${w * 2}px;top:0;width:${w}px;height:${h}px;border:0;visibility:hidden`;
	document.body.append(frame);
	try {
		const doc = frame.contentDocument;
		if (!doc) throw new Error('no document to measure in');
		doc.documentElement.className = document.documentElement.className;
		const sheet = doc.createElement('style');
		sheet.textContent = linked;
		doc.head.append(sheet);
		const card = doc.importNode(element, true);
		await Promise.all(
			[...card.querySelectorAll('img')].map(async (image) => {
				image.loading = 'eager';
				if (image.src.startsWith('data:')) return;
				try {
					image.src = await asData(new URL(image.getAttribute('src') ?? '', document.baseURI).href);
				} catch {
					image.remove(); // A logo that does not arrive should not cost the picture.
				}
			})
		);
		doc.body.style.margin = '0';
		const zoomed = doc.createElement('div');
		zoomed.style.cssText = `width:${WIDTH}px;height:${HEIGHT}px;zoom:${SCALE}`;
		zoomed.append(card);
		doc.body.append(zoomed);
		await doc.fonts.load('400 16px "Inter Variable"', 'Año');
		for (const part of card.querySelectorAll<HTMLElement>('[data-fit]')) fit(part);

		const body = new XMLSerializer().serializeToString(doc.body);
		const css = embedded.replaceAll('&', '&amp;').replaceAll('<', '&lt;');
		const root = `xmlns="http://www.w3.org/2000/svg" class="${doc.documentElement.className}" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}"`;
		const image = await loaded(`data:image/svg+xml;charset=utf-8,${encodeURIComponent(`<svg ${root}><style>${css}</style><foreignObject width="${w}" height="${h}">${body}</foreignObject></svg>`)}`);

		const canvas = document.createElement('canvas');
		canvas.width = w;
		canvas.height = h;
		const context = canvas.getContext('2d');
		if (!context) throw new Error('canvas 2d context unavailable');
		context.drawImage(image, 0, 0);
		if (card.querySelector('img')) {
			// Safari says an SVG is loaded before the pictures inside it are; they
			// have arrived by a second drawing.
			await new Promise((resolve) => setTimeout(resolve, 150));
			context.clearRect(0, 0, w, h);
			context.drawImage(image, 0, 0);
		}
		return await new Promise<Blob>((resolve, reject) => canvas.toBlob((blob) => (blob ? resolve(blob) : reject(new Error('the picture could not be encoded'))), 'image/png'));
	} finally {
		frame.remove();
	}
}
