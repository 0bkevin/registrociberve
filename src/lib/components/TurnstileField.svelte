<script lang="ts">
	import { browser } from '$app/environment';
	import { env } from '$env/dynamic/public';

	import * as Field from '$lib/components/ui/field/index.js';
	import type { Lang } from '$lib/ui';

	type TurnstileApi = {
		render: (
			container: HTMLElement,
				options: {
					sitekey: string;
					action?: string;
					language: Lang;
					callback: (token: string) => void;
					'expired-callback': () => void;
					'error-callback': () => void;
			}
		) => string;
		reset: (widgetId?: string) => void;
		remove: (widgetId?: string) => void;
	};

	type Props = {
		id?: string;
		token?: string;
		error?: string;
		resetKey?: number;
		action?: string;
		lang: Lang;
	};

	type TurnstileWindow = Window &
		typeof globalThis & {
			turnstile?: TurnstileApi;
			turnstileReady?: Promise<void>;
		};

	const generatedId = $props.id();
	let { id: providedId, token = $bindable(''), error = '', resetKey = 0, action, lang }: Props = $props();
	const id = $derived(providedId ?? generatedId);

	const TURNSTILE_SCRIPT = 'https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit';
	const siteKey = $derived(env.PUBLIC_TURNSTILE_SITE_KEY?.trim() ?? '');

	let container = $state<HTMLDivElement | null>(null);
	let widgetId: string | undefined;
	let lastResetKey = $state<number | null>(null);

	const turnstileWindow = () => window as TurnstileWindow;

	function waitForTurnstile() {
		const win = turnstileWindow();
		if (win.turnstile) return Promise.resolve();
		if (win.turnstileReady) return win.turnstileReady;

		win.turnstileReady = new Promise<void>((resolve, reject) => {
			const existing = document.querySelector<HTMLScriptElement>('script[data-turnstile-script]');
			if (existing) {
				existing.addEventListener('load', () => resolve(), { once: true });
				existing.addEventListener('error', () => reject(new Error('Turnstile failed to load.')), { once: true });
				return;
			}

			const script = document.createElement('script');
			script.src = TURNSTILE_SCRIPT;
			script.async = true;
			script.defer = true;
			script.dataset.turnstileScript = 'true';
			script.onload = () => resolve();
			script.onerror = () => reject(new Error('Turnstile failed to load.'));
			document.head.append(script);
		});

		return win.turnstileReady;
	}

	$effect(() => {
		if (!browser || !siteKey || !container || widgetId) return;
		// Read props before the async boundary so a language change recreates the widget.
		const options = { sitekey: siteKey, action, language: lang };

		let cancelled = false;

		waitForTurnstile()
			.then(() => {
				const win = turnstileWindow();
				if (cancelled || !container || !win.turnstile || widgetId) return;

				widgetId = win.turnstile.render(container, {
					...options,
					callback: (value: string) => (token = value),
					'expired-callback': () => (token = ''),
					'error-callback': () => (token = '')
				});
			})
			.catch((cause: unknown) => {
				console.warn(cause);
				token = '';
			});

		return () => {
			cancelled = true;
			const win = turnstileWindow();
			if (widgetId && win.turnstile) win.turnstile.remove(widgetId);
			widgetId = undefined;
			token = '';
		};
	});

	$effect(() => {
		if (lastResetKey === null) {
			lastResetKey = resetKey;
			return;
		}
		if (resetKey === lastResetKey) return;
		lastResetKey = resetKey;
		token = '';
		const win = browser ? turnstileWindow() : null;
		if (widgetId && win?.turnstile) win.turnstile.reset(widgetId);
	});
</script>

{#if siteKey}
	<Field.Field>
		<div class="flex min-h-[4.375rem] justify-center" aria-invalid={Boolean(error)}>
			<div id={id} bind:this={container}></div>
		</div>
		{#if error}<Field.Error>{error}</Field.Error>{/if}
	</Field.Field>
{/if}
