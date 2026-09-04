import { createHash } from 'node:crypto';

import { env } from '$env/dynamic/private';

import { createDb, dbSql as sql } from '$lib/server/db';
import type { Lang } from '$lib/ui';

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
const DEFAULT_CACHE_SIZE = 2000;

const cache = new Map<string, string>();
const warnedMissingKeys = new Set<string>();

export const hashSource = (value: string) => createHash('sha256').update(value).digest('hex');

const parsePositiveInt = (value: string | undefined, fallback: number) => {
	const n = Number(value);
	return Number.isFinite(n) && n > 0 ? Math.floor(n) : fallback;
};

const sourceLocale = () => env.TRANSLATION_SOURCE_LOCALE?.trim() || DEFAULT_SOURCE_LOCALE;

const targetLocales = () =>
	(env.TRANSLATION_TARGET_LOCALES?.trim() || DEFAULT_TARGET_LOCALES)
		.split(',')
		.map((locale) => locale.trim())
		.filter(Boolean);

const targetLocaleFor = (lang: Lang) => {
	if (lang === 'es') return sourceLocale();
	return targetLocales()[0] ?? lang;
};

const sameLanguage = (a: string, b: string) =>
	a.toLowerCase().split('-')[0] === b.toLowerCase().split('-')[0];

const cacheKey = (sourceHash: string, targetLocale: string, context = '') =>
	`${sourceLocale()}\u0000${targetLocale}\u0000${context}\u0000${sourceHash}`;

const recordKey = (item: Pick<PreparedTranslation, 'recordType' | 'recordId' | 'fieldName' | 'sourceHash'>) =>
	`${item.recordType}\u0000${item.recordId}\u0000${item.fieldName}\u0000${item.sourceHash}`;

const remember = (key: string, value: string) => {
	const max = parsePositiveInt(env.TRANSLATION_CACHE_SIZE, DEFAULT_CACHE_SIZE);
	if (cache.size >= max) {
		const oldest = cache.keys().next().value;
		if (oldest) cache.delete(oldest);
	}
	cache.set(key, value);
};

const shouldTranslate = (lang: Lang, targetLocale: string) =>
	!sameLanguage(sourceLocale(), targetLocale) && lang !== 'es';

const isTranslatableText = (value: string) => {
	const trimmed = value.trim();
	return trimmed.length > 0 && /\p{L}/u.test(trimmed) && !/^https?:\/\//i.test(trimmed);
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

export async function translateRefs(lang: Lang, refs: TranslationRef[], platform?: App.Platform | null) {
	const targetLocale = targetLocaleFor(lang);
	if (!shouldTranslate(lang, targetLocale)) return;

	const prepared = prepareRefs(refs);
	const uncached = applyCachedTranslations(targetLocale, prepared);
	const missing = await applyStoredTranslations(targetLocale, uncached, platform);

	if (missing.length > 0) warnMissingTranslations(targetLocale, missing);
}
