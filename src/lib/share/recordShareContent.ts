import type { RecordShareImageInput } from '$lib/share/recordShareImage';
import { sanitizeEntityLogoPath } from '$lib/share/entityLogoPath';
import { formatNumber } from '$lib/i18n';
import { defaultSocialImageFor } from '$lib/seo';
import type { Lang } from '$lib/ui';

export type ShareImageSpec = Omit<RecordShareImageInput, 'url' | 'tokens'>;

type SocialImagePayload = {
	lang: Lang;
	kind?: string;
	eyebrow?: string;
	title: string;
	logo?: string;
	description?: string;
	metrics: { label: string; value: string; strong?: boolean; logo?: string }[];
	timeline?: {
		title: string;
		points: { year: string; value: number; highlight?: boolean }[];
		caption?: string;
	} | null;
	highlight?: { label: string; value?: string; note?: string; context?: string } | null;
	ranked?: { title: string; items: { label: string; value?: string; highlight?: boolean }[] } | null;
	footnote?: string;
};

const MAX_SOCIAL_IMAGE_PAYLOAD_LENGTH = 6000;
const BASE64URL_ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_';
function sanitizeLogoPath(value: string | null | undefined) {
	return sanitizeEntityLogoPath(value);
}

export function cleanShareText(value: string | number | null | undefined) {
	return String(value ?? '').replace(/\s+/g, ' ').trim();
}

export function compactShareText(value: string, maxLength: number) {
	if (value.length <= maxLength) return value;

	const sliced = value.slice(0, maxLength - 1).trimEnd();
	const boundary = Math.max(
		sliced.lastIndexOf('.'),
		sliced.lastIndexOf(';'),
		sliced.lastIndexOf('\n'),
		sliced.lastIndexOf(' · '),
		sliced.lastIndexOf(' | ')
	);

	const trimmed = (boundary > maxLength * 0.55 ? sliced.slice(0, boundary) : sliced).trimEnd();
	return trimmed.endsWith('…') ? trimmed : `${trimmed}…`;
}

function uniqueParts(parts: (string | number | null | undefined)[]) {
	const seen = new Set<string>();
	const out: string[] = [];

	for (const part of parts) {
		const value = cleanShareText(part);
		if (!value) continue;
		const key = value.toLocaleLowerCase();
		if (seen.has(key)) continue;
		seen.add(key);
		out.push(value);
	}

	return out;
}

function metricLine(metrics: ShareImageSpec['metrics']) {
	const primary = metrics.find((metric) => metric.strong) ?? metrics[0];
	const secondary = metrics.find((metric) => metric !== primary && cleanShareText(metric.value));

	return [primary, secondary]
		.map((metric) => {
			const value = cleanShareText(metric?.value);
			return value ? `${cleanShareText(metric?.label)}: ${compactShareText(value, 58)}` : null;
		})
		.filter(Boolean)
		.join(' · ');
}

function highlightLine(highlight: ShareImageSpec['highlight']) {
	if (!highlight) return null;

	const value = cleanShareText(highlight.value);
	const note = compactShareText(cleanShareText(highlight.note), 110);
	const detail = uniqueParts([value, note]).join(' · ');

	return detail ? `${cleanShareText(highlight.label)}: ${detail}` : null;
}

export function buildRecordShareText(
	shareTitle: string,
	plainText: string | null | undefined,
	shareImage: ShareImageSpec
) {
	const keyFact = highlightLine(shareImage.highlight);
	const metrics = metricLine(shareImage.metrics);
	const parts = uniqueParts([
		compactShareText(cleanShareText(shareTitle), 125),
		shareImage.eyebrow,
		keyFact,
		metrics,
		compactShareText(cleanShareText(plainText), 150)
	]);

	return compactShareText(parts.join('\n'), 420) || cleanShareText(shareTitle);
}

function compactMetric(metric: ShareImageSpec['metrics'][number], lang: Lang) {
	const label = compactShareText(cleanShareText(metric.label), 32);
	const value = compactShareText(typeof metric.value === 'number' ? formatNumber(metric.value, lang) : cleanShareText(metric.value), 54);

	return label && value ? { label, value, strong: metric.strong, logo: sanitizeLogoPath(metric.logo) } : null;
}

function compactHighlight(highlight: ShareImageSpec['highlight']) {
	if (!highlight) return null;

	const label = compactShareText(cleanShareText(highlight.label), 42);
	const value = compactShareText(cleanShareText(highlight.value), 56);
	const note = compactShareText(cleanShareText(highlight.note), 190);
	const context = compactShareText(cleanShareText(highlight.context), 56);

	return label && (value || note || context) ? { label, value, note, context } : null;
}

function compactTimeline(timeline: ShareImageSpec['timeline']) {
	if (!timeline || timeline.points.length === 0) return null;

	const points: { year: string; value: number; highlight?: boolean }[] = [];
	for (const point of timeline.points) {
		const year = compactShareText(cleanShareText(point.year), 8);
		const value = Number(point.value);
		if (!year || !Number.isFinite(value)) continue;
		points.push({ year, value, highlight: point.highlight });
		if (points.length === 12) break;
	}

	const title = compactShareText(cleanShareText(timeline.title), 42);
	const caption = compactShareText(cleanShareText(timeline.caption), 110);
	return title && points.length > 0 ? { title, points, caption } : null;
}

function compactRanked(ranked: ShareImageSpec['ranked'], lang: Lang) {
	if (!ranked || ranked.items.length === 0) return null;

	const items: { label: string; value?: string; highlight?: boolean }[] = [];
	for (const item of ranked.items) {
		const label = compactShareText(cleanShareText(item.label), 42);
		const value = compactShareText(item.value == null ? '' : formatNumber(item.value, lang), 12);
		if (!label) continue;
		items.push({ label, value, highlight: item.highlight });
		if (items.length === 4) break;
	}

	const title = compactShareText(cleanShareText(ranked.title), 42);
	return title && items.length > 0 ? { title, items } : null;
}

function encodeBase64Url(value: string) {
	const bytes = new TextEncoder().encode(value);
	let out = '';

	for (let index = 0; index < bytes.length; index += 3) {
		const a = bytes[index];
		const b = bytes[index + 1];
		const c = bytes[index + 2];

		out += BASE64URL_ALPHABET[a >> 2];
		out += BASE64URL_ALPHABET[((a & 3) << 4) | ((b ?? 0) >> 4)];
		if (b !== undefined) out += BASE64URL_ALPHABET[((b & 15) << 2) | ((c ?? 0) >> 6)];
		if (c !== undefined) out += BASE64URL_ALPHABET[c & 63];
	}

	return out;
}

export function buildRecordSocialImagePath(shareImage: ShareImageSpec) {
	const payload: SocialImagePayload = {
		lang: shareImage.lang,
		kind: compactShareText(cleanShareText(shareImage.kind), 32),
		eyebrow: compactShareText(cleanShareText(shareImage.eyebrow), 92),
		title: compactShareText(cleanShareText(shareImage.title), 140),
		logo: sanitizeLogoPath(shareImage.logo),
		description: compactShareText(cleanShareText(shareImage.description), 230),
		metrics: shareImage.metrics.map((metric) => compactMetric(metric, shareImage.lang)).filter((metric): metric is NonNullable<typeof metric> => !!metric).slice(0, 4),
		timeline: compactTimeline(shareImage.timeline),
		highlight: compactHighlight(shareImage.highlight),
		ranked: compactRanked(shareImage.ranked, shareImage.lang),
		footnote: compactShareText(cleanShareText(shareImage.footnote), 160)
	};
	const encodedPayload = encodeBase64Url(JSON.stringify(payload));
	if (encodedPayload.length > MAX_SOCIAL_IMAGE_PAYLOAD_LENGTH) return defaultSocialImageFor(shareImage.lang);

	const params = new URLSearchParams({ payload: encodedPayload });

	return `/imagen-compartir/registro.svg?${params.toString()}`;
}
