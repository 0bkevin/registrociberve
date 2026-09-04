import { createHash } from 'node:crypto';

import { sql } from 'drizzle-orm';
import { drizzle } from 'drizzle-orm/postgres-js';
import { nanoid } from 'nanoid';
import postgres from 'postgres';

import * as schema from '../src/lib/server/db/schema';

type TranslationMode = 'store' | 'update-source';
type ProviderName = 'openai' | 'libretranslate' | 'google' | 'deepl';

type TranslationSource = {
	record_type: string;
	record_id: string;
	field_name: string;
	source_text: string;
	context: string;
};

type ExistingTranslation = {
	record_type: string;
	record_id: string;
	field_name: string;
	source_hash: string;
};

type TextToTranslate = {
	id: string;
	source_text: string;
	context: string;
	sources: TranslationSource[];
};

type TranslatedSource = {
	source: TranslationSource;
	translated_text: string;
};

type RequiredTableRow = {
	table_name: string;
	exists: boolean;
};

type TranslationProvider = {
	id: string;
	translateBatch: (items: TextToTranslate[], sourceLocale: string, targetLocale: string) => Promise<(string | null)[]>;
};

type Database = ReturnType<typeof createDatabase>['db'];
type EmptyRows = Record<string, unknown>[];
type QueryTag = <TRows extends Record<string, unknown>[]>(
	strings: TemplateStringsArray,
	...params: unknown[]
) => Promise<TRows>;

const DEFAULT_SOURCE_LOCALE = 'es';
const DEFAULT_TARGET_LOCALES = 'en';
const DEFAULT_PROVIDER: ProviderName = 'openai';
const DEFAULT_OPENAI_MODEL = 'gpt-5.4-mini';
const DEFAULT_BATCH_SIZE = 25;
const DEFAULT_TIMEOUT_MS = 30000;
const DEFAULT_MAX_OUTPUT_TOKENS = 8000;
const SOURCE_TABLES = [
	'incidents',
	'incident_classifications',
	'incident_vectors',
	'incident_severity_assessments',
	'victims',
	'incident_victims',
	'attackers',
	'incident_attackers',
	'incident_chronology_events',
	'incident_impacts',
	'incident_evidence_sources',
	'incident_verifications'
];

const rawArgs = process.argv.slice(2);

const hasFlag = (name: string) => rawArgs.includes(`--${name}`);

const argValue = (name: string) => {
	const inline = rawArgs.find((arg) => arg.startsWith(`--${name}=`));
	if (inline) return inline.slice(name.length + 3);

	const index = rawArgs.indexOf(`--${name}`);
	if (index === -1) return undefined;

	const value = rawArgs[index + 1];
	return value && !value.startsWith('--') ? value : undefined;
};

const requiredEnv = (name: string) => {
	const value = process.env[name]?.trim();
	if (!value) throw new Error(`${name} is required.`);
	return value;
};

const optionalEnv = (name: string) => process.env[name]?.trim() || undefined;

const parseList = (value: string) =>
	value
		.split(',')
		.map((locale) => locale.trim())
		.filter(Boolean);

const parsePositiveInt = (value: string | undefined, fallback: number) => {
	const parsed = Number(value);
	return Number.isFinite(parsed) && parsed > 0 ? Math.floor(parsed) : fallback;
};

const parseMode = (value: string | undefined): TranslationMode => {
	const mode = value ?? 'store';
	if (mode === 'store' || mode === 'update-source') return mode;
	throw new Error(`Unsupported translation mode "${mode}". Use "store" or "update-source".`);
};

const parseProviderName = (value: string | undefined): ProviderName => {
	const provider = value ?? DEFAULT_PROVIDER;
	if (provider === 'openai' || provider === 'libretranslate' || provider === 'google' || provider === 'deepl') {
		return provider;
	}
	throw new Error(`Unsupported translation provider "${provider}". Use "openai", "google", "deepl", or "libretranslate".`);
};

const dryRun = hasFlag('dry-run');
const force = hasFlag('force');
const mode = parseMode(argValue('mode'));
const providerName = parseProviderName(argValue('provider') ?? optionalEnv('TRANSLATION_PROVIDER'));
const sourceLocale = argValue('source') ?? optionalEnv('TRANSLATION_SOURCE_LOCALE') ?? DEFAULT_SOURCE_LOCALE;
const targetLocales = parseList(argValue('targets') ?? optionalEnv('TRANSLATION_TARGET_LOCALES') ?? DEFAULT_TARGET_LOCALES);
const updateTargetLocale = argValue('target') ?? optionalEnv('TRANSLATION_TARGET_LOCALE') ?? DEFAULT_SOURCE_LOCALE;
const updateInputLocale =
	argValue('input-source') ?? argValue('source') ?? optionalEnv('TRANSLATION_INPUT_LOCALE') ?? 'auto';
const batchSize = parsePositiveInt(argValue('batch-size') ?? optionalEnv('TRANSLATION_BATCH_SIZE'), DEFAULT_BATCH_SIZE);
const timeout = parsePositiveInt(argValue('timeout') ?? optionalEnv('TRANSLATION_TIMEOUT_MS'), DEFAULT_TIMEOUT_MS);
const limit = parsePositiveInt(argValue('limit'), 0);
const updateProgressInterval = parsePositiveInt(
	argValue('update-progress') ?? optionalEnv('TRANSLATION_UPDATE_PROGRESS_INTERVAL'),
	100
);
const dbBatchSize = parsePositiveInt(argValue('db-batch-size') ?? optionalEnv('TRANSLATION_DB_BATCH_SIZE'), 1000);

const hashSource = (value: string) => createHash('sha256').update(value).digest('hex');

const currentFieldKey = (item: Pick<TranslationSource, 'record_type' | 'record_id' | 'field_name'>) =>
	`${item.record_type}\u0000${item.record_id}\u0000${item.field_name}`;
const currentFieldHashKey = (
	item: Pick<TranslationSource, 'record_type' | 'record_id' | 'field_name' | 'source_text'>
) => `${currentFieldKey(item)}\u0000${hashSource(item.source_text)}`;

const sameLanguage = (a: string, b: string) =>
	a.toLowerCase().split('-')[0] === b.toLowerCase().split('-')[0];

const languageBase = (locale: string) => locale.toLowerCase().split('-')[0];

const isAutoLocale = (locale: string) => locale.toLowerCase() === 'auto';

const decodeHtmlEntities = (value: string) =>
	value.replace(/&(#x?[0-9a-f]+|amp|lt|gt|quot|apos|#39);/gi, (match, entity: string) => {
		const normalized = entity.toLowerCase();
		if (normalized === 'amp') return '&';
		if (normalized === 'lt') return '<';
		if (normalized === 'gt') return '>';
		if (normalized === 'quot') return '"';
		if (normalized === 'apos' || normalized === '#39') return "'";
		if (normalized.startsWith('#x')) return String.fromCodePoint(Number.parseInt(normalized.slice(2), 16));
		if (normalized.startsWith('#')) return String.fromCodePoint(Number.parseInt(normalized.slice(1), 10));
		return match;
	});

const isTranslatableText = (value: string) => {
	const trimmed = value.trim();
	return trimmed.length > 0 && /\p{L}/u.test(trimmed) && !/^https?:\/\//i.test(trimmed);
};

const batches = <T>(items: T[], size: number) => {
	const grouped: T[][] = [];
	for (let i = 0; i < items.length; i += size) grouped.push(items.slice(i, i + size));
	return grouped;
};

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

const elapsedSeconds = (startedAt: number) => Math.round((Date.now() - startedAt) / 1000);

const databaseTargetSummary = (databaseUrl: string) => {
	try {
		const url = new URL(databaseUrl);
		return `${url.username || '(no user)'}@${url.host}/${url.pathname.slice(1) || '(no database)'}${
			url.searchParams.get('sslmode') ? `?sslmode=${url.searchParams.get('sslmode')}` : ''
		}`;
	} catch {
		return '(unparseable DATABASE_URL)';
	}
};

function createDatabase(databaseUrl: string) {
	const client = postgres(databaseUrl, { max: 1 });
	return { client, db: drizzle(client, { schema }) };
}

const createQuery =
	(db: Database): QueryTag =>
	<TRows extends Record<string, unknown>[]>(strings: TemplateStringsArray, ...params: unknown[]) =>
		db.execute<TRows[number]>(sql(strings, ...params)) as unknown as Promise<TRows>;

async function assertRequiredTables(query: QueryTag) {
	const requiredTables = mode === 'store' ? [...SOURCE_TABLES, 'record_translations'] : SOURCE_TABLES;
	const rows = await query<RequiredTableRow[]>`
		SELECT table_name, to_regclass('public.' || table_name) IS NOT NULL AS exists
		FROM jsonb_array_elements_text(${JSON.stringify(requiredTables)}::jsonb) AS table_name
	`;
	const missing = rows.filter((row) => !row.exists).map((row) => row.table_name);
	if (missing.length === 0) return;

	throw new Error(
		`DATABASE_URL does not point to a migrated Registro Ciber database. Missing tables: ${missing.join(', ')}. ` +
			'Check DATABASE_URL or run migrations on the target database.'
	);
}

const fetchWithTimeout = async (url: string, init: RequestInit) => {
	const controller = new AbortController();
	const timeoutId = setTimeout(() => controller.abort(), timeout);

	try {
		return await fetch(url, { ...init, signal: controller.signal });
	} finally {
		clearTimeout(timeoutId);
	}
};

const parseJsonOutput = (value: string) => {
	const trimmed = value.trim();
	const fenced = /^```(?:json)?\s*([\s\S]*?)\s*```$/i.exec(trimmed);
	return JSON.parse(fenced ? fenced[1] : trimmed) as unknown;
};

const extractResponseText = (body: unknown) => {
	if (!body || typeof body !== 'object') return null;
	const outputText = (body as { output_text?: unknown }).output_text;
	if (typeof outputText === 'string') return outputText;

	const output = (body as { output?: unknown }).output;
	if (!Array.isArray(output)) return null;

	const parts: string[] = [];
	for (const item of output) {
		const content = item && typeof item === 'object' ? (item as { content?: unknown }).content : null;
		if (!Array.isArray(content)) continue;
		for (const part of content) {
			if (part && typeof part === 'object' && typeof (part as { text?: unknown }).text === 'string') {
				parts.push((part as { text: string }).text);
			}
		}
	}

	return parts.length > 0 ? parts.join('\n') : null;
};

const createOpenAiProvider = (): TranslationProvider => {
	const apiKey = requiredEnv('OPENAI_API_KEY');
	const model = optionalEnv('OPENAI_TRANSLATION_MODEL') ?? DEFAULT_OPENAI_MODEL;
	const maxOutputTokens = parsePositiveInt(optionalEnv('OPENAI_TRANSLATION_MAX_OUTPUT_TOKENS'), DEFAULT_MAX_OUTPUT_TOKENS);
	const reasoningEffort = optionalEnv('OPENAI_TRANSLATION_REASONING_EFFORT');

	return {
		id: `openai:${model}`,
		async translateBatch(items, sourceLocaleForBatch, targetLocale) {
			const payload: Record<string, unknown> = {
				model,
				store: false,
				instructions: [
					'Translate each item for a public cybersecurity incident registry.',
					'Preserve names, URLs, domains, CVE IDs, hashes, product names, quoted strings, and numbers.',
					'Keep the meaning factual and concise. Do not add facts or commentary.',
					'Return only the requested JSON shape.'
				].join(' '),
				input: JSON.stringify({
					source_locale: sourceLocaleForBatch,
					target_locale: targetLocale,
					items: items.map((item) => ({
						id: item.id,
						context: item.context,
						text: item.source_text
					}))
				}),
				max_output_tokens: maxOutputTokens,
				text: {
					format: {
						type: 'json_schema',
						name: 'translation_batch',
						strict: true,
						schema: {
							type: 'object',
							additionalProperties: false,
							properties: {
								translations: {
									type: 'array',
									items: {
										type: 'object',
										additionalProperties: false,
										properties: {
											id: { type: 'string' },
											text: { type: 'string' }
										},
										required: ['id', 'text']
									}
								}
							},
							required: ['translations']
						}
					}
				}
			};

			if (reasoningEffort) payload.reasoning = { effort: reasoningEffort };

			const response = await fetchWithTimeout('https://api.openai.com/v1/responses', {
				method: 'POST',
				headers: {
					Authorization: `Bearer ${apiKey}`,
					'Content-Type': 'application/json'
				},
				body: JSON.stringify(payload)
			});

			if (!response.ok) {
				const message = await response.text();
				throw new Error(`OpenAI translation failed (${response.status}): ${message.slice(0, 1000)}`);
			}

			const body = await response.json();
			const output = extractResponseText(body);
			if (!output) throw new Error('OpenAI translation response did not include output text.');

			const parsed = parseJsonOutput(output);
			const translations = parsed && typeof parsed === 'object'
				? (parsed as { translations?: unknown }).translations
				: null;
			if (!Array.isArray(translations)) throw new Error('OpenAI translation response did not match schema.');

			const byId = new Map<string, string>();
			for (const translation of translations) {
				if (!translation || typeof translation !== 'object') continue;
				const id = (translation as { id?: unknown }).id;
				const text = (translation as { text?: unknown }).text;
				if (typeof id === 'string' && typeof text === 'string') byId.set(id, text.trim());
			}

			return items.map((item) => byId.get(item.id) || null);
		}
	};
};

const createLibreTranslateProvider = (): TranslationProvider => {
	const baseUrl = requiredEnv('LIBRETRANSLATE_URL').replace(/\/+$/, '');
	const apiKey = optionalEnv('LIBRETRANSLATE_API_KEY');

	return {
		id: 'libretranslate',
		async translateBatch(items, sourceLocaleForBatch, targetLocale) {
			const translations: (string | null)[] = [];
			for (const item of items) {
				const body: Record<string, unknown> = {
					q: item.source_text,
					source: isAutoLocale(sourceLocaleForBatch) ? 'auto' : languageBase(sourceLocaleForBatch),
					target: languageBase(targetLocale),
					format: 'text'
				};
				if (apiKey) body.api_key = apiKey;

				const response = await fetchWithTimeout(`${baseUrl}/translate`, {
					method: 'POST',
					headers: { 'Content-Type': 'application/json' },
					body: JSON.stringify(body)
				});

				if (!response.ok) {
					const message = await response.text();
					console.warn(`LibreTranslate failed (${response.status}) for ${item.id}:`, message.slice(0, 300));
					translations.push(null);
					continue;
				}

				const data = await response.json();
				const translated = data && typeof data === 'object'
					? (data as { translatedText?: unknown }).translatedText
					: null;
				translations.push(typeof translated === 'string' ? translated.trim() : null);
			}

			return translations;
		}
	};
};

const createGoogleProvider = (): TranslationProvider => {
	const apiKey = requiredEnv('GOOGLE_TRANSLATE_API_KEY');
	const endpoint = optionalEnv('GOOGLE_TRANSLATE_URL') ?? 'https://translation.googleapis.com/language/translate/v2';
	const model = optionalEnv('GOOGLE_TRANSLATE_MODEL');

	return {
		id: model ? `google:${model}` : 'google',
		async translateBatch(items, sourceLocaleForBatch, targetLocale) {
			const url = new URL(endpoint);
			url.searchParams.set('key', apiKey);
			const body: Record<string, unknown> = {
				q: items.map((item) => item.source_text),
				target: languageBase(targetLocale),
				format: 'text'
			};
			if (!isAutoLocale(sourceLocaleForBatch)) body.source = languageBase(sourceLocaleForBatch);
			if (model) body.model = model;

			const response = await fetchWithTimeout(url.toString(), {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify(body)
			});

			if (!response.ok) {
				const message = await response.text();
				throw new Error(`Google translation failed (${response.status}): ${message.slice(0, 1000)}`);
			}

			const data = await response.json();
			const translations = data && typeof data === 'object'
				? (data as { data?: { translations?: unknown } }).data?.translations
				: null;
			if (!Array.isArray(translations)) throw new Error('Google translation response did not include translations.');

			return items.map((_, index) => {
				const item = translations[index];
				const text = item && typeof item === 'object'
					? (item as { translatedText?: unknown }).translatedText
					: null;
				return typeof text === 'string' ? decodeHtmlEntities(text).trim() : null;
			});
		}
	};
};

const deeplTargetLanguage = (locale: string) => {
	const normalized = locale.toUpperCase().replace(/_/g, '-');
	if (normalized === 'EN') return optionalEnv('DEEPL_DEFAULT_EN_TARGET') ?? 'EN-US';
	return normalized;
};

const deeplSourceLanguage = (locale: string) =>
	isAutoLocale(locale) ? undefined : languageBase(locale).toUpperCase();

const createDeepLProvider = (): TranslationProvider => {
	const apiKey = requiredEnv('DEEPL_API_KEY');
	const baseUrl = (optionalEnv('DEEPL_API_URL') ?? 'https://api-free.deepl.com').replace(/\/+$/, '');
	const modelType = optionalEnv('DEEPL_MODEL_TYPE');

	return {
		id: modelType ? `deepl:${modelType}` : 'deepl',
		async translateBatch(items, sourceLocaleForBatch, targetLocale) {
			const sourceLang = deeplSourceLanguage(sourceLocaleForBatch);
			const body: Record<string, unknown> = {
				text: items.map((item) => item.source_text),
				target_lang: deeplTargetLanguage(targetLocale),
				context: [...new Set(items.map((item) => item.context).filter(Boolean))].join('\n')
			};
			if (sourceLang) body.source_lang = sourceLang;
			if (modelType) body.model_type = modelType;

			const response = await fetchWithTimeout(`${baseUrl}/v2/translate`, {
				method: 'POST',
				headers: {
					Authorization: `DeepL-Auth-Key ${apiKey}`,
					'Content-Type': 'application/json'
				},
				body: JSON.stringify(body)
			});

			if (!response.ok) {
				const message = await response.text();
				throw new Error(`DeepL translation failed (${response.status}): ${message.slice(0, 1000)}`);
			}

			const data = await response.json();
			const translations = data && typeof data === 'object'
				? (data as { translations?: unknown }).translations
				: null;
			if (!Array.isArray(translations)) throw new Error('DeepL translation response did not include translations.');

			return items.map((_, index) => {
				const item = translations[index];
				const text = item && typeof item === 'object' ? (item as { text?: unknown }).text : null;
				return typeof text === 'string' ? text.trim() : null;
			});
		}
	};
};

const createProvider = () => {
	if (providerName === 'openai') return createOpenAiProvider();
	if (providerName === 'google') return createGoogleProvider();
	if (providerName === 'deepl') return createDeepLProvider();
	return createLibreTranslateProvider();
};

async function loadSources(query: QueryTag, includeDerivedTerms: boolean) {
	const sourceQueries: Promise<TranslationSource[]>[] = [
		query<TranslationSource[]>`
			SELECT 'incident' AS record_type, id::text AS record_id, 'title' AS field_name, title AS source_text, 'Incident title' AS context
			FROM incidents
			WHERE title IS NOT NULL AND title <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident' AS record_type, id::text AS record_id, 'description' AS field_name, description AS source_text, 'Incident description' AS context
			FROM incidents
			WHERE description IS NOT NULL AND description <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_classification' AS record_type, id::text AS record_id, 'rationale' AS field_name, rationale AS source_text, 'Incident classification rationale' AS context
			FROM incident_classifications
			WHERE rationale IS NOT NULL AND rationale <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_vector' AS record_type, id::text AS record_id, 'vector_detail' AS field_name, vector_detail AS source_text, 'Incident initial access vector detail' AS context
			FROM incident_vectors
			WHERE vector_detail IS NOT NULL AND vector_detail <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_severity_assessment' AS record_type, incident_id::text AS record_id, 'rationale' AS field_name, rationale AS source_text, 'Incident severity assessment rationale' AS context
			FROM incident_severity_assessments
			WHERE rationale IS NOT NULL AND rationale <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'victim' AS record_type, id::text AS record_id, 'industry' AS field_name, industry AS source_text, 'Affected organization industry' AS context
			FROM victims
			WHERE industry IS NOT NULL AND industry <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_victim' AS record_type, (incident_id::text || ':' || victim_id::text) AS record_id, 'industry' AS field_name, industry AS source_text, 'Affected organization industry' AS context
			FROM incident_victims
			WHERE victim_id IS NOT NULL AND industry IS NOT NULL AND industry <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'attacker' AS record_type, id::text AS record_id, 'profile_summary' AS field_name, profile_summary AS source_text, 'Threat actor profile summary' AS context
			FROM attackers
			WHERE profile_summary IS NOT NULL AND profile_summary <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'attacker' AS record_type, id::text AS record_id, 'known_attack_vectors[' || (ord - 1)::text || ']' AS field_name, value AS source_text, 'Threat actor known attack vector' AS context
			FROM attackers, jsonb_array_elements_text(CASE WHEN jsonb_typeof(known_attack_vectors) = 'array' THEN known_attack_vectors ELSE '[]'::jsonb END) WITH ORDINALITY AS item(value, ord)
			WHERE value <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_attacker' AS record_type, (incident_id::text || ':' || attacker_id::text) AS record_id, 'observed_summary' AS field_name, observed_summary AS source_text, 'Threat actor incident summary' AS context
			FROM incident_attackers
			WHERE attacker_id IS NOT NULL AND observed_summary IS NOT NULL AND observed_summary <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_chronology_event' AS record_type, id::text AS record_id, 'description' AS field_name, description AS source_text, 'Incident timeline event description' AS context
			FROM incident_chronology_events
			WHERE description IS NOT NULL AND description <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_impact' AS record_type, incident_id::text AS record_id, 'impact_description' AS field_name, impact_description AS source_text, 'Incident impact summary' AS context
			FROM incident_impacts
			WHERE impact_description IS NOT NULL AND impact_description <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_impact' AS record_type, incident_id::text AS record_id, 'affected_system_types[' || (ord - 1)::text || ']' AS field_name, value AS source_text, 'Affected system type' AS context
			FROM incident_impacts, jsonb_array_elements_text(CASE WHEN jsonb_typeof(affected_system_types) = 'array' THEN affected_system_types ELSE '[]'::jsonb END) WITH ORDINALITY AS item(value, ord)
			WHERE value <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_impact' AS record_type, incident_id::text AS record_id, 'exposed_data_types[' || (ord - 1)::text || ']' AS field_name, value AS source_text, 'Compromised information type' AS context
			FROM incident_impacts, jsonb_array_elements_text(CASE WHEN jsonb_typeof(exposed_data_types) = 'array' THEN exposed_data_types ELSE '[]'::jsonb END) WITH ORDINALITY AS item(value, ord)
			WHERE value <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_impact' AS record_type, incident_id::text AS record_id, 'exposed_file_types[' || (ord - 1)::text || ']' AS field_name, value AS source_text, 'Exposed data format' AS context
			FROM incident_impacts, jsonb_array_elements_text(CASE WHEN jsonb_typeof(exposed_file_types) = 'array' THEN exposed_file_types ELSE '[]'::jsonb END) WITH ORDINALITY AS item(value, ord)
			WHERE value <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_evidence_source' AS record_type, id::text AS record_id, 'title' AS field_name, title AS source_text, 'Incident evidence source title' AS context
			FROM incident_evidence_sources
			WHERE title IS NOT NULL AND title <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_evidence_source' AS record_type, id::text AS record_id, 'supported_claims[' || (ord - 1)::text || ']' AS field_name, value AS source_text, 'Evidence supported claim' AS context
			FROM incident_evidence_sources, jsonb_array_elements_text(CASE WHEN jsonb_typeof(supported_claims) = 'array' THEN supported_claims ELSE '[]'::jsonb END) WITH ORDINALITY AS item(value, ord)
			WHERE value <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_evidence_source' AS record_type, id::text AS record_id, 'uncertainty_explanation' AS field_name, uncertainty_explanation AS source_text, 'Evidence uncertainty explanation' AS context
			FROM incident_evidence_sources
			WHERE uncertainty_explanation IS NOT NULL AND uncertainty_explanation <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_evidence_source' AS record_type, id::text AS record_id, 'relevance_explanation' AS field_name, relevance_explanation AS source_text, 'Evidence relevance explanation' AS context
			FROM incident_evidence_sources
			WHERE relevance_explanation IS NOT NULL AND relevance_explanation <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_verification' AS record_type, incident_id::text AS record_id, 'missing_evidence_items[' || (ord - 1)::text || ']' AS field_name, value AS source_text, 'Missing evidence note' AS context
			FROM incident_verifications, jsonb_array_elements_text(CASE WHEN jsonb_typeof(missing_evidence_items) = 'array' THEN missing_evidence_items ELSE '[]'::jsonb END) WITH ORDINALITY AS item(value, ord)
			WHERE value <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_verification' AS record_type, incident_id::text AS record_id, 'conflicting_evidence_items[' || (ord - 1)::text || ']' AS field_name, value AS source_text, 'Evidence ambiguity or conflict note' AS context
			FROM incident_verifications, jsonb_array_elements_text(CASE WHEN jsonb_typeof(conflicting_evidence_items) = 'array' THEN conflicting_evidence_items ELSE '[]'::jsonb END) WITH ORDINALITY AS item(value, ord)
			WHERE value <> ''
		`,
		query<TranslationSource[]>`
			SELECT 'incident_verification' AS record_type, incident_id::text AS record_id, 'analyst_notes[' || (ord - 1)::text || ']' AS field_name, value AS source_text, 'Incident verification analyst note' AS context
			FROM incident_verifications, jsonb_array_elements_text(CASE WHEN jsonb_typeof(analyst_notes) = 'array' THEN analyst_notes ELSE '[]'::jsonb END) WITH ORDINALITY AS item(value, ord)
			WHERE value <> ''
		`
	];

	if (includeDerivedTerms) {
		sourceQueries.push(query<TranslationSource[]>`
			SELECT 'term' AS record_type, 'exposed_data_types' AS record_id, encode(sha256(convert_to(value, 'UTF8')), 'hex') AS field_name, value AS source_text, 'Exposed data type statistics label' AS context
			FROM (
				SELECT DISTINCT value
				FROM incident_impacts, jsonb_array_elements_text(CASE WHEN jsonb_typeof(exposed_data_types) = 'array' THEN exposed_data_types ELSE '[]'::jsonb END) AS value
				WHERE value <> ''
			) values
		`);
	}

	const rows = await Promise.all(sourceQueries);
	const deduped = new Map<string, TranslationSource>();
	for (const row of rows.flat()) {
		const source = row.source_text.trim();
		if (!isTranslatableText(source)) continue;
		deduped.set(currentFieldKey(row), { ...row, source_text: source });
	}

	const values = [...deduped.values()];
	return limit > 0 ? values.slice(0, limit) : values;
}

async function loadExisting(query: QueryTag, targetLocale: string) {
	const rows = await query<ExistingTranslation[]>`
		SELECT record_type, record_id, field_name, source_hash
		FROM record_translations
		WHERE source_locale = ${sourceLocale}
			AND target_locale = ${targetLocale}
	`;
	return new Set(rows.map((row) => `${currentFieldKey(row)}\u0000${row.source_hash}`));
}

async function upsertTranslations(
	db: Database,
	targetLocale: string,
	sources: TranslationSource[],
	translations: string[],
	providerId: string
) {
	const now = new Date();
	const rows = sources.map((source, index) => ({
		id: nanoid(21),
		recordType: source.record_type,
		recordId: source.record_id,
		fieldName: source.field_name,
		sourceLocale,
		targetLocale,
		sourceHash: hashSource(source.source_text),
		sourceText: source.source_text,
		translatedText: translations[index],
		provider: providerId,
		createdAt: now,
		updatedAt: now
	}));

	let saved = 0;
	for (const [index, batch] of batches(rows, dbBatchSize).entries()) {
		await db
			.insert(schema.recordTranslations)
			.values(batch)
			.onConflictDoUpdate({
				target: [
					schema.recordTranslations.recordType,
					schema.recordTranslations.recordId,
					schema.recordTranslations.fieldName,
					schema.recordTranslations.sourceLocale,
					schema.recordTranslations.targetLocale,
					schema.recordTranslations.sourceHash
				],
				set: {
					sourceText: sql.raw('excluded.source_text'),
					translatedText: sql.raw('excluded.translated_text'),
					provider: sql.raw('excluded.provider'),
					updatedAt: sql`now()`
				},
				setWhere: sql`${schema.recordTranslations.sourceText} IS DISTINCT FROM ${sql.raw('excluded.source_text')}
					OR ${schema.recordTranslations.translatedText} IS DISTINCT FROM ${sql.raw('excluded.translated_text')}
					OR ${schema.recordTranslations.provider} IS DISTINCT FROM ${sql.raw('excluded.provider')}`
			});

		saved += batch.length;
		console.log(
			`[${targetLocale}] saved translation rows ${saved}/${rows.length} (DB batch ${index + 1}/${Math.ceil(rows.length / dbBatchSize)}).`
		);
	}
}

const uniqueSources = (sources: TranslationSource[]) => {
	const unique = new Map<string, TextToTranslate>();
	for (const source of sources) {
		const key = `${source.context}\u0000${source.source_text}`;
		const existing = unique.get(key);
		if (existing) {
			existing.sources.push(source);
			continue;
		}

		unique.set(key, {
			id: `item_${unique.size + 1}`,
			source_text: source.source_text,
			context: source.context,
			sources: [source]
		});
	}
	return [...unique.values()];
};

async function translateSources(
	provider: TranslationProvider,
	providerSourceLocale: string,
	targetLocale: string,
	sources: TranslationSource[]
) {
	const uniqueItems = uniqueSources(sources);
	const translatedSources: TranslatedSource[] = [];
	let translatedUnique = 0;
	let failed = 0;

	for (const [index, batch] of batches(uniqueItems, batchSize).entries()) {
		const results = await provider.translateBatch(batch, providerSourceLocale, targetLocale);

		results.forEach((text, resultIndex) => {
			if (!text) {
				failed += batch[resultIndex].sources.length;
				console.warn('Translation failed:', batch[resultIndex]);
				return;
			}

			translatedUnique += 1;
			for (const source of batch[resultIndex].sources) {
				translatedSources.push({ source, translated_text: text });
			}
		});

		console.log(
			`[${targetLocale}] batch ${index + 1}/${Math.ceil(uniqueItems.length / batchSize)}: ${translatedSources.length} fields ready`
		);
	}

	console.log(`[${targetLocale}] translated ${translatedUnique} unique strings for ${translatedSources.length} fields.`);
	return { translatedSources, failed };
}

const arrayIndex = (fieldName: string, baseName: string) => {
	const match = new RegExp(`^${baseName}\\[(\\d+)\\]$`).exec(fieldName);
	if (!match) return null;
	const index = Number(match[1]);
	return Number.isInteger(index) && index >= 0 ? index : null;
};

async function updateSourceText(query: QueryTag, source: TranslationSource, translatedText: string) {
	const translated = translatedText.trim();
	if (!translated || translated === source.source_text) return 'unchanged' as const;

	if (source.record_type === 'incident' && source.field_name === 'title') {
		await query<EmptyRows>`UPDATE incidents SET title = ${translated}, updated_at = now() WHERE id = ${source.record_id}`;
		return 'updated' as const;
	}
	if (source.record_type === 'incident' && source.field_name === 'description') {
		await query<EmptyRows>`UPDATE incidents SET description = ${translated}, updated_at = now() WHERE id = ${source.record_id}`;
		return 'updated' as const;
	}
	if (source.record_type === 'incident_classification' && source.field_name === 'rationale') {
		await query<EmptyRows>`UPDATE incident_classifications SET rationale = ${translated}, updated_at = now() WHERE id = ${source.record_id}`;
		return 'updated' as const;
	}
	if (source.record_type === 'incident_vector' && source.field_name === 'vector_detail') {
		await query<EmptyRows>`UPDATE incident_vectors SET vector_detail = ${translated}, updated_at = now() WHERE id = ${source.record_id}`;
		return 'updated' as const;
	}
	if (source.record_type === 'incident_severity_assessment' && source.field_name === 'rationale') {
		await query<EmptyRows>`UPDATE incident_severity_assessments SET rationale = ${translated}, updated_at = now() WHERE incident_id = ${source.record_id}`;
		return 'updated' as const;
	}
	if (source.record_type === 'victim' && source.field_name === 'industry') {
		await query<EmptyRows>`UPDATE victims SET industry = ${translated}, updated_at = now() WHERE id = ${source.record_id}`;
		return 'updated' as const;
	}
	if (source.record_type === 'incident_victim' && source.field_name === 'industry') {
		const [incidentId, victimId] = source.record_id.split(':');
		if (!incidentId || !victimId) return 'skipped' as const;
		await query<EmptyRows>`UPDATE incident_victims SET industry = ${translated}, updated_at = now() WHERE incident_id = ${incidentId} AND victim_id = ${victimId}`;
		return 'updated' as const;
	}
	if (source.record_type === 'attacker' && source.field_name === 'profile_summary') {
		await query<EmptyRows>`UPDATE attackers SET profile_summary = ${translated}, updated_at = now() WHERE id = ${source.record_id}`;
		return 'updated' as const;
	}

	const attackVectorIndex = arrayIndex(source.field_name, 'known_attack_vectors');
	if (source.record_type === 'attacker' && attackVectorIndex !== null) {
		await query<EmptyRows>`
			UPDATE attackers
			SET known_attack_vectors = jsonb_set(
					CASE WHEN jsonb_typeof(known_attack_vectors) = 'array' THEN known_attack_vectors ELSE '[]'::jsonb END,
					ARRAY[${String(attackVectorIndex)}]::text[],
					to_jsonb(${translated}::text),
					false
				),
				updated_at = now()
			WHERE id = ${source.record_id}
		`;
		return 'updated' as const;
	}

	if (source.record_type === 'incident_attacker' && source.field_name === 'observed_summary') {
		const [incidentId, attackerId] = source.record_id.split(':');
		if (!incidentId || !attackerId) return 'skipped' as const;
		await query<EmptyRows>`UPDATE incident_attackers SET observed_summary = ${translated}, updated_at = now() WHERE incident_id = ${incidentId} AND attacker_id = ${attackerId}`;
		return 'updated' as const;
	}
	if (source.record_type === 'incident_chronology_event' && source.field_name === 'description') {
		await query<EmptyRows>`UPDATE incident_chronology_events SET description = ${translated}, updated_at = now() WHERE id = ${source.record_id}`;
		return 'updated' as const;
	}
	if (source.record_type === 'incident_impact' && source.field_name === 'impact_description') {
		await query<EmptyRows>`UPDATE incident_impacts SET impact_description = ${translated}, updated_at = now() WHERE incident_id = ${source.record_id}`;
		return 'updated' as const;
	}

	const affectedSystemIndex = arrayIndex(source.field_name, 'affected_system_types');
	if (source.record_type === 'incident_impact' && affectedSystemIndex !== null) {
		await query<EmptyRows>`
			UPDATE incident_impacts
			SET affected_system_types = jsonb_set(
					CASE WHEN jsonb_typeof(affected_system_types) = 'array' THEN affected_system_types ELSE '[]'::jsonb END,
					ARRAY[${String(affectedSystemIndex)}]::text[],
					to_jsonb(${translated}::text),
					false
				),
				updated_at = now()
			WHERE incident_id = ${source.record_id}
		`;
		return 'updated' as const;
	}

	const exposedDataIndex = arrayIndex(source.field_name, 'exposed_data_types');
	if (source.record_type === 'incident_impact' && exposedDataIndex !== null) {
		await query<EmptyRows>`
			UPDATE incident_impacts
			SET exposed_data_types = jsonb_set(
					CASE WHEN jsonb_typeof(exposed_data_types) = 'array' THEN exposed_data_types ELSE '[]'::jsonb END,
					ARRAY[${String(exposedDataIndex)}]::text[],
					to_jsonb(${translated}::text),
					false
				),
				updated_at = now()
			WHERE incident_id = ${source.record_id}
		`;
		return 'updated' as const;
	}

	const exposedFileIndex = arrayIndex(source.field_name, 'exposed_file_types');
	if (source.record_type === 'incident_impact' && exposedFileIndex !== null) {
		await query<EmptyRows>`
			UPDATE incident_impacts
			SET exposed_file_types = jsonb_set(
					CASE WHEN jsonb_typeof(exposed_file_types) = 'array' THEN exposed_file_types ELSE '[]'::jsonb END,
					ARRAY[${String(exposedFileIndex)}]::text[],
					to_jsonb(${translated}::text),
					false
				),
				updated_at = now()
			WHERE incident_id = ${source.record_id}
		`;
		return 'updated' as const;
	}

	if (source.record_type === 'incident_evidence_source' && source.field_name === 'title') {
		await query<EmptyRows>`UPDATE incident_evidence_sources SET title = ${translated}, updated_at = now() WHERE id = ${source.record_id}`;
		return 'updated' as const;
	}
	if (source.record_type === 'incident_evidence_source' && source.field_name === 'uncertainty_explanation') {
		await query<EmptyRows>`UPDATE incident_evidence_sources SET uncertainty_explanation = ${translated}, updated_at = now() WHERE id = ${source.record_id}`;
		return 'updated' as const;
	}
	if (source.record_type === 'incident_evidence_source' && source.field_name === 'relevance_explanation') {
		await query<EmptyRows>`UPDATE incident_evidence_sources SET relevance_explanation = ${translated}, updated_at = now() WHERE id = ${source.record_id}`;
		return 'updated' as const;
	}

	const supportedClaimIndex = arrayIndex(source.field_name, 'supported_claims');
	if (source.record_type === 'incident_evidence_source' && supportedClaimIndex !== null) {
		await query<EmptyRows>`
			UPDATE incident_evidence_sources
			SET supported_claims = jsonb_set(
					CASE WHEN jsonb_typeof(supported_claims) = 'array' THEN supported_claims ELSE '[]'::jsonb END,
					ARRAY[${String(supportedClaimIndex)}]::text[],
					to_jsonb(${translated}::text),
					false
				),
				updated_at = now()
			WHERE id = ${source.record_id}
		`;
		return 'updated' as const;
	}

	const missingEvidenceIndex = arrayIndex(source.field_name, 'missing_evidence_items');
	if (source.record_type === 'incident_verification' && missingEvidenceIndex !== null) {
		await query<EmptyRows>`
			UPDATE incident_verifications
			SET missing_evidence_items = jsonb_set(
					CASE WHEN jsonb_typeof(missing_evidence_items) = 'array' THEN missing_evidence_items ELSE '[]'::jsonb END,
					ARRAY[${String(missingEvidenceIndex)}]::text[],
					to_jsonb(${translated}::text),
					false
				),
				updated_at = now()
			WHERE incident_id = ${source.record_id}
		`;
		return 'updated' as const;
	}

	const conflictingEvidenceIndex = arrayIndex(source.field_name, 'conflicting_evidence_items');
	if (source.record_type === 'incident_verification' && conflictingEvidenceIndex !== null) {
		await query<EmptyRows>`
			UPDATE incident_verifications
			SET conflicting_evidence_items = jsonb_set(
					CASE WHEN jsonb_typeof(conflicting_evidence_items) = 'array' THEN conflicting_evidence_items ELSE '[]'::jsonb END,
					ARRAY[${String(conflictingEvidenceIndex)}]::text[],
					to_jsonb(${translated}::text),
					false
				),
				updated_at = now()
			WHERE incident_id = ${source.record_id}
		`;
		return 'updated' as const;
	}

	const analystNoteIndex = arrayIndex(source.field_name, 'analyst_notes');
	if (source.record_type === 'incident_verification' && analystNoteIndex !== null) {
		await query<EmptyRows>`
			UPDATE incident_verifications
			SET analyst_notes = jsonb_set(
					CASE WHEN jsonb_typeof(analyst_notes) = 'array' THEN analyst_notes ELSE '[]'::jsonb END,
					ARRAY[${String(analystNoteIndex)}]::text[],
					to_jsonb(${translated}::text),
					false
				),
				updated_at = now()
			WHERE incident_id = ${source.record_id}
		`;
		return 'updated' as const;
	}

	return 'skipped' as const;
}

async function storeTranslations(db: Database, query: QueryTag, sources: TranslationSource[]) {
	console.log(`Using ${providerName} provider to store translations from ${sourceLocale}.`);
	const provider = dryRun ? null : createProvider();

	for (const targetLocale of targetLocales) {
		if (sameLanguage(sourceLocale, targetLocale)) {
			console.log(`[${targetLocale}] skipped because it matches source locale ${sourceLocale}.`);
			continue;
		}

		const existing = await loadExisting(query, targetLocale);
		const missing = force
			? sources
			: sources.filter((source) => !existing.has(currentFieldHashKey(source)));
		const uniqueMissing = new Set(missing.map((source) => `${source.context}\u0000${source.source_text}`));

		console.log(
			`[${targetLocale}] ${missing.length} missing or stale fields (${uniqueMissing.size} unique strings)${force ? ' (--force)' : ''}.`
		);
		if (dryRun || missing.length === 0 || !provider) continue;

		const result = await translateSources(provider, sourceLocale, targetLocale, missing);
		if (result.translatedSources.length > 0) {
			await upsertTranslations(
				db,
				targetLocale,
				result.translatedSources.map((item) => item.source),
				result.translatedSources.map((item) => item.translated_text),
				provider.id
			);
		}

		console.log(`[${targetLocale}] saved ${result.translatedSources.length}; failed ${result.failed}.`);
	}
}

async function updateSourceFields(query: QueryTag, sources: TranslationSource[]) {
	console.log(
		`Using ${providerName} provider to update source fields from ${updateInputLocale} to ${updateTargetLocale}.`
	);

	if (!isAutoLocale(updateInputLocale) && sameLanguage(updateInputLocale, updateTargetLocale)) {
		console.log(`[${updateTargetLocale}] skipped because input source matches target locale.`);
		return;
	}

	if (dryRun) {
		console.log(`[${updateTargetLocale}] would translate and update ${sources.length} fields.`);
		return;
	}

	const provider = createProvider();
	const uniqueItems = uniqueSources(sources);
	const uniqueBatches = batches(uniqueItems, batchSize);
	const startedAt = Date.now();
	let updated = 0;
	let unchanged = 0;
	let skipped = 0;
	let failed = 0;
	let translatedUnique = 0;
	let processedFields = 0;

	const logProgress = (forceLog = false) => {
		const done = processedFields + failed;
		if (!forceLog && done % updateProgressInterval !== 0) return;
		console.log(
			`[${updateTargetLocale}] update progress ${done}/${sources.length} fields: updated ${updated}; unchanged ${unchanged}; skipped ${skipped}; failed ${failed}; elapsed ${elapsedSeconds(startedAt)}s.`
		);
	};

	for (const [batchIndex, batch] of uniqueBatches.entries()) {
		console.log(
			`[${updateTargetLocale}] translate/update batch ${batchIndex + 1}/${uniqueBatches.length}: ${batch.length} unique strings.`
		);
		const results = await provider.translateBatch(batch, updateInputLocale, updateTargetLocale);

		for (const [resultIndex, text] of results.entries()) {
			const item = batch[resultIndex];
			if (!text) {
				failed += item.sources.length;
				console.warn('Translation failed:', item);
				logProgress();
				continue;
			}

			translatedUnique += 1;
			for (const source of item.sources) {
				let status: Awaited<ReturnType<typeof updateSourceText>> | null = null;
				for (let attempt = 1; attempt <= 3; attempt += 1) {
					try {
						status = await updateSourceText(query, source, text);
						break;
					} catch (cause) {
						if (attempt === 3) {
							console.warn(
								`Update failed for ${source.record_type}:${source.record_id}:${source.field_name}; leaving source text unchanged.`,
								cause
							);
							failed += 1;
							break;
						}
						console.warn(
							`Update attempt ${attempt}/3 failed for ${source.record_type}:${source.record_id}:${source.field_name}; retrying.`,
							cause
						);
						await sleep(attempt * 1000);
					}
				}

				if (status === 'updated') updated += 1;
				if (status === 'unchanged') unchanged += 1;
				if (status === 'skipped') skipped += 1;
				if (status) processedFields += 1;
				logProgress();
			}
		}

		logProgress(true);
	}

	console.log(
		`[${updateTargetLocale}] translated ${translatedUnique} unique strings; updated ${updated}; unchanged ${unchanged}; skipped ${skipped}; failed ${failed}; elapsed ${elapsedSeconds(startedAt)}s.`
	);
}

async function main() {
	const databaseUrl = requiredEnv('DATABASE_URL');
	console.log(`Database target: ${databaseTargetSummary(databaseUrl)}`);
	const connection = createDatabase(databaseUrl);
	const query = createQuery(connection.db);

	try {
		await assertRequiredTables(query);
		const sources = await loadSources(query, mode === 'store');
		console.log(`Found ${sources.length} translatable database fields${limit > 0 ? ` (limited to ${limit})` : ''}.`);

		if (mode === 'store') {
			await storeTranslations(connection.db, query, sources);
		} else {
			await updateSourceFields(query, sources);
		}
	} finally {
		await connection.client.end({ timeout: 1 });
	}
}

main().catch((cause) => {
	console.error(cause);
	process.exit(1);
});
