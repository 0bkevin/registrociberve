/// <reference types="bun" />

import { describe, expect, test } from 'bun:test';

import { buildDatasetCsv, buildDatasetJson, CSV_COLUMNS, csvCell } from './dataset';
import type { RegistryExportRows } from './export-types';

const SITE = 'https://registrociberve.com';

function parseCsvRow(line: string): string[] {
	const cells: string[] = [];
	let current = '';
	let inQuotes = false;
	for (let i = 0; i < line.length; i++) {
		const ch = line[i];
		if (inQuotes) {
			if (ch === '"' && line[i + 1] === '"') {
				current += '"';
				i++;
			} else if (ch === '"') {
				inQuotes = false;
			} else {
				current += ch;
			}
		} else if (ch === '"') {
			inQuotes = true;
		} else if (ch === ',') {
			cells.push(current);
			current = '';
		} else {
			current += ch;
		}
	}
	cells.push(current);
	return cells;
}

function sampleRows(): RegistryExportRows {
	return {
		incidents: [
			{
				id: 'inc-csv',
				title: 'Incidente "doble", con coma\ny salto',
				description: 'Descripción de prueba.',
				incident_type: 'data_leak',
				evidence_level: 'corroborated',
				evidence_level_reason: null,
				attribution_note: null,
				incident_date: '2026-11-01',
				actor_claim_date: null,
				public_report_date: '2026-11-02',
				created_at: '2026-11-02T00:00:00.000Z',
				updated_at: '2026-12-19T00:00:00.000Z'
			}
		],
		classifications: [
			{
				incident_id: 'inc-csv',
				taxonomy: 'ENISA_RSIT',
				taxonomy_version: '1003',
				category: 'information_content_security',
				subcategory: 'data_leak',
				is_primary: true
			},
			{
				incident_id: 'inc-csv',
				taxonomy: 'ENISA_RSIT',
				taxonomy_version: '1003',
				category: 'availability',
				subcategory: 'outage',
				is_primary: false
			}
		],
		sources: [
			{
				id: 'src-1',
				incident_id: 'inc-csv',
				url: 'https://example.org/1',
				title: 'Nota 1',
				publisher_name: 'Medio',
				published_at: '2026-11-02',
				source_category: 'media',
				evidence_purpose: 'corroboration',
				evidence_origin: 'independent'
			}
		],
		victims: [
			{
				id: 'vic-1',
				name: 'Bolsa de Valores Ejemplo',
				sector: 'finance',
				victim_kind: 'organization',
				created_at: '2026-11-02T00:00:00.000Z',
				updated_at: '2026-11-02T00:00:00.000Z'
			},
			{
				id: 'vic-2',
				name: 'Ministerio Ejemplo',
				sector: 'government',
				victim_kind: 'organization',
				created_at: '2026-11-02T00:00:00.000Z',
				updated_at: '2026-11-02T00:00:00.000Z'
			}
		],
		incidentVictims: [
			{
				incident_id: 'inc-csv',
				victim_id: 'vic-1',
				name: 'Bolsa de Valores Ejemplo',
				sector: 'finance',
				incident_victim_role: 'direct_victim',
				created_at: '2026-11-02T00:00:00.000Z',
				updated_at: '2026-11-02T00:00:00.000Z'
			},
			{
				incident_id: 'inc-csv',
				victim_id: 'vic-2',
				name: 'Ministerio Ejemplo',
				sector: 'government',
				incident_victim_role: 'indirect_victim',
				created_at: '2026-11-02T00:00:00.000Z',
				updated_at: '2026-11-02T00:00:00.000Z'
			}
		],
		attackers: [
			{
				id: 'att-1',
				name: 'J Group (reclamante atribuido; identidad incierta)',
				aliases: [],
				actor_type: 'criminal',
				actor_form: 'group',
				motivation: 'financial',
				profile_summary: null,
				created_at: '2026-11-02T00:00:00.000Z',
				updated_at: '2026-11-02T00:00:00.000Z'
			},
			{
				id: 'att-2',
				name: 'Vendedor Secundario',
				aliases: [],
				actor_type: 'criminal',
				actor_form: 'individual',
				motivation: 'financial',
				profile_summary: null,
				created_at: '2026-11-02T00:00:00.000Z',
				updated_at: '2026-11-02T00:00:00.000Z'
			}
		],
		incidentAttackers: [
			{
				incident_id: 'inc-csv',
				attacker_id: 'att-1',
				name: 'J Group (reclamante atribuido; identidad incierta)',
				incident_role: 'perpetrator',
				attribution_basis: 'actor_claim',
				attribution_confidence: 'low',
				claim_source_id: 'src-1',
				created_at: '2026-11-02T00:00:00.000Z',
				updated_at: '2026-11-02T00:00:00.000Z'
			},
			{
				incident_id: 'inc-csv',
				attacker_id: 'att-2',
				name: 'Vendedor Secundario',
				incident_role: 'perpetrator',
				attribution_basis: 'actor_claim',
				attribution_confidence: 'low',
				claim_source_id: null,
				created_at: '2026-11-02T00:00:00.000Z',
				updated_at: '2026-11-02T00:00:00.000Z'
			}
		],
		assets: [
			{
				incident_id: 'inc-csv',
				asset_type: 'database',
				is_primary: true,
				source_id: 'src-1',
				evidence_location: 'source',
				updated_at: '2026-12-19T05:00:00.000Z'
			},
			{
				incident_id: 'inc-csv',
				asset_type: 'website',
				is_primary: false,
				source_id: null,
				evidence_location: 'description',
				updated_at: '2026-12-19T05:00:00.000Z'
			}
		],
		impacts: [{ incident_id: 'inc-csv', theft_claimed: true, exposure_confirmed: null, updated_at: '2026-11-02T00:00:00.000Z' }],
		exposure: [
			{
				incident_id: 'inc-csv', basis: 'claimed', unit: 'records', amount: 30_000_000, in_total: true, overlap_group: 'identity',
				source_id: null, evidence_location: 'description', evidence_quote: '30 millones de registros', note: null, updated_at: '2026-11-02T00:00:00.000Z'
			}
		],
		techniques: [
			{
				id: 't-1',
				incident_id: 'inc-csv',
				attack_id: 'T1190',
				attack_name: 'Exploit Public-Facing Application',
				tactic: 'initial-access',
				attack_version: '20.1',
				confidence_level: 'medium',
				source_id: 'src-1',
				created_at: '2026-12-19T00:00:00.000Z',
				updated_at: '2026-12-19T00:00:00.000Z'
			}
		],
		campaigns: [],
		incidentCampaigns: []
	};
}

describe('dataset export', () => {
	test('csvCell escapes commas, quotes and newlines per RFC 4180', () => {
		expect(csvCell(null)).toBe('');
		expect(csvCell('plain')).toBe('plain');
		expect(csvCell('a,b')).toBe('"a,b"');
		expect(csvCell('say "hi"')).toBe('"say ""hi"""');
		expect(csvCell('line1\nline2')).toBe('"line1\nline2"');
	});

	test('buildDatasetJson includes counts, provenance, conservative NIS2 crosswalks and latest child timestamp', () => {
		const out = buildDatasetJson(sampleRows(), SITE);
		expect(out.counts.incidents).toBe(1);
		expect(out.license.id).toBe('CC-BY-4.0');
		expect(out.data_modified_at).toBe('2026-12-19T05:00:00.000Z');
		const inc = out.incidents[0];
		expect(inc.evidence_level_letter).toBe('B');
		expect(inc.admiralty_credibility?.code).toBe(2);
		expect(inc.assets[0]).toEqual({
			asset_type: 'database',
			is_primary: true,
			veris_asset_variety: 'S - Database',
			evidence_location: 'source',
			source_id: 'src-1'
		});
		expect(inc.victims[0].stix_sectors).toEqual(['financial-services']);
		expect(inc.victims[0].nis2_sector).toBeNull();
		expect(inc.victims[1].nis2_sector).toEqual({ annex: 'I', sector: 'Public administration' });
		expect(inc.attack_techniques[0].url).toBe('https://attack.mitre.org/techniques/T1190/');
		expect(inc.exposure).toMatchObject({ theft_claimed: true, confirmed: null, figures: [{ basis: 'claimed', unit: 'records', amount: 30_000_000, overlap_group: 'identity' }] });
	});

	test('buildDatasetCsv encodes multi-value cells as lossless JSON arrays with positional correspondence', () => {
		const csv = buildDatasetCsv(sampleRows(), SITE);
		const header = csv.split('\r\n')[0];
		expect(header).toBe(CSV_COLUMNS.join(','));
		expect(csv).toContain('"Incidente ""doble"", con coma\ny salto"');

		// Re-join the embedded-newline row to parse columns accurately.
		const dataLine = csv.slice(header.length + 2, -2);
		const cells = parseCsvRow(dataLine);
		expect(cells).toHaveLength(CSV_COLUMNS.length);

		const byCol = Object.fromEntries(CSV_COLUMNS.map((col, idx) => [col, cells[idx]]));
		expect(JSON.parse(byCol.attackers)).toEqual([
			'J Group (reclamante atribuido; identidad incierta)',
			'Vendedor Secundario'
		]);
		expect(JSON.parse(byCol.attacker_roles)).toEqual(['perpetrator', 'perpetrator']);
		expect(JSON.parse(byCol.attribution_confidences)).toEqual(['low', 'low']);
		expect(JSON.parse(byCol.victims)).toEqual(['Bolsa de Valores Ejemplo', 'Ministerio Ejemplo']);
		expect(JSON.parse(byCol.victim_sectors)).toEqual(['finance', 'government']);
		expect(JSON.parse(byCol.victim_nis2_sectors)).toEqual(['Annex I: Public administration']);
		expect(JSON.parse(byCol.attack_techniques)).toEqual(['T1190']);
		expect([byCol.theft_claimed, byCol.exposure_confirmed]).toEqual(['true', '']);
		expect(JSON.parse(byCol.exposure_figures)).toEqual([{ basis: 'claimed', unit: 'records', amount: 30_000_000, in_total: true, overlap_group: 'identity' }]);
	});
});
