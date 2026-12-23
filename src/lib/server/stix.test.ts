/// <reference types="bun" />

import { describe, expect, test } from 'bun:test';

import type { RegistryExportRows } from './export-types';
import { computeDataModifiedAt, etagMatches, httpLastModifiedHeader, strongEtag } from './export-types';
import {
	buildStixBundle,
	REGISTRY_IDENTITY_ID,
	rowsForIncident,
	stixId,
	LICENSE_MARKING,
	TLP_WHITE,
	uuidv5
} from './stix';

const SITE = 'https://registrociberve.com';

function fixtureRows(): RegistryExportRows {
	return {
		incidents: [
			{
				id: 'inc-1',
				title: 'Desfiguración de portal público',
				description: 'Portal alterado con mensaje político.',
				incident_type: 'defacement',
				evidence_level: 'confirmed',
				evidence_level_reason: 'Confirmación oficial.',
				attribution_note: 'Reivindicación directa.',
				incident_date: '2024-08-01',
				actor_claim_date: '2024-08-01',
				public_report_date: '2024-08-02',
				created_at: '2026-06-24T10:00:00.000Z',
				updated_at: '2026-12-19T12:00:00.000Z'
			},
			{
				id: 'inc-2',
				title: 'Oferta en foro sin confirmación',
				description: null,
				incident_type: 'data_leak',
				evidence_level: 'claimed',
				evidence_level_reason: null,
				attribution_note: null,
				incident_date: null,
				actor_claim_date: '2024-08-05',
				public_report_date: '2024-08-06',
				created_at: '2026-06-24T11:00:00.000Z',
				updated_at: '2026-12-19T12:00:00.000Z'
			}
		],
		classifications: [
			{
				incident_id: 'inc-1',
				taxonomy: 'ENISA_RSIT',
				taxonomy_version: '1003',
				category: 'information_content_security',
				subcategory: 'unauthorised_information_modification',
				is_primary: true
			},
			{
				incident_id: 'inc-1',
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
				incident_id: 'inc-1',
				url: 'https://example.org/report',
				title: 'Reporte independiente',
				publisher_name: 'Observatorio',
				published_at: '2024-08-02',
				source_category: 'media',
				evidence_purpose: 'corroboration',
				evidence_origin: 'independent'
			}
		],
		victims: [
			{
				id: 'vic-1',
				name: 'Ministerio Ejemplo',
				sector: 'government',
				victim_kind: 'organization',
				created_at: '2026-06-24T10:00:00.000Z',
				updated_at: '2026-06-24T10:00:00.000Z'
			}
		],
		incidentVictims: [
			{
				incident_id: 'inc-1',
				victim_id: 'vic-1',
				name: 'Ministerio Ejemplo',
				sector: 'government',
				incident_victim_role: 'direct_victim',
				created_at: '2026-06-24T10:00:00.000Z',
				updated_at: '2026-06-24T10:00:00.000Z'
			}
		],
		attackers: [
			{
				id: 'att-1',
				name: 'Grupo Alfa',
				aliases: ['AlfaOps'],
				actor_type: 'hacktivist',
				actor_form: 'group',
				motivation: 'political',
				profile_summary: 'Colectivo hacktivista.',
				created_at: '2026-06-24T10:00:00.000Z',
				updated_at: '2026-06-24T10:00:00.000Z'
			},
			{
				id: 'att-2',
				name: 'Vendedor Foro',
				aliases: [],
				actor_type: 'criminal',
				actor_form: 'individual',
				motivation: 'financial',
				profile_summary: null,
				created_at: '2026-06-24T10:00:00.000Z',
				updated_at: '2026-06-24T10:00:00.000Z'
			}
		],
		incidentAttackers: [
			{
				incident_id: 'inc-1',
				attacker_id: 'att-1',
				name: 'Grupo Alfa',
				incident_role: 'perpetrator',
				attribution_basis: 'actor_claim',
				attribution_confidence: 'medium',
				claim_source_id: 'src-1',
				created_at: '2026-06-24T10:00:00.000Z',
				updated_at: '2026-06-24T10:00:00.000Z'
			},
			{
				incident_id: 'inc-1',
				attacker_id: 'att-2',
				name: 'Vendedor Foro',
				incident_role: 'facilitator',
				attribution_basis: 'forum_listing',
				attribution_confidence: 'low',
				claim_source_id: null,
				created_at: '2026-06-24T10:00:00.000Z',
				updated_at: '2026-06-24T10:00:00.000Z'
			}
		],
		assets: [
			{ incident_id: 'inc-1', asset_type: 'website', is_primary: true },
			{ incident_id: 'inc-2', asset_type: 'unknown', is_primary: true }
		],
		impacts: [{ incident_id: 'inc-1', theft_claimed: true, exposure_confirmed: null, updated_at: '2026-11-02T00:00:00.000Z' }],
		exposure: [
			{
				incident_id: 'inc-1', basis: 'claimed', unit: 'records', amount: 30_000_000, in_total: true, overlap_group: 'identity',
				source_id: null, evidence_location: 'description', evidence_quote: '30 millones de registros', note: null, updated_at: '2026-11-02T00:00:00.000Z'
			}
		],
		techniques: [
			{
				id: 'tech-1',
				incident_id: 'inc-1',
				attack_id: 'T1491.002',
				attack_name: 'External Defacement',
				tactic: 'impact',
				attack_version: '20.1',
				confidence_level: 'medium',
				source_id: 'src-1',
				created_at: '2026-12-19T12:00:00.000Z',
				updated_at: '2026-12-19T12:00:00.000Z'
			}
		],
		campaigns: [
			{
				id: 'camp-1',
				name: '#OpEjemplo (2024)',
				aliases: ['#OpEjemplo'],
				description: 'Campaña coordinada de prueba.',
				created_at: '2026-12-19T12:00:00.000Z',
				updated_at: '2026-12-19T12:00:00.000Z'
			}
		],
		incidentCampaigns: [
			{
				incident_id: 'inc-1',
				campaign_id: 'camp-1',
				source_id: 'src-1',
				created_at: '2026-12-19T12:00:00.000Z',
				updated_at: '2026-12-19T12:00:00.000Z'
			}
		]
	};
}

describe('STIX 2.1 bundle export', () => {
	test('uuidv5 produces deterministic RFC 4122 v5 UUIDs', () => {
		const a = uuidv5('incident:inc-1');
		const b = uuidv5('incident:inc-1');
		expect(a).toBe(b);
		expect(a).toMatch(/^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/);
	});

	test('full bundle includes SDOs, markings, crosswalks and derived campaign relationships', () => {
		const bundle = buildStixBundle(fixtureRows(), { siteUrl: SITE });
		expect(bundle).not.toBeNull();
		expect(bundle!.type).toBe('bundle');
		expect(bundle!.id).toMatch(/^bundle--/);

		const objects = bundle!.objects;
		expect(objects[0]).toEqual(TLP_WHITE);
		expect(objects[1]).toEqual(LICENSE_MARKING);
		for (const object of objects.filter((o) => o.type !== 'marking-definition')) {
			expect(object.object_marking_refs).toEqual([TLP_WHITE.id, LICENSE_MARKING.id]);
		}
		expect(objects.find((o) => o.id === REGISTRY_IDENTITY_ID)?.type).toBe('identity');

		const incident = objects.find((o) => o.id === stixId('incident', 'inc-1'))!;
		expect(incident.x_rcve_evidence_level_letter).toBe('A');
		expect(incident.x_rcve_admiralty_credibility).toBe(1);
		expect(incident.kill_chain_phases).toEqual([
			{ kill_chain_name: 'mitre-attack', phase_name: 'impact' }
		]);
		expect(incident.x_rcve_assets).toEqual([
			{ asset_type: 'website', is_primary: true, veris_asset_variety: 'S - Web application' }
		]);

		const victim = objects.find((o) => o.id === stixId('identity', 'victim:vic-1'))!;
		expect(victim.sectors).toEqual(['government']);
		expect(victim.x_rcve_nis2_sector).toEqual({ annex: 'I', sector: 'Public administration' });

		const actor = objects.find((o) => o.id === stixId('threat-actor', 'att-1'))!;
		expect(actor.threat_actor_types).toEqual(['activist']);
		expect(actor.primary_motivation).toBe('ideology');

		const campaign = objects.find((o) => o.id === stixId('campaign', 'camp-1'))!;
		expect(campaign.external_references).toEqual([
			{ source_name: 'RegistroCiberVE', url: `${SITE}/campanas/camp-1`, external_id: 'camp-1' }
		]);

		const rels = objects.filter((o) => o.type === 'relationship');
		const derived = rels.filter((r) => r.x_rcve_derived === true);
		expect(derived.map((r) => r.relationship_type).sort()).toEqual([
			'attributed-to',
			'targets',
			'uses'
		]);
		// Facilitator (att-2) must NOT produce a campaign attributed-to relationship.
		const attributedTargets = derived
			.filter((r) => r.relationship_type === 'attributed-to')
			.map((r) => r.target_ref);
		expect(attributedTargets).toEqual([stixId('threat-actor', 'att-1')]);

		// STIX forbids empty lists and null values on exported properties.
		for (const obj of objects) {
			for (const value of Object.values(obj)) {
				expect(value).not.toBeNull();
				expect(value).not.toBeUndefined();
				if (Array.isArray(value)) expect(value.length).toBeGreaterThan(0);
			}
		}
	});

	test('single-incident scoping omits unrelated objects and partial derived campaign links', () => {
		const rows = fixtureRows();
		expect(rowsForIncident(rows, 'missing')).toBeNull();
		expect(buildStixBundle(rows, { siteUrl: SITE, incidentId: 'missing' })).toBeNull();

		const single = buildStixBundle(rows, { siteUrl: SITE, incidentId: 'inc-1' })!;
		expect(single.objects.filter((o) => o.type === 'incident')).toHaveLength(1);
		expect(single.objects.filter((o) => o.x_rcve_derived === true)).toHaveLength(0);
	});

	test('derived campaign targets exclude indirect victims', () => {
		const rows = fixtureRows();
		rows.victims.push({
			id: 'vic-indirect',
			name: 'Subsidiaria Indirecta',
			sector: 'telecommunications',
			victim_kind: 'organization',
			created_at: '2026-06-24T10:00:00.000Z',
			updated_at: '2026-06-24T10:00:00.000Z'
		});
		rows.incidentVictims.push({
			incident_id: 'inc-1',
			victim_id: 'vic-indirect',
			name: 'Subsidiaria Indirecta',
			sector: 'telecommunications',
			incident_victim_role: 'indirect_victim',
			created_at: '2026-06-24T10:00:00.000Z',
			updated_at: '2026-06-24T10:00:00.000Z'
		});
		const bundle = buildStixBundle(rows, { siteUrl: SITE })!;
		const derivedTargets = bundle.objects
			.filter((o) => o.type === 'relationship' && o.x_rcve_derived === true && o.relationship_type === 'targets')
			.map((o) => o.target_ref);
		expect(derivedTargets).toEqual([stixId('identity', 'victim:vic-1')]);
		// Indirect victim is still preserved via the incident related-to link.
		const incidentVictimRels = bundle.objects.filter(
			(o) =>
				o.type === 'relationship' &&
				o.x_rcve_relationship === 'victim' &&
				o.target_ref === stixId('identity', 'victim:vic-indirect')
		);
		expect(incidentVictimRels).toHaveLength(1);
		expect(incidentVictimRels[0].x_rcve_victim_role).toBe('indirect_victim');
	});

	test('incident modified reflects child-row timestamps and bundle id reflects content changes', () => {
		const base = fixtureRows();
		base.assets[0].updated_at = '2026-12-20T15:00:00.000Z';
		const b1 = buildStixBundle(base, { siteUrl: SITE })!;
		const inc1 = b1.objects.find((o) => o.id === stixId('incident', 'inc-1'))!;
		expect(inc1.modified).toBe('2026-12-20T15:00:00.000Z');

		const mutated = fixtureRows();
		mutated.assets[0].updated_at = '2026-12-20T15:00:00.000Z';
		mutated.sources[0].title = 'Reporte independiente corregido';
		const b2 = buildStixBundle(mutated, { siteUrl: SITE })!;
		expect(b2.id).not.toBe(b1.id);
	});

	test('export metadata includes all child tables, clamps future Last-Modified, and matches ETags', () => {
		const rows = fixtureRows();
		rows.assets[0].updated_at = '2026-12-21T01:00:00.000Z';
		expect(computeDataModifiedAt(rows)).toBe('2026-12-21T01:00:00.000Z');

		const now = new Date('2026-12-19T17:00:00.000Z');
		expect(httpLastModifiedHeader('2026-12-19T22:00:00.000Z', now)).toBe(now.toUTCString());
		expect(httpLastModifiedHeader('2026-12-19T12:00:00.000Z', now)).toBe(
			new Date('2026-12-19T12:00:00.000Z').toUTCString()
		);

		const tag = strongEtag('hello');
		expect(etagMatches(tag, tag)).toBe(true);
		expect(etagMatches(`W/${tag}`, tag)).toBe(true);
		expect(etagMatches('"other"', tag)).toBe(false);
	});
});
