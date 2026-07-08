// See https://svelte.dev/docs/kit/types#app.d.ts
// for information about these interfaces
import type { IncomingRequestCfProperties } from '@cloudflare/workers-types';
import type { Lang, Theme } from '$lib/ui';

declare global {
	namespace App {
		// interface Error {}
		interface Locals {
			theme: Theme;
			lang: Lang;
		}
		// interface PageData {}
		// interface PageState {}
		interface Platform {
			ctx?: {
				waitUntil(promise: Promise<unknown>): void;
			};
			context?: {
				waitUntil(promise: Promise<unknown>): void;
			};
			env?: {
				DATABASE_URL?: string;
				HYPERDRIVE?: {
					connectionString: string;
				};
				TURNSTILE_SECRET_KEY?: string;
				TURNSTILE_ALLOWED_HOSTNAMES?: string;
			};
			cf?: IncomingRequestCfProperties;
		}
	}
}

export {};
