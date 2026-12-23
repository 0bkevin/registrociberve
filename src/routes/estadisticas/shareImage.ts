/**
 * Client-side composer for the shareable chart card: a 1200×675 (OG-sized)
 * PNG carrying the brand rule + wordmark, the chart title and range, the chart
 * itself, a footnote explaining what the reader is looking at, and a QR code
 * that opens the exact expanded chart + filter state being shared.
 */
import QRCode from 'qrcode';

export type ShareCardInput = {
	/** ECharts getDataURL() output (PNG data URL, transparent background). */
	chartDataUrl: string;
	title: string;
	rangeLabel: string;
	/** What the figure is filtered by besides its range, in words. */
	filters: string[];
	footnote: string;
	/** Deep link encoded in the QR and printed under the footnote. */
	url: string;
	tokens: { background: string; foreground: string; muted: string; border: string; brand: string };
};

/** Resolve any CSS color (incl. oklch tokens) to #rrggbb via a 1×1 canvas. */
function cssToHex(raw: string): string {
	const ctx = document.createElement('canvas').getContext('2d');
	if (!ctx) return '#000000';
	ctx.fillStyle = '#000';
	ctx.fillStyle = raw;
	ctx.fillRect(0, 0, 1, 1);
	const [r, g, b] = ctx.getImageData(0, 0, 1, 1).data;
	return `#${[r, g, b].map((n) => n.toString(16).padStart(2, '0')).join('')}`;
}

function loadImage(src: string): Promise<HTMLImageElement> {
	return new Promise((resolve, reject) => {
		const img = new Image();
		img.onload = () => resolve(img);
		img.onerror = reject;
		img.src = src;
	});
}

function wrapText(ctx: CanvasRenderingContext2D, text: string, maxWidth: number, maxLines: number) {
	const words = text.split(' ');
	const lines: string[] = [];
	let line = '';
	for (const word of words) {
		const candidate = line ? `${line} ${word}` : word;
		if (ctx.measureText(candidate).width > maxWidth && line) {
			lines.push(line);
			line = word;
			if (lines.length === maxLines - 1) break;
		} else {
			line = candidate;
		}
	}
	if (line && lines.length < maxLines) lines.push(line);
	return lines;
}

/** The text, cut with an ellipsis where it stops fitting. */
function fit(ctx: CanvasRenderingContext2D, text: string, maxWidth: number) {
	if (ctx.measureText(text).width <= maxWidth) return text;
	let end = text.length;
	while (end && ctx.measureText(`${text.slice(0, end)}…`).width > maxWidth) end--;
	return `${text.slice(0, end).trimEnd()}…`;
}

export async function composeShareImage(input: ShareCardInput): Promise<Blob> {
	const W = 1200;
	const H = 675;
	const S = 2; // export at 2× for crisp feeds
	const PAD = 48;
	const T = input.tokens;

	const canvas = document.createElement('canvas');
	canvas.width = W * S;
	canvas.height = H * S;
	const ctx = canvas.getContext('2d');
	if (!ctx) throw new Error('canvas 2d context unavailable');
	ctx.scale(S, S);
	const font = (weight: number, size: number) => `${weight} ${size}px 'Inter Variable', 'Inter', sans-serif`;

	// Surface + hairline frame + wine brand rule along the top.
	ctx.fillStyle = T.background;
	ctx.fillRect(0, 0, W, H);
	ctx.strokeStyle = T.border;
	ctx.lineWidth = 1;
	ctx.strokeRect(0.5, 0.5, W - 1, H - 1);
	ctx.fillStyle = T.brand;
	ctx.fillRect(0, 0, W, 5);

	// Wordmark (the navbar's dual-tone mark) and the range, on one line.
	ctx.textBaseline = 'alphabetic';
	ctx.font = font(700, 20);
	ctx.fillStyle = T.foreground;
	ctx.fillText('RegistroCiber', PAD, 60);
	const w1 = ctx.measureText('RegistroCiber').width;
	ctx.fillStyle = T.brand;
	ctx.fillText('VE', PAD + w1, 60);
	ctx.font = font(500, 15);
	ctx.fillStyle = T.muted;
	ctx.fillText(input.rangeLabel, W - PAD - ctx.measureText(input.rangeLabel).width, 60);
	// A filtered figure says so, or its numbers would pass for the whole registry's.
	const filters = fit(ctx, input.filters.join(' · '), W - PAD * 2);
	ctx.fillStyle = T.foreground;
	ctx.fillText(filters, W - PAD - ctx.measureText(filters).width, 82);

	// Chart title.
	ctx.font = font(650, 30);
	ctx.fillStyle = T.foreground;
	ctx.fillText(input.title, PAD, 110);

	// The chart, letterboxed into its area.
	const chart = await loadImage(input.chartDataUrl);
	const area = { x: PAD, y: 130, w: W - PAD * 2, h: 370 };
	const scale = Math.min(area.w / chart.width, area.h / chart.height);
	const dw = chart.width * scale;
	const dh = chart.height * scale;
	ctx.drawImage(chart, area.x + (area.w - dw) / 2, area.y + (area.h - dh) / 2, dw, dh);

	// Divider, then the footer: footnote + link left, QR right.
	const fy = 522;
	ctx.strokeStyle = T.border;
	ctx.beginPath();
	ctx.moveTo(PAD, fy);
	ctx.lineTo(W - PAD, fy);
	ctx.stroke();

	const qrBox = 118;
	const qrX = W - PAD - qrBox;
	const qrY = fy + 18;
	const textMax = qrX - PAD - 32;

	ctx.font = font(450, 14.5);
	ctx.fillStyle = T.muted;
	const lines = wrapText(ctx, input.footnote, textMax, 4);
	lines.forEach((line, i) => ctx.fillText(line, PAD, fy + 34 + i * 22));
	ctx.font = font(550, 13);
	ctx.fillStyle = T.brand;
	ctx.fillText(fit(ctx, input.url, textMax), PAD, fy + 34 + lines.length * 22 + 8);

	// QR always renders wine-on-white (scanners want dark-on-light), floated on
	// a white card so it stays scannable on the dark theme too.
	const qr = document.createElement('canvas');
	await QRCode.toCanvas(qr, input.url, {
		width: (qrBox - 16) * S,
		margin: 0,
		color: { dark: cssToHex('oklch(0.4 0.13 16)'), light: '#ffffff' }
	});
	ctx.fillStyle = '#ffffff';
	ctx.beginPath();
	ctx.roundRect(qrX, qrY, qrBox, qrBox, 10);
	ctx.fill();
	ctx.strokeStyle = T.border;
	ctx.stroke();
	ctx.drawImage(qr, qrX + 8, qrY + 8, qrBox - 16, qrBox - 16);

	return await new Promise<Blob>((resolve, reject) => {
		canvas.toBlob((blob) => (blob ? resolve(blob) : reject(new Error('toBlob failed'))), 'image/png');
	});
}
