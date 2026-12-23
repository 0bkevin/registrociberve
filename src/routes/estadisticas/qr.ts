/** A QR code in the registry's dots: round modules, with its three marks drawn as rings. */
import QRCode from 'qrcode';

const MARK = 7;

export function qrOf(text: string) {
	let modules;
	try {
		({ modules } = QRCode.create(text, { errorCorrectionLevel: 'M' }));
	} catch {
		return null; // A link with dozens of filters may not fit in a code.
	}
	const { size } = modules;
	const dot = (x: number, y: number, r: number) => `M${x - r} ${y}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
	const box = (x: number, y: number, side: number, r: number) =>
		`M${x + r} ${y}h${side - 2 * r}a${r} ${r} 0 0 1 ${r} ${r}v${side - 2 * r}a${r} ${r} 0 0 1 ${-r} ${r}h${2 * r - side}a${r} ${r} 0 0 1 ${-r} ${-r}v${2 * r - side}a${r} ${r} 0 0 1 ${r} ${-r}z`;
	const marks = [[0, 0], [size - MARK, 0], [0, size - MARK]];
	const inMark = (x: number, y: number) => marks.some(([left, top]) => x >= left && x < left + MARK && y >= top && y < top + MARK);

	const path = marks.map(([x, y]) => box(x, y, 7, 2) + box(x + 1, y + 1, 5, 1.2) + box(x + 2, y + 2, 3, 0.9));
	for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) if (modules.get(y, x) && !inMark(x, y)) path.push(dot(x + 0.5, y + 0.5, 0.46));
	return { size, path: path.join('') };
}
