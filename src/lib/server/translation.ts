import { AsyncLocalStorage } from 'node:async_hooks';
import { createHash } from 'node:crypto';

import { env } from '$env/dynamic/private';
import { GT } from 'generaltranslation';
import { nanoid } from 'nanoid';

import { createDb, dbSql as sql, schema } from '$lib/server/db';
import type { Lang } from '$lib/ui';

type TranslationMetadata = {
	context?: string;
	dataFormat?: 'STRING';
	maxChars?: number;
};

type TranslationEntry = {
	source: string;
	metadata?: TranslationMetadata;
};

type TranslationRefOptions = {
	context: string;
	recordType?: string;
	recordId?: string | null;
	fieldName?: string;
	maxChars?: number;
};

export type TranslationRef = TranslationRefOptions & {
	value: string | null | undefined;
	set: (value: string) => void;
};

type PreparedTranslation = {
	recordType: string;
	recordId: string;
	fieldName: string;
	source: string;
	sourceHash: string;
	context: string;
	maxChars?: number;
	refs: TranslationRef[];
};

type StoredTranslationRow = {
	record_type: string;
	record_id: string;
	field_name: string;
	source_hash: string;
	translated_text: string;
};

type DbConnection = ReturnType<typeof createDb>;

const DEFAULT_SOURCE_LOCALE = 'es';
const DEFAULT_TARGET_LOCALES = 'en';
const DEFAULT_TIMEOUT_MS = 8000;
const DEFAULT_BATCH_SIZE = 40;
const DEFAULT_CACHE_SIZE = 2000;

const cache = new Map<string, string>();
const clients = new Map<string, GT>();
const warnedMissingKeys = new Set<string>();
const inFlightRuntimeFills = new Map<string, Promise<void>>();

export const hashSource = (value: string) => createHash('sha256').update(value).digest('hex');

const parsePositiveInt = (value: string | undefined, fallback: number) => {
	const n = Number(value);
	return Number.isFinite(n) && n > 0 ? Math.floor(n) : fallback;
};

const sourceLocale = () => env.GT_SOURCE_LOCALE?.trim() || DEFAULT_SOURCE_LOCALE;

const targetLocales = () =>
	(env.GT_TARGET_LOCALES?.trim() || DEFAULT_TARGET_LOCALES)
		.split(',')
		.map((locale) => locale.trim())
		.filter(Boolean);

const targetLocaleFor = (lang: Lang) => {
	if (lang === 'es') return sourceLocale();
	return targetLocales()[0] ?? lang;
};

const sameLanguage = (a: string, b: string) =>
	a.toLowerCase().split('-')[0] === b.toLowerCase().split('-')[0];

const hasCredentials = () =>
	!!env.GT_PROJECT_ID?.trim() && !!(env.GT_API_KEY?.trim() || env.GT_DEV_API_KEY?.trim());

const storedTranslationsOnly = new AsyncLocalStorage<true>();

/**
 * Runs `task` so translations come only from the stored table and the in-memory
 * cache: no runtime machine-translation calls and no translation writes, even
 * when GT_RUNTIME_FALLBACK is on. The read-only MCP endpoint uses this so
 * automated clients can neither write to the database nor spend translation
 * credits.
 */
export const withStoredTranslationsOnly = <T>(task: () => Promise<T>) =>
	storedTranslationsOnly.run(true, task);

const runtimeFallbackEnabled = () =>
	!storedTranslationsOnly.getStore() &&
	['1', 'true', 'on', 'background'].includes((env.GT_RUNTIME_FALLBACK ?? '').toLowerCase());

const cacheKey = (sourceHash: string, targetLocale: string, context = '') =>
	`${sourceLocale()}\u0000${targetLocale}\u0000${context}\u0000${sourceHash}`;

const recordKey = (item: Pick<PreparedTranslation, 'recordType' | 'recordId' | 'fieldName' | 'sourceHash'>) =>
	`${item.recordType}\u0000${item.recordId}\u0000${item.fieldName}\u0000${item.sourceHash}`;

const remember = (key: string, value: string) => {
	const max = parsePositiveInt(env.GT_TRANSLATION_CACHE_SIZE, DEFAULT_CACHE_SIZE);
	if (cache.size >= max) {
		const oldest = cache.keys().next().value;
		if (oldest) cache.delete(oldest);
	}
	cache.set(key, value);
};

const clientFor = (targetLocale: string) => {
	const key = [
		env.GT_PROJECT_ID,
		env.GT_API_KEY,
		env.GT_DEV_API_KEY,
		env.GT_BASE_URL,
		sourceLocale(),
		targetLocale
	].join('\u0000');
	const existing = clients.get(key);
	if (existing) return existing;

	const gt = new GT({
		apiKey: env.GT_API_KEY?.trim() || undefined,
		devApiKey: env.GT_DEV_API_KEY?.trim() || undefined,
		projectId: env.GT_PROJECT_ID?.trim() || undefined,
		baseUrl: env.GT_BASE_URL?.trim() || undefined,
		sourceLocale: sourceLocale(),
		targetLocale,
		locales: [sourceLocale(), ...targetLocales()]
	});

	clients.set(key, gt);
	return gt;
};

const shouldTranslate = (lang: Lang, targetLocale: string) =>
	!sameLanguage(sourceLocale(), targetLocale) && lang !== 'es';

const isTranslatableText = (value: string) => {
	const trimmed = value.trim();
	return trimmed.length > 0 && /\p{L}/u.test(trimmed) && !/^https?:\/\//i.test(trimmed);
};

const batches = <T>(items: T[], size: number) => {
	const grouped: T[][] = [];
	for (let i = 0; i < items.length; i += size) grouped.push(items.slice(i, i + size));
	return grouped;
};

const translatedText = (result: unknown) => {
	if (!result || typeof result !== 'object') return null;
	if (!('success' in result) || result.success !== true) return null;
	if (!('translation' in result) || typeof result.translation !== 'string') return null;
	return result.translation;
};

const createConnection = (platform?: App.Platform | null): DbConnection | null => {
	try {
		return createDb(platform);
	} catch {
		return null;
	}
};

const normalizeOptions = (options: string | TranslationRefOptions): TranslationRefOptions =>
	typeof options === 'string' ? { context: options } : options;

export const fieldRef = <T extends Record<string, unknown>, K extends keyof T>(
	object: T,
	key: K,
	options: string | TranslationRefOptions
): TranslationRef => {
	const normalized = normalizeOptions(options);
	return {
		...normalized,
		fieldName: normalized.fieldName ?? String(key),
		value: typeof object[key] === 'string' ? object[key] : null,
		set: (value) => {
			object[key] = value as T[K];
		}
	};
};

export const arrayRefs = (
	values: string[],
	options: string | (TranslationRefOptions & { fieldName: string })
): TranslationRef[] => {
	const normalized = normalizeOptions(options);
	return values.map((value, index) => ({
		...normalized,
		fieldName: `${normalized.fieldName ?? 'items'}[${index}]`,
		value,
		set: (translated) => {
			values[index] = translated;
		}
	}));
};

const prepareRefs = (refs: TranslationRef[]) => {
	const pending = new Map<string, PreparedTranslation>();

	for (const ref of refs) {
		const source = ref.value;
		if (!source || !isTranslatableText(source)) continue;
		if (!ref.recordType || !ref.recordId || !ref.fieldName) continue;

		const sourceHash = hashSource(source);
		const context = ref.context ?? '';
		const key = recordKey({
			recordType: ref.recordType,
			recordId: ref.recordId,
			fieldName: ref.fieldName,
			sourceHash
		});
		const entry = pending.get(key);
		if (entry) {
			entry.refs.push(ref);
			continue;
		}

		pending.set(key, {
			recordType: ref.recordType,
			recordId: ref.recordId,
			fieldName: ref.fieldName,
			source,
			sourceHash,
			context,
			maxChars: ref.maxChars,
			refs: [ref]
		});
	}

	return [...pending.values()];
};

const applyCachedTranslations = (targetLocale: string, items: PreparedTranslation[]) => {
	const missing: PreparedTranslation[] = [];

	for (const item of items) {
		const cached = cache.get(cacheKey(item.sourceHash, targetLocale, item.context));
		if (!cached) {
			missing.push(item);
			continue;
		}

		for (const ref of item.refs) ref.set(cached);
	}

	return missing;
};

async function applyStoredTranslations(
	targetLocale: string,
	items: PreparedTranslation[],
	platform?: App.Platform | null
) {
	const connection = createConnection(platform);
	if (!connection || items.length === 0) return items;

	try {
		const requested = JSON.stringify(
			items.map((item) => ({
				record_type: item.recordType,
				record_id: item.recordId,
				field_name: item.fieldName,
				source_hash: item.sourceHash
			}))
		);
		const rows = await connection.db.execute<StoredTranslationRow>(sql`
			WITH requested AS (
				SELECT *
				FROM jsonb_to_recordset(${requested}::jsonb) AS r(
					record_type text,
					record_id text,
					field_name text,
					source_hash text
				)
			)
			SELECT
				rt.record_type,
				rt.record_id,
				rt.field_name,
				rt.source_hash,
				rt.translated_text
			FROM requested r
			JOIN record_translations rt
				ON rt.record_type = r.record_type
				AND rt.record_id = r.record_id
				AND rt.field_name = r.field_name
				AND rt.source_hash = r.source_hash
			WHERE rt.source_locale = ${sourceLocale()}
				AND rt.target_locale = ${targetLocale}
		`);
		const stored = new Map(rows.map((row) => [recordKey({
			recordType: row.record_type,
			recordId: row.record_id,
			fieldName: row.field_name,
			sourceHash: row.source_hash
		}), row.translated_text]));
		const missing: PreparedTranslation[] = [];

		for (const item of items) {
			const translated = stored.get(recordKey(item));
			if (!translated) {
				missing.push(item);
				continue;
			}

			remember(cacheKey(item.sourceHash, targetLocale, item.context), translated);
			for (const ref of item.refs) ref.set(translated);
		}

		return missing;
	} catch (cause) {
		const code = cause && typeof cause === 'object' && 'code' in cause ? cause.code : null;
		if (code !== '42P01') {
			console.warn('Unable to read stored translations; using source text.', cause);
		}
		return items;
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}

const warnMissingTranslations = (targetLocale: string, items: PreparedTranslation[]) => {
	const newlyMissing = items.filter((item) => {
		const key = `${targetLocale}\u0000${recordKey(item)}`;
		if (warnedMissingKeys.has(key)) return false;
		warnedMissingKeys.add(key);
		return true;
	});

	if (newlyMissing.length === 0) return;

	const sample = newlyMissing
		.slice(0, 5)
		.map((item) => `${item.recordType}:${item.recordId}:${item.fieldName}`);
	console.warn(
		`Missing ${newlyMissing.length} stored ${targetLocale} translations. Run bun run translate:db.`,
		sample
	);
};

async function upsertStoredTranslations(
	targetLocale: string,
	items: PreparedTranslation[],
	translated: string[],
	platform?: App.Platform | null
) {
	const connection = createConnection(platform);
	if (!connection || items.length === 0) return;

	const now = new Date();
	const rows = items.map((item, index) => ({
		id: nanoid(21),
		recordType: item.recordType,
		recordId: item.recordId,
		fieldName: item.fieldName,
		sourceLocale: sourceLocale(),
		targetLocale,
		sourceHash: item.sourceHash,
		sourceText: item.source,
		translatedText: translated[index],
		provider: 'generaltranslation',
		createdAt: now,
		updatedAt: now
	}));

	try {
		await connection.db
			.insert(schema.recordTranslations)
			.values(rows)
			.onConflictDoNothing({
				target: [
					schema.recordTranslations.recordType,
					schema.recordTranslations.recordId,
					schema.recordTranslations.fieldName,
					schema.recordTranslations.sourceLocale,
					schema.recordTranslations.targetLocale,
					schema.recordTranslations.sourceHash
				]
			});
	} catch (cause) {
		console.warn('Unable to store runtime translations.', cause);
	} finally {
		await connection.sql.end({ timeout: 1 });
	}
}

async function fillMissingTranslations(
	targetLocale: string,
	items: PreparedTranslation[],
	platform?: App.Platform | null
) {
	if (!hasCredentials() || items.length === 0) return;

	const gt = clientFor(targetLocale);
	const timeout = parsePositiveInt(env.GT_TRANSLATION_TIMEOUT_MS, DEFAULT_TIMEOUT_MS);
	const batchSize = parsePositiveInt(env.GT_TRANSLATION_BATCH_SIZE, DEFAULT_BATCH_SIZE);

	for (const batch of batches(items, batchSize)) {
		const entries: TranslationEntry[] = batch.map((item) => ({
			source: item.source,
			metadata: {
				context: item.context || undefined,
				dataFormat: 'STRING',
				maxChars: item.maxChars
			}
		}));

		const results = await gt.translateMany(
			entries,
			{
				targetLocale,
				sourceLocale: sourceLocale(),
				modelProvider: env.GT_MODEL_PROVIDER?.trim() || undefined
			},
			timeout
		);
		const translated = results.map((result) => translatedText(result));
		const successfulItems = batch.filter((_, index) => translated[index]);
		const successfulTranslations = translated.filter((text): text is string => !!text);

		successfulItems.forEach((item, index) => {
			remember(cacheKey(item.sourceHash, targetLocale, item.context), successfulTranslations[index]);
		});
		await upsertStoredTranslations(targetLocale, successfulItems, successfulTranslations, platform);
	}
}

async function fillMissingTranslationsDeduped(
	targetLocale: string,
	items: PreparedTranslation[],
	platform?: App.Platform | null
) {
	const fillItems: PreparedTranslation[] = [];
	const fillKeys: string[] = [];

	for (const item of items) {
		const key = `${targetLocale}\u0000${recordKey(item)}`;
		if (inFlightRuntimeFills.has(key)) continue;
		fillItems.push(item);
		fillKeys.push(key);
	}

	if (fillItems.length === 0) return;

	const task = fillMissingTranslations(targetLocale, fillItems, platform).finally(() => {
		for (const key of fillKeys) inFlightRuntimeFills.delete(key);
	});

	for (const key of fillKeys) inFlightRuntimeFills.set(key, task);
	await task;
}

export async function translateRefs(lang: Lang, refs: TranslationRef[], platform?: App.Platform | null) {
	const targetLocale = targetLocaleFor(lang);
	if (!shouldTranslate(lang, targetLocale)) return;

	const prepared = prepareRefs(refs);
	const uncached = applyCachedTranslations(targetLocale, prepared);
	const missing = await applyStoredTranslations(targetLocale, uncached, platform);

	if (missing.length === 0) return;
	warnMissingTranslations(targetLocale, missing);

	if (runtimeFallbackEnabled()) {
		const fill = fillMissingTranslationsDeduped(targetLocale, missing, platform).catch((cause) => {
			console.warn('General Translation background fill failed; using source text for now.', cause);
		});
		if (platform?.ctx) {
			platform.ctx.waitUntil(fill);
		} else {
			platform?.context?.waitUntil(fill);
		}
	}
}
