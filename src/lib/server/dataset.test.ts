/// <reference types="bun" />

import { describe, expect, test } from 'bun:test';

import { buildDatasetCsv, buildDatasetJson, CSV_COLUMNS, csvCell } from './dataset';
import type { RegistryExportRows } from './registry-export';

const SITE = 'https://registrociberve.com';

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
				name: 'Banco Ejemplo',
				sector: 'finance',
				victim_kind: 'organization',
				created_at: '2026-11-02T00:00:00.000Z',
				updated_at: '2026-11-02T00:00:00.000Z'
			}
		],
		incidentVictims: [
			{
				incident_id: 'inc-csv',
				victim_id: 'vic-1',
				name: 'Banco Ejemplo',
				sector: 'finance',
				incident_victim_role: 'direct_victim',
				created_at: '2026-11-02T00:00:00.000Z',
				updated_at: '2026-11-02T00:00:00.000Z'
			}
		],
		attackers: [],
		incidentAttackers: [],
		assets: [
			{ incident_id: 'inc-csv', asset_type: 'database', is_primary: true },
			{ incident_id: 'inc-csv', asset_type: 'website', is_primary: false }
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

	test('buildDatasetJson includes counts, crosswalks and incident metadata', () => {
		const out = buildDatasetJson(sampleRows(), SITE);
		expect(out.counts.incidents).toBe(1);
		expect(out.data_modified_at).toBe('2026-12-19T00:00:00.000Z');
		const inc = out.incidents[0];
		expect(inc.evidence_level_letter).toBe('B');
		expect(inc.admiralty_credibility?.code).toBe(2);
		expect(inc.assets[0].veris_asset_variety).toBe('S - Database');
		expect(inc.victims[0].stix_sectors).toEqual(['financial-services']);
		expect(inc.victims[0].nis2_sector).toEqual({ annex: 'I', sector: 'Banking' });
		expect(inc.attack_techniques[0].url).toBe('https://attack.mitre.org/techniques/T1190/');
	});

	test('buildDatasetCsv outputs header and properly escaped row', () => {
		const csv = buildDatasetCsv(sampleRows(), SITE);
		const header = csv.split('\r\n')[0];
		expect(header).toBe(CSV_COLUMNS.join(','));
		expect(csv).toContain('"Incidente ""doble"", con coma\ny salto"');
		expect(csv).toContain('S - Database');
		expect(csv).toContain('Annex I: Banking');
		expect(csv).toContain('T1190');
	});
});
