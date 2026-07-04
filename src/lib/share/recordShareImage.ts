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
	return String(value ?? '').replace(/\s+/g, ' ').trim();
}

function cleanNumber(value: number | null | undefined) {
	if (typeof value !== 'number' || !Number.isFinite(value)) return null;
	return value;
}

function formatNumber(value: number) {
	return new Intl.NumberFormat().format(value);
}

function font(weight: number, size: number) {
	return `${weight} ${size}px 'Inter Variable', 'Inter', sans-serif`;
}

function trimToWidth(ctx: CanvasRenderingContext2D, text: string, maxWidth: number) {
	if (ctx.measureText(text).width <= maxWidth) return text;
	let next = text;
	while (next.length > 0 && ctx.measureText(`${next}...`).width > maxWidth) {
		next = next.slice(0, -1);
	}
	return `${next.trimEnd()}...`;
}

function wrapLines(
	ctx: CanvasRenderingContext2D,
	text: string,
	maxWidth: number,
	maxLines: number
) {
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

function drawWrappedText(
	ctx: CanvasRenderingContext2D,
	text: string,
	x: number,
	y: number,
	maxWidth: number,
	lineHeight: number,
	maxLines: number
) {
	const lines = wrapLines(ctx, text, maxWidth, maxLines);
	lines.forEach((line, index) => ctx.fillText(line, x, y + index * lineHeight));
	return y + lines.length * lineHeight;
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

function drawChartShell(
	ctx: CanvasRenderingContext2D,
	chart: RecordShareChart,
	x: number,
	y: number,
	w: number,
	h: number,
	tokens: ShareImageTokens
) {
	roundedRect(ctx, x, y, w, h, 10);
	ctx.fillStyle = tokens.card;
	ctx.fill();
	ctx.strokeStyle = tokens.border;
	ctx.stroke();

	ctx.font = font(720, 12);
	ctx.fillStyle = tokens.brand;
	ctx.fillText(cleanText(chart.title).toUpperCase(), x + 16, y + 27);
}

function drawBarChart(
	ctx: CanvasRenderingContext2D,
	chart: RecordShareChart,
	x: number,
	y: number,
	w: number,
	h: number,
	tokens: ShareImageTokens
) {
	drawChartShell(ctx, chart, x, y, w, h, tokens);

	const items = chart.items
		.map((item) => ({ ...item, label: cleanText(item.label), value: cleanNumber(item.value) }))
		.filter((item): item is { label: string; value: number; highlight?: boolean } => !!item.label && item.value != null)
		.slice(0, 5);
	if (items.length === 0) return;

	const max = Math.max(...items.map((item) => item.value), 1);
	const innerX = x + 16;
	const innerW = w - 32;
	const rowH = Math.min(27, (h - 58) / items.length);
	const barX = innerX + 140;
	const barW = innerW - 205;
	const startY = y + 54;

	items.forEach((item, index) => {
		const rowY = startY + index * rowH;
		const barWidth = Math.max(2, (item.value / max) * barW);

		ctx.font = font(600, 12);
		ctx.fillStyle = item.highlight ? tokens.foreground : tokens.muted;
		ctx.fillText(trimToWidth(ctx, item.label, 128), innerX, rowY);

		ctx.fillStyle = tokens.border;
		ctx.globalAlpha = 0.55;
		roundedRect(ctx, barX, rowY - 9, barW, 8, 4);
		ctx.fill();
		ctx.globalAlpha = item.highlight ? 1 : 0.48;
		ctx.fillStyle = item.highlight ? tokens.brand : tokens.muted;
		roundedRect(ctx, barX, rowY - 9, barWidth, 8, 4);
		ctx.fill();
		ctx.globalAlpha = 1;

		ctx.font = font(650, 12);
		ctx.fillStyle = tokens.foreground;
		ctx.fillText(formatNumber(item.value), x + w - 16 - ctx.measureText(formatNumber(item.value)).width, rowY);
	});

	const note = cleanText(chart.note);
	if (note) {
		ctx.font = font(450, 11.5);
		ctx.fillStyle = tokens.muted;
		ctx.fillText(trimToWidth(ctx, note, innerW), innerX, y + h - 15);
	}
}

function drawColumnChart(
	ctx: CanvasRenderingContext2D,
	chart: RecordShareChart,
	x: number,
	y: number,
	w: number,
	h: number,
	tokens: ShareImageTokens
) {
	drawChartShell(ctx, chart, x, y, w, h, tokens);

	const items = chart.items
		.map((item) => ({ ...item, label: cleanText(item.label), value: cleanNumber(item.value) }))
		.filter((item): item is { label: string; value: number; highlight?: boolean } => !!item.label && item.value != null)
		.slice(-16);
	if (items.length === 0) return;

	const max = Math.max(...items.map((item) => item.value), 1);
	const innerX = x + 16;
	const innerY = y + 48;
	const innerW = w - 32;
	const innerH = h - 80;
	const gap = Math.max(3, Math.min(8, innerW / items.length / 5));
	const barW = Math.max(5, (innerW - gap * (items.length - 1)) / items.length);
	const baseY = innerY + innerH;

	ctx.strokeStyle = tokens.border;
	ctx.beginPath();
	ctx.moveTo(innerX, baseY + 0.5);
	ctx.lineTo(innerX + innerW, baseY + 0.5);
	ctx.stroke();

	items.forEach((item, index) => {
		const barH = Math.max(2, (item.value / max) * innerH);
		const bx = innerX + index * (barW + gap);
		const by = baseY - barH;

		ctx.globalAlpha = item.highlight ? 1 : 0.52;
		ctx.fillStyle = item.highlight ? tokens.brand : tokens.muted;
		roundedRect(ctx, bx, by, barW, barH, Math.min(5, barW / 2));
		ctx.fill();
		ctx.globalAlpha = 1;

		if (item.highlight || index === 0 || index === items.length - 1 || items.length <= 8) {
			ctx.font = font(item.highlight ? 720 : 560, 10.5);
			ctx.fillStyle = item.highlight ? tokens.brand : tokens.muted;
			const label = trimToWidth(ctx, item.label, barW + 16);
			ctx.fillText(label, bx + barW / 2 - ctx.measureText(label).width / 2, baseY + 19);
		}
	});

	const peak = items.reduce((best, item) => (item.value > best.value ? item : best), items[0]);
	ctx.font = font(620, 11.5);
	ctx.fillStyle = tokens.foreground;
	const peakText = `${peak.label}: ${formatNumber(peak.value)}`;
	ctx.fillText(trimToWidth(ctx, peakText, innerW), innerX, y + h - 15);
}

function drawChartBlock(
	ctx: CanvasRenderingContext2D,
	chart: RecordShareChart,
	x: number,
	y: number,
	w: number,
	h: number,
	tokens: ShareImageTokens
) {
	if (chart.variant === 'columns') drawColumnChart(ctx, chart, x, y, w, h, tokens);
	else drawBarChart(ctx, chart, x, y, w, h, tokens);
}

export async function composeRecordShareImage(input: RecordShareImageInput): Promise<Blob> {
	const W = 1200;
	const H = 675;
	const S = 2;
	const PAD = 48;
	const T = input.tokens;

	const canvas = document.createElement('canvas');
	canvas.width = W * S;
	canvas.height = H * S;
	const ctx = canvas.getContext('2d');
	if (!ctx) throw new Error('canvas 2d context unavailable');
	ctx.scale(S, S);
	ctx.textBaseline = 'alphabetic';

	ctx.fillStyle = T.background;
	ctx.fillRect(0, 0, W, H);
	ctx.strokeStyle = T.border;
	ctx.lineWidth = 1;
	ctx.strokeRect(0.5, 0.5, W - 1, H - 1);
	ctx.fillStyle = T.brand;
	ctx.fillRect(0, 0, W, 5);

	ctx.font = font(700, 20);
	ctx.fillStyle = T.foreground;
	ctx.fillText('RegistroCiber', PAD, 60);
	const brandW = ctx.measureText('RegistroCiber').width;
	ctx.fillStyle = T.brand;
	ctx.fillText('VE', PAD + brandW, 60);

	ctx.font = font(700, 11);
	const kind = cleanText(input.kind).toUpperCase();
	const kindW = ctx.measureText(kind).width + 28;
	roundedRect(ctx, W - PAD - kindW, 37, kindW, 30, 8);
	ctx.fillStyle = T.card;
	ctx.fill();
	ctx.strokeStyle = T.border;
	ctx.stroke();
	ctx.fillStyle = T.brand;
	ctx.fillText(kind, W - PAD - kindW + 14, 57);

	ctx.font = font(720, 34);
	ctx.fillStyle = T.foreground;
	const titleBottom = drawWrappedText(ctx, cleanText(input.title), PAD, 118, W - PAD * 2, 40, 2);

	let contentY = titleBottom + 18;
	const description = cleanText(input.description);
	if (description) {
		ctx.font = font(450, 17);
		ctx.fillStyle = T.muted;
		contentY = drawWrappedText(ctx, description, PAD, contentY, W - PAD * 2, 25, 2) + 8;
	}

	const facts = input.facts
		.map((fact) => ({ label: cleanText(fact.label), value: cleanText(fact.value) }))
		.filter((fact) => fact.label && fact.value)
		.slice(0, 4);
	const cols = Math.max(facts.length, 1);
	const gap = 14;
	const factW = (W - PAD * 2 - gap * (cols - 1)) / cols;
	const factH = 76;
	const factY = Math.min(Math.max(contentY + 18, 220), 252);

	facts.forEach((fact, index) => {
		const col = index;
		const x = PAD + col * (factW + gap);
		const y = factY;

		roundedRect(ctx, x, y, factW, factH, 10);
		ctx.fillStyle = T.card;
		ctx.fill();
		ctx.strokeStyle = T.border;
		ctx.stroke();

		ctx.font = font(700, 10.5);
		ctx.fillStyle = T.muted;
		ctx.fillText(fact.label.toUpperCase(), x + 16, y + 25);

		ctx.font = font(680, 18);
		ctx.fillStyle = T.foreground;
		drawWrappedText(ctx, fact.value, x + 16, y + 54, factW - 32, 22, 2);
	});

	const dataY = factY + factH + 26;
	const footerY = 542;
	const charts = (input.charts ?? [])
		.map((chart) => ({
			...chart,
			title: cleanText(chart.title),
			items: chart.items.filter((item) => cleanNumber(item.value) != null && cleanText(item.label))
		}))
		.filter((chart) => chart.title && chart.items.length > 0)
		.slice(0, 2);

	if (charts.length > 0) {
		const chartGap = 28;
		const chartW = charts.length === 1 ? W - PAD * 2 : (W - PAD * 2 - chartGap) / 2;
		const chartH = Math.max(142, footerY - dataY - 22);
		charts.forEach((chart, index) => {
			drawChartBlock(ctx, chart, PAD + index * (chartW + chartGap), dataY, chartW, chartH, T);
		});
	} else {
		let sectionY = dataY + 2;
		const sections = (input.sections ?? [])
			.map((section) => ({
				title: cleanText(section.title),
				items: section.items.map(cleanText).filter(Boolean)
			}))
			.filter((section) => section.title && section.items.length > 0)
			.slice(0, 2);

		if (sections.length > 0 && sectionY < 500) {
			const sectionGap = 32;
			const sectionW = (W - PAD * 2 - sectionGap) / 2;
			sections.forEach((section, index) => {
				const x = PAD + index * (sectionW + sectionGap);
				ctx.font = font(720, 12);
				ctx.fillStyle = T.brand;
				ctx.fillText(section.title.toUpperCase(), x, sectionY);

				ctx.font = font(450, 14.5);
				ctx.fillStyle = T.muted;
				section.items.slice(0, 3).forEach((item, itemIndex) => {
					const y = sectionY + 26 + itemIndex * 24;
					ctx.fillText('-', x, y);
					ctx.fillText(trimToWidth(ctx, item, sectionW - 20), x + 16, y);
				});
			});
			sectionY += 104;
		}
	}

	ctx.strokeStyle = T.border;
	ctx.beginPath();
	ctx.moveTo(PAD, footerY);
	ctx.lineTo(W - PAD, footerY);
	ctx.stroke();

	const qrBox = 106;
	const qrX = W - PAD - qrBox;
	const qrY = footerY + 18;
	const footnote = cleanText(
		input.footnote ?? 'Compiled from public sources. Open the record for evidence and context.'
	);
	const textMax = qrX - PAD - 34;

	ctx.font = font(450, 14);
	ctx.fillStyle = T.muted;
	const noteBottom = drawWrappedText(ctx, footnote, PAD, footerY + 35, textMax, 21, 3);
	ctx.font = font(620, 13);
	ctx.fillStyle = T.brand;
	ctx.fillText(trimToWidth(ctx, input.url, textMax), PAD, noteBottom + 8);

	const qr = document.createElement('canvas');
	await QRCode.toCanvas(qr, input.url, {
		width: (qrBox - 16) * S,
		margin: 0,
		color: {
			dark: cssToHex(T.brand),
			light: cssToHex('oklch(0.99 0.004 20)')
		}
	});
	ctx.fillStyle = 'oklch(0.99 0.004 20)';
	roundedRect(ctx, qrX, qrY, qrBox, qrBox, 10);
	ctx.fill();
	ctx.strokeStyle = T.border;
	ctx.stroke();
	ctx.drawImage(qr, qrX + 8, qrY + 8, qrBox - 16, qrBox - 16);

	return await new Promise<Blob>((resolve, reject) => {
		canvas.toBlob((blob) => (blob ? resolve(blob) : reject(new Error('toBlob failed'))), 'image/png');
	});
}
