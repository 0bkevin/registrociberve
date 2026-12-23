<script lang="ts">
	/**
	 * The name in the hero's dots, sinking below the edge of the page. The dots
	 * are plain CSS; under a mouse, a canvas on the same grid lights the ones it
	 * touches. Each dot swells, turns cream and goes out at its own pace.
	 */

	/** Reach of the pointer, in dots. */
	const REACH = 8;
	/** The dots settle within this many milliseconds of the last movement. */
	const SETTLE = 2000;

	type Point = { x: number; y: number };

	function touchable(node: HTMLElement) {
		const text = node.querySelector('p');
		const canvas = node.querySelector('canvas');
		const ctx = canvas?.getContext('2d');
		if (!text || !canvas || !ctx) return;

		const mouse = matchMedia('(hover: hover) and (pointer: fine)');
		const calm = matchMedia('(prefers-reduced-motion: reduce)');
		const letters = document.createElement('canvas');
		let size = '';
		let step = 0;
		let columns = 0;
		/** How lit each dot is, 0 to 1, and the trait that sets it apart from its neighbours. */
		let lit = new Float32Array();
		let trait = new Float32Array();
		let last: Point | null = null;
		let frame = 0;
		let before = 0;
		let moved = 0;

		const wake = () => {
			moved = performance.now();
			if (frame) return;
			before = moved;
			frame = requestAnimationFrame(draw);
		};

		/** Matches the canvas to the text as it is laid out now. */
		const fit = () => {
			const { width, height, left, top } = text.getBoundingClientRect();
			const key = `${width} ${height} ${devicePixelRatio}`;
			if (key === size) return;
			size = key;
			const style = getComputedStyle(text);
			step = parseFloat(style.backgroundSize);
			columns = Math.ceil(width / step);
			lit = new Float32Array(columns * Math.ceil(height / step));
			trait = lit.map(() => Math.random());
			for (const each of [canvas, letters]) {
				each.width = Math.round(width * devicePixelRatio);
				each.height = Math.round(height * devicePixelRatio);
			}
			ctx.scale(devicePixelRatio, devicePixelRatio);
			ctx.fillStyle = getComputedStyle(canvas).color;

			// The letters cut the lit dots exactly as they cut the ones below. Each is
			// placed where the browser put it, so the tracking and kerning match.
			const pen = letters.getContext('2d');
			const content = text.firstChild;
			if (!pen || !content) return;
			pen.scale(devicePixelRatio, devicePixelRatio);
			pen.font = `${style.fontWeight} ${style.fontSize} ${style.fontFamily}`;
			const range = document.createRange();
			for (const [i, letter] of [...(content.textContent ?? '')].entries()) {
				range.setStart(content, i);
				range.setEnd(content, i + 1);
				const box = range.getBoundingClientRect();
				pen.fillText(letter, box.left - left, box.top - top + pen.measureText(letter).fontBoundingBoxAscent);
			}
		};

		/** Lights the dots along the stretch the pointer just covered, so a fast pass leaves no gaps. */
		const touch = (from: Point, to: Point) => {
			const dx = to.x - from.x;
			const dy = to.y - from.y;
			const length = dx * dx + dy * dy;
			for (let i = 0; i < lit.length; i++) {
				const x = ((i % columns) + 0.5) * step;
				const y = (Math.floor(i / columns) + 0.5) * step;
				const along = length ? Math.min(1, Math.max(0, ((x - from.x) * dx + (y - from.y) * dy) / length)) : 0;
				const near = 1 - Math.hypot(x - from.x - along * dx, y - from.y - along * dy) / (REACH * step);
				// Close dots always answer; towards the rim only the most sensitive do.
				if (near > 0) lit[i] = Math.max(lit[i], Math.min(1, near * 2.2 - trait[i] * 0.9));
			}
		};

		const draw = (now: number) => {
			const elapsed = Math.min(50, now - before);
			before = now;
			let alive = false;
			for (let i = 0; i < lit.length; i++) {
				if (lit[i] <= 0) continue;
				lit[i] *= Math.exp(-elapsed / (calm.matches ? 90 : 110 + trait[i] * 320));
				if (lit[i] < 0.02) lit[i] = 0;
			}
			if (last) touch(last, last);
			ctx.clearRect(0, 0, canvas.width, canvas.height);
			for (let i = 0; i < lit.length; i++) {
				if (lit[i] <= 0) continue;
				alive = true;
				ctx.globalAlpha = lit[i];
				ctx.beginPath();
				ctx.arc(((i % columns) + 0.5) * step, (Math.floor(i / columns) + 0.5) * step, step * (calm.matches ? 0.43 : 0.42 + lit[i] * 0.08), 0, Math.PI * 2);
				ctx.fill();
			}
			ctx.globalAlpha = 1;
			ctx.globalCompositeOperation = 'destination-in';
			ctx.drawImage(letters, 0, 0, canvas.width / devicePixelRatio, canvas.height / devicePixelRatio);
			ctx.globalCompositeOperation = 'source-over';
			frame = alive && now - moved < SETTLE ? requestAnimationFrame(draw) : 0;
		};

		const move = (event: PointerEvent) => {
			if (!mouse.matches) return;
			if (!last) fit();
			const to = { x: event.offsetX, y: event.offsetY };
			touch(last ?? to, to);
			last = to;
			wake();
		}
		const leave = () => {
			last = null;
			wake();
		};

		node.addEventListener('pointermove', move);
		node.addEventListener('pointerleave', leave);
		return () => {
			cancelAnimationFrame(frame);
			node.removeEventListener('pointermove', move);
			node.removeEventListener('pointerleave', leave);
		};
	}
</script>

<div class="wordmark" aria-hidden="true" {@attach touchable}>
	<p>RegistroCiberVE</p>
	<canvas></canvas>
</div>

<style>
	.wordmark {
		position: relative;
		margin-top: 2.25rem;
	}
	p {
		height: 0.72em;
		overflow: visible;
		font-size: min((100vw - 2.5rem) / 7.4, 9.4rem);
		font-weight: 700;
		line-height: 0.95;
		letter-spacing: -0.055em;
		white-space: nowrap;
		color: transparent;
		background: radial-gradient(circle closest-side, color-mix(in oklch, var(--hero-accent) 62%, var(--hero)) 78%, transparent 92%) 0 0 / var(--d) var(--d);
		background-clip: text;
		-webkit-background-clip: text;
		user-select: none;
		--d: clamp(3.5px, 0.5vw, 6px);
	}
	canvas {
		position: absolute;
		inset: 0;
		width: 100%;
		height: 100%;
		color: var(--hero-foreground);
		pointer-events: none;
	}
</style>
