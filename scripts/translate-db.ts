import { createHash } from 'node:crypto';

import { sql } from 'drizzle-orm';
import { drizzle } from 'drizzle-orm/postgres-js';
import { GT } from 'generaltranslation';
import { nanoid } from 'nanoid';
import postgres from 'postgres';

import * as schema from '../src/lib/server/db/schema';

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

type TranslationResult = {
	success?: boolean;
	translation?: unknown;
	error?: string;
};

type Database = ReturnType<typeof createDatabase>['db'];
type QueryTag = <TRows extends Record<string, unknown>[]>(
	strings: TemplateStringsArray,
	...params: unknown[]
) => Promise<TRows>;

const DEFAULT_SOURCE_LOCALE = 'es';
const DEFAULT_TARGET_LOCALES = 'en';
const DEFAULT_BATCH_SIZE = 40;
const DEFAULT_TIMEOUT_MS = 30000;

const args = new Set(process.argv.slice(2));
const dryRun = args.has('--dry-run');
const force = args.has('--force');

const requiredEnv = (name: string) => {
	const value = process.env[name]?.trim();
	if (!value) throw new Error(`${name} is required.`);
	return value;
};

const optionalEnv = (name: string) => process.env[name]?.trim() || undefined;

const sourceLocale = optionalEnv('GT_SOURCE_LOCALE') ?? DEFAULT_SOURCE_LOCALE;
const targetLocales = (optionalEnv('GT_TARGET_LOCALES') ?? DEFAULT_TARGET_LOCALES)
	.split(',')
	.map((locale) => locale.trim())
	.filter(Boolean);
const batchSize = Math.max(1, Number(optionalEnv('GT_TRANSLATION_BATCH_SIZE')) || DEFAULT_BATCH_SIZE);
const timeout = Math.max(1000, Number(optionalEnv('GT_TRANSLATION_TIMEOUT_MS')) || DEFAULT_TIMEOUT_MS);

const hashSource = (value: string) => createHash('sha256').update(value).digest('hex');

const currentFieldKey = (item: Pick<TranslationSource, 'record_type' | 'record_id' | 'field_name'>) =>
	`${item.record_type}\u0000${item.record_id}\u0000${item.field_name}`;
const currentFieldHashKey = (
	item: Pick<TranslationSource, 'record_type' | 'record_id' | 'field_name' | 'source_text'>
) => `${currentFieldKey(item)}\u0000${hashSource(item.source_text)}`;

const isTranslatableText = (value: string) => {
	const trimmed = value.trim();
	return trimmed.length > 0 && /\p{L}/u.test(trimmed) && !/^https?:\/\//i.test(trimmed);
};

const batches = <T>(items: T[], size: number) => {
	const grouped: T[][] = [];
	for (let i = 0; i < items.length; i += size) grouped.push(items.slice(i, i + size));
	return grouped;
};

const translatedText = (result: TranslationResult) => {
	if (result.success !== true || typeof result.translation !== 'string') return null;
	return result.translation;
};

function createDatabase(databaseUrl: string) {
	const client = postgres(databaseUrl, { max: 1 });
	return { client, db: drizzle(client, { schema }) };
}

const createQuery =
	(db: Database): QueryTag =>
	<TRows extends Record<string, unknown>[]>(strings: TemplateStringsArray, ...params: unknown[]) =>
		db.execute<TRows[number]>(sql(strings, ...params)) as unknown as Promise<TRows>;

async function loadSources(query: QueryTag) {
	const rows = await Promise.all([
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
		`,
		query<TranslationSource[]>`
			SELECT 'term' AS record_type, 'exposed_data_types' AS record_id, encode(sha256(convert_to(value, 'UTF8')), 'hex') AS field_name, value AS source_text, 'Exposed data type statistics label' AS context
			FROM (
				SELECT DISTINCT value
				FROM incident_impacts, jsonb_array_elements_text(CASE WHEN jsonb_typeof(exposed_data_types) = 'array' THEN exposed_data_types ELSE '[]'::jsonb END) AS value
				WHERE value <> ''
			) values
		`
	]);

	const deduped = new Map<string, TranslationSource>();
	for (const row of rows.flat()) {
		const source = row.source_text.trim();
		if (!isTranslatableText(source)) continue;
		deduped.set(currentFieldKey(row), { ...row, source_text: source });
	}
	return [...deduped.values()];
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
	translations: string[]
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
		provider: 'generaltranslation',
		createdAt: now,
		updatedAt: now
	}));

	await db
		.insert(schema.recordTranslations)
		.values(rows)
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
}

async function translateMissing(db: Database, targetLocale: string, missing: TranslationSource[]) {
	if (missing.length === 0) return { translated: 0, failed: 0 };

	const gt = new GT({
		apiKey: optionalEnv('GT_API_KEY'),
		devApiKey: optionalEnv('GT_DEV_API_KEY'),
		projectId: requiredEnv('GT_PROJECT_ID'),
		baseUrl: optionalEnv('GT_BASE_URL'),
		sourceLocale,
		targetLocale,
		locales: [sourceLocale, ...targetLocales]
	});

	const unique = new Map<string, { source_text: string; context: string; sources: TranslationSource[] }>();
	for (const source of missing) {
		const key = `${source.context}\u0000${source.source_text}`;
		const existing = unique.get(key);
		if (existing) {
			existing.sources.push(source);
			continue;
		}
		unique.set(key, { source_text: source.source_text, context: source.context, sources: [source] });
	}

	const uniqueItems = [...unique.values()];
	let translated = 0;
	let translatedUnique = 0;
	let failed = 0;

	for (const [index, batch] of batches(uniqueItems, batchSize).entries()) {
		const results = await gt.translateMany(
			batch.map((source) => ({
				source: source.source_text,
				metadata: {
					context: source.context,
					dataFormat: 'STRING' as const
				}
			})),
			{
				targetLocale,
				sourceLocale,
				modelProvider: optionalEnv('GT_MODEL_PROVIDER')
			},
			timeout
		);

		const successfulSources: TranslationSource[] = [];
		const successfulTranslations: string[] = [];

		results.forEach((result, resultIndex) => {
			const text = translatedText(result as TranslationResult);
			if (!text) {
				failed += batch[resultIndex].sources.length;
				console.warn('Translation failed:', batch[resultIndex], (result as TranslationResult).error);
				return;
			}
			translatedUnique += 1;
			for (const source of batch[resultIndex].sources) {
				successfulSources.push(source);
				successfulTranslations.push(text);
			}
		});

		if (!dryRun && successfulSources.length > 0) {
			await upsertTranslations(db, targetLocale, successfulSources, successfulTranslations);
		}

		translated += successfulSources.length;
		console.log(
			`[${targetLocale}] batch ${index + 1}/${Math.ceil(uniqueItems.length / batchSize)}: ${successfulSources.length} fields translated`
		);
	}

	console.log(`[${targetLocale}] translated ${translatedUnique} unique strings for ${translated} fields.`);
	return { translated, failed };
}

async function main() {
	const databaseUrl = requiredEnv('DATABASE_URL');
	if (!dryRun) {
		requiredEnv('GT_PROJECT_ID');
		if (!optionalEnv('GT_API_KEY') && !optionalEnv('GT_DEV_API_KEY')) {
			throw new Error('GT_API_KEY or GT_DEV_API_KEY is required.');
		}
	}

	const connection = createDatabase(databaseUrl);
	const query = createQuery(connection.db);

	try {
		const sources = await loadSources(query);
		console.log(`Found ${sources.length} translatable database fields.`);

		for (const targetLocale of targetLocales) {
			if (targetLocale.split('-')[0].toLowerCase() === sourceLocale.split('-')[0].toLowerCase()) {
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
			if (dryRun || missing.length === 0) continue;

			const result = await translateMissing(connection.db, targetLocale, missing);
			console.log(`[${targetLocale}] saved ${result.translated}; failed ${result.failed}.`);
		}
	} finally {
		await connection.client.end({ timeout: 1 });
	}
}

main().catch((cause) => {
	console.error(cause);
	process.exit(1);
});
