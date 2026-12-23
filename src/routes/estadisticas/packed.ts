/** How to lay `count` equal marks in a box so that they are as large as they can be, up to `most` px with their gap. */
export function packed(count: number, width: number, height: number, most: number) {
	let best = { across: 1, pitch: 0 };
	for (let across = 1; across <= Math.max(1, count); across++) {
		const pitch = Math.min(width / across, height / Math.ceil(count / across));
		// Once they reach the most they may be, more across only makes fewer rows.
		if (pitch >= most) return { across: Math.max(across, Math.min(count, Math.floor(width / most))), pitch: most };
		if (pitch > best.pitch) best = { across, pitch };
	}
	return best;
}
