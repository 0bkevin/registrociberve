import QRCode from 'qrcode';

export type ShareImageTokens = {
	background: string;
	foreground: string;
	muted: string;
	border: string;
	brand: string;
	card: string;
};

export type RecordShareFact = {
	label: string;
	value: string | number | null | undefined;
};

export type RecordShareSection = {
	title: string;
	items: (string | null | undefined)[];
};

export type RecordShareChartItem = {
	label: string;
	value: number | null | undefined;
	highlight?: boolean;
};

export type RecordShareChart = {
	title: string;
	items: RecordShareChartItem[];
	variant?: 'bars' | 'columns';
	note?: string | null;
};

export type RecordShareImageInput = {
	kind: string;
	title: string;
	description?: string | null;
	facts: RecordShareFact[];
	sections?: RecordShareSection[];
	charts?: RecordShareChart[];
	footnote?: string;
	url: string;
	tokens: ShareImageTokens;
};

// A fixed light neutral for the QR panel: QR codes need a light quiet zone to
// stay scannable, so it stays constant across light and dark themes.
const QR_LIGHT = 'oklch(0.99 0.004 20)';

export function cssToHex(raw: string): string {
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

function formatNumber(value: number) {
	return new Intl.NumberFormat().format(value);
}

function font(weight: number, size: number) {
	return `${weight} ${size}px 'Inter Variable', 'Inter', system-ui, sans-serif`;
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
	if (lines.length === maxLines && words.join(' ') !== lines.join(' ')) {
		lines[lines.length - 1] = trimToWidth(ctx, lines[lines.length - 1], maxWidth);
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

// A 1px bordered panel on the card surface: the elevation primitive for the
// whole image (borders-first, no decorative shadows).
function panel(
	ctx: CanvasRenderingContext2D,
	x: number,
	y: number,
	w: number,
	h: number,
	r: number,
	tokens: ShareImageTokens
) {
	roundedRect(ctx, x, y, w, h, r);
	ctx.fillStyle = tokens.card;
	ctx.fill();
	ctx.lineWidth = 1;
	ctx.strokeStyle = tokens.border;
	ctx.stroke();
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
	setTrack('0.11em');
	ctx.fillText(text.toUpperCase(), x, y);
	setTrack('0px');
}

function drawBarChart(
	ctx: CanvasRenderingContext2D,
	chart: RecordShareChart,
	x: number,
	y: number,
	w: number,
	h: number,
	tokens: ShareImageTokens,
	setTrack: TrackSetter
) {
	const items = chart.items
		.map((item) => ({ ...item, label: cleanText(item.label), value: cleanNumber(item.value) }))
		.filter(
			(item): item is { label: string; value: number; highlight?: boolean } =>
				!!item.label && item.value != null
		)
		.slice(0, 5);
	if (items.length === 0) return;

	const max = Math.max(...items.map((item) => item.value), 1);
	const pad = 18;
	const innerX = x + pad;
	const innerW = w - pad * 2;
	const note = cleanText(chart.note);

	const headY = y + 20;
	const rowsTop = headY + 26;
	const rowsBottom = y + h - (note ? 34 : 16);
	const rowH = Math.min(30, (rowsBottom - rowsTop) / items.length);

	const labelW = Math.min(150, innerW * 0.42);
	const valueW = 56;
	const trackX = innerX + labelW + 12;
	const trackW = innerW - labelW - valueW - 24;

	drawEyebrow(ctx, chart.title, innerX, headY, tokens.brand, setTrack, 11);

	ctx.textBaseline = 'middle';
	items.forEach((item, index) => {
		const midY = rowsTop + rowH * index + rowH / 2;
		const barY = midY - 4;
		const valueText = formatNumber(item.value);

		ctx.font = font(item.highlight ? 650 : 550, 12.5);
		ctx.fillStyle = item.highlight ? tokens.foreground : tokens.muted;
		ctx.fillText(trimToWidth(ctx, item.label, labelW), innerX, midY);

		roundedRect(ctx, trackX, barY, trackW, 8, 4);
		ctx.fillStyle = tokens.border;
		ctx.globalAlpha = 0.5;
		ctx.fill();
		ctx.globalAlpha = 1;

		const barWidth = Math.max(3, (item.value / max) * trackW);
		roundedRect(ctx, trackX, barY, barWidth, 8, 4);
		ctx.fillStyle = item.highlight ? tokens.brand : tokens.muted;
		ctx.globalAlpha = item.highlight ? 1 : 0.55;
		ctx.fill();
		ctx.globalAlpha = 1;

		ctx.font = font(650, 12.5);
		ctx.fillStyle = tokens.foreground;
		ctx.textAlign = 'right';
		ctx.fillText(valueText, x + w - pad, midY);
		ctx.textAlign = 'left';
	});
	ctx.textBaseline = 'top';

	if (note) {
		ctx.font = font(450, 11.5);
		ctx.fillStyle = tokens.muted;
		ctx.fillText(trimToWidth(ctx, note, innerW), innerX, y + h - 26);
	}
}

function drawColumnChart(
	ctx: CanvasRenderingContext2D,
	chart: RecordShareChart,
	x: number,
	y: number,
	w: number,
	h: number,
	tokens: ShareImageTokens,
	setTrack: TrackSetter
) {
	const items = chart.items
		.map((item) => ({ ...item, label: cleanText(item.label), value: cleanNumber(item.value) }))
		.filter(
			(item): item is { label: string; value: number; highlight?: boolean } =>
				!!item.label && item.value != null
		)
		.slice(-16);
	if (items.length === 0) return;

	const max = Math.max(...items.map((item) => item.value), 1);
	const pad = 18;
	const innerX = x + pad;
	const innerW = w - pad * 2;

	const headY = y + 20;
	const plotTop = headY + 30;
	const axisY = y + h - 40;
	const plotH = axisY - plotTop;
	const gap = Math.max(3, Math.min(9, innerW / items.length / 5));
	const barW = Math.max(5, (innerW - gap * (items.length - 1)) / items.length);

	drawEyebrow(ctx, chart.title, innerX, headY, tokens.brand, setTrack, 11);

	ctx.strokeStyle = tokens.border;
	ctx.lineWidth = 1;
	ctx.beginPath();
	ctx.moveTo(innerX, axisY + 0.5);
	ctx.lineTo(innerX + innerW, axisY + 0.5);
	ctx.stroke();

	items.forEach((item, index) => {
		const barH = Math.max(3, (item.value / max) * plotH);
		const bx = innerX + index * (barW + gap);
		const by = axisY - barH;

		roundedRect(ctx, bx, by, barW, barH, Math.min(5, barW / 2));
		ctx.fillStyle = item.highlight ? tokens.brand : tokens.muted;
		ctx.globalAlpha = item.highlight ? 1 : 0.5;
		ctx.fill();
		ctx.globalAlpha = 1;

		const showLabel =
			item.highlight || index === 0 || index === items.length - 1 || items.length <= 8;
		if (showLabel) {
			ctx.font = font(item.highlight ? 680 : 550, 10.5);
			ctx.fillStyle = item.highlight ? tokens.brand : tokens.muted;
			ctx.textAlign = 'center';
			ctx.fillText(trimToWidth(ctx, item.label, barW + 20), bx + barW / 2, axisY + 8);
			ctx.textAlign = 'left';
		}
	});

	const peak = items.reduce((best, item) => (item.value > best.value ? item : best), items[0]);
	ctx.font = font(600, 11.5);
	ctx.fillStyle = tokens.foreground;
	const peakText = `${peak.label}: ${formatNumber(peak.value)}`;
	ctx.fillText(trimToWidth(ctx, peakText, innerW), innerX, y + h - 24);
}

function drawChartBlock(
	ctx: CanvasRenderingContext2D,
	chart: RecordShareChart,
	x: number,
	y: number,
	w: number,
	h: number,
	tokens: ShareImageTokens,
	setTrack: TrackSetter
) {
	panel(ctx, x, y, w, h, 12, tokens);
	if (chart.variant === 'columns') drawColumnChart(ctx, chart, x, y, w, h, tokens, setTrack);
	else drawBarChart(ctx, chart, x, y, w, h, tokens, setTrack);
}

export async function composeRecordShareImage(input: RecordShareImageInput): Promise<Blob> {
	const W = 1200;
	const H = 675;
	const S = 2;
	const PAD = 52;
	const CONTENT_W = W - PAD * 2;
	const FOOTER_TOP = 540;
	const T = input.tokens;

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

	// Surface + frame: a bordered document with a thin brand rule along the top,
	// like institutional letterhead.
	ctx.fillStyle = T.background;
	ctx.fillRect(0, 0, W, H);
	ctx.lineWidth = 1;
	ctx.strokeStyle = T.border;
	ctx.strokeRect(0.5, 0.5, W - 1, H - 1);
	ctx.fillStyle = T.brand;
	ctx.fillRect(0, 0, W, 4);

	// Header: wordmark left, record-kind chip right, centered on one baseline.
	const headerMid = 58;
	ctx.textBaseline = 'middle';
	ctx.font = font(760, 21);
	ctx.fillStyle = T.foreground;
	ctx.fillText('RegistroCiber', PAD, headerMid);
	const brandW = ctx.measureText('RegistroCiber').width;
	ctx.fillStyle = T.brand;
	ctx.fillText('VE', PAD + brandW, headerMid);

	const kind = cleanText(input.kind).toUpperCase();
	ctx.font = font(700, 11);
	setTrack('0.09em');
	const kindTextW = ctx.measureText(kind).width;
	setTrack('0px');
	const chipPadX = 15;
	const chipH = 30;
	const chipW = kindTextW + chipPadX * 2;
	const chipX = W - PAD - chipW;
	const chipY = headerMid - chipH / 2;
	panel(ctx, chipX, chipY, chipW, chipH, 8, T);
	ctx.font = font(700, 11);
	ctx.fillStyle = T.brand;
	setTrack('0.09em');
	ctx.fillText(kind, chipX + chipPadX, headerMid + 0.5);
	setTrack('0px');
	ctx.textBaseline = 'top';

	// Title.
	ctx.font = font(760, 35);
	ctx.fillStyle = T.foreground;
	setTrack('-0.01em');
	let cursor = drawWrappedText(ctx, cleanText(input.title), PAD, 96, CONTENT_W, 43, 2);
	setTrack('0px');

	// Description.
	const description = cleanText(input.description);
	if (description) {
		ctx.font = font(440, 17.5);
		ctx.fillStyle = T.muted;
		cursor = drawWrappedText(ctx, description, PAD, cursor + 12, CONTENT_W, 25, 2);
	}

	// Fact row: evenly divided stat cards, flowing directly below the intro so
	// nothing can collide regardless of title/description length.
	const facts = input.facts
		.map((fact) => ({ label: cleanText(fact.label), value: cleanText(fact.value) }))
		.filter((fact) => fact.label && fact.value)
		.slice(0, 4);
	const cols = Math.max(facts.length, 1);
	const gap = 16;
	const factW = (CONTENT_W - gap * (cols - 1)) / cols;
	const factH = 82;
	const factsTop = cursor + 26;

	facts.forEach((fact, index) => {
		const fx = PAD + index * (factW + gap);
		panel(ctx, fx, factsTop, factW, factH, 12, T);
		drawEyebrow(ctx, fact.label, fx + 16, factsTop + 16, T.muted, setTrack);
		ctx.font = font(640, 19);
		ctx.fillStyle = T.foreground;
		drawWrappedText(ctx, fact.value, fx + 16, factsTop + 38, factW - 32, 22, 2);
	});

	// Data region: charts fill the space between the facts and the fixed footer.
	const dataTop = factsTop + factH + 26;
	const charts = (input.charts ?? [])
		.map((chart) => ({
			...chart,
			title: cleanText(chart.title),
			items: chart.items.filter(
				(item) => cleanNumber(item.value) != null && cleanText(item.label)
			)
		}))
		.filter((chart) => chart.title && chart.items.length > 0)
		.slice(0, 2);

	if (charts.length > 0) {
		const chartGap = 24;
		const chartW =
			charts.length === 1 ? CONTENT_W : (CONTENT_W - chartGap) / 2;
		const chartH = FOOTER_TOP - 20 - dataTop;
		charts.forEach((chart, index) => {
			drawChartBlock(ctx, chart, PAD + index * (chartW + chartGap), dataTop, chartW, chartH, T, setTrack);
		});
	} else {
		const sections = (input.sections ?? [])
			.map((section) => ({
				title: cleanText(section.title),
				items: section.items.map(cleanText).filter(Boolean)
			}))
			.filter((section) => section.title && section.items.length > 0)
			.slice(0, 2);

		if (sections.length > 0) {
			const sectionGap = 32;
			const sectionW = (CONTENT_W - sectionGap) / 2;
			sections.forEach((section, index) => {
				const sx = PAD + index * (sectionW + sectionGap);
				drawEyebrow(ctx, section.title, sx, dataTop, T.brand, setTrack, 12);
				ctx.font = font(440, 14.5);
				ctx.fillStyle = T.muted;
				section.items.slice(0, 3).forEach((item, itemIndex) => {
					const iy = dataTop + 28 + itemIndex * 26;
					roundedRect(ctx, sx + 1, iy + 7, 4, 4, 2);
					ctx.fillStyle = T.brand;
					ctx.fill();
					ctx.fillStyle = T.muted;
					ctx.fillText(trimToWidth(ctx, item, sectionW - 18), sx + 16, iy);
				});
			});
		}
	}

	// Footer: divider, sourcing note + canonical URL on the left, QR on the right.
	ctx.strokeStyle = T.border;
	ctx.lineWidth = 1;
	ctx.beginPath();
	ctx.moveTo(PAD, FOOTER_TOP + 0.5);
	ctx.lineTo(W - PAD, FOOTER_TOP + 0.5);
	ctx.stroke();

	const qrBox = 104;
	const qrX = W - PAD - qrBox;
	const qrY = FOOTER_TOP + 18;
	const textMax = qrX - PAD - 32;

	const footnote = cleanText(
		input.footnote ?? 'Compiled from public sources. Open the record for evidence and context.'
	);
	ctx.font = font(440, 14);
	ctx.fillStyle = T.muted;
	const noteBottom = drawWrappedText(ctx, footnote, PAD, FOOTER_TOP + 22, textMax, 20, 3);
	ctx.font = font(600, 13.5);
	ctx.fillStyle = T.brand;
	ctx.fillText(trimToWidth(ctx, input.url, textMax), PAD, noteBottom + 8);

	const qr = document.createElement('canvas');
	await QRCode.toCanvas(qr, input.url, {
		width: (qrBox - 16) * S,
		margin: 0,
		color: {
			dark: cssToHex(T.brand),
			light: cssToHex(QR_LIGHT)
		}
	});
	panel(ctx, qrX, qrY, qrBox, qrBox, 12, T);
	ctx.fillStyle = QR_LIGHT;
	roundedRect(ctx, qrX + 6, qrY + 6, qrBox - 12, qrBox - 12, 8);
	ctx.fill();
	ctx.drawImage(qr, qrX + 8, qrY + 8, qrBox - 16, qrBox - 16);

	return await new Promise<Blob>((resolve, reject) => {
		canvas.toBlob(
			(blob) => (blob ? resolve(blob) : reject(new Error('toBlob failed'))),
			'image/png'
		);
	});
}
