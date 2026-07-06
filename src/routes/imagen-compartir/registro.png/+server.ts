import sharp from 'sharp';

import type { RequestHandler } from './$types';

type SocialImagePayload = {
	kind?: string;
	eyebrow?: string;
	title?: string;
	logo?: string;
	description?: string;
	metrics?: { label?: string; value?: string; strong?: boolean; logo?: string }[];
	timeline?: {
		title?: string;
		points?: { year?: string; value?: number; highlight?: boolean }[];
		caption?: string;
	} | null;
	highlight?: { label?: string; value?: string; note?: string; context?: string } | null;
	ranked?: { title?: string; items?: { label?: string; value?: string; highlight?: boolean }[] } | null;
	footnote?: string;
};

const W = 1200;
const H = 630;
const PAD = 56;
const MAX_RAW_PAYLOAD_LENGTH = 6000;
const MAX_DECODED_PAYLOAD_LENGTH = 5000;
const MAX_METRICS = 4;
const MAX_TIMELINE_POINTS = 12;
const MAX_RANKED_ITEMS = 4;
const BASE64URL_PATTERN = /^[A-Za-z0-9_-]+$/;
// Logos are only ever fetched from this exact same-origin asset shape, so an
// attacker-supplied payload can't turn the render into a path traversal / SSRF.
const LOGO_PATH_PATTERN = /^\/entity-logos\/(atacantes|victimas)\/[A-Za-z0-9_-]+\.avif$/;
const LOGO_PX = 132;
const COLORS = {
	background: '#fbfaf9',
	card: '#fffefe',
	foreground: '#24191c',
	muted: '#6f6265',
	border: '#e6dddd',
	brand: '#8f1d2d',
	brandSoft: '#f7e9eb',
	// Constant near-white substrate that favicons are seated on (mirrors the
	// --logo-surface token), so a logo authored for a light page stays legible.
	logoSurface: '#f7f3f2'
};

class PayloadError extends Error {
	constructor(
		readonly status: 400 | 414,
		message: string
	) {
		super(message);
	}
}

function clean(value: unknown) {
	return String(value ?? '').replace(/\s+/g, ' ').trim();
}

function escapeXml(value: unknown) {
	return clean(value)
		.replace(/&/g, '&amp;')
		.replace(/</g, '&lt;')
		.replace(/>/g, '&gt;')
		.replace(/"/g, '&quot;');
}

function clampText(value: unknown, maxLength: number) {
	const text = clean(value);
	if (text.length <= maxLength) return text;
	return `${text.slice(0, maxLength - 1).trimEnd()}…`;
}

function wrapText(value: unknown, maxChars: number, maxLines: number) {
	const words = clean(value).split(' ').filter(Boolean);
	const lines: string[] = [];
	let line = '';

	for (const word of words) {
		const candidate = line ? `${line} ${word}` : word;
		if (candidate.length > maxChars && line) {
			lines.push(line);
			line = word;
			if (lines.length === maxLines) break;
		} else {
			line = candidate;
		}
	}

	if (line && lines.length < maxLines) lines.push(line);
	if (lines.length > 0 && words.join(' ') !== lines.join(' ')) {
		lines[lines.length - 1] = clampText(lines[lines.length - 1], maxChars);
	}

	return lines;
}

function asRecord(value: unknown, field = 'payload') {
	if (value && typeof value === 'object' && !Array.isArray(value)) {
		return value as Record<string, unknown>;
	}

	throw new PayloadError(400, `${field} must be an object`);
}

function optionalRecord(value: unknown, field: string) {
	if (value == null) return null;
	return asRecord(value, field);
}

function optionalString(value: unknown, maxLength: number, field: string) {
	if (value == null) return undefined;
	if (typeof value !== 'string' && typeof value !== 'number') {
		throw new PayloadError(400, `${field} must be a string`);
	}

	return clampText(value, maxLength);
}

function optionalBoolean(value: unknown, field: string) {
	if (value == null) return undefined;
	if (typeof value !== 'boolean') throw new PayloadError(400, `${field} must be a boolean`);
	return value;
}

function optionalFiniteNumber(value: unknown, field: string) {
	if (value == null) return undefined;
	const number = typeof value === 'number' ? value : Number(value);
	if (!Number.isFinite(number)) throw new PayloadError(400, `${field} must be a finite number`);
	return number;
}

function sanitizeLogoPath(value: unknown) {
	if (value == null) return undefined;
	if (typeof value !== 'string') throw new PayloadError(400, 'logo must be a string');
	return LOGO_PATH_PATTERN.test(value) ? value : undefined;
}

function sanitizeMetric(value: unknown) {
	const input = asRecord(value, 'metric');
	const label = optionalString(input.label, 30, 'metric.label');
	const metricValue = optionalString(input.value, 54, 'metric.value');
	if (!label || !metricValue) return null;

	return {
		label,
		value: metricValue,
		strong: optionalBoolean(input.strong, 'metric.strong'),
		logo: sanitizeLogoPath(input.logo)
	};
}

function sanitizeTimeline(value: unknown): SocialImagePayload['timeline'] {
	const input = optionalRecord(value, 'timeline');
	if (!input) return null;
	if (input.points != null && !Array.isArray(input.points)) {
		throw new PayloadError(400, 'timeline.points must be an array');
	}

	const title = optionalString(input.title, 42, 'timeline.title');
	const rawPoints = Array.isArray(input.points) ? input.points : [];
	const points = rawPoints
		.slice(0, MAX_TIMELINE_POINTS)
		.map((point, index) => {
			const item = asRecord(point, `timeline.points[${index}]`);
			const year = optionalString(item.year, 8, `timeline.points[${index}].year`);
			const value = optionalFiniteNumber(item.value, `timeline.points[${index}].value`);
			if (!year || value == null) return null;

			return {
				year,
				value,
				highlight: optionalBoolean(item.highlight, `timeline.points[${index}].highlight`)
			};
		})
		.filter((point): point is NonNullable<typeof point> => !!point);
	const caption = optionalString(input.caption, 110, 'timeline.caption');

	return title && points.length > 0 ? { title, points, caption } : null;
}

function sanitizeHighlight(value: unknown): SocialImagePayload['highlight'] {
	const input = optionalRecord(value, 'highlight');
	if (!input) return null;

	const label = optionalString(input.label, 42, 'highlight.label');
	const output = {
		label,
		value: optionalString(input.value, 56, 'highlight.value'),
		note: optionalString(input.note, 190, 'highlight.note'),
		context: optionalString(input.context, 56, 'highlight.context')
	};

	return output.label && (output.value || output.note || output.context) ? output : null;
}

function sanitizeRanked(value: unknown): SocialImagePayload['ranked'] {
	const input = optionalRecord(value, 'ranked');
	if (!input) return null;
	if (input.items != null && !Array.isArray(input.items)) {
		throw new PayloadError(400, 'ranked.items must be an array');
	}

	const title = optionalString(input.title, 42, 'ranked.title');
	const rawItems = Array.isArray(input.items) ? input.items : [];
	const items = rawItems
		.slice(0, MAX_RANKED_ITEMS)
		.map((item, index) => {
			const rankedItem = asRecord(item, `ranked.items[${index}]`);
			const label = optionalString(rankedItem.label, 42, `ranked.items[${index}].label`);
			if (!label) return null;

			return {
				label,
				value: optionalString(rankedItem.value, 12, `ranked.items[${index}].value`),
				highlight: optionalBoolean(rankedItem.highlight, `ranked.items[${index}].highlight`)
			};
		})
		.filter((item): item is NonNullable<typeof item> => !!item);

	return title && items.length > 0 ? { title, items } : null;
}

function sanitizePayload(value: unknown): SocialImagePayload {
	const input = asRecord(value);
	if (input.metrics != null && !Array.isArray(input.metrics)) {
		throw new PayloadError(400, 'metrics must be an array');
	}

	const rawMetrics = Array.isArray(input.metrics) ? input.metrics : [];

	return {
		kind: optionalString(input.kind, 32, 'kind'),
		eyebrow: optionalString(input.eyebrow, 92, 'eyebrow'),
		title: optionalString(input.title, 140, 'title'),
		logo: sanitizeLogoPath(input.logo),
		description: optionalString(input.description, 230, 'description'),
		metrics: rawMetrics
			.slice(0, MAX_METRICS)
			.map(sanitizeMetric)
			.filter((metric): metric is NonNullable<typeof metric> => !!metric),
		timeline: sanitizeTimeline(input.timeline),
		highlight: sanitizeHighlight(input.highlight),
		ranked: sanitizeRanked(input.ranked),
		footnote: optionalString(input.footnote, 160, 'footnote')
	};
}

function textLines({
	lines,
	x,
	y,
	size,
	lineHeight,
	weight,
	color,
	letterSpacing = 0,
	transform = ''
}: {
	lines: string[];
	x: number;
	y: number;
	size: number;
	lineHeight: number;
	weight: number;
	color: string;
	letterSpacing?: number;
	transform?: string;
}) {
	return lines
		.map(
			(line, index) =>
				`<text x="${x}" y="${y + index * lineHeight}" fill="${color}" font-size="${size}" font-weight="${weight}" letter-spacing="${letterSpacing}"${transform}>${escapeXml(line)}</text>`
		)
		.join('');
}

// Fetches a same-origin logo and normalises it to a padded square PNG data URI.
// librsvg (sharp's SVG backend) can't decode AVIF inline, so we rasterise to PNG
// here first. Any failure resolves to null so the card still renders without it.
async function loadLogoUri(fetch: typeof globalThis.fetch, path: string): Promise<string | null> {
	try {
		const response = await fetch(path);
		if (!response.ok) return null;
		const input = Buffer.from(await response.arrayBuffer());
		const png = await sharp(input)
			.resize(LOGO_PX, LOGO_PX, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } })
			.png()
			.toBuffer();
		return `data:image/png;base64,${png.toString('base64')}`;
	} catch {
		return null;
	}
}

// Collects every logo path referenced by the payload, deduped, and resolves each to
// a data URI (or drops it) so the SVG can embed them.
async function loadLogoUris(fetch: typeof globalThis.fetch, payload: SocialImagePayload) {
	const paths = new Set<string>();
	if (payload.logo) paths.add(payload.logo);
	for (const metric of payload.metrics ?? []) if (metric.logo) paths.add(metric.logo);

	const entries = await Promise.all(
		[...paths].map(async (path) => [path, await loadLogoUri(fetch, path)] as const)
	);
	return new Map(entries.filter((entry): entry is [string, string] => entry[1] !== null));
}

// A logo seated as an app-icon: a rounded tile of the constant light substrate with
// the image drawn object-contain inside a clip. No border, matching EntityMark.
function logoMarkSvg(uri: string, x: number, y: number, size: number, id: string) {
	const r = Math.min(10, size * 0.22);
	return `
		<clipPath id="${id}"><rect x="${x}" y="${y}" width="${size}" height="${size}" rx="${r}" /></clipPath>
		<rect x="${x}" y="${y}" width="${size}" height="${size}" rx="${r}" fill="${COLORS.logoSurface}" />
		<image x="${x}" y="${y}" width="${size}" height="${size}" href="${uri}" preserveAspectRatio="xMidYMid meet" clip-path="url(#${id})" />
	`;
}

function metricSvg(
	metrics: NonNullable<SocialImagePayload['metrics']>,
	y: number,
	logoUris: Map<string, string>
) {
	const cleaned = metrics
		.map((metric) => ({
			label: clampText(metric.label, 30),
			logo: metric.logo ? logoUris.get(metric.logo) : undefined,
			// A logo eats horizontal room, so clamp the value tighter when one is present.
			value: clampText(metric.value, metric.logo && logoUris.has(metric.logo) ? 18 : 24),
			strong: metric.strong
		}))
		.filter((metric) => metric.label && metric.value)
		.slice(0, 4);

	if (cleaned.length === 0) return '';

	const w = W - PAD * 2;
	const h = 76;
	const colW = w / cleaned.length;
	const dividers = cleaned
		.slice(1)
		.map((_, index) => {
			const x = PAD + colW * (index + 1);
			return `<line x1="${x}" y1="${y + 18}" x2="${x}" y2="${y + h - 18}" stroke="${COLORS.border}" />`;
		})
		.join('');
	const av = 40;
	const content = cleaned
		.map((metric, index) => {
			const x = PAD + colW * index + 22;
			// Entity facts (target / actor) lead with their logo as an avatar, label +
			// name stacked beside it, like an owner row. Never a tile mid-value.
			const mark = metric.logo ? logoMarkSvg(metric.logo, x, y + (h - av) / 2, av, `metric-${index}`) : '';
			const textX = metric.logo ? x + av + 13 : x;
			return `
				${mark}
				<text x="${textX}" y="${y + 28}" fill="${COLORS.muted}" font-size="11" font-weight="760" letter-spacing="1.4">${escapeXml(metric.label.toUpperCase())}</text>
				<text x="${textX}" y="${y + 55}" fill="${metric.strong ? COLORS.brand : COLORS.foreground}" font-size="22" font-weight="760">${escapeXml(metric.value)}</text>
			`;
		})
		.join('');

	return `
		<rect x="${PAD}" y="${y}" width="${w}" height="${h}" rx="14" fill="${COLORS.card}" stroke="${COLORS.border}" />
		${dividers}
		${content}
	`;
}

function timelineSvg(
	timeline: NonNullable<SocialImagePayload['timeline']>,
	ranked: SocialImagePayload['ranked'],
	y: number
) {
	const points = (timeline.points ?? []).filter((point) => clean(point.year) && Number.isFinite(point.value)).slice(0, 12);
	if (points.length === 0) return '';

	const x = PAD;
	const w = W - PAD * 2;
	const h = 112;
	const rankedItems = ranked?.items?.filter((item) => clean(item.label)).slice(0, 3) ?? [];
	const hasRanked = rankedItems.length > 0;
	const gap = hasRanked ? 42 : 0;
	const rankedW = hasRanked ? 300 : 0;
	const timelineW = w - rankedW - gap - 52;
	const plotX = x + 26;
	const titleY = y + 31;
	const baseY = y + 80;
	const topY = y + 48;
	const plotH = baseY - topY;
	const max = Math.max(...points.map((point) => point.value ?? 0), 1);
	const inset = Math.min(42, timelineW / (points.length + 1));
	const usableW = Math.max(1, timelineW - inset * 2);
	const pointX = (index: number) => plotX + inset + (points.length > 1 ? (usableW / (points.length - 1)) * index : usableW / 2);
	const pointY = (value: number) => baseY - (points.length === 1 ? 0.55 : Math.max(0.06, value / max)) * plotH;
	const showYear = (point: (typeof points)[number], index: number) =>
		point.highlight || index === 0 || index === points.length - 1 || points.length <= 6;
	// Label every count when the series is short enough to stay legible; otherwise
	// only the highlighted year. Dropping the trend line keeps it discrete-counts.
	const labelAll = points.length <= 8;
	const rankedX = x + w - 26 - rankedW;

	return `
		<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="14" fill="${COLORS.card}" stroke="${COLORS.border}" />
		<text x="${plotX}" y="${titleY}" fill="${COLORS.muted}" font-size="12" font-weight="780" letter-spacing="1.4">${escapeXml(clean(timeline.title).toUpperCase())}</text>
		<line x1="${plotX}" y1="${baseY}" x2="${plotX + timelineW}" y2="${baseY}" stroke="${COLORS.border}" />
		${points
			.map((point, index) => {
				const px = pointX(index);
				const py = pointY(point.value ?? 0);
				const on = !!point.highlight;
				return `
					<line x1="${px}" y1="${baseY}" x2="${px}" y2="${py}" stroke="${on ? COLORS.brand : COLORS.border}" stroke-width="${on ? 3 : 2}" />
					<circle cx="${px}" cy="${py}" r="${on ? 6 : 4.5}" fill="${on ? COLORS.brand : COLORS.muted}" />
					${
						point.value && (on || labelAll)
							? `<text x="${px}" y="${py - 13}" text-anchor="middle" fill="${on ? COLORS.foreground : COLORS.muted}" font-size="${on ? 12 : 11}" font-weight="${on ? 700 : 560}">${escapeXml(point.value)}</text>`
							: ''
					}
					${
						showYear(point, index)
							? `<text x="${px}" y="${baseY + 19}" text-anchor="middle" fill="${on ? COLORS.foreground : COLORS.muted}" font-size="11" font-weight="${on ? 700 : 520}">${escapeXml(point.year)}</text>`
							: ''
					}
				`;
			})
			.join('')}
		${
			hasRanked
				? `
					<line x1="${rankedX - 22}" y1="${y + 18}" x2="${rankedX - 22}" y2="${y + h - 18}" stroke="${COLORS.border}" />
					<text x="${rankedX}" y="${titleY}" fill="${COLORS.muted}" font-size="12" font-weight="780" letter-spacing="1.4">${escapeXml(clean(ranked?.title).toUpperCase())}</text>
					${rankedItems
						.map((item, index) => {
							const rowY = y + 55 + index * 24;
							const on = !!item.highlight;
							return `
								<circle cx="${rankedX + 4}" cy="${rowY - 4}" r="${on ? 4 : 3}" fill="${on ? COLORS.brand : COLORS.border}" />
								<text x="${rankedX + 16}" y="${rowY}" fill="${on ? COLORS.foreground : COLORS.muted}" font-size="14" font-weight="${on ? 700 : 560}">${escapeXml(clampText(item.label, 25))}</text>
								${
									item.value
										? `<text x="${x + w - 26}" y="${rowY}" text-anchor="end" fill="${COLORS.foreground}" font-size="13" font-weight="700">${escapeXml(item.value)}</text>`
										: ''
								}
							`;
						})
						.join('')}
				`
				: ''
		}
	`;
}

function featureSvg(payload: SocialImagePayload, y: number) {
	const x = PAD;
	const w = W - PAD * 2;
	const h = 112;
	const highlight = payload.highlight;
	const timeline = payload.timeline;
	const ranked = payload.ranked;

	if (highlight && (highlight.value || highlight.note || highlight.context)) {
		const noteLines = wrapText(highlight.note || highlight.context || '', 88, highlight.value ? 2 : 3);
		return `
			<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="14" fill="${COLORS.brandSoft}" stroke="#e8cdd2" />
			<text x="${x + 26}" y="${y + 32}" fill="${COLORS.brand}" font-size="12" font-weight="780" letter-spacing="1.4">${escapeXml(clean(highlight.label).toUpperCase())}</text>
			${
				highlight.value
					? `<text x="${x + 26}" y="${y + 72}" fill="${COLORS.foreground}" font-size="34" font-weight="790">${escapeXml(highlight.value)}</text>`
					: ''
			}
			${textLines({
				lines: noteLines,
				x: highlight.value ? x + 360 : x + 26,
				y: highlight.value ? y + 52 : y + 58,
				size: 18,
				lineHeight: 25,
				weight: 520,
				color: highlight.value ? COLORS.muted : COLORS.foreground
			})}
		`;
	}

	if (timeline?.points && timeline.points.length > 0) return timelineSvg(timeline, ranked, y);

	if (ranked?.items && ranked.items.length > 0) {
		const items = ranked.items.slice(0, 4);
		return `
			<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="14" fill="${COLORS.card}" stroke="${COLORS.border}" />
			<text x="${x + 26}" y="${y + 31}" fill="${COLORS.muted}" font-size="12" font-weight="780" letter-spacing="1.4">${escapeXml(clean(ranked.title).toUpperCase())}</text>
			${items
				.map((item, index) => {
					const itemX = x + 26 + index * 258;
					return `
						<circle cx="${itemX}" cy="${y + 68}" r="5" fill="${item.highlight ? COLORS.brand : COLORS.border}" />
						<text x="${itemX + 14}" y="${y + 66}" fill="${item.highlight ? COLORS.brand : COLORS.foreground}" font-size="19" font-weight="700">${escapeXml(clampText(item.label, 25))}</text>
						${
							item.value
								? `<text x="${itemX + 14}" y="${y + 91}" fill="${COLORS.muted}" font-size="15" font-weight="560">${escapeXml(item.value)}</text>`
								: ''
						}
					`;
				})
				.join('')}
		`;
	}

	return '';
}

function decodePayload(raw: string) {
	if (raw.trim().startsWith('{')) return raw;
	if (!BASE64URL_PATTERN.test(raw)) throw new PayloadError(400, 'payload must be base64url encoded JSON');

	return Buffer.from(raw, 'base64url').toString('utf8');
}

function parsePayload(url: URL): SocialImagePayload {
	const raw = url.searchParams.get('payload');
	if (!raw) return {};
	if (raw.length > MAX_RAW_PAYLOAD_LENGTH) throw new PayloadError(414, 'payload is too large');

	try {
		const decoded = decodePayload(raw);
		if (decoded.length > MAX_DECODED_PAYLOAD_LENGTH) {
			throw new PayloadError(414, 'payload is too large');
		}

		return sanitizePayload(JSON.parse(decoded));
	} catch (error) {
		if (error instanceof PayloadError) throw error;
		throw new PayloadError(400, 'payload must be valid JSON');
	}
}

function renderSvg(payload: SocialImagePayload, logoUris: Map<string, string>) {
	// Hero mark: the record's own entity logo, seated to the left of the heading; the
	// eyebrow/title/description block is indented past it. Incidents carry no hero
	// logo (their facts do), so the heading stays flush left.
	const heroUri = payload.logo ? logoUris.get(payload.logo) : undefined;
	const heroSize = 68;
	const heroX = PAD;
	const heroY = 96;
	const textX = heroUri ? heroX + heroSize + 22 : PAD;
	const wrapWidth = heroUri ? 37 : 45;

	const title = clean(payload.title) || 'RegistroCiberVE';
	const titleLines = wrapText(title, wrapWidth, 2);
	const descriptionLines = wrapText(payload.description, heroUri ? 80 : 96, 2);
	const eyebrow = clean(payload.eyebrow);
	const kind = clampText(payload.kind, 30).toUpperCase();
	const footnote = clean(payload.footnote) || 'Registro publico de incidentes de ciberseguridad en Venezuela.';
	const titleY = eyebrow ? 172 : 145;
	const descY = titleY + titleLines.length * 46 + 16;
	const metricsY = Math.min(328, descY + Math.max(descriptionLines.length, 1) * 25 + 28);
	const featureY = metricsY + 98;

	return `
		<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" font-family="Arial, Helvetica, sans-serif">
			<rect width="${W}" height="${H}" fill="${COLORS.background}" />
			<path d="M0 0H${W}V5H0Z" fill="${COLORS.brand}" />
			<g opacity="0.09" stroke="${COLORS.brand}">
				${Array.from({ length: 24 }, (_, index) => `<line x1="${index * 52}" y1="0" x2="${index * 52}" y2="${H}" />`).join('')}
				${Array.from({ length: 13 }, (_, index) => `<line x1="0" y1="${index * 52}" x2="${W}" y2="${index * 52}" />`).join('')}
			</g>
			<rect x="0.5" y="0.5" width="${W - 1}" height="${H - 1}" fill="none" stroke="${COLORS.border}" />

			<text x="${PAD}" y="66" font-size="23" font-weight="790"><tspan fill="${COLORS.foreground}">RegistroCiber</tspan><tspan fill="${COLORS.brand}">VE</tspan></text>
			${
				kind
					? `<rect x="${W - PAD - 220}" y="43" width="220" height="34" rx="9" fill="${COLORS.brandSoft}" stroke="#e8cdd2" />
						<text x="${W - PAD - 200}" y="65" fill="${COLORS.brand}" font-size="12" font-weight="780" letter-spacing="1.2">${escapeXml(kind)}</text>`
					: ''
			}

			${heroUri ? logoMarkSvg(heroUri, heroX, heroY, heroSize, 'hero') : ''}
			${
				eyebrow
					? `<text x="${textX}" y="120" fill="${COLORS.brand}" font-size="12" font-weight="780" letter-spacing="1.35">${escapeXml(eyebrow.toUpperCase())}</text>`
					: ''
			}
			${textLines({
				lines: titleLines,
				x: textX,
				y: titleY,
				size: 40,
				lineHeight: 46,
				weight: 820,
				color: COLORS.foreground
			})}
			${textLines({
				lines: descriptionLines,
				x: textX,
				y: descY,
				size: 19,
				lineHeight: 25,
				weight: 460,
				color: COLORS.muted
			})}
			${metricSvg(payload.metrics ?? [], metricsY, logoUris)}
			${featureSvg(payload, featureY)}

			<line x1="${PAD}" y1="568" x2="${W - PAD}" y2="568" stroke="${COLORS.border}" />
			${textLines({
				lines: wrapText(footnote, 112, 2),
				x: PAD,
				y: 596,
				size: 15,
				lineHeight: 20,
				weight: 500,
				color: COLORS.muted
			})}
		</svg>
	`;
}

export const GET: RequestHandler = async ({ url, fetch }) => {
	let payload: SocialImagePayload;
	try {
		payload = parsePayload(url);
	} catch (error) {
		if (error instanceof PayloadError) {
			return new Response(error.message, { status: error.status });
		}

		throw error;
	}

	const logoUris = await loadLogoUris(fetch, payload);
	const svg = renderSvg(payload, logoUris);
	const png = await sharp(Buffer.from(svg)).png().toBuffer();

	return new Response(png, {
		headers: {
			'content-type': 'image/png',
			'cache-control': 'public, max-age=86400, s-maxage=604800, stale-while-revalidate=86400'
		}
	});
};
