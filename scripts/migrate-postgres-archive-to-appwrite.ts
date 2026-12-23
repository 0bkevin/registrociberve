import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import manifest from '../docs/incident-registry-counts.json';

const databaseId = process.env.APPWRITE_DATABASE_ID ?? 'registrociberve';
const tableId = process.env.APPWRITE_ARCHIVE_TABLE_ID;
if (!tableId || tableId === 'postgres_rows') {
	throw new Error('Set APPWRITE_ARCHIVE_TABLE_ID to a new private release table; preserve postgres_rows as the pre-audit archive.');
}
const container = process.env.POSTGRES_CONTAINER ?? 'registrociberve-appwrite-inspect';
const sourceDatabase = process.env.POSTGRES_DATABASE ?? 'registro';
const batchSize = Number.parseInt(process.env.APPWRITE_BATCH_SIZE ?? '100', 10);

const tables = [
	{ name: 'attackers', keys: ['id'] },
	{ name: 'campaigns', keys: ['id'] },
	{ name: 'incident_assets', keys: ['incident_id', 'asset_type'] },
	{ name: 'incident_attack_techniques', keys: ['id'] },
	{ name: 'incident_attackers', keys: ['incident_id', 'attacker_id'] },
	{ name: 'incident_campaigns', keys: ['incident_id', 'campaign_id'] },
	{ name: 'incident_chronology_events', keys: ['id'] },
	{ name: 'incident_classifications', keys: ['id'] },
	{ name: 'incident_date_summaries', keys: ['incident_id'] },
	{ name: 'incident_evidence_sources', keys: ['id'] },
	{ name: 'incident_exposure_figures', keys: ['incident_id', 'basis', 'unit'] },
	{ name: 'incident_impacts', keys: ['incident_id'] },
	{ name: 'incident_severity_assessments', keys: ['incident_id'] },
	{ name: 'incident_submissions', keys: ['id'] },
	{ name: 'incident_vectors', keys: ['id'] },
	{ name: 'incident_verifications', keys: ['incident_id'] },
	{ name: 'incident_victims', keys: ['incident_id', 'victim_id'] },
	{ name: 'incidents', keys: ['id'] },
	{ name: 'record_correction_reports', keys: ['id'] },
	{ name: 'record_translations', keys: ['id'] },
	{ name: 'victims', keys: ['id'] }
] as const;

type SourceRow = Record<string, unknown>;

async function run(command: string[], inherit = false) {
	const process = Bun.spawn(command, {
		stdout: inherit ? 'inherit' : 'pipe',
		stderr: inherit ? 'inherit' : 'pipe'
	});
	const [stdout, stderr, exitCode] = await Promise.all([
		inherit ? Promise.resolve('') : new Response(process.stdout).text(),
		inherit ? Promise.resolve('') : new Response(process.stderr).text(),
		process.exited
	]);

	if (exitCode !== 0) {
		throw new Error(`${command.slice(0, 4).join(' ')} failed (${exitCode}): ${stderr || stdout}`);
	}

	return stdout;
}

async function exportRows(table: string): Promise<SourceRow[]> {
	const identifier = `"${table.replaceAll('"', '""')}"`;
	const query = `COPY (SELECT encode(convert_to(row_to_json(source_row)::text, 'UTF8'), 'hex') FROM public.${identifier} source_row) TO STDOUT`;
	const stdout = await run([
		'docker',
		'exec',
		container,
		'psql',
		'-U',
		'postgres',
		'-d',
		sourceDatabase,
		'-v',
		'ON_ERROR_STOP=1',
		'-At',
		'-c',
		query
	]);

	return stdout
		.split('\n')
		.filter(Boolean)
		.map((line) => JSON.parse(Buffer.from(line, 'hex').toString('utf8')) as SourceRow);
}

function sourceKey(row: SourceRow, keys: readonly string[]) {
	return keys.map((key) => `${key}=${String(row[key] ?? '')}`).join('|');
}

function appwriteId(table: string, key: string) {
	return createHash('sha256').update(`${table}:${key}`).digest('hex').slice(0, 36);
}

async function upsertBatch(rows: Record<string, unknown>[]) {
	const command = [
		'bunx',
		'appwrite-cli',
		'tablesdb',
		'upsert-rows',
		'--database-id',
		databaseId,
		'--table-id',
		tableId,
		'--json'
	];

	for (const row of rows) command.push('--rows', JSON.stringify(row));
	await run(command);
}

async function main() {
	if (!Number.isInteger(batchSize) || batchSize < 1 || batchSize > 1000) {
		throw new Error('APPWRITE_BATCH_SIZE must be an integer between 1 and 1000.');
	}

	const configuredTables = tables.map((table) => table.name).sort();
	const manifestTables = Object.keys(manifest.tables).sort();
	assert.deepEqual(
		configuredTables,
		manifestTables,
		'Appwrite archive exporter tables must cover every table in docs/incident-registry-counts.json'
	);

	let imported = 0;
	for (const table of tables) {
		const sourceRows = await exportRows(table.name);
		const transformed = sourceRows.map((row) => {
			const key = sourceKey(row, table.keys);
			return {
				$id: appwriteId(table.name, key),
				source_table: table.name,
				source_key: key,
				payload: JSON.stringify(row)
			};
		});

		for (let index = 0; index < transformed.length; index += batchSize) {
			await upsertBatch(transformed.slice(index, index + batchSize));
		}

		imported += transformed.length;
		console.log(`${table.name}: ${transformed.length}`);
	}

	console.log(`Imported ${imported} PostgreSQL rows into ${databaseId}/${tableId}.`);
}

await main();
