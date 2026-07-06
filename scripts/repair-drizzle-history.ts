import { createHash } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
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
	| { kind: 'constraint'; table: string; name: string }
	| { kind: 'column'; table: string; name: string };

type ObjectCheckGroup = {
	label: string;
	objects: ExpectedObject[];
};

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
		{ label: 'current Drizzle schema baseline', objects: currentInitialSchema },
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

const sql = postgres(process.env.DATABASE_URL, {
	max: 1,
	onnotice: () => undefined
});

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
	const rows = await sql<{ exists: boolean }[]>`
		select to_regclass('drizzle.__drizzle_migrations') is not null as "exists"
	`;
	return rows[0]?.exists ?? false;
}

async function ensureMigrationTable() {
	await sql`create schema if not exists "drizzle"`;
	await sql`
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

	return sql<{ id: number; hash: string; createdAt: string | null }[]>`
		select id, hash, created_at::text as "createdAt"
		from "drizzle"."__drizzle_migrations"
		order by created_at asc nulls first, id asc
	`;
}

async function objectExists(object: ExpectedObject) {
	if (object.kind === 'relation') {
		const rows = await sql<{ exists: boolean }[]>`
			select to_regclass(${`public.${object.name}`}) is not null as "exists"
		`;
		return rows[0]?.exists ?? false;
	}

	if (object.kind === 'type') {
		const rows = await sql<{ exists: boolean }[]>`
			select to_regtype(${`public.${object.name}`}) is not null as "exists"
		`;
		return rows[0]?.exists ?? false;
	}

	if (object.kind === 'column') {
		const rows = await sql<{ exists: boolean }[]>`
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

	const rows = await sql<{ exists: boolean }[]>`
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
		} else if (object.kind === 'column') {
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
			break;
		}

		if (dryRun) {
			inserted.push(`${entry.tag} would be recorded (${check.label})`);
		} else {
			await sql`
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

	if (inserted.length === 0) {
		console.log('No migration history rows needed repair.');
	}
} finally {
	await sql.end();
}
