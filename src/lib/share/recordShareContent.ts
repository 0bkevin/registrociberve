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

export function buildRecordShareText(shareTitle: string, plainText: string | null | undefined, facts: (string | null)[]) {
	const parts = uniqueParts([
		compactShareText(cleanShareText(shareTitle), 125),
		...facts,
		compactShareText(cleanShareText(plainText), 150)
	]);

	return compactShareText(parts.join('\n'), 420) || cleanShareText(shareTitle);
}
