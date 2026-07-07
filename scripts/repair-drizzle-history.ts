import { createHash } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { sql as dbSql } from 'drizzle-orm';
import { drizzle } from 'drizzle-orm/postgres-js';
import postgres from 'postgres';

type JournalEntry = {
	idx: number;
	when: number;
	tag: string;
};

type Journal = {
	entries: JournalEntry[];
};

type ExpectedObject =
	| { kind: 'relation'; name: string }
	| { kind: 'type'; name: string }
	| { kind: 'absentType'; name: string }
	| { kind: 'constraint'; table: string; name: string }
	| { kind: 'column'; table: string; name: string }
	| { kind: 'absentColumn'; table: string; name: string };

type ObjectCheckGroup = {
	label: string;
	objects: ExpectedObject[];
};

type QueryTag = <TRows extends Record<string, unknown>[]>(
	strings: TemplateStringsArray,
	...params: unknown[]
) => Promise<TRows>;

const legacyInitialSchema: ExpectedObject[] = [
	{ kind: 'relation', name: 'attackers' },
	{ kind: 'relation', name: 'incident_attackers' },
	{ kind: 'relation', name: 'incident_evidence_sources' },
	{ kind: 'relation', name: 'incident_impacts' },
	{ kind: 'relation', name: 'incident_timeline_events' },
	{ kind: 'relation', name: 'incident_timelines' },
	{ kind: 'relation', name: 'incident_verifications' },
	{ kind: 'relation', name: 'incident_victims' },
	{ kind: 'relation', name: 'incidents' },
	{ kind: 'relation', name: 'victims' },
	{ kind: 'relation', name: 'attackers_name_idx' },
	{ kind: 'relation', name: 'incident_timelines_best_date_idx' },
	{ kind: 'relation', name: 'incident_victims_name_idx' },
	{ kind: 'relation', name: 'incidents_type_idx' },
	{ kind: 'relation', name: 'victims_name_idx' },
	{ kind: 'relation', name: 'victims_domain_idx' }
];

const currentInitialSchema: ExpectedObject[] = [
	{ kind: 'type', name: 'incident_status' },
	{ kind: 'type', name: 'verification_status' },
	{ kind: 'type', name: 'actor_type' },
	{ kind: 'type', name: 'actor_form' },
	{ kind: 'type', name: 'motivation' },
	{ kind: 'type', name: 'attribution_basis' },
	{ kind: 'type', name: 'incident_role' },
	{ kind: 'type', name: 'event_type' },
	{ kind: 'type', name: 'source_category' },
	{ kind: 'type', name: 'evidence_purpose' },
	{ kind: 'type', name: 'confidence_level' },
	{ kind: 'type', name: 'incident_classification_category' },
	{ kind: 'type', name: 'incident_vector' },
	{ kind: 'type', name: 'incident_severity_level' },
	{ kind: 'type', name: 'functional_impact' },
	{ kind: 'type', name: 'information_impact' },
	{ kind: 'type', name: 'recoverability' },
	{ kind: 'type', name: 'affected_scope' },
	{ kind: 'type', name: 'critical_service_impact' },
	{ kind: 'type', name: 'public_confidence_impact' },
	{ kind: 'type', name: 'victim_sector' },
	{ kind: 'type', name: 'organization_type' },
	{ kind: 'type', name: 'victim_kind' },
	{ kind: 'type', name: 'victim_criticality' },
	{ kind: 'type', name: 'incident_victim_role' },
	{ kind: 'relation', name: 'attackers' },
	{ kind: 'relation', name: 'incident_attackers' },
	{ kind: 'relation', name: 'incident_classifications' },
	{ kind: 'relation', name: 'incident_chronology_events' },
	{ kind: 'relation', name: 'incident_date_summaries' },
	{ kind: 'relation', name: 'incident_evidence_sources' },
	{ kind: 'relation', name: 'incident_impacts' },
	{ kind: 'relation', name: 'incident_primary_classifications' },
	{ kind: 'relation', name: 'incident_primary_vectors' },
	{ kind: 'relation', name: 'incident_severity_assessments' },
	{ kind: 'relation', name: 'incident_verifications' },
	{ kind: 'relation', name: 'incident_victims' },
	{ kind: 'relation', name: 'incident_vectors' },
	{ kind: 'relation', name: 'incidents' },
	{ kind: 'relation', name: 'victims' },
	{ kind: 'relation', name: 'attackers_name_idx' },
	{ kind: 'relation', name: 'incident_classifications_category_idx' },
	{ kind: 'relation', name: 'incident_classifications_incident_idx' },
	{ kind: 'relation', name: 'incident_chronology_events_incident_id_sequence_key' },
	{ kind: 'relation', name: 'incident_date_summaries_primary_date_idx' },
	{ kind: 'relation', name: 'incident_evidence_sources_incident_id_display_order_key' },
	{ kind: 'relation', name: 'incident_victims_name_idx' },
	{ kind: 'relation', name: 'incident_vectors_incident_idx' },
	{ kind: 'relation', name: 'incident_vectors_vector_idx' },
	{ kind: 'relation', name: 'incidents_status_idx' },
	{ kind: 'relation', name: 'victims_name_idx' },
	{ kind: 'relation', name: 'victims_domain_idx' }
];

const currentInitialSchemaWithoutVerificationStatus = currentInitialSchema.filter(
	(object) => !(object.kind === 'type' && object.name === 'verification_status')
);

const preTaxonomyInitialSchema: ExpectedObject[] = [
	{ kind: 'type', name: 'incident_type' },
	{ kind: 'type', name: 'impact_level' },
	{ kind: 'type', name: 'incident_status' },
	{ kind: 'type', name: 'verification_status' },
	{ kind: 'type', name: 'actor_type' },
	{ kind: 'type', name: 'incident_role' },
	{ kind: 'type', name: 'event_type' },
	{ kind: 'type', name: 'source_category' },
	{ kind: 'type', name: 'evidence_purpose' },
	{ kind: 'type', name: 'confidence_level' },
	{ kind: 'type', name: 'victim_risk_rating' },
	{ kind: 'type', name: 'victim_sector' },
	{ kind: 'type', name: 'organization_type' },
	{ kind: 'relation', name: 'attackers' },
	{ kind: 'relation', name: 'incident_attackers' },
	{ kind: 'relation', name: 'incident_chronology_events' },
	{ kind: 'relation', name: 'incident_date_summaries' },
	{ kind: 'relation', name: 'incident_evidence_sources' },
	{ kind: 'relation', name: 'incident_impacts' },
	{ kind: 'relation', name: 'incident_verifications' },
	{ kind: 'relation', name: 'incident_victims' },
	{ kind: 'relation', name: 'incidents' },
	{ kind: 'relation', name: 'victims' },
	{ kind: 'relation', name: 'attackers_name_idx' },
	{ kind: 'relation', name: 'incident_chronology_events_incident_id_sequence_key' },
	{ kind: 'relation', name: 'incident_date_summaries_primary_date_idx' },
	{ kind: 'relation', name: 'incident_evidence_sources_incident_id_display_order_key' },
	{ kind: 'relation', name: 'incident_victims_name_idx' },
	{ kind: 'relation', name: 'incidents_type_idx' },
	{ kind: 'relation', name: 'victims_name_idx' },
	{ kind: 'relation', name: 'victims_domain_idx' }
];

const migrationChecks: Record<string, ObjectCheckGroup[]> = {
	'0000_hesitant_kulan_gath': [
		{
			label: 'current Drizzle schema baseline after verification status removal',
			objects: currentInitialSchemaWithoutVerificationStatus
		},
		{ label: 'current Drizzle schema baseline', objects: currentInitialSchema },
		{ label: 'pre-taxonomy Drizzle schema baseline', objects: preTaxonomyInitialSchema },
		{ label: 'legacy 0000 migration objects', objects: legacyInitialSchema }
	],
	'0001_user_submissions': [
		{
			label: 'user submission migration objects',
			objects: [
				{ kind: 'type', name: 'reported_record_type' },
				{ kind: 'type', name: 'user_submission_status' },
				{ kind: 'relation', name: 'record_correction_reports' },
				{ kind: 'relation', name: 'incident_submissions' },
				{ kind: 'relation', name: 'record_correction_reports_record_idx' },
				{ kind: 'relation', name: 'record_correction_reports_status_idx' },
				{ kind: 'relation', name: 'incident_submissions_status_idx' },
				{ kind: 'relation', name: 'incident_submissions_created_at_idx' }
			]
		}
	],
	'0002_record_translations': [
		{
			label: 'record translation objects after source-hash versioning',
			objects: [
				{ kind: 'relation', name: 'record_translations' },
				{ kind: 'constraint', table: 'record_translations', name: 'record_translations_source_key' },
				{ kind: 'relation', name: 'record_translations_lookup_idx' },
				{ kind: 'relation', name: 'record_translations_source_hash_idx' }
			]
		},
		{
			label: 'record translation migration objects',
			objects: [
				{ kind: 'relation', name: 'record_translations' },
				{ kind: 'constraint', table: 'record_translations', name: 'record_translations_current_key' },
				{ kind: 'relation', name: 'record_translations_lookup_idx' },
				{ kind: 'relation', name: 'record_translations_source_hash_idx' }
			]
		}
	],
	'0003_entity_logo_paths': [
		{
			label: 'entity logo path migration columns',
			objects: [
				{ kind: 'column', table: 'victims', name: 'logo_path' },
				{ kind: 'column', table: 'attackers', name: 'logo_path' }
			]
		}
	],
	'0004_legacy_baseline_compatibility': [
		{
			label: 'legacy baseline compatibility objects',
			objects: [
				{ kind: 'relation', name: 'incident_date_summaries' },
				{ kind: 'relation', name: 'incident_chronology_events' },
				{ kind: 'relation', name: 'incident_date_summaries_primary_date_idx' },
				{ kind: 'column', table: 'incident_date_summaries', name: 'publicly_reported_at' },
				{ kind: 'column', table: 'incident_date_summaries', name: 'attacker_claimed_at' },
				{ kind: 'column', table: 'incident_date_summaries', name: 'primary_timeline_date' },
				{ kind: 'column', table: 'incident_chronology_events', name: 'sequence' },
				{ kind: 'column', table: 'incident_chronology_events', name: 'occurred_at' },
				{ kind: 'column', table: 'incident_evidence_sources', name: 'display_order' },
				{ kind: 'column', table: 'incident_evidence_sources', name: 'publisher_name' },
				{ kind: 'column', table: 'incident_evidence_sources', name: 'source_category' },
				{ kind: 'column', table: 'incident_evidence_sources', name: 'evidence_purpose' },
				{ kind: 'column', table: 'incident_evidence_sources', name: 'confidence_level' },
				{ kind: 'column', table: 'incident_evidence_sources', name: 'supported_claims' },
				{ kind: 'constraint', table: 'incident_evidence_sources', name: 'incident_evidence_sources_incident_id_display_order_key' },
				{ kind: 'column', table: 'incident_impacts', name: 'exfiltration_claimed' },
				{ kind: 'column', table: 'incident_impacts', name: 'exfiltration_confirmed' },
				{ kind: 'column', table: 'incident_impacts', name: 'affected_system_types' },
				{ kind: 'column', table: 'incident_impacts', name: 'exposed_data_types' },
				{ kind: 'column', table: 'incident_impacts', name: 'exposed_file_types' },
				{ kind: 'column', table: 'incident_impacts', name: 'exposed_record_count' },
				{ kind: 'column', table: 'incident_impacts', name: 'affected_person_count' },
				{ kind: 'column', table: 'incident_impacts', name: 'impact_description' },
				{ kind: 'column', table: 'victims', name: 'entity_sector' },
				{ kind: 'column', table: 'victims', name: 'social_links' },
				{ kind: 'column', table: 'incident_verifications', name: 'has_official_statement' },
				{ kind: 'column', table: 'incident_verifications', name: 'strongest_source_url' },
				{ kind: 'column', table: 'incident_verifications', name: 'missing_evidence_items' },
				{ kind: 'column', table: 'incident_verifications', name: 'conflicting_evidence_items' },
				{ kind: 'column', table: 'incident_verifications', name: 'analyst_notes' },
				{ kind: 'constraint', table: 'incident_victims', name: 'incident_victims_incident_id_victim_id_pk' },
				{ kind: 'constraint', table: 'incident_attackers', name: 'incident_attackers_incident_id_attacker_id_pk' }
			]
		}
	],
	'0004_incident_taxonomy_and_severity': [
		{
			label: 'incident taxonomy and severity migration objects',
			objects: [
				{ kind: 'type', name: 'incident_classification_category' },
				{ kind: 'type', name: 'incident_vector' },
				{ kind: 'type', name: 'actor_form' },
				{ kind: 'type', name: 'motivation' },
				{ kind: 'type', name: 'attribution_basis' },
				{ kind: 'type', name: 'incident_severity_level' },
				{ kind: 'type', name: 'functional_impact' },
				{ kind: 'type', name: 'information_impact' },
				{ kind: 'type', name: 'recoverability' },
				{ kind: 'type', name: 'affected_scope' },
				{ kind: 'type', name: 'critical_service_impact' },
				{ kind: 'type', name: 'public_confidence_impact' },
				{ kind: 'type', name: 'victim_kind' },
				{ kind: 'type', name: 'victim_criticality' },
				{ kind: 'type', name: 'incident_victim_role' },
				{ kind: 'relation', name: 'incident_classifications' },
				{ kind: 'relation', name: 'incident_vectors' },
				{ kind: 'relation', name: 'incident_severity_assessments' },
				{ kind: 'relation', name: 'incident_primary_classifications' },
				{ kind: 'relation', name: 'incident_primary_vectors' },
				{ kind: 'relation', name: 'incident_classifications_incident_idx' },
				{ kind: 'relation', name: 'incident_classifications_category_idx' },
				{ kind: 'relation', name: 'incident_vectors_incident_idx' },
				{ kind: 'relation', name: 'incident_vectors_vector_idx' },
				{ kind: 'relation', name: 'incidents_status_idx' },
				{ kind: 'constraint', table: 'incident_classifications', name: 'incident_classifications_incident_id_incidents_id_fk' },
				{ kind: 'constraint', table: 'incident_classifications', name: 'incident_classifications_source_fk' },
				{ kind: 'constraint', table: 'incident_vectors', name: 'incident_vectors_incident_id_incidents_id_fk' },
				{ kind: 'constraint', table: 'incident_vectors', name: 'incident_vectors_source_fk' },
				{ kind: 'constraint', table: 'incident_severity_assessments', name: 'incident_severity_assessments_incident_id_incidents_id_fk' },
				{ kind: 'constraint', table: 'incident_attackers', name: 'incident_attackers_claim_source_fk' },
				{ kind: 'column', table: 'victims', name: 'victim_kind' },
				{ kind: 'column', table: 'victims', name: 'criticality' },
				{ kind: 'column', table: 'victims', name: 'public_service' },
				{ kind: 'column', table: 'incident_victims', name: 'victim_kind' },
				{ kind: 'column', table: 'incident_victims', name: 'criticality' },
				{ kind: 'column', table: 'incident_victims', name: 'public_service' },
				{ kind: 'column', table: 'incident_victims', name: 'incident_victim_role' },
				{ kind: 'column', table: 'attackers', name: 'actor_form' },
				{ kind: 'column', table: 'attackers', name: 'motivation' },
				{ kind: 'column', table: 'incident_attackers', name: 'attribution_confidence' },
				{ kind: 'column', table: 'incident_attackers', name: 'attribution_basis' },
				{ kind: 'column', table: 'incident_attackers', name: 'claim_source_id' },
				{ kind: 'column', table: 'incident_impacts', name: 'confidentiality_impacted' },
				{ kind: 'column', table: 'incident_impacts', name: 'integrity_impacted' },
				{ kind: 'column', table: 'incident_impacts', name: 'availability_impacted' },
				{ kind: 'column', table: 'incident_impacts', name: 'data_impacted' },
				{ kind: 'column', table: 'incident_impacts', name: 'people_impacted' },
				{ kind: 'column', table: 'incident_impacts', name: 'systems_impacted' },
				{ kind: 'column', table: 'incident_impacts', name: 'money_impacted' },
				{ kind: 'column', table: 'incident_impacts', name: 'service_availability_impacted' }
			]
		}
	],
	'0005_drop_incident_verification_status': [
		{
			label: 'incident verification status removal',
			objects: [
				{ kind: 'absentColumn', table: 'incidents', name: 'verification_status' },
				{ kind: 'absentType', name: 'verification_status' }
			]
		}
	],
	'0006_query_performance_and_translation_versions': [
		{
			label: 'query performance and translation-version objects',
			objects: [
				{ kind: 'constraint', table: 'record_translations', name: 'record_translations_source_key' },
				{ kind: 'relation', name: 'incident_classifications_one_primary_idx' },
				{ kind: 'relation', name: 'incident_vectors_one_primary_idx' },
				{ kind: 'relation', name: 'incident_classifications_source_idx' },
				{ kind: 'relation', name: 'incident_vectors_source_idx' },
				{ kind: 'relation', name: 'incident_victims_victim_idx' },
				{ kind: 'relation', name: 'incident_attackers_attacker_idx' },
				{ kind: 'relation', name: 'incident_attackers_name_idx' },
				{ kind: 'relation', name: 'incident_attackers_claim_source_idx' },
				{ kind: 'relation', name: 'incident_date_summaries_canonical_date_idx' },
				{ kind: 'relation', name: 'incidents_search_trgm_idx' },
				{ kind: 'relation', name: 'victims_search_trgm_idx' },
				{ kind: 'relation', name: 'incident_victims_search_trgm_idx' },
				{ kind: 'relation', name: 'attackers_search_trgm_idx' },
				{ kind: 'relation', name: 'incident_attackers_search_trgm_idx' }
			]
		}
	]
};

const args = new Set(process.argv.slice(2));
const dryRun = args.has('--dry-run');

if (args.has('--help') || args.has('-h')) {
	console.log(`Repair Drizzle's migration ledger for databases whose schema already exists.

Usage:
  bun run db:repair-history [--dry-run]

This records already-applied migrations in drizzle.__drizzle_migrations after verifying
the database already has the expected Drizzle schema objects. It does not apply schema changes.`);
	process.exit(0);
}

if (!process.env.DATABASE_URL) {
	throw new Error('DATABASE_URL is required.');
}

const client = postgres(process.env.DATABASE_URL, {
	max: 1,
	onnotice: () => undefined
});
const db = drizzle(client);
const query: QueryTag = <TRows extends Record<string, unknown>[]>(
	strings: TemplateStringsArray,
	...params: unknown[]
) => db.execute<TRows[number]>(dbSql(strings, ...params)) as unknown as Promise<TRows>;
const execute = (strings: TemplateStringsArray, ...params: unknown[]) => db.execute(dbSql(strings, ...params));

const root = process.cwd();
const journalPath = path.join(root, 'drizzle', 'meta', '_journal.json');

async function readJournal() {
	const raw = await readFile(journalPath, 'utf8');
	const journal = JSON.parse(raw) as Journal;
	return [...journal.entries].sort((a, b) => a.when - b.when);
}

async function migrationHash(tag: string) {
	const migrationSql = await readFile(path.join(root, 'drizzle', `${tag}.sql`), 'utf8');
	return createHash('sha256').update(migrationSql).digest('hex');
}

async function migrationTableExists() {
	const rows = await query<{ exists: boolean }[]>`
		select to_regclass('drizzle.__drizzle_migrations') is not null as "exists"
	`;
	return rows[0]?.exists ?? false;
}

async function ensureMigrationTable() {
	await execute`create schema if not exists "drizzle"`;
	await execute`
		create table if not exists "drizzle"."__drizzle_migrations" (
			id serial primary key,
			hash text not null,
			created_at bigint
		)
	`;
}

async function existingMigrations() {
	if (!(await migrationTableExists())) {
		return [];
	}

	return query<{ id: number; hash: string; createdAt: string | null }[]>`
		select id, hash, created_at::text as "createdAt"
		from "drizzle"."__drizzle_migrations"
		order by created_at asc nulls first, id asc
	`;
}

async function objectExists(object: ExpectedObject) {
	if (object.kind === 'relation') {
		const rows = await query<{ exists: boolean }[]>`
			select to_regclass(${`public.${object.name}`}) is not null as "exists"
		`;
		return rows[0]?.exists ?? false;
	}

	if (object.kind === 'type') {
		const rows = await query<{ exists: boolean }[]>`
			select to_regtype(${`public.${object.name}`}) is not null as "exists"
		`;
		return rows[0]?.exists ?? false;
	}

	if (object.kind === 'absentType') {
		const rows = await query<{ exists: boolean }[]>`
			select to_regtype(${`public.${object.name}`}) is not null as "exists"
		`;
		return !(rows[0]?.exists ?? false);
	}

	if (object.kind === 'column') {
		const rows = await query<{ exists: boolean }[]>`
			select exists (
				select 1
				from information_schema.columns
				where table_schema = 'public'
					and table_name = ${object.table}
					and column_name = ${object.name}
			) as "exists"
		`;
		return rows[0]?.exists ?? false;
	}

	if (object.kind === 'absentColumn') {
		const rows = await query<{ exists: boolean }[]>`
			select exists (
				select 1
				from information_schema.columns
				where table_schema = 'public'
					and table_name = ${object.table}
					and column_name = ${object.name}
			) as "exists"
		`;
		return !(rows[0]?.exists ?? false);
	}

	const rows = await query<{ exists: boolean }[]>`
		select exists (
			select 1
			from pg_constraint constraint_item
			join pg_class table_item on table_item.oid = constraint_item.conrelid
			join pg_namespace namespace_item on namespace_item.oid = table_item.relnamespace
			where namespace_item.nspname = 'public'
				and table_item.relname = ${object.table}
				and constraint_item.conname = ${object.name}
		) as "exists"
	`;
	return rows[0]?.exists ?? false;
}

async function missingObjects(objects: ExpectedObject[]) {
	const missing: string[] = [];

	for (const object of objects) {
		if (await objectExists(object)) {
			continue;
		}

		if (object.kind === 'constraint') {
			missing.push(`${object.table}.${object.name}`);
		} else if (object.kind === 'column' || object.kind === 'absentColumn') {
			missing.push(`${object.table}.${object.name}`);
		} else {
			missing.push(object.name);
		}
	}

	return missing;
}

async function satisfiedCheckFor(tag: string) {
	const groups = migrationChecks[tag];
	if (!groups) {
		throw new Error(
			`Migration ${tag} has no repair-history schema checks. Add checks before repairing this migration.`
		);
	}

	let closest = { label: groups[0].label, missing: [] as string[] };

	for (const group of groups) {
		const missing = await missingObjects(group.objects);

		if (missing.length === 0) {
			return { satisfied: true, label: group.label, missing };
		}

		if (closest.missing.length === 0 || missing.length < closest.missing.length) {
			closest = { label: group.label, missing };
		}
	}

	return { satisfied: false, ...closest };
}

try {
	const entries = await readJournal();
	const rows = await existingMigrations();
	const byCreatedAt = new Map(rows.map((row) => [Number(row.createdAt), row]));
	const byHash = new Map(rows.map((row) => [row.hash, row]));
	const inserted: string[] = [];
	const skipped: string[] = [];
	let stopped = false;

	if (!dryRun) {
		await ensureMigrationTable();
	}

	for (const entry of entries) {
		const hash = await migrationHash(entry.tag);
		const existingByCreatedAt = byCreatedAt.get(entry.when);
		const existingByHash = byHash.get(hash);

		if (existingByCreatedAt) {
			if (existingByCreatedAt.hash !== hash) {
				throw new Error(
					`Migration ${entry.tag} is recorded at ${entry.when}, but the stored hash does not match the file.`
				);
			}

			const check = await satisfiedCheckFor(entry.tag);
			if (!check.satisfied) {
				throw new Error(
					`Migration ${entry.tag} is recorded, but ${check.label} is missing objects (${check.missing.join(', ')}). Run bun run db:migrate or repair the schema before trusting the migration ledger.`
				);
			}

			skipped.push(`${entry.tag} already recorded`);
			continue;
		}

		if (existingByHash) {
			throw new Error(
				`Migration ${entry.tag} has a matching hash in the ledger with a different created_at value.`
			);
		}

		const check = await satisfiedCheckFor(entry.tag);
		if (!check.satisfied) {
			console.log(
				`Stopped before ${entry.tag}: ${check.label} is missing objects (${check.missing.join(', ')}).`
			);
			console.log('Run bun run db:migrate to apply pending schema changes.');
			stopped = true;
			break;
		}

		if (dryRun) {
			inserted.push(`${entry.tag} would be recorded (${check.label})`);
		} else {
			await execute`
				insert into "drizzle"."__drizzle_migrations" (hash, created_at)
				values (${hash}, ${entry.when})
			`;
			inserted.push(`${entry.tag} recorded (${check.label})`);
			byCreatedAt.set(entry.when, { id: -1, hash, createdAt: String(entry.when) });
			byHash.set(hash, { id: -1, hash, createdAt: String(entry.when) });
		}
	}

	for (const message of skipped) {
		console.log(message);
	}

	for (const message of inserted) {
		console.log(message);
	}

	if (inserted.length === 0 && !stopped) {
		console.log('No migration history rows needed repair.');
	}
} finally {
	await client.end();
}
