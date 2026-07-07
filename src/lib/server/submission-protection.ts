import { dev } from '$app/environment';
import { env } from '$env/dynamic/private';

import type { RequestEvent } from '@sveltejs/kit';

import { clientAddress } from '$lib/server/request-protection';

type ProtectionResult =
	| { ok: true }
	| {
			ok: false;
			status: 400 | 500;
			errors: { form: string };
		};

type TurnstileResponse = {
	success?: boolean;
	'error-codes'?: string[];
	action?: string;
	hostname?: string;
};

type SubmissionProtectionOptions = {
	action: string;
};

const TURNSTILE_VERIFY_URL = 'https://challenges.cloudflare.com/turnstile/v0/siteverify';
const MIN_SUBMIT_TIME_MS = 3000;
const CLOCK_SKEW_MS = 5000;

const stringField = (body: unknown, key: string) => {
	if (!body || typeof body !== 'object' || !(key in body)) return '';
	const value = (body as Record<string, unknown>)[key];
	return typeof value === 'string' ? value : '';
};

const numberField = (body: unknown, key: string) => {
	if (!body || typeof body !== 'object' || !(key in body)) return null;
	const value = (body as Record<string, unknown>)[key];
	return typeof value === 'number' && Number.isFinite(value) ? value : null;
};

const turnstileSecret = (platform?: App.Platform | null) =>
	platform?.env?.TURNSTILE_SECRET_KEY?.trim() || env.TURNSTILE_SECRET_KEY?.trim() || '';

const configuredTurnstileHostnames = (platform?: App.Platform | null) =>
	[
		platform?.env?.TURNSTILE_ALLOWED_HOSTNAMES,
		env.TURNSTILE_ALLOWED_HOSTNAMES
	]
		.filter(Boolean)
		.flatMap((value) => String(value).split(','))
		.map((value) => value.trim().toLowerCase())
		.filter(Boolean);

export async function verifySubmissionProtection(
	event: RequestEvent,
	body: unknown,
	options: SubmissionProtectionOptions
): Promise<ProtectionResult> {
	if (stringField(body, 'botTrap').trim()) {
		return { ok: false, status: 400, errors: { form: 'Unable to verify this submission.' } };
	}

	const startedAt = numberField(body, 'formStartedAt');
	const now = Date.now();
	if (!startedAt || startedAt > now + CLOCK_SKEW_MS || now - startedAt < MIN_SUBMIT_TIME_MS) {
		return { ok: false, status: 400, errors: { form: 'Unable to verify this submission.' } };
	}

	const secret = turnstileSecret(event.platform);
	if (!secret) {
		if (dev) return { ok: true };
		console.error('TURNSTILE_SECRET_KEY is not configured.');
		return {
			ok: false,
			status: 500,
			errors: { form: 'Submission verification is not configured.' }
		};
	}

	const token = stringField(body, 'turnstileToken').trim();
	if (!token) {
		return { ok: false, status: 400, errors: { form: 'Complete the verification and try again.' } };
	}

	const form = new FormData();
	form.set('secret', secret);
	form.set('response', token);
	const remoteip = clientAddress(event);
	if (remoteip) form.set('remoteip', remoteip);

	let result: TurnstileResponse;
	try {
		const response = await fetch(TURNSTILE_VERIFY_URL, {
			method: 'POST',
			body: form
		});
		result = (await response.json()) as TurnstileResponse;
	} catch (cause) {
		console.warn('Turnstile verification failed to complete.', cause);
		return { ok: false, status: 400, errors: { form: 'Complete the verification and try again.' } };
	}

	if (!result.success) {
		console.warn('Turnstile rejected a submission.', result['error-codes']);
		return { ok: false, status: 400, errors: { form: 'Complete the verification and try again.' } };
	}

	if (result.action !== options.action) {
		console.warn('Turnstile action mismatch.', result.action);
		return { ok: false, status: 400, errors: { form: 'Complete the verification and try again.' } };
	}

	const hostname = result.hostname?.trim().toLowerCase();
	if (!hostname) {
		console.warn('Turnstile response did not include a hostname.');
		return { ok: false, status: 400, errors: { form: 'Complete the verification and try again.' } };
	}

	const allowedHostnames = new Set([event.url.hostname.toLowerCase(), ...configuredTurnstileHostnames(event.platform)]);
	if (!allowedHostnames.has(hostname)) {
		console.warn('Turnstile hostname mismatch.', result.hostname);
		return { ok: false, status: 400, errors: { form: 'Complete the verification and try again.' } };
	}

	return { ok: true };
}
