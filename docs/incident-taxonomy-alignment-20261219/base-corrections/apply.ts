/**
 * Apply corrections.json to rows that already exist in the input runtime.
 * Every previous value is checked before writing, so the corrections fail on
 * any other input instead of overwriting newer edits. Then insert the rows of
 * additions.json, which hold incidents split from an existing record.
 *
 * As a script it writes the corrected, pre-alignment runtime used to export the
 * coding dossiers. Never writes to Appwrite.
 * bun docs/incident-taxonomy-alignment-20261219/base-corrections/apply.ts INPUT.tar.gz OUTPUT.tar.gz
 */
import { PGlite, type Transaction } from '@electric-sql/pglite';
import { createHash } from 'node:crypto';
import assert from 'node:assert/strict';

type Change<T> = { from: T; to: T };
type Field = Change<string | boolean | null> & { en?: string };
type Correction = {
	incident: string;
	reasons: string[];
	fields?: Record<string, Field>;
	rsit?: Change<string> & { rationale: Change<string> };
	sources?: {
		id: string;
		origin?: Change<string>;
		addClaim?: string;
		checkedAgainst?: { url: string; retrieved: string; quote: string };
		why?: string;
	}[];
};

/** A change to one row that is not an incident field. */
type RowChange = Change<unknown> & {
	table: string;
	id: string;
	field: string;
	reason: string;
	translation?: { id: string; en: string };
};
type Additions = { reason: string; rows: Record<string, Record<string, unknown>[]> };

const file = new URL('./corrections.json', import.meta.url).pathname;
const additionsFile = new URL('./additions.json', import.meta.url).pathname;
const rowFields = new Set(['attackers.profile_summary', 'incident_evidence_sources.supported_claims']);
const incidentFields = new Set(['incident_type', 'title', 'description', 'evidence_level', 'evidence_level_reason']);
const impactFields = new Set(['impact_description', 'integrity_impacted', 'data_impacted']);
const enumCasts: Record<string, string> = { incident_type: '::incident_type', evidence_level: '::evidence_level' };
const correctedAt = '2026-12-22T19:00:00Z';
const digest = (value: string) => createHash('sha256').update(value).digest('hex');

export async function loadCorrections() {
	return (await Bun.file(file).json()) as { corrections: Correction[]; rows: RowChange[] };
}

async function updateOne(tx: Transaction, sql: string, params: unknown[], label: string) {
	const { rows } = await tx.query(`${sql} RETURNING 1`, params);
	assert.equal(rows.length, 1, `${label}: the stored value is not the expected previous value`);
}

/** Returns the row keys the corrections touch and the number of rows added, by table, for the caller to verify. */
export async function applyCorrections(db: PGlite) {
	const touched = new Map<string, Set<string>>();
	const touch = (table: string, id: string) => {
		const ids = touched.get(table) ?? new Set<string>();
		ids.add(id);
		touched.set(table, ids);
	};
	const { corrections, rows: rowChanges } = await loadCorrections();
	const { rows: additions } = (await Bun.file(additionsFile).json()) as Additions;
	const added = new Map<string, number>();
	await db.transaction(async (tx) => {
		for (const c of corrections) {
			const label = c.incident;
			assert.ok(c.reasons.length > 0, `${label}: a correction needs a reason`);
			for (const [name, change] of Object.entries(c.fields ?? {})) {
				const inIncident = incidentFields.has(name);
				assert.ok(inIncident || impactFields.has(name), `${label}: field ${name} cannot be corrected`);
				assert.notEqual(change.from, change.to, `${label}: ${name} does not change`);
				const table = inIncident ? 'incidents' : 'incident_impacts';
				const cast = enumCasts[name] ?? '';
				await updateOne(
					tx,
					`UPDATE ${table} SET ${name} = $2${cast}, updated_at = $4 WHERE ${inIncident ? 'id' : 'incident_id'} = $1 AND ${name} IS NOT DISTINCT FROM $3${cast}`,
					[c.incident, change.to, change.from, correctedAt],
					`${label} ${name}`
				);
				touch(table, c.incident);

				const translations = await tx.query<{ id: string }>(
					`SELECT id FROM record_translations WHERE record_type = 'incident' AND record_id = $1 AND field_name = $2 AND source_locale = 'es' AND target_locale = 'en'`,
					[c.incident, name]
				);
				if (change.en) {
					assert.ok(translations.rows.length <= 1, `${label}: more than one stored translation of ${name}`);
					const id = translations.rows[0]?.id ?? `${name.replaceAll('_', '-')}-${c.incident}`;
					await tx.query(
						`INSERT INTO record_translations (id, record_type, record_id, field_name, source_locale, target_locale, source_hash, source_text, translated_text, provider, updated_at)
						VALUES ($1, 'incident', $2, $3, 'es', 'en', $4, $5, $6, 'editorial', $7)
						ON CONFLICT (id) DO UPDATE SET source_hash = excluded.source_hash, source_text = excluded.source_text,
							translated_text = excluded.translated_text, provider = excluded.provider, updated_at = excluded.updated_at`,
						[id, c.incident, name, digest(String(change.to)), change.to, change.en, correctedAt]
					);
					touch('record_translations', id);
				} else {
					assert.equal(translations.rows.length, 0, `${label}: ${name} has a stored translation that must be updated`);
				}
			}
			if (c.rsit) {
				const [fromCategory, fromSubcategory] = c.rsit.from.split('/');
				const [toCategory, toSubcategory] = c.rsit.to.split('/');
				const primary = await tx.query<{ id: string }>(
					'SELECT id FROM incident_classifications WHERE incident_id = $1 AND is_primary',
					[c.incident]
				);
				assert.equal(primary.rows.length, 1, `${label}: expected one primary classification`);
				await updateOne(
					tx,
					`UPDATE incident_classifications SET category = $2::incident_classification_category, subcategory = $3, rationale = $4, updated_at = $8
					WHERE id = $1 AND category::text = $5 AND subcategory = $6 AND rationale = $7`,
					[primary.rows[0].id, toCategory, toSubcategory, c.rsit.rationale.to, fromCategory, fromSubcategory, c.rsit.rationale.from, correctedAt],
					`${label} RSIT`
				);
				touch('incident_classifications', primary.rows[0].id);
			}
			for (const s of c.sources ?? []) {
				if (s.origin) {
					await updateOne(
						tx,
						'UPDATE incident_evidence_sources SET evidence_origin = $3::evidence_origin, updated_at = $5 WHERE id = $1 AND incident_id = $2 AND evidence_origin = $4::evidence_origin',
						[s.id, c.incident, s.origin.to, s.origin.from, correctedAt],
						`${label} ${s.id} origin`
					);
				}
				if (s.addClaim) {
					assert.ok(s.checkedAgainst, `${label} ${s.id}: an added claim needs the page it was read in`);
					await updateOne(
						tx,
						`UPDATE incident_evidence_sources SET supported_claims = COALESCE(supported_claims, '[]'::jsonb) || jsonb_build_array($3::text), updated_at = $4
						WHERE id = $1 AND incident_id = $2 AND NOT COALESCE(supported_claims, '[]'::jsonb) ? $3`,
						[s.id, c.incident, s.addClaim, correctedAt],
						`${label} ${s.id} claim`
					);
				}
				touch('incident_evidence_sources', s.id);
			}
		}
		for (const r of rowChanges) {
			const label = `${r.table} ${r.id} ${r.field}`;
			assert.ok(rowFields.has(`${r.table}.${r.field}`), `${label}: cannot be corrected`);
			assert.ok(r.reason, `${label}: a correction needs a reason`);
			await updateOne(
				tx,
				`UPDATE ${r.table} SET ${r.field} = (jsonb_populate_record(NULL::${r.table}, jsonb_build_object('${r.field}', $2::jsonb))).${r.field}, updated_at = $4
				WHERE id = $1 AND to_jsonb(${r.field}) = $3::jsonb`,
				[r.id, JSON.stringify(r.to), JSON.stringify(r.from), correctedAt],
				label
			);
			touch(r.table, r.id);
			if (r.translation) {
				await updateOne(
					tx,
					'UPDATE record_translations SET source_hash = $2, source_text = $3, translated_text = $4, updated_at = $7 WHERE id = $1 AND record_id = $5 AND field_name = $6',
					[r.translation.id, digest(String(r.to)), r.to, r.translation.en, r.id, r.field, correctedAt],
					`${label} translation`
				);
				touch('record_translations', r.translation.id);
			}
		}
		for (const [table, rows] of Object.entries(additions)) {
			assert.match(table, /^[a-z_]+$/);
			for (const row of rows) {
				const columns = Object.keys(row).map((c) => `"${c}"`).join(', ');
				await tx.query(`INSERT INTO ${table} (${columns}) SELECT ${columns} FROM jsonb_populate_record(NULL::${table}, $1::jsonb)`, [JSON.stringify(row)]);
			}
			if (rows.length) added.set(table, rows.length);
		}
		// GUIDE.md §4: the level must be backed by a source of the required origin.
		const { rows: broken } = await tx.query<{ id: string }>(`
			SELECT i.id FROM incidents i JOIN main_registry_incidents m ON m.id = i.id
			WHERE (i.evidence_level = 'confirmed' AND NOT EXISTS (SELECT 1 FROM incident_evidence_sources s WHERE s.incident_id = i.id AND s.evidence_origin = 'victim_or_authority'))
				OR (i.evidence_level IN ('corroborated', 'disputed') AND NOT EXISTS (SELECT 1 FROM incident_evidence_sources s WHERE s.incident_id = i.id AND s.evidence_origin IN ('victim_or_authority', 'independent')))`);
		assert.deepEqual(broken.map((r) => r.id), [], 'Evidence level without a source of the required origin');
		// GUIDE.md §2: public type and primary RSIT pair must be compatible.
		const { rows: pairs } = await tx.query<{ id: string }>(`
			SELECT i.id FROM incidents i JOIN main_registry_incidents m ON m.id = i.id
			JOIN incident_classifications c ON c.incident_id = i.id AND c.is_primary
			WHERE NOT CASE i.incident_type::text
				WHEN 'data_leak' THEN c.subcategory IN ('data_leak', 'unauthorised_information_access')
				WHEN 'service_disruption' THEN c.category = 'availability'
				WHEN 'ransomware' THEN c.subcategory IN ('unauthorised_information_modification', 'data_leak')
				WHEN 'defacement' THEN c.subcategory = 'unauthorised_information_modification'
				WHEN 'account_takeover' THEN c.subcategory IN ('unprivileged_account_compromise', 'privileged_account_compromise')
				WHEN 'intrusion' THEN c.category IN ('intrusions', 'malicious_code', 'intrusion_attempts')
				WHEN 'fraud' THEN c.category = 'fraud'
				ELSE c.category = 'other' END`);
		assert.deepEqual(pairs.map((r) => r.id), [], 'Public type and primary RSIT pair do not match');
	});
	return { touched, added };
}

if (import.meta.main) {
	const [input, output] = process.argv.slice(2);
	if (!input || !output || input === output) throw new Error('Usage: base-corrections/apply.ts INPUT OUTPUT');
	const db = await PGlite.create({ loadDataDir: new Blob([await Bun.file(input).arrayBuffer()]) });
	await db.exec('SET search_path TO public, drizzle');
	const { touched, added } = await applyCorrections(db);
	await Bun.write(output, await db.dumpDataDir('gzip'));
	await db.close();
	console.log(JSON.stringify({ corrected: Object.fromEntries([...touched].map(([table, ids]) => [table, ids.size])), added: Object.fromEntries(added) }));
	process.exit(0);
}
