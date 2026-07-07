BEGIN;

-- Manual/agent audit integration for batches 002-004.
-- Integrates only concrete corrections supported by reviewed public evidence.
-- Actor claims remain unconfirmed unless a victim/official source or independent technical validation supports them.

-- Batch 002 source metadata corrections.
DELETE FROM incident_evidence_sources
WHERE id = 'VD34BM_aOzTmWDfZz0jPc';

UPDATE incident_evidence_sources
SET
	url = 'https://thedailytechfeed.com/june-02-2026-daily-cybersecurity-threat-report/',
	publisher_name = 'The Daily Tech Feed',
	title = '[June-02-2026] Daily Cybersecurity Threat Report',
	uncertainty_explanation = 'Corrected during manual audit: previous t.co target was stored, but the resolved public source is The Daily Tech Feed. This corroborates the SENIAT claim but does not confirm authenticity.',
	updated_at = now()
WHERE id = 'Cac3SQs-dWQfI6dnI-JG3';

UPDATE incident_evidence_sources
SET
	source_category = 'security_research',
	confidence_level = 'medium',
	uncertainty_explanation = 'Ransomware.live indexes a leak-site claim; it is not an official victim statement or independent forensic confirmation.',
	updated_at = now()
WHERE id = 'dQjsRMEbbLL2eJFtvWGKt';

UPDATE incident_evidence_sources
SET
	evidence_purpose = 'corroborating',
	confidence_level = 'low',
	uncertainty_explanation = 'Stored X URL was not publicly verifiable beyond generic metadata during audit; corroboration comes from public social monitoring and remains unconfirmed.',
	updated_at = now()
WHERE id = 'xlTe3QmVaoKcKpWhKYAs8';

UPDATE incident_attackers
SET
	observed_malware_type = 'ransomware',
	observed_malware_family = 'thegentlemen',
	updated_at = now()
WHERE incident_id = 'VlEwvjCBWzWWVaXuVCKP2'
	AND attacker_id = 'l7MQWgRl5v85lJsHzZQ_f';

UPDATE incident_impacts
SET
	exposed_data_types = '["phone_numbers", "subscriber_identity_data", "account_metadata"]'::jsonb,
	impact_description = 'Unconfirmed claim of a Movistar Venezuela 2026 database leak with 4.15M alleged records. Public sources are forum or monitoring reports, not official confirmation or forensic validation.',
	updated_at = now()
WHERE incident_id = 'W4lrlzhOG90zuhbxGMPr5';

UPDATE incident_impacts
SET
	systems_impacted = true,
	exposed_record_count = 11500,
	affected_person_count = 7500,
	exposed_data_types = '["subscriber_profile_data", "contact_data", "network_device_metadata", "infrastructure_location_metadata"]'::jsonb,
	affected_system_types = '["uisp_network_management_panel", "olt_gpon_fiber_infrastructure"]'::jsonb,
	impact_description = 'Unconfirmed claim of exposure of 7,500 users and 4,000 OLT/GPON assets for CANTV ABA Ultra. No official confirmation or independent technical validation was found.',
	updated_at = now()
WHERE incident_id = 'p5tNkLSwcRYS-w5hhzwqy';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	information_impact = 'sensitive_personal_data',
	affected_scope = 'multiple_users',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'The public claim alleges exposure of subscriber and network-device metadata for a telecom access service. No official or technical validation was found.',
	updated_at = now()
WHERE incident_id = 'p5tNkLSwcRYS-w5hhzwqy';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	systems_impacted = true,
	exposed_record_count = 5000000,
	exposed_data_types = '["identity_data", "contact_data", "financial_account_metadata", "merchant_profile_data", "payment_terminal_metadata"]'::jsonb,
	affected_system_types = '["payment_processing_database"]'::jsonb,
	impact_description = 'Extraofficial and unconfirmed public reports describe a claim of more than 5M records associated with Consorcio Credicard customers and merchants. No official statement or independent validation was found.',
	updated_at = now()
WHERE incident_id = 'sHT52nWrOjrrm_Y6wGYHT';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	information_impact = 'sensitive_personal_data',
	affected_scope = 'national',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'High potential impact if authentic due to payment-processing, customer and merchant data categories and reported scale; public evidence remains media/social reporting, not official or forensic confirmation.',
	updated_at = now()
WHERE incident_id = 'sHT52nWrOjrrm_Y6wGYHT';

-- Batch 003 corrections.
UPDATE incident_impacts
SET
	people_impacted = false,
	systems_impacted = true,
	exposed_data_types = '["infrastructure_documentation", "network_maps", "fiber_routes", "gps_coordinates", "regulatory_permits", "contracts", "legal_tax_records"]'::jsonb,
	exposed_file_types = '["kmz", "dwg"]'::jsonb,
	affected_system_types = '["isp_network_documentation", "fiber_network_maps", "school_connectivity_project_records"]'::jsonb,
	impact_description = 'Public VECERT/X reporting supports an unconfirmed actor claim of sensitive ISP infrastructure documentation exposure for 360NET C.A.; no official confirmation or operational outage was found.',
	updated_at = now()
WHERE incident_id = '46IsQOWu3K4CIxB9dTSwC';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	information_impact = 'proprietary_data',
	critical_service_impact = 'potential',
	confidence_level = 'low',
	rationale = 'Infrastructure documentation exposure would be sensitive if authentic, but public evidence remains a low-confidence OSINT/actor-claim report.',
	updated_at = now()
WHERE incident_id = '46IsQOWu3K4CIxB9dTSwC';

UPDATE incident_impacts
SET
	exposed_record_count = 48692000,
	impact_description = 'Unverified L4TAMFUCKERS/GordonFreeman bundled claim: SAIME about 35.2M biographical records, SAREN about 13.4M birth-certificate/civil-registry documents, and Carnet Fronterizo about 92K records. No official confirmation or independent authenticity validation was found.',
	updated_at = now()
WHERE incident_id = 'y3gqgb0mfajM5DddGQAF4';

UPDATE incident_attackers
SET
	aliases = '["Izanagi", "YoSoyGroot", "L4TAMFUCKERS"]'::jsonb,
	updated_at = now()
WHERE incident_id = 'y3gqgb0mfajM5DddGQAF4'
	AND attacker_id = 'hzZuA28kxDmr21I5NkLrE';

UPDATE incident_attackers
SET
	aliases = '["L4TAMFUCKERS", "Izanagi", "cantpwn", "YoSoyGroot"]'::jsonb,
	updated_at = now()
WHERE incident_id = 'MI2toi6FSKEMLPkCb8NE7'
	AND attacker_id = 'hzZuA28kxDmr21I5NkLrE';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exposed_record_count = 195104,
	exposed_data_types = '["biometric_data", "identity_records", "military_service_records", "financial_records", "family_member_records", "residential_location_data"]'::jsonb,
	people_impacted = true,
	confidentiality_impacted = true,
	impact_description = 'Public OSINT/X reporting claims IPSFA database exposure affecting military personnel and family-member records, including biometric, identity, military, financial and residential-location data. No official confirmation was found.',
	updated_at = now()
WHERE incident_id = 'Yb_FnBUQT8m13YftC7m1L';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	affected_scope = 'organization',
	information_impact = 'government_sensitive',
	critical_service_impact = 'potential',
	public_confidence_impact = 'significant',
	confidence_level = 'low',
	rationale = 'The claim involves military social-protection records with biometric, identity, financial and family-member data. Evidence is a public OSINT/social report, not official confirmation.',
	updated_at = now()
WHERE incident_id = 'Yb_FnBUQT8m13YftC7m1L';

INSERT INTO incident_attackers (
	incident_id,
	attacker_id,
	name,
	aliases,
	incident_role,
	attribution_confidence,
	attribution_basis,
	claim_source_id,
	observed_summary
) VALUES (
	'Yb_FnBUQT8m13YftC7m1L',
	'hzZuA28kxDmr21I5NkLrE',
	'GordonFreeman',
	'["L4TAMFUCKERS"]'::jsonb,
	'claimed_actor',
	'low',
	'researcher_assessment',
	'3AEwPUA9RCCMYoPqvNosL',
	'Public OSINT/social report names GordonFreeman with the IPSFA claim; no direct actor source or official confirmation was found.'
) ON CONFLICT (incident_id, attacker_id) DO UPDATE SET
	aliases = EXCLUDED.aliases,
	incident_role = EXCLUDED.incident_role,
	attribution_confidence = EXCLUDED.attribution_confidence,
	attribution_basis = EXCLUDED.attribution_basis,
	claim_source_id = EXCLUDED.claim_source_id,
	observed_summary = EXCLUDED.observed_summary,
	updated_at = now();

UPDATE victims
SET
	public_service = false,
	criticality = 'important',
	updated_at = now()
WHERE id = '_TKmzjSDaGz1cjCn-Tqwg';

UPDATE incident_victims
SET
	public_service = false,
	criticality = 'important',
	updated_at = now()
WHERE incident_id = '0c_9p24sq6-JtiM-Rxjqz'
	AND victim_id = '_TKmzjSDaGz1cjCn-Tqwg';

UPDATE incident_impacts
SET
	impact_description = 'Payload ransomware trackers list Meditron C.A. as a claimed victim. Public sources support a leak-site/ransomware claim, but no public confirmation of encryption, outage, data authenticity or 102 GB volume was verified.',
	updated_at = now()
WHERE incident_id = '0c_9p24sq6-JtiM-Rxjqz';

UPDATE incident_impacts
SET
	systems_impacted = true,
	exposed_data_types = '["passenger_name_records", "customer_contact_data", "employee_identity_documents", "sql_databases", "internal_reports", "network_topology", "flight_operations_data"]'::jsonb,
	affected_system_types = '["kiu_reservation_dispatch", "mapas_2_network", "network_core", "backup_systems"]'::jsonb,
	impact_description = 'Public OSINT reports an unverified actor claim of 165 GB exfiltration and operational-system access at Conviasa, including PNR/customer data, SQL databases, internal reports, network topology and KIU/MAPAS-2 systems. No official confirmation was found.',
	updated_at = now()
WHERE incident_id = 'U6WPMk6VEh1tRm8iDLgiE';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	affected_scope = 'organization',
	functional_impact = 'unknown',
	information_impact = 'sensitive_personal_data',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'The public claim involves passenger/customer data and airline operational systems, but remains an unconfirmed actor/media report.',
	updated_at = now()
WHERE incident_id = 'U6WPMk6VEh1tRm8iDLgiE';

INSERT INTO incident_attackers (
	incident_id,
	attacker_id,
	name,
	aliases,
	incident_role,
	attribution_confidence,
	attribution_basis,
	claim_source_id,
	observed_summary
) VALUES (
	'U6WPMk6VEh1tRm8iDLgiE',
	'hzZuA28kxDmr21I5NkLrE',
	'GordonFreeman',
	'["Shukaku_Daemon"]'::jsonb,
	'claimed_actor',
	'low',
	'researcher_assessment',
	'720gppq3YRJc_XnL4WJ8s',
	'Public monitoring names GordonFreeman with Shukaku_Daemon in the Conviasa claim; no official confirmation was found.'
) ON CONFLICT (incident_id, attacker_id) DO UPDATE SET
	aliases = EXCLUDED.aliases,
	incident_role = EXCLUDED.incident_role,
	attribution_confidence = EXCLUDED.attribution_confidence,
	attribution_basis = EXCLUDED.attribution_basis,
	claim_source_id = EXCLUDED.claim_source_id,
	observed_summary = EXCLUDED.observed_summary,
	updated_at = now();

DELETE FROM incident_attackers
WHERE incident_id = 'U6WPMk6VEh1tRm8iDLgiE'
	AND attacker_id = 'UFclUDqtixWulbmulGaQ-';

UPDATE incident_impacts
SET
	exposed_record_count = 3000000,
	exposed_data_types = '["national_id_numbers", "names", "sex", "date_of_birth", "phone_numbers", "state_municipality", "health_center_affiliation"]'::jsonb,
	exfiltration_claimed = true,
	impact_description = 'Public OSINT reports an unverified [Mod] Tanaka claim of about 3M Farmapatria citizen/pharmacy records in JSON format. No official confirmation or independent authenticity validation was found.',
	updated_at = now()
WHERE incident_id = 'fHn-CfDb6wWFj3ftxdkNJ';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	affected_scope = 'national',
	information_impact = 'sensitive_personal_data',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'The public claim alleges a large state-linked pharmacy/citizen dataset with identifiers and health-center affiliation fields. Evidence is unconfirmed OSINT reporting.',
	updated_at = now()
WHERE incident_id = 'fHn-CfDb6wWFj3ftxdkNJ';

-- Batch 004 corrections.
UPDATE incident_verifications
SET
	strongest_source_url = 'https://darkforums.ru/Thread-credix-net-Fibextelecom-credit-service-Data-leak-44548-rows-Venezuela',
	updated_at = now()
WHERE incident_id = 'W-il9FSVwlPWd8kJoAUUm';

UPDATE incident_impacts
SET
	exposed_data_types = '["employee_records", "admin_records", "email_addresses", "password_hashes", "system_administration_details"]'::jsonb,
	impact_description = 'Forum and monitoring sources support an unconfirmed SmartBuy employee/admin database dump claim, including employee/admin records, emails, password hashes and system administration details. Public evidence reviewed did not support customer records.',
	updated_at = now()
WHERE incident_id = 'L5V1o_pVhQ9HJAgiZQbJp';

UPDATE incident_evidence_sources
SET
	published_at = '2026-04-15',
	updated_at = now()
WHERE id = 'pgJ4q2O6h7qSejqAyD-WS';

UPDATE incident_impacts
SET
	data_impacted = true,
	exfiltration_claimed = true,
	confidentiality_impacted = true,
	exposed_data_types = '["operational_technology_data", "grid_maps", "recovery_sequences", "protection_logic"]'::jsonb,
	impact_description = 'Sources support an extraordinary actor claim against SEN/CORPOELEC involving SCADA/OT access and alleged critical-data exfiltration. They do not verify actual control, disruption or technical authenticity.',
	updated_at = now()
WHERE incident_id = '4nlch1dTjv2LHI_Pb_srO';

UPDATE incident_severity_assessments
SET
	information_impact = 'government_sensitive',
	confidence_level = 'low',
	rationale = 'If authentic, the claimed SCADA/OT and grid-recovery material would be government-sensitive critical-infrastructure data. Public evidence remains an unverified actor claim.',
	updated_at = now()
WHERE incident_id = '4nlch1dTjv2LHI_Pb_srO';

UPDATE incident_impacts
SET
	exposed_record_count = 7697654,
	impact_description = 'Sources support an unconfirmed malconguerra2 claim involving MRW Venezuela shipping/logistics records, contact information and payment/shipment metadata. The visible record count is 7,697,654; no official confirmation was found.',
	updated_at = now()
WHERE incident_id = 'VXbVQQ0ZLMSuH-O4VfyAl';

UPDATE incident_evidence_sources
SET
	published_at = '2026-04-15',
	updated_at = now()
WHERE id = 'BvX-4Tf_9xzkL6iQ49eDh';

UPDATE incident_impacts
SET
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	data_impacted = NULL,
	people_impacted = NULL,
	impact_description = 'VECERT indexes a BlackHexBrotherHood CPNB Venezuela post dated 2026-04-09; no non-Telegram public source verifies dataset contents, file names, payroll details or exposed data categories.',
	updated_at = now()
WHERE incident_id = 'navzYsYJHxV_TTY4S-w4H';

DELETE FROM incident_evidence_sources
WHERE id = 'SV3XFuOzzEfQO21Tjr3gM';

UPDATE incident_date_summaries
SET
	attacker_claimed_at = '2026-04-14',
	updated_at = now()
WHERE incident_id = 'RtWkIdDOBivtUrZ-bt8g9';

UPDATE incident_impacts
SET
	exposed_data_types = '["sensitive_data_unspecified"]'::jsonb,
	impact_description = 'Public ransomware reporting supports a Qilin claim against BNC. The reviewed public text/images did not support specific passport, account, date-of-birth or ID-card categories; no official BNC confirmation or verified dataset sample was found.',
	updated_at = now()
WHERE incident_id = 'ZIJpwH6ybmc9xcCj7aE3s';

UPDATE incident_severity_assessments
SET
	information_impact = 'suspected',
	rationale = 'Qilin ransomware reporting against a bank justifies high severity as a claim, but public sources reviewed did not validate specific sensitive-data categories, encryption or outage.',
	updated_at = now()
WHERE incident_id = 'ZIJpwH6ybmc9xcCj7aE3s';

UPDATE incident_impacts
SET
	exposed_record_count = 26588178,
	exposed_data_types = '["raffle_transactions", "payment_records", "buyer_contact_information", "ticket_order_metadata", "payment_references"]'::jsonb,
	impact_description = 'DarkForums actor claim supports generic Venezuelan raffle/prize-draw platform data exposure, including 25,715,841 raffle records and 872,337 payment records. No official confirmation and no clear single legal victim were found.',
	updated_at = now()
WHERE incident_id = 'c-pMalXMyanDpySaZtJXj';

UPDATE incident_date_summaries
SET
	primary_timeline_date = '2026-04-04',
	attacker_claimed_at = '2026-04-04',
	publicly_reported_at = '2026-04-04',
	updated_at = now()
WHERE incident_id = 'c-pMalXMyanDpySaZtJXj';

UPDATE incident_evidence_sources
SET
	published_at = '2026-04-04',
	updated_at = now()
WHERE id = 'KbjukYY2l3QMYakI-4mcl';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'The claim involves large-scale raffle and payment records with buyer/contact and payment-reference data. It remains a single unconfirmed actor claim without a clear legal victim.',
	updated_at = now()
WHERE incident_id = 'c-pMalXMyanDpySaZtJXj';

WITH touched_incidents(id) AS (
	VALUES
		('cn6r31fd9pAfncxYnCb30'),
		('VlEwvjCBWzWWVaXuVCKP2'),
		('l4lRNuFi3Yqdq3Fpp9Gpb'),
		('W4lrlzhOG90zuhbxGMPr5'),
		('p5tNkLSwcRYS-w5hhzwqy'),
		('sHT52nWrOjrrm_Y6wGYHT'),
		('46IsQOWu3K4CIxB9dTSwC'),
		('y3gqgb0mfajM5DddGQAF4'),
		('MI2toi6FSKEMLPkCb8NE7'),
		('Yb_FnBUQT8m13YftC7m1L'),
		('0c_9p24sq6-JtiM-Rxjqz'),
		('U6WPMk6VEh1tRm8iDLgiE'),
		('fHn-CfDb6wWFj3ftxdkNJ'),
		('W-il9FSVwlPWd8kJoAUUm'),
		('L5V1o_pVhQ9HJAgiZQbJp'),
		('IrP50tiPyqlt8YMmHyZoh'),
		('4nlch1dTjv2LHI_Pb_srO'),
		('VXbVQQ0ZLMSuH-O4VfyAl'),
		('navzYsYJHxV_TTY4S-w4H'),
		('RtWkIdDOBivtUrZ-bt8g9'),
		('ZIJpwH6ybmc9xcCj7aE3s'),
		('c-pMalXMyanDpySaZtJXj')
),
explicit_translation_ids(record_type, record_id) AS (
	VALUES
		('victim', '_TKmzjSDaGz1cjCn-Tqwg')
)
DELETE FROM record_translations rt
WHERE (rt.record_type = 'incident' AND rt.record_id IN (SELECT id FROM touched_incidents))
	OR (rt.record_type IN ('incident_impact', 'incident_severity_assessment', 'incident_verification') AND rt.record_id IN (SELECT id FROM touched_incidents))
	OR (rt.record_type = 'incident_classification' AND rt.record_id IN (SELECT id FROM incident_classifications WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_vector' AND rt.record_id IN (SELECT id FROM incident_vectors WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_evidence_source' AND rt.record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_attacker' AND rt.record_id IN (SELECT incident_id || ':' || attacker_id FROM incident_attackers WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_victim' AND rt.record_id IN (SELECT incident_id || ':' || victim_id FROM incident_victims WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR EXISTS (
		SELECT 1
		FROM explicit_translation_ids eti
		WHERE eti.record_type = rt.record_type
			AND eti.record_id = rt.record_id
	);

COMMIT;
