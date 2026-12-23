import { MARK_DOTS, MARK_DOT_RADIUS, MARK_PAGE } from '$lib/components/brandmark';
import { sanitizeEntityLogoPath } from '$lib/share/entityLogoPath';
import { formatNumber } from '$lib/i18n';
import type { Lang } from '$lib/ui';

export type ShareImageTokens = {
	background: string;
	foreground: string;
	muted: string;
	border: string;
	brand: string;
	card: string;
	/** Solid wine fill (button surface); consistent across themes. Used for rules,
	 *  primary chips, and the QR foreground. */
	primary: string;
	primaryForeground: string;
	/** Constant near-white substrate that logos are seated on as app-icons, so a
	 *  favicon authored for a light page stays legible in either theme. */
	logoSurface: string;
};

/** One curated key fact, shown in the metadata band. `strong` gives the value the
 *  brand color (used for the single most defining fact, e.g. the target). `logo`
 *  seats a small entity mark before the value (used for the target / actor facts). */
export type RecordShareMetric = {
	label: string;
	value: string | number | null | undefined;
	strong?: boolean;
	logo?: string | null;
};

/** A per-year activity strip (actor / victim). Rendered as a lollipop timeline that
 *  stays legible from 2 years to a dozen, unlike a sparse column chart. */
export type RecordShareTimeline = {
	title: string;
	points: { year: string | number; value: number | null | undefined; highlight?: boolean }[];
	/** Short caption under the axis, e.g. "Top targets: BANAVIH, INCES". */
	caption?: string | null;
};

/** A ranked mini-list (top targets / linked actors) shown beside the timeline. */
export type RecordShareRanked = {
	title: string;
	items: { label: string; value: number | null | undefined; highlight?: boolean }[];
};

/** The incident feature block. `figure` leads with a documented number (records,
 *  people); `statement` sets the documented-impact text when there is no figure.
 *  Either way it is a record field, not a hero metric. */
export type RecordShareHighlight = {
	variant?: 'figure' | 'statement';
	label: string;
	value?: string | null;
	unit?: string | null;
	note?: string | null;
	/** Small context chip, e.g. "1 of 42 data-sale records". */
	context?: string | null;
	/** `bold` (default) sets the figure in a wine-tinted panel at full weight; `calm`
	 *  uses a neutral panel and a lighter figure, reading as a fact, not an alarm. */
	tone?: 'bold' | 'calm';
};

export type RecordShareImageInput = {
	lang: Lang;
	kind: string;
	eyebrow?: string | null;
	title: string;
	/** The record's own entity logo, seated as a hero mark beside the title
	 *  (actor / target records). Incidents carry logos on their facts instead. */
	logo?: string | null;
	description?: string | null;
	metrics: RecordShareMetric[];
	timeline?: RecordShareTimeline | null;
	ranked?: RecordShareRanked | null;
	highlight?: RecordShareHighlight | null;
	footnote?: string;
	url: string;
	tokens: ShareImageTokens;
};

// A fixed light neutral for the QR panel: QR codes need a light quiet zone to
// stay scannable, so it stays constant across light and dark themes.
const QR_LIGHT = 'oklch(0.99 0.004 20)';

function cssToHex(raw: string): string {
	const ctx = document.createElement('canvas').getContext('2d');
	if (!ctx) return '#000000';
	ctx.fillStyle = '#000000';
	ctx.fillStyle = raw;
	ctx.fillRect(0, 0, 1, 1);
	const [r, g, b] = ctx.getImageData(0, 0, 1, 1).data;
	return `#${[r, g, b].map((n) => n.toString(16).padStart(2, '0')).join('')}`;
}

function cleanText(value: string | number | null | undefined) {
	return String(value ?? '')
		.replace(/\s+/g, ' ')
		.trim();
}

function cleanNumber(value: number | null | undefined) {
	if (typeof value !== 'number' || !Number.isFinite(value)) return null;
	return value;
}

function font(weight: number, size: number) {
	return `${weight} ${size}px 'Inter Variable', 'Inter', system-ui, sans-serif`;
}

// Mixes two CSS colors by alpha-compositing `top` at `alpha` over `base`, using a
// tiny offscreen canvas. Lets us tint panels toward the brand without a second
// token, and stay correct in oklch.
function mix(top: string, base: string, alpha: number): string {
	const c = document.createElement('canvas');
	c.width = c.height = 1;
	const ctx = c.getContext('2d');
	if (!ctx) return base;
	ctx.fillStyle = base;
	ctx.fillRect(0, 0, 1, 1);
	ctx.globalAlpha = Math.max(0, Math.min(1, alpha));
	ctx.fillStyle = top;
	ctx.fillRect(0, 0, 1, 1);
	const [r, g, b] = ctx.getImageData(0, 0, 1, 1).data;
	return `#${[r, g, b].map((n) => n.toString(16).padStart(2, '0')).join('')}`;
}

function trimToWidth(ctx: CanvasRenderingContext2D, text: string, maxWidth: number) {
	if (ctx.measureText(text).width <= maxWidth) return text;
	let next = text;
	while (next.length > 0 && ctx.measureText(`${next}…`).width > maxWidth) {
		next = next.slice(0, -1);
	}
	return `${next.trimEnd()}…`;
}

function wrapLines(ctx: CanvasRenderingContext2D, text: string, maxWidth: number, maxLines: number) {
	const words = cleanText(text).split(' ').filter(Boolean);
	const lines: string[] = [];
	let line = '';

	for (const word of words) {
		const candidate = line ? `${line} ${word}` : word;
		if (ctx.measureText(candidate).width > maxWidth && line) {
			lines.push(line);
			line = word;
			if (lines.length === maxLines) break;
		} else {
			line = candidate;
		}
	}

	if (line && lines.length < maxLines) lines.push(line);

	// Truncated (words dropped to fit maxLines): force an ellipsis on the last line
	// even when it already fits, so truncation is never silent.
	if (lines.length > 0 && words.join(' ') !== lines.join(' ')) {
		let last = lines[lines.length - 1];
		while (last.length > 0 && ctx.measureText(`${last}…`).width > maxWidth) {
			last = last.slice(0, -1);
		}
		lines[lines.length - 1] = `${last.trimEnd()}…`;
	}

	return lines;
}

// Draws top-anchored wrapped text and returns the y just below the last line.
// Assumes ctx.textBaseline === 'top' so the return value is a true bottom edge.
function drawWrappedText(
	ctx: CanvasRenderingContext2D,
	text: string,
	x: number,
	top: number,
	maxWidth: number,
	lineHeight: number,
	maxLines: number
) {
	const lines = wrapLines(ctx, text, maxWidth, maxLines);
	lines.forEach((line, index) => ctx.fillText(line, x, top + index * lineHeight));
	return top + lines.length * lineHeight;
}

function roundedRect(
	ctx: CanvasRenderingContext2D,
	x: number,
	y: number,
	w: number,
	h: number,
	r: number
) {
	ctx.beginPath();
	ctx.roundRect(x, y, w, h, r);
}

// Loads a same-origin logo for canvas compositing. Resolves to null on any failure
// (missing file, decode error) so a broken logo silently falls back to no mark
// rather than rejecting the whole render.
function loadLogo(src: string): Promise<HTMLImageElement | null> {
	return new Promise((resolve) => {
		const img = new Image();
		img.crossOrigin = 'anonymous';
		img.decoding = 'async';
		img.onload = () => resolve(img);
		img.onerror = () => resolve(null);
		img.src = src;
	});
}

function drawBrandmark(ctx: CanvasRenderingContext2D, x: number, y: number, size: number, color: string) {
	const mark = new Path2D(MARK_PAGE);
	for (const [cx, cy] of MARK_DOTS) {
		mark.moveTo(cx + MARK_DOT_RADIUS, cy);
		mark.arc(cx, cy, MARK_DOT_RADIUS, 0, Math.PI * 2);
	}
	ctx.save();
	ctx.translate(x, y);
	ctx.scale(size / 24, size / 24);
	ctx.fillStyle = color;
	ctx.fill(mark);
	ctx.restore();
}

// Seats a logo as an app-icon: a rounded tile filled with the constant light
// substrate, the image drawn `object-contain` inside a clip. No border or padding,
// matching EntityMark, so it reads as the logo itself, not a card.
function drawLogoMark(
	ctx: CanvasRenderingContext2D,
	img: HTMLImageElement,
	x: number,
	y: number,
	size: number,
	tokens: ShareImageTokens
) {
	const r = Math.min(10, size * 0.22);
	ctx.save();
	roundedRect(ctx, x, y, size, size, r);
	ctx.fillStyle = tokens.logoSurface;
	ctx.fill();
	ctx.clip();
	const iw = img.naturalWidth || img.width;
	const ih = img.naturalHeight || img.height;
	if (iw > 0 && ih > 0) {
		const scale = Math.min(size / iw, size / ih);
		const dw = iw * scale;
		const dh = ih * scale;
		ctx.drawImage(img, x + (size - dw) / 2, y + (size - dh) / 2, dw, dh);
	}
	ctx.restore();
}

type TrackSetter = (value: string) => void;

// Uppercase metadata label with wide tracking, per the type system. Falls back
// gracefully where the canvas has no letterSpacing support.
function drawEyebrow(
	ctx: CanvasRenderingContext2D,
	text: string,
	x: number,
	y: number,
	color: string,
	setTrack: TrackSetter,
	size = 10.5
) {
	ctx.font = font(700, size);
	ctx.fillStyle = color;
	setTrack('0.12em');
	ctx.fillText(text.toUpperCase(), x, y);
	setTrack('0px');
	return ctx.measureText(text.toUpperCase()).width;
}

// The record surface: a barely-there ledger ruling that concentrates centrally and
// dissolves at the edges (radial mask), tying the card to the site's hero field.
// Rendered on an offscreen canvas so the mask never touches foreground content.
function drawLedgerField(ctx: CanvasRenderingContext2D, W: number, H: number, tokens: ShareImageTokens) {
	const off = document.createElement('canvas');
	off.width = W;
	off.height = H;
	const o = off.getContext('2d');
	if (!o) return;

	o.strokeStyle = tokens.brand;
	o.globalAlpha = 0.16;
	o.lineWidth = 1;
	const step = 46;
	o.beginPath();
	for (let x = step; x < W; x += step) {
		o.moveTo(x + 0.5, 0);
		o.lineTo(x + 0.5, H);
	}
	for (let y = step; y < H; y += step) {
		o.moveTo(0, y + 0.5);
		o.lineTo(W, y + 0.5);
	}
	o.stroke();

	// Radial mask: keep the ruling near the upper-centre, fade it out toward edges.
	o.globalAlpha = 1;
	o.globalCompositeOperation = 'destination-in';
	const grad = o.createRadialGradient(W * 0.42, H * 0.36, 0, W * 0.42, H * 0.36, W * 0.62);
	grad.addColorStop(0, 'rgba(0,0,0,1)');
	grad.addColorStop(0.62, 'rgba(0,0,0,0.55)');
	grad.addColorStop(1, 'rgba(0,0,0,0)');
	o.fillStyle = grad;
	o.fillRect(0, 0, W, H);

	ctx.drawImage(off, 0, 0, W, H);
}

// A 1px bordered panel on the card surface: the elevation primitive for the whole
// image (borders-first, no decorative shadows). `fill` overrides the card tint.
function panel(
	ctx: CanvasRenderingContext2D,
	x: number,
	y: number,
	w: number,
	h: number,
	r: number,
	tokens: ShareImageTokens,
	fill?: string,
	stroke?: string
) {
	roundedRect(ctx, x, y, w, h, r);
	ctx.fillStyle = fill ?? tokens.card;
	ctx.fill();
	ctx.lineWidth = 1;
	ctx.strokeStyle = stroke ?? tokens.border;
	ctx.stroke();
}

// The lollipop activity timeline: a baseline with one stem+dot per year, height by
// count, the record's own year highlighted in brand. Every count is labelled above
// its dot and the year below the baseline, so the chart reads as evidence, not a
// trend line. `showCaption` is dropped when a ranked list already names the entities.
function drawTimeline(
	ctx: CanvasRenderingContext2D,
	timeline: RecordShareTimeline,
	x: number,
	y: number,
	w: number,
	h: number,
	tokens: ShareImageTokens,
	setTrack: TrackSetter,
	lang: Lang,
	showCaption = true
) {
	const points = timeline.points
		.map((p) => ({ year: cleanText(p.year), value: cleanNumber(p.value) ?? 0, highlight: p.highlight }))
		.filter((p) => p.year);
	if (points.length === 0) return;

	const max = Math.max(...points.map((p) => p.value), 1);
	const caption = showCaption ? cleanText(timeline.caption) : '';

	const topPad = 30;
	const baseY = y + h - (caption ? 46 : 30);
	const plotTop = y + topPad;
	const plotH = baseY - plotTop;

	drawEyebrow(ctx, timeline.title, x, y, tokens.muted, setTrack, 10.5);

	// Baseline.
	ctx.strokeStyle = tokens.border;
	ctx.lineWidth = 1;
	ctx.beginPath();
	ctx.moveTo(x, baseY + 0.5);
	ctx.lineTo(x + w, baseY + 0.5);
	ctx.stroke();

	const n = points.length;
	// Inset so first/last dots and their labels stay inside the column.
	const inset = Math.min(46, w / (n + 1) / 1.4);
	const usableW = w - inset * 2;
	const stepX = n > 1 ? usableW / (n - 1) : 0;
	// A lone year would otherwise stand at full height as a stark tall stem; seat it
	// at a calm mid-height instead.
	const heightFrac = (value: number) => (n === 1 ? 0.55 : Math.max(0.06, value / max));

	// Show every count above its dot when the series is short enough to stay legible;
	// dense series fall back to labelling only the ends and the highlighted year.
	const labelAll = n <= 8;

	points.forEach((p, i) => {
		const px = x + inset + (n > 1 ? stepX * i : usableW / 2);
		const py = baseY - heightFrac(p.value) * plotH;
		const on = !!p.highlight;

		// Stem.
		ctx.strokeStyle = on ? tokens.brand : mix(tokens.muted, tokens.background, 0.55);
		ctx.lineWidth = on ? 3 : 2;
		ctx.beginPath();
		ctx.moveTo(px, baseY);
		ctx.lineTo(px, py);
		ctx.stroke();

		// Dot.
		const r = on ? 7 : 5;
		ctx.beginPath();
		ctx.arc(px, py, r, 0, Math.PI * 2);
		ctx.fillStyle = on ? tokens.brand : mix(tokens.muted, tokens.background, 0.7);
		ctx.fill();
		if (on) {
			ctx.beginPath();
			ctx.arc(px, py, r + 3.5, 0, Math.PI * 2);
			ctx.strokeStyle = mix(tokens.brand, tokens.background, 0.35);
			ctx.lineWidth = 2;
			ctx.stroke();
		}

		// Count above the dot: every point when the series is short (so each year is a
		// recoverable figure), otherwise just the highlighted one. The record's own
		// year is heavier; the rest are quiet.
		if (p.value > 0 && (on || labelAll)) {
			ctx.font = font(on ? 700 : 550, on ? 13 : 12);
			ctx.fillStyle = on ? tokens.foreground : tokens.muted;
			ctx.textAlign = 'center';
			ctx.fillText(formatNumber(p.value, lang), px, py - r - (on ? 18 : 15));
			ctx.textAlign = 'left';
		}

		// Year label below the baseline: show ends always, highlight always, and
		// interior years only when there is room.
		const showYear = on || i === 0 || i === n - 1 || n <= 7;
		if (showYear) {
			ctx.font = font(on ? 650 : 500, 11);
			ctx.fillStyle = on ? tokens.foreground : tokens.muted;
			ctx.textAlign = 'center';
			ctx.fillText(p.year, px, baseY + 10);
			ctx.textAlign = 'left';
		}
	});

	if (caption) {
		ctx.font = font(450, 12);
		ctx.fillStyle = tokens.muted;
		ctx.fillText(trimToWidth(ctx, caption, w), x, y + h - 16);
	}
}

// A compact ranked list (top targets / linked actors): name + count, the leader
// marked with a small brand tick. No bars, just a legible ledger of who.
function drawRanked(
	ctx: CanvasRenderingContext2D,
	ranked: RecordShareRanked,
	x: number,
	y: number,
	w: number,
	tokens: ShareImageTokens,
	setTrack: TrackSetter,
	lang: Lang
) {
	const items = ranked.items
		.map((it) => ({ label: cleanText(it.label), value: cleanNumber(it.value), highlight: it.highlight }))
		.filter((it) => it.label)
		.slice(0, 3);
	if (items.length === 0) return;

	drawEyebrow(ctx, ranked.title, x, y, tokens.muted, setTrack, 10.5);

	const rowsTop = y + 26;
	const rowH = 34;
	ctx.textBaseline = 'middle';
	items.forEach((it, i) => {
		const midY = rowsTop + rowH * i + rowH / 2;
		const on = !!it.highlight;

		// Leading tick.
		ctx.beginPath();
		ctx.arc(x + 4, midY, on ? 4 : 3, 0, Math.PI * 2);
		ctx.fillStyle = on ? tokens.brand : mix(tokens.muted, tokens.background, 0.6);
		ctx.fill();

		const valueText = it.value != null ? formatNumber(it.value, lang) : '';
		ctx.font = font(650, 13);
		ctx.fillStyle = tokens.foreground;
		ctx.textAlign = 'right';
		const valueW = valueText ? ctx.measureText(valueText).width : 0;
		if (valueText) ctx.fillText(valueText, x + w, midY);
		ctx.textAlign = 'left';

		ctx.font = font(on ? 600 : 500, 14);
		ctx.fillStyle = on ? tokens.foreground : tokens.muted;
		ctx.fillText(trimToWidth(ctx, it.label, w - 22 - valueW - 12), x + 18, midY);

		if (i < items.length - 1) {
			ctx.strokeStyle = tokens.border;
			ctx.lineWidth = 1;
			ctx.beginPath();
			ctx.moveTo(x, rowsTop + rowH * (i + 1) + 0.5);
			ctx.lineTo(x + w, rowsTop + rowH * (i + 1) + 0.5);
			ctx.stroke();
		}
	});
	ctx.textBaseline = 'top';
}

async function drawQrPanel(
	ctx: CanvasRenderingContext2D,
	url: string,
	x: number,
	y: number,
	size: number,
	scale: number,
	tokens: ShareImageTokens
) {
	panel(ctx, x, y, size, size, 12, tokens);
	ctx.fillStyle = QR_LIGHT;
	roundedRect(ctx, x + 6, y + 6, size - 12, size - 12, 8);
	ctx.fill();

	try {
		const QRCode = await import('qrcode');
		const qr = document.createElement('canvas');
		await QRCode.toCanvas(qr, url, {
			width: (size - 16) * scale,
			margin: 0,
			color: {
				dark: cssToHex(tokens.primary),
				light: cssToHex(QR_LIGHT)
			}
		});
		ctx.drawImage(qr, x + 8, y + 8, size - 16, size - 16);
	} catch {
		ctx.font = font(700, 10.5);
		ctx.fillStyle = tokens.brand;
		ctx.textAlign = 'center';
		ctx.textBaseline = 'middle';
		ctx.fillText('OPEN RECORD', x + size / 2, y + size / 2);
		ctx.textAlign = 'left';
		ctx.textBaseline = 'top';
	}
}

// The incident feature: a documented figure or impact statement, set in a wine-
// tinted record panel. A field on a record, not a hero metric. All body text is
// clamped to the panel height so a long summary can never spill past the border.
function drawHighlight(
	ctx: CanvasRenderingContext2D,
	hl: RecordShareHighlight,
	x: number,
	y: number,
	w: number,
	h: number,
	tokens: ShareImageTokens,
	setTrack: TrackSetter
) {
	const variant = hl.variant ?? (cleanText(hl.value) ? 'figure' : 'statement');
	const note = cleanText(hl.note);
	const value = cleanText(hl.value);
	const isFigure = variant === 'figure' && !!value;
	const calm = hl.tone === 'calm';

	// A figure hugs its content into a compact panel so the card never shows a big
	// empty box; a statement uses the full height as a paragraph. The compact panel is
	// centred in the zone so the freed space breathes evenly above and below it.
	const panelH = isFigure ? Math.min(h, 132) : h;
	const panelY = y + (h - panelH) / 2;
	const fill = calm ? tokens.card : mix(tokens.brand, tokens.card, 0.06);
	const stroke = calm ? tokens.border : mix(tokens.brand, tokens.border, 0.4);
	panel(ctx, x, panelY, w, panelH, 14, tokens, fill, stroke);

	const padX = 26;
	const padY = 24;
	const innerX = x + padX;
	const innerBottom = panelY + panelH - padY;
	const eyebrowY = panelY + padY;

	// Header row: label left, context chip pinned right so it never overlaps body.
	drawEyebrow(ctx, hl.label, innerX, eyebrowY, tokens.brand, setTrack, 11);
	const context = cleanText(hl.context);
	if (context) {
		ctx.font = font(600, 10.5);
		setTrack('0.05em');
		const label = context.toUpperCase();
		const cw = ctx.measureText(label).width + 24;
		const ch = 26;
		const cx = x + w - padX - cw;
		const cy = eyebrowY - 8;
		panel(ctx, cx, cy, cw, ch, ch / 2, tokens, tokens.card, tokens.border);
		ctx.fillStyle = tokens.brand;
		ctx.textBaseline = 'middle';
		ctx.fillText(label, cx + 12, cy + ch / 2 + 0.5);
		ctx.textBaseline = 'top';
		setTrack('0px');
	}
	const innerW = x + w - padX - innerX;

	if (isFigure) {
		const unit = cleanText(hl.unit);
		const figureSize = calm ? 40 : 46;
		ctx.textBaseline = 'alphabetic';
		ctx.font = font(730, figureSize);
		ctx.fillStyle = tokens.foreground;
		setTrack('-0.02em');
		const valueBaseline = eyebrowY + (calm ? 56 : 62);
		ctx.fillText(value, innerX, valueBaseline);
		let cursorX = innerX + ctx.measureText(value).width;
		setTrack('0px');
		if (unit) {
			ctx.font = font(560, 18);
			ctx.fillStyle = tokens.muted;
			ctx.fillText(unit, cursorX + 12, valueBaseline);
			cursorX += 12 + ctx.measureText(unit).width;
		}
		ctx.textBaseline = 'top';

		// Note set to the RIGHT of the figure on the same optical row (OG layout), so
		// the panel reads as one dense fact rather than a number over dead space.
		if (note) {
			const noteX = cursorX + 30;
			const noteW = x + w - padX - noteX;
			const lineH = 22;
			ctx.font = font(450, 15.5);
			const lines = wrapLines(ctx, note, noteW, 2);
			const figureMid = valueBaseline - figureSize * 0.36;
			const noteTop = figureMid - (lines.length * lineH) / 2;
			ctx.fillStyle = tokens.muted;
			lines.forEach((line, i) => ctx.fillText(line, noteX, noteTop + i * lineH));
		}
	} else if (note) {
		// Statement: the documented-impact text set as a readable paragraph, sized to
		// use the panel's full remaining height.
		const stmtTop = eyebrowY + 30;
		const lineH = 24;
		const maxLines = Math.max(1, Math.min(5, Math.floor((innerBottom - stmtTop) / lineH)));
		ctx.font = font(460, 18.5);
		ctx.fillStyle = tokens.foreground;
		drawWrappedText(ctx, note, innerX, stmtTop, innerW, lineH, maxLines);
	}
}

export async function composeRecordShareImage(input: RecordShareImageInput): Promise<Blob> {
	const W = 1200;
	const H = 675;
	const S = 2;
	const PAD = 56;
	const CONTENT_W = W - PAD * 2;
	const FOOTER_TOP = 548;
	// Deepen the accent toward the solid wine before use. In light this is a no-op
	// (brand and primary are the same token); in dark it pulls the UI-lifted salmon
	// back toward wine so the card stays authoritative, not candy-pink, while keeping
	// AA contrast on the near-black ground.
	const T = { ...input.tokens, brand: mix(input.tokens.primary, input.tokens.brand, 0.32) };

	const canvas = document.createElement('canvas');
	canvas.width = W * S;
	canvas.height = H * S;
	const ctx = canvas.getContext('2d');
	if (!ctx) throw new Error('canvas 2d context unavailable');
	ctx.scale(S, S);
	ctx.textBaseline = 'top';
	ctx.textAlign = 'left';

	const canTrack = 'letterSpacing' in ctx;
	const setTrack: TrackSetter = (value) => {
		if (canTrack) (ctx as unknown as { letterSpacing: string }).letterSpacing = value;
	};

	// Preload every referenced logo up front so the rest of the render stays
	// synchronous. A logo that fails to load resolves to null and is simply skipped.
	const logoSources = new Set<string>();
	const addLogoSource = (src: string | null | undefined) => {
		const path = sanitizeEntityLogoPath(src);
		if (path) logoSources.add(path);
	};
	addLogoSource(input.logo);
	for (const metric of input.metrics) addLogoSource(metric.logo);
	const logos = new Map(
		await Promise.all([...logoSources].map(async (src) => [src, await loadLogo(src)] as const))
	);
	const logoFor = (src: string | null | undefined) => {
		const path = sanitizeEntityLogoPath(src);
		return path ? (logos.get(path) ?? null) : null;
	};

	// Surface: bordered document with the subliminal ledger field and a thin wine
	// rule along the top, like institutional letterhead.
	ctx.fillStyle = T.background;
	ctx.fillRect(0, 0, W, H);
	drawLedgerField(ctx, W, H, T);
	ctx.fillStyle = T.primary;
	ctx.fillRect(0, 0, W, 5);
	ctx.lineWidth = 1;
	ctx.strokeStyle = T.border;
	ctx.strokeRect(0.5, 0.5, W - 1, H - 1);

	// Header: mark and wordmark left, record-kind chip right, on one baseline.
	const headerMid = 62;
	drawBrandmark(ctx, PAD - 2, headerMid - 16.5, 32, T.brand);
	const nameX = PAD + 40;
	ctx.textBaseline = 'middle';
	ctx.font = font(770, 22);
	ctx.fillStyle = T.foreground;
	ctx.fillText('RegistroCiber', nameX, headerMid);
	const brandW = ctx.measureText('RegistroCiber').width;
	ctx.fillStyle = T.brand;
	ctx.fillText('VE', nameX + brandW, headerMid);

	const kind = cleanText(input.kind).toUpperCase();
	if (kind) {
		ctx.font = font(700, 11);
		setTrack('0.09em');
		const kindTextW = ctx.measureText(kind).width;
		setTrack('0px');
		const chipPadX = 15;
		const chipH = 30;
		const chipW = kindTextW + chipPadX * 2;
		const chipX = W - PAD - chipW;
		const chipY = headerMid - chipH / 2;
		panel(ctx, chipX, chipY, chipW, chipH, 8, T, mix(T.brand, T.card, 0.08), mix(T.brand, T.border, 0.35));
		ctx.font = font(700, 11);
		ctx.fillStyle = T.brand;
		setTrack('0.09em');
		ctx.fillText(kind, chipX + chipPadX, headerMid + 0.5);
		setTrack('0px');
	}
	ctx.textBaseline = 'top';

	// Hero mark: the record's own entity logo, seated as an app-icon to the left of
	// the heading (like the record page hero). The eyebrow/title/description block is
	// indented past it; the band below returns to full width.
	const heroLogo = logoFor(input.logo);
	const heroSize = 66;
	const heroIndent = heroLogo ? heroSize + 22 : 0;
	if (heroLogo) drawLogoMark(ctx, heroLogo, PAD, 104, heroSize, T);
	const textX = PAD + heroIndent;
	const textW = CONTENT_W - heroIndent;

	// Eyebrow: record type + primary axis (date / active range).
	let cursor = 104;
	const eyebrow = cleanText(input.eyebrow);
	if (eyebrow) {
		drawEyebrow(ctx, eyebrow, textX, cursor, T.brand, setTrack, 11.5);
		cursor += 26;
	}

	// Title.
	ctx.font = font(770, 37);
	ctx.fillStyle = T.foreground;
	setTrack('-0.015em');
	cursor = drawWrappedText(ctx, cleanText(input.title), textX, cursor, textW, 42, 2);
	setTrack('0px');

	// Description (one line, so a long lede never crowds the data).
	const description = cleanText(input.description);
	if (description) {
		ctx.font = font(440, 17.5);
		ctx.fillStyle = T.muted;
		cursor = drawWrappedText(ctx, description, textX, cursor + 10, textW, 25, 1);
	}
	// Keep the band clear of a tall hero mark even when the heading is short.
	if (heroLogo) cursor = Math.max(cursor, 104 + heroSize);

	// Metadata band: curated key facts as a divided stat row (not identical cards).
	const metrics = input.metrics
		.map((m) => ({ label: cleanText(m.label), value: typeof m.value === 'number' ? formatNumber(m.value, input.lang) : cleanText(m.value), strong: m.strong, logo: logoFor(m.logo) }))
		.filter((m) => m.label && m.value)
		.slice(0, 4);
	const bandTop = cursor + 24;
	const bandH = 70;
	if (metrics.length > 0) {
		panel(ctx, PAD, bandTop, CONTENT_W, bandH, 14, T);
		const cols = metrics.length;
		const colW = CONTENT_W / cols;
		metrics.forEach((m, i) => {
			const cx = PAD + colW * i;
			if (i > 0) {
				ctx.strokeStyle = T.border;
				ctx.lineWidth = 1;
				ctx.beginPath();
				ctx.moveTo(cx + 0.5, bandTop + 16);
				ctx.lineTo(cx + 0.5, bandTop + bandH - 16);
				ctx.stroke();
			}
			// An entity fact (target / actor) leads with its logo as an avatar; the
			// label + name stack beside it, like an owner row. This reads as identity
			// rather than a tile wedged mid-value, and never nests a card in the band.
			const cellX = cx + 22;
			let textX = cellX;
			if (m.logo) {
				const av = 40;
				drawLogoMark(ctx, m.logo, cellX, bandTop + (bandH - av) / 2, av, T);
				textX = cellX + av + 13;
			}
			drawEyebrow(ctx, m.label, textX, bandTop + 18, T.muted, setTrack, 10);
			ctx.font = font(680, 21);
			ctx.fillStyle = m.strong ? T.brand : T.foreground;
			ctx.fillText(trimToWidth(ctx, m.value, PAD + colW * i + colW - 18 - textX), textX, bandTop + 40);
		});
	}

	// Feature zone: fills between the band and the footer. Incidents get a documented
	// figure; actors/victims get an activity timeline (+ optional ranked list).
	const zoneTop = bandTop + bandH + 24;
	const zoneH = FOOTER_TOP - 20 - zoneTop;

	const timelinePoints = (input.timeline?.points ?? []).filter(
		(p) => cleanText(p.year) && cleanNumber(p.value) != null
	);
	const rankedItems = (input.ranked?.items ?? []).filter(
		(it) => cleanText(it.label) && cleanNumber(it.value) != null
	);

	const highlightHasContent =
		!!input.highlight && !!(cleanText(input.highlight.value) || cleanText(input.highlight.note));

	if (input.highlight && highlightHasContent) {
		drawHighlight(ctx, input.highlight, PAD, zoneTop, CONTENT_W, zoneH, T, setTrack);
	} else if (input.timeline && timelinePoints.length > 0) {
		if (input.ranked && rankedItems.length > 0) {
			const gap = 48;
			const rankedW = 300;
			const timelineW = CONTENT_W - rankedW - gap;
			// The ranked list already names these entities, so drop the timeline caption
			// to avoid saying the same thing twice.
			drawTimeline(ctx, input.timeline, PAD, zoneTop, timelineW, zoneH, T, setTrack, input.lang, false);
			// A hairline divider between the two feature columns.
			const divX = PAD + timelineW + gap / 2;
			ctx.strokeStyle = T.border;
			ctx.lineWidth = 1;
			ctx.beginPath();
			ctx.moveTo(divX + 0.5, zoneTop + 6);
			ctx.lineTo(divX + 0.5, zoneTop + zoneH - 6);
			ctx.stroke();
			drawRanked(ctx, input.ranked, PAD + timelineW + gap, zoneTop, rankedW, T, setTrack, input.lang);
		} else {
			drawTimeline(ctx, input.timeline, PAD, zoneTop, CONTENT_W, zoneH, T, setTrack, input.lang);
		}
	} else if (input.ranked && rankedItems.length > 0) {
		drawRanked(ctx, input.ranked, PAD, zoneTop, CONTENT_W, T, setTrack, input.lang);
	}

	// Footer: divider, sourcing note + canonical URL on the left, QR on the right.
	ctx.strokeStyle = T.border;
	ctx.lineWidth = 1;
	ctx.beginPath();
	ctx.moveTo(PAD, FOOTER_TOP + 0.5);
	ctx.lineTo(W - PAD, FOOTER_TOP + 0.5);
	ctx.stroke();

	const qrBox = 100;
	const qrX = W - PAD - qrBox;
	const qrY = FOOTER_TOP + 20;
	const textMax = qrX - PAD - 34;

	const footnote = cleanText(
		input.footnote ?? 'Compiled from public sources. Open the record for evidence and context.'
	);
	ctx.font = font(440, 14);
	ctx.fillStyle = T.muted;
	const noteBottom = drawWrappedText(ctx, footnote, PAD, FOOTER_TOP + 24, textMax, 20, 2);
	ctx.font = font(600, 13.5);
	ctx.fillStyle = T.brand;
	ctx.fillText(trimToWidth(ctx, input.url, textMax), PAD, noteBottom + 10);

	await drawQrPanel(ctx, input.url, qrX, qrY, qrBox, S, T);

	return await new Promise<Blob>((resolve, reject) => {
		canvas.toBlob(
			(blob) => (blob ? resolve(blob) : reject(new Error('toBlob failed'))),
			'image/png'
		);
	});
}
