import type { RecordShareImageInput } from '$lib/share/recordShareImage';

export type ShareImageSpec = Omit<RecordShareImageInput, 'url' | 'tokens'>;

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
