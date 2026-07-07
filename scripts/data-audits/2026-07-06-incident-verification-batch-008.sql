BEGIN;

-- Manual audit batch 008.
-- Scope: ten incidents from .tmp/manual-incident-audit/batch-008.json.
-- Claims are kept as unconfirmed unless supported by official/victim confirmation or independent technical validation.

UPDATE incident_classifications
SET
	confidence_level = 'medium',
	rationale = 'DarkForums and a secondary security-monitoring article support a malconguerra2 claim of a 207.5 GB PNB dataset. No official confirmation or independent validation was found.',
	source_id = 'TCeOAO0nV_QqcO1iJgID1',
	updated_at = now()
WHERE incident_id = 'X6OzPo3gmSFVO9vjcVjrQ'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exposed_data_types = '["law_enforcement_records_claimed", "identity_records_claimed", "documents_claimed", "images_claimed"]'::jsonb,
	exposed_file_types = '["json", "png", "pdf"]'::jsonb,
	affected_system_types = '["police_data_repository_claimed"]'::jsonb,
	impact_description = 'The actor claims 207.5 GB of PNB data and 153.5K JSON records, with JSON/PNG/PDF material. Authenticity, completeness, source system and affected-person count are not confirmed by official or independent forensic evidence.',
	updated_at = now()
WHERE incident_id = 'X6OzPo3gmSFVO9vjcVjrQ';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'If authentic, the claimed PNB dataset would expose sensitive law-enforcement/government information at large volume. Evidence remains actor-claim and secondary monitoring only.',
	updated_at = now()
WHERE incident_id = 'X6OzPo3gmSFVO9vjcVjrQ';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established by public sources; evidence is limited to a public dataset publication claim.',
	confidence_level = 'low',
	source_id = 'TCeOAO0nV_QqcO1iJgID1',
	updated_at = now()
WHERE incident_id = 'X6OzPo3gmSFVO9vjcVjrQ'
	AND is_primary = true;

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Ransomware.live and DeXpose support a Devman ransomware/leak-site listing for Productos Lacteos Flor de Aragua C.A.; public sources do not confirm encryption, outage, or data authenticity.',
	source_id = '7tyshklOPASQra2f3Dtxd',
	updated_at = now()
WHERE incident_id = 'mnCvSu9BwIRwg9pLNi2io'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	data_impacted = true,
	systems_impacted = true,
	exposed_data_types = '["business_data_claimed", "hr_data_claimed", "client_data_claimed", "financial_data_claimed"]'::jsonb,
	impact_description = 'Ransomware trackers list Productos Lacteos Flor de Aragua C.A. as a Devman claimed victim. Public sources support the ransomware/leak-site claim but not confirmed encryption, outage, data authenticity or volume.',
	updated_at = now()
WHERE incident_id = 'mnCvSu9BwIRwg9pLNi2io';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Public ransomware trackers support a Devman claim, but no victim confirmation, independent dataset validation, encryption evidence or outage evidence was found.',
	updated_at = now()
WHERE incident_id = 'mnCvSu9BwIRwg9pLNi2io';

UPDATE incident_attackers
SET
	claim_source_id = '7tyshklOPASQra2f3Dtxd',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'devman',
	updated_at = now()
WHERE incident_id = 'mnCvSu9BwIRwg9pLNi2io'
	AND attacker_id = '_UGrUHBUX7YzHKM6iNJt3';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Ransomware.live and a public repost support a Qilin ransomware/leak-site listing for Rio Supermarket. No official confirmation, outage evidence, or data validation was found.',
	source_id = 'yUocNoOQ08cqxrYEQV4Mk',
	updated_at = now()
WHERE incident_id = 'cl0oyIFIaFHFDvRUDZ3Hr'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	data_impacted = true,
	systems_impacted = true,
	exposed_data_types = '["sensitive_data_unspecified"]'::jsonb,
	impact_description = 'Public ransomware tracking supports a Qilin claim against Rio Supermarket. Public sources reviewed do not confirm encryption, outage, data authenticity, volume, or specific data categories.',
	updated_at = now()
WHERE incident_id = 'cl0oyIFIaFHFDvRUDZ3Hr';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'The Qilin listing supports a ransomware claim, but no public source confirms encryption, service disruption, or validated leaked data.',
	updated_at = now()
WHERE incident_id = 'cl0oyIFIaFHFDvRUDZ3Hr';

UPDATE incident_attackers
SET
	claim_source_id = 'yUocNoOQ08cqxrYEQV4Mk',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'qilin',
	updated_at = now()
WHERE incident_id = 'cl0oyIFIaFHFDvRUDZ3Hr'
	AND attacker_id = 'nSfiUd-Fa6Aksxib_bylX';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'destructive_malware_wiper',
	confidence_level = 'high',
	rationale = 'Public reporting connects the PDVSA/energy-sector disruption to a cyberattack and separate security reporting describes Lotus wiper activity against Venezuelan energy utility firms.',
	source_id = 'ldAAZOrl7neQfd6zTiZXg',
	updated_at = now()
WHERE incident_id = 'BQ5j35c4hnNSKMOyYWFQU'
	AND is_primary = true;

UPDATE incident_impacts
SET
	data_impacted = true,
	integrity_impacted = true,
	availability_impacted = true,
	systems_impacted = true,
	service_disrupted = true,
	service_availability_impacted = true,
	affected_system_types = '["administrative_systems", "energy_export_operations", "energy_utility_systems", "windows_domain_joined_systems_possible"]'::jsonb,
	impact_description = 'Public reports describe a cyberattack affecting PDVSA administrative/export operations and security reporting describes Lotus wiper activity against Venezuelan energy utility firms. PDVSA stated operational areas and export commitments remained continuous, while media reported disruption; public sources do not prove every affected PDVSA system was wiped.',
	updated_at = now()
WHERE incident_id = 'BQ5j35c4hnNSKMOyYWFQU';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'degraded_critical',
	information_impact = 'destructive_loss',
	recoverability = 'extended',
	affected_scope = 'sector',
	critical_service_impact = 'disrupted',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'The incident affected critical energy-sector systems and public reporting supports destructive malware activity in the same campaign context. Exact PDVSA data-loss scope remains partially disputed by public sources.',
	updated_at = now()
WHERE incident_id = 'BQ5j35c4hnNSKMOyYWFQU';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	exposed_record_count = 14000000,
	exposed_data_types = '["citizen_records_unspecified"]'::jsonb,
	impact_description = 'Single low-confidence LeakBase claim for a dataset titled 14M Venezuela citizen full data. Source availability is weak and no official confirmation, independent validation, victim system, actor, or data schema was found.',
	updated_at = now()
WHERE incident_id = 'h_NN8qpojaznBv2BaSF-Q';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Potential impact is significant if a 14M citizen dataset is authentic, but the record rests on a single low-confidence forum claim with no identified source system or validation.',
	updated_at = now()
WHERE incident_id = 'h_NN8qpojaznBv2BaSF-Q';

UPDATE incident_attackers
SET
	attribution_confidence = 'unknown',
	attribution_basis = NULL,
	updated_at = now()
WHERE incident_id = 'h_NN8qpojaznBv2BaSF-Q'
	AND attacker_id = 'UFclUDqtixWulbmulGaQ-';

UPDATE incident_impacts
SET
	exposed_data_types = '["payroll_records_claimed", "employee_names_claimed", "national_id_numbers_claimed", "salary_data_claimed", "government_hr_records_claimed"]'::jsonb,
	affected_system_types = '["government_payroll_databases_claimed"]'::jsonb,
	impact_description = 'Public reporting supports a BlackHexBrotherHood/HvcKMvsoneria33 claim involving payroll databases for 31 Venezuelan state institutions. Authenticity, source systems and exact affected-person count remain unconfirmed.',
	updated_at = now()
WHERE incident_id = 'bM7j28catjesPY-EESLxi';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'The claim involves payroll/HR data from numerous state institutions, but evidence is secondary public reporting and no official or independent validation was found.',
	updated_at = now()
WHERE incident_id = 'bM7j28catjesPY-EESLxi';

UPDATE incident_attackers
SET
	claim_source_id = 'AFhNvfjgQGjaItfOz92eX',
	attribution_basis = 'media_report',
	attribution_confidence = 'low',
	updated_at = now()
WHERE incident_id = 'bM7j28catjesPY-EESLxi'
	AND attacker_id = 'QyjeyMJJhxKT79dL8j_0w';

UPDATE incident_classifications
SET
	category = 'undetermined',
	subcategory = 'unconfirmed_actor_claim',
	confidence_level = 'low',
	rationale = 'The available public evidence is a single low-confidence actor claim naming gob.ve/SEBIN without public verification of access, outage, exfiltration, or affected systems.',
	source_id = '2HSSwDCguhh8bmTFj1683',
	updated_at = now()
WHERE incident_id = '92TxZfxke6BpxkvSSCdnU'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = NULL,
	exfiltration_confirmed = false,
	data_impacted = NULL,
	systems_impacted = NULL,
	service_disrupted = false,
	impact_description = 'Single public actor claim naming Gobierno de Venezuela/gob.ve/SEBIN. No public source verifies access, outage, exfiltration, affected systems, or data exposure.',
	updated_at = now()
WHERE incident_id = '92TxZfxke6BpxkvSSCdnU';

UPDATE incident_severity_assessments
SET
	severity_level = 'unknown',
	functional_impact = 'unknown',
	information_impact = 'unknown',
	recoverability = 'unknown',
	affected_scope = 'unknown',
	critical_service_impact = 'potential',
	public_confidence_impact = 'unknown',
	confidence_level = 'low',
	rationale = 'Severity cannot be assessed from a single unverified actor claim with no public impact details.',
	updated_at = now()
WHERE incident_id = '92TxZfxke6BpxkvSSCdnU';

UPDATE incident_impacts
SET
	data_impacted = true,
	integrity_impacted = true,
	availability_impacted = true,
	systems_impacted = true,
	service_disrupted = true,
	service_availability_impacted = true,
	affected_system_types = '["news_website", "hosting_server", "content_archive"]'::jsonb,
	exposed_data_types = '["journalistic_archive_destroyed"]'::jsonb,
	impact_description = 'El Pitazo reported total outage of elpitazo.net and deletion of almost 11 years of journalistic archive data from the Contabo-hosted server. Public reporting supports destructive data loss and service disruption; no exfiltration was reported and the exact cause remains unconfirmed.',
	updated_at = now()
WHERE incident_id = 'I-KVwzXK4SmYdBqfSYMhj';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'degraded_critical',
	information_impact = 'destructive_loss',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Multiple public reports support total website outage and destructive archive loss for a media outlet. The cause is not conclusively attributed, but availability and data-integrity impact are well supported.',
	updated_at = now()
WHERE incident_id = 'I-KVwzXK4SmYdBqfSYMhj';

WITH touched_incidents(id) AS (
	VALUES
		('X6OzPo3gmSFVO9vjcVjrQ'),
		('mnCvSu9BwIRwg9pLNi2io'),
		('cl0oyIFIaFHFDvRUDZ3Hr'),
		('BQ5j35c4hnNSKMOyYWFQU'),
		('h_NN8qpojaznBv2BaSF-Q'),
		('bM7j28catjesPY-EESLxi'),
		('92TxZfxke6BpxkvSSCdnU'),
		('I-KVwzXK4SmYdBqfSYMhj')
)
DELETE FROM record_translations rt
WHERE (rt.record_type = 'incident' AND rt.record_id IN (SELECT id FROM touched_incidents))
	OR (rt.record_type IN ('incident_impact', 'incident_severity_assessment', 'incident_verification') AND rt.record_id IN (SELECT id FROM touched_incidents))
	OR (rt.record_type = 'incident_classification' AND rt.record_id IN (SELECT id FROM incident_classifications WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_vector' AND rt.record_id IN (SELECT id FROM incident_vectors WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_evidence_source' AND rt.record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_attacker' AND rt.record_id IN (SELECT incident_id || ':' || attacker_id FROM incident_attackers WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_victim' AND rt.record_id IN (SELECT incident_id || ':' || victim_id FROM incident_victims WHERE incident_id IN (SELECT id FROM touched_incidents)));

COMMIT;
