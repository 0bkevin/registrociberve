BEGIN;

-- Manual incident audit batch 001.
-- Scope: first 10 incidents from the full manifest.
-- Principles:
-- - keep actor claims as claims unless an official/victim statement or independent technical validation exists;
-- - fix malformed JSONB values introduced as JSON strings;
-- - add only directly relevant corroborating public sources found during the audit;
-- - replace migrated severity rationale with standards-oriented assessment notes.

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
	url,
	title,
	publisher_name,
	published_at,
	accessed_at,
	source_category,
	evidence_purpose,
	confidence_level,
	supported_claims,
	language,
	uncertainty_explanation,
	relevance_explanation
) VALUES (
	'source-taxstamp-vecert-x-20260703',
	'tax-stamp-malconguerra2-2026-07-03',
	3,
	'https://x.com/VECERTRadar/status/2073256407869063436',
	'VECERT Radar post on Venezuela tax stamp collection database claim',
	'VECERT Radar / X',
	'2026-07-03',
	now(),
	'social_media',
	'corroborating',
	'medium',
	'["public_osint_alert", "malconguerra2", "tax_stamp_collection_database", "one_point_five_million_rows", "pii_credentials_tokens_payment_references"]'::jsonb,
	'en',
	'The post is a public OSINT alert and does not confirm authenticity of the dataset or the initial access vector.',
	'Corroborates the same tax stamp collection database claim, actor, volume and sensitive data classes described in the primary forum source.'
) ON CONFLICT (id) DO UPDATE SET
	display_order = EXCLUDED.display_order,
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	published_at = EXCLUDED.published_at,
	accessed_at = EXCLUDED.accessed_at,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	relevance_explanation = EXCLUDED.relevance_explanation,
	updated_at = now();

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
	url,
	title,
	publisher_name,
	published_at,
	accessed_at,
	source_category,
	evidence_purpose,
	confidence_level,
	supported_claims,
	language,
	uncertainty_explanation,
	relevance_explanation
) VALUES (
	'source-intt-hacknotice-20260608',
	'mSbWQM0bLBm_nDhFKDGFT',
	2,
	'https://hacknotice.com/2026/06/08/database-l4tamfuck3rs-bd-intt-venezuela-2026-788k-records-national-transit-registry/',
	'HackNotice: BD INTT Venezuela 2026 788k Records National Transit Registry',
	'HackNotice',
	'2026-06-08',
	now(),
	'security_research',
	'corroborating',
	'medium',
	'["public_monitoring_report", "intt", "l4tamfuck3rs", "gordonfreeman", "seven_hundred_eighty_eight_k_records", "national_transit_registry"]'::jsonb,
	'en',
	'HackNotice preserves a public monitoring entry; it does not provide official confirmation or independent validation of the full dataset.',
	'Directly references the INTT Venezuela 2026 claim, the 788k record count, and the national transit registry scope.'
) ON CONFLICT (id) DO UPDATE SET
	display_order = EXCLUDED.display_order,
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	published_at = EXCLUDED.published_at,
	accessed_at = EXCLUDED.accessed_at,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	relevance_explanation = EXCLUDED.relevance_explanation,
	updated_at = now();

UPDATE incident_evidence_sources
SET
	supported_claims = '["existencia de reclamo publico", "nombre de la victima", "volumen alegado de 54 mil carpetas", "tamano alegado de 5.8 GB", "estado no verificado"]'::jsonb,
	updated_at = now()
WHERE id = 'banavih-dataset-sale-2026-06-23-source-1';

UPDATE incident_evidence_sources
SET
	supported_claims = '["existencia de segundo reporte publico", "nombre BANAVIH", "alias L4T4MFUCK3R$", "volumen alegado aproximado de 54 mil carpetas"]'::jsonb,
	updated_at = now()
WHERE id = 'banavih-dataset-sale-2026-06-23-source-2';

UPDATE incident_evidence_sources
SET
	supported_claims = '["existencia de reclamo publico", "nombre de la victima", "alias J1NX5", "volumen alegado superior a 2 millones de registros", "estado no confirmado"]'::jsonb,
	updated_at = now()
WHERE id = 'inces-j1nx5-data-sale-2026-06-24-source-1';

UPDATE incident_evidence_sources
SET
	supported_claims = '["existencia de reporte publico adicional", "nombre de la victima", "volumen alegado de 2M+ registros", "estado alegado/no verificado"]'::jsonb,
	updated_at = now()
WHERE id = 'inces-j1nx5-data-sale-2026-06-24-source-2';

UPDATE incident_evidence_sources
SET
	supported_claims = '["existencia de reporte publico adicional", "nombre de la victima", "base de datos completa alegada", "volumen alegado de 2M+ registros"]'::jsonb,
	updated_at = now()
WHERE id = 'inces-j1nx5-data-sale-2026-06-24-source-3';

UPDATE incident_evidence_sources
SET
	supported_claims = '["existencia de reporte publico no-X", "nombre de la victima", "volumen alegado de mas de 2 millones de registros", "formato CSV alegado", "ausencia de confirmacion independiente"]'::jsonb,
	updated_at = now()
WHERE id = 'inces-j1nx5-data-sale-2026-06-24-source-4';

UPDATE incident_classifications
SET
	confidence_level = 'medium',
	rationale = 'Public forum and OSINT alerts consistently describe a claimed exposure of confidential tax-stamp collection data. No official confirmation or independent forensic validation was found.',
	source_id = 'source-taxstamp-darkforums-20260703',
	updated_at = now()
WHERE incident_id = 'tax-stamp-malconguerra2-2026-07-03'
	AND is_primary = true;

UPDATE incident_classifications
SET
	confidence_level = 'low',
	rationale = 'Multiple public OSINT and media reports support a claimed data sale involving INCES, but the source material remains actor/report based and unconfirmed.',
	source_id = 'inces-j1nx5-data-sale-2026-06-24-source-1',
	updated_at = now()
WHERE incident_id = 'inces-j1nx5-data-sale-2026-06-24'
	AND is_primary = true;

UPDATE incident_classifications
SET
	confidence_level = 'medium',
	rationale = 'Public dark-web monitoring sources and HackNotice consistently describe a claimed BANAVIH dataset sale, with no official confirmation or independent technical validation.',
	source_id = 'banavih-dataset-sale-2026-06-23-source-1',
	updated_at = now()
WHERE incident_id = 'banavih-dataset-sale-2026-06-23'
	AND is_primary = true;

UPDATE incident_classifications
SET
	confidence_level = 'medium',
	rationale = 'The primary forum post and secondary monitoring sources directly describe a claimed MPPSP employee-data exposure. Public evidence does not confirm an operational compromise beyond the leak claim.',
	source_id = 'source-mppsp-darkforums-20260622',
	updated_at = now()
WHERE incident_id = 'mppsp-l4tamfuck3r-2026-06-22'
	AND is_primary = true;

UPDATE incident_classifications
SET
	confidence_level = 'medium',
	rationale = 'The primary forum post and corroborating OSINT report directly describe a claimed SIVERC confidential document exposure. Authenticity and initial access remain unconfirmed.',
	source_id = 'source-siverc-darkforums-20260622',
	updated_at = now()
WHERE incident_id = 'siverc-malconguerra2-2026-06-22'
	AND is_primary = true;

UPDATE incident_classifications
SET
	confidence_level = 'medium',
	rationale = 'The public evidence describes a single claimed mining-sector administrative dataset involving several state mining entities, not separate confirmed breaches by entity.',
	source_id = 'source-mining-darkforums-20260621',
	updated_at = now()
WHERE incident_id = 'mining-ministry-l4tamfuck3r-2026-06-21'
	AND is_primary = true;

UPDATE incident_classifications
SET
	confidence_level = 'medium',
	rationale = 'Media and monitoring sources directly describe a claimed BCV Sovereign Gold Platform data leak. The BCV did not publicly confirm the incident in reviewed sources.',
	source_id = 'M-4atVesR3YWxBzeKxDIz',
	updated_at = now()
WHERE incident_id = 'YG6r6aiURg85ffqxLrVbe'
	AND is_primary = true;

UPDATE incident_classifications
SET
	confidence_level = 'low',
	rationale = 'The public actor claim supports a possible municipal tax-system data exposure, but the exact SAMATH system link and dataset authenticity remain unconfirmed.',
	source_id = 'samath-bhb-x-2066171553574785415',
	updated_at = now()
WHERE incident_id = '8c78HnmxiRUBx5-hUevvP'
	AND is_primary = true;

UPDATE incident_classifications
SET
	confidence_level = 'medium',
	rationale = 'The primary forum claim and public screenshots support a bundled government payroll leak claim affecting Education, Defense and Health payroll records. No official confirmation was found.',
	source_id = 'wFln1fzZx5N2-s7fNJMyi',
	updated_at = now()
WHERE incident_id = 'tu67M26YKuaan8PUYVc5t'
	AND is_primary = true;

UPDATE incident_classifications
SET
	confidence_level = 'medium',
	rationale = 'The forum thread and HackNotice monitoring entry directly describe a claimed INTT national-transit-registry data leak. No official confirmation or independent validation was found.',
	source_id = 'E2XGocX1qzvs_AHCxZLkJ',
	updated_at = now()
WHERE incident_id = 'mSbWQM0bLBm_nDhFKDGFT'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established in public sources; evidence is limited to a public leak or sale claim.',
	confidence_level = 'low',
	source_id = CASE incident_id
		WHEN 'tax-stamp-malconguerra2-2026-07-03' THEN 'source-taxstamp-darkforums-20260703'
		WHEN 'inces-j1nx5-data-sale-2026-06-24' THEN 'inces-j1nx5-data-sale-2026-06-24-source-1'
		WHEN 'banavih-dataset-sale-2026-06-23' THEN 'banavih-dataset-sale-2026-06-23-source-1'
		WHEN 'mppsp-l4tamfuck3r-2026-06-22' THEN 'source-mppsp-darkforums-20260622'
		WHEN 'siverc-malconguerra2-2026-06-22' THEN 'source-siverc-darkforums-20260622'
		WHEN 'mining-ministry-l4tamfuck3r-2026-06-21' THEN 'source-mining-darkforums-20260621'
		WHEN 'YG6r6aiURg85ffqxLrVbe' THEN 'M-4atVesR3YWxBzeKxDIz'
		WHEN '8c78HnmxiRUBx5-hUevvP' THEN 'samath-bhb-x-2066171553574785415'
		WHEN 'tu67M26YKuaan8PUYVc5t' THEN 'wFln1fzZx5N2-s7fNJMyi'
		WHEN 'mSbWQM0bLBm_nDhFKDGFT' THEN 'E2XGocX1qzvs_AHCxZLkJ'
	END,
	updated_at = now()
WHERE incident_id IN (
	'tax-stamp-malconguerra2-2026-07-03',
	'inces-j1nx5-data-sale-2026-06-24',
	'banavih-dataset-sale-2026-06-23',
	'mppsp-l4tamfuck3r-2026-06-22',
	'siverc-malconguerra2-2026-06-22',
	'mining-ministry-l4tamfuck3r-2026-06-21',
	'YG6r6aiURg85ffqxLrVbe',
	'8c78HnmxiRUBx5-hUevvP',
	'tu67M26YKuaan8PUYVc5t',
	'mSbWQM0bLBm_nDhFKDGFT'
)
	AND is_primary = true;

UPDATE incident_impacts
SET
	affected_system_types = '["tax_stamp_collection_system", "regional_tax_collection_infrastructure", "taxpayer_registry", "operator_authentication_module", "payment_transaction_logs"]'::jsonb,
	exposed_data_types = '["full_names", "national_id_numbers", "emails", "phone_numbers", "physical_addresses", "geographic_location_codes", "natural_person_taxpayer_records", "legal_entity_profiles", "operator_credentials", "password_hashes", "refresh_tokens", "bank_transaction_references", "tax_payment_records"]'::jsonb,
	impact_description = 'Actor and OSINT sources claim a 1.5 GB JSON repository with about 1.5 million tax-stamp collection records, including taxpayer PII, legal-entity profiles, operator credentials, password hashes, refresh tokens and bank transaction references. No official confirmation, forensic validation or service disruption was found.',
	updated_at = now()
WHERE incident_id = 'tax-stamp-malconguerra2-2026-07-03';

UPDATE incident_impacts
SET
	affected_system_types = '["public_registration_portal", "participant_database", "virtual_learning_platform_possible"]'::jsonb,
	exposed_data_types = '["names", "national_id_numbers", "geographic_location_data", "student_or_user_records", "operational_timestamps"]'::jsonb,
	exposed_file_types = '["structured_database_dump_claimed"]'::jsonb,
	cve_ids = '[]'::jsonb,
	impact_description = 'Public OSINT and media reports describe a claimed sale of more than 2 million INCES records, possibly including names, national IDs, geographic fields and student/user records. The dataset authenticity and source system remain unconfirmed.',
	updated_at = now()
WHERE incident_id = 'inces-j1nx5-data-sale-2026-06-24';

UPDATE incident_impacts
SET
	affected_system_types = '["institutional_document_repository", "housing_case_management_system_possible"]'::jsonb,
	exposed_data_types = '["full_names", "national_id_numbers", "housing_credit_information", "government_administrative_records", "property_documents", "institutional_staff_data", "official_signatures", "qr_validation_data", "document_metadata"]'::jsonb,
	exposed_file_types = '["document_folders_claimed", "property_documents_claimed", "metadata_claimed"]'::jsonb,
	cve_ids = '[]'::jsonb,
	impact_description = 'Public monitoring sources describe a claimed BANAVIH dataset sale of about 54k folders and 5.8 GB, with possible housing-credit, property, administrative and personal documents. The figure is folder count, not confirmed exposed person count.',
	updated_at = now()
WHERE incident_id = 'banavih-dataset-sale-2026-06-23';

UPDATE incident_impacts
SET
	impact_description = 'The public claim describes 22.9k images and personal data of MPPSP employees from a registration system. No official confirmation, independent dataset validation or operational outage was found.',
	updated_at = now()
WHERE incident_id = 'mppsp-l4tamfuck3r-2026-06-22';

UPDATE incident_impacts
SET
	impact_description = 'The actor claims 121 GB of confidential SIVERC documents and about 85k historical records, including regulatory documents, company records and personal data. Public sources did not confirm authenticity or service disruption.',
	updated_at = now()
WHERE incident_id = 'siverc-malconguerra2-2026-06-22';

UPDATE incident_impacts
SET
	impact_description = 'The public claim describes about 10k employee or contractor records across state mining entities, including PII, employment, location, commute and vehicle data. No official confirmation, independent dataset validation or operational outage was found.',
	updated_at = now()
WHERE incident_id = 'mining-ministry-l4tamfuck3r-2026-06-21';

UPDATE incident_impacts
SET
	exfiltration_confirmed = false,
	impact_description = 'Media and monitoring sources report a claimed 186.5k-record leak from the BCV Sovereign Gold Platform involving identification data and records linked to state security/intelligence entities. No official BCV confirmation or service interruption was found.',
	updated_at = now()
WHERE incident_id = 'YG6r6aiURg85ffqxLrVbe';

UPDATE incident_impacts
SET
	affected_person_count = 68500,
	impact_description = 'The actor claims 68.5k users, 52k vehicle records and 129k tax-payment records from the Bolivar/Heres tax administration system. The 68.5k user figure is kept as affected_person_count; the vehicle and payment counts are not summed into people or record totals.',
	updated_at = now()
WHERE incident_id = '8c78HnmxiRUBx5-hUevvP';

UPDATE incident_impacts
SET
	impact_description = 'The actor claim and public screenshots report 424,252 payroll records: Education 392,286, Defense 22,507 and Health 9,459. The evidence supports a bundled government payroll dataset claim, not separate confirmed incidents by ministry.',
	updated_at = now()
WHERE incident_id = 'tu67M26YKuaan8PUYVc5t';

UPDATE incident_impacts
SET
	exfiltration_confirmed = false,
	impact_description = 'The actor claim and HackNotice monitoring entry describe a claimed INTT national transit registry leak with 788k records. No official confirmation, independent validation or operational outage was found.',
	updated_at = now()
WHERE incident_id = 'mSbWQM0bLBm_nDhFKDGFT';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'Public sources support a large claimed government tax collection data exposure involving PII, credentials/tokens and payment references. No official confirmation or forensic validation was found.',
	updated_at = now()
WHERE incident_id = 'tax-stamp-malconguerra2-2026-07-03';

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
	rationale = 'Multiple public reports describe a claimed 2M+ INCES records sale with personal/student data. Severity remains high because of the volume, but confidence remains low due to lack of official or technical confirmation.',
	updated_at = now()
WHERE incident_id = 'inces-j1nx5-data-sale-2026-06-24';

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
	rationale = 'Public monitoring sources support a claimed BANAVIH document exposure involving housing, property, administrative and identity data. No official confirmation or independent dataset validation was found.',
	updated_at = now()
WHERE incident_id = 'banavih-dataset-sale-2026-06-23';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'sensitive_personal_data',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'The public claim describes employee photos, identity and salary-related data from a ministry registration system. Public evidence does not confirm service disruption or independent dataset authenticity.',
	updated_at = now()
WHERE incident_id = 'mppsp-l4tamfuck3r-2026-06-22';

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
	rationale = 'The SIVERC claim involves confidential regulatory records, company files, tax/bank documents and personal data in a health-product control context. No official confirmation or operational impact was found.',
	updated_at = now()
WHERE incident_id = 'siverc-malconguerra2-2026-06-22';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'sector',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'The mining-sector claim includes employee/contractor PII, workplace, location, commute and vehicle information across several state mining entities. The incident remains a single unconfirmed dataset claim.',
	updated_at = now()
WHERE incident_id = 'mining-ministry-l4tamfuck3r-2026-06-21';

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
	rationale = 'Media and monitoring sources support a claimed BCV Sovereign Gold Platform data leak with 186.5k records and sensitive state-linked context. No official BCV confirmation or outage was found.',
	updated_at = now()
WHERE incident_id = 'YG6r6aiURg85ffqxLrVbe';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'sensitive_personal_data',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'The public actor claim describes municipal tax-administration user, vehicle and payment records. Confidence is low because the exact SAMATH system linkage and dataset authenticity are not independently confirmed.',
	updated_at = now()
WHERE incident_id = '8c78HnmxiRUBx5-hUevvP';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'The bundled payroll claim includes more than 424k records from government payroll datasets affecting education, defense and health personnel. No official confirmation or independent validation was found.',
	updated_at = now()
WHERE incident_id = 'tu67M26YKuaan8PUYVc5t';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'sensitive_personal_data',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'Public sources support a claimed 788k-record INTT national transit registry leak involving identity and transport registry data. No official confirmation, independent validation or service disruption was found.',
	updated_at = now()
WHERE incident_id = 'mSbWQM0bLBm_nDhFKDGFT';

UPDATE incident_attackers
SET
	claim_source_id = 'samath-bhb-x-2066171553574785415',
	attribution_basis = 'actor_claim',
	attribution_confidence = 'low',
	updated_at = now()
WHERE incident_id = '8c78HnmxiRUBx5-hUevvP';

UPDATE incident_attackers
SET
	claim_source_id = 'inces-j1nx5-data-sale-2026-06-24-source-1',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'low',
	updated_at = now()
WHERE incident_id = 'inces-j1nx5-data-sale-2026-06-24';

UPDATE incident_attackers
SET
	claim_source_id = 'banavih-hacknotice-20260624',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = CASE
		WHEN attacker_id = 'DRewHfKimb6srsh64wlpg' THEN 'low'::confidence_level
		ELSE 'medium'::confidence_level
	END,
	updated_at = now()
WHERE incident_id = 'banavih-dataset-sale-2026-06-23';

UPDATE incident_attackers
SET
	claim_source_id = 'M-4atVesR3YWxBzeKxDIz',
	attribution_basis = 'media_report',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = 'YG6r6aiURg85ffqxLrVbe';

UPDATE incident_attackers
SET
	claim_source_id = 'source-intt-hacknotice-20260608',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = 'mSbWQM0bLBm_nDhFKDGFT';

INSERT INTO incident_verifications (
	incident_id,
	has_official_statement,
	strongest_source_url,
	missing_evidence_items,
	conflicting_evidence_items,
	analyst_notes,
	verified_at,
	verified_by
) VALUES
	('tax-stamp-malconguerra2-2026-07-03', false, 'https://x.com/VECERTRadar/status/2073256407869063436', '["official_confirmation", "independent_dataset_validation", "initial_access_vector"]'::jsonb, '[]'::jsonb, '["Manual audit batch 001: public sources directly support the claim, actor, target class and claimed volume; authenticity remains unconfirmed."]'::jsonb, now(), 'Codex manual audit 2026-07-06'),
	('inces-j1nx5-data-sale-2026-06-24', false, 'https://undercodenews.com/massive-alleged-leak-of-2m-venezuelan-inces-records-sparks-cybercrime-market-alarm-dark-web-recent-claims-video/', '["official_confirmation", "independent_dataset_validation", "initial_access_vector", "direct_actor_source"]'::jsonb, '[]'::jsonb, '["Manual audit batch 001: multiple public reports support the INCES data-sale claim, but attribution and authenticity are report-based."]'::jsonb, now(), 'Codex manual audit 2026-07-06'),
	('banavih-dataset-sale-2026-06-23', false, 'https://app.hacknotice.com/hack/6a3bbf59578c0daf2d97eb6a', '["official_confirmation", "independent_dataset_validation", "initial_access_vector"]'::jsonb, '[]'::jsonb, '["Manual audit batch 001: sources support a BANAVIH document dataset sale claim; 54k is treated as folders, not confirmed affected people."]'::jsonb, now(), 'Codex manual audit 2026-07-06'),
	('mppsp-l4tamfuck3r-2026-06-22', false, 'https://hacknotice.com/2026/06/24/l4tamfuck3r-ministry-of-penitentiary-services-of-venezuela-22-9k-images-data/', '["official_confirmation", "independent_dataset_validation", "initial_access_vector"]'::jsonb, '[]'::jsonb, '["Manual audit batch 001: forum and monitoring sources support the claimed MPPSP employee image/data leak; no outage was found."]'::jsonb, now(), 'Codex manual audit 2026-07-06'),
	('siverc-malconguerra2-2026-06-22', false, 'https://darkforums.ru/Thread-VENEZUELA-SIVERC-121GB-CONFIDENTIAL-DOCUMENTS-85K-HISTORY-06-21-2026', '["official_confirmation", "independent_dataset_validation", "initial_access_vector"]'::jsonb, '[]'::jsonb, '["Manual audit batch 001: primary and corroborating public sources support the SIVERC confidential-document leak claim; authenticity remains unconfirmed."]'::jsonb, now(), 'Codex manual audit 2026-07-06'),
	('mining-ministry-l4tamfuck3r-2026-06-21', false, 'https://www.gm7.org/archives/116620', '["official_confirmation", "independent_dataset_validation", "initial_access_vector"]'::jsonb, '[]'::jsonb, '["Manual audit batch 001: evidence supports one bundled state-mining-sector dataset claim rather than separate confirmed incidents per entity."]'::jsonb, now(), 'Codex manual audit 2026-07-06'),
	('YG6r6aiURg85ffqxLrVbe', false, 'https://www.criptonoticias.com/seguridad-bitcoin/hackers-banco-central-venezuela/', '["official_bcv_confirmation", "independent_dataset_validation", "initial_access_vector"]'::jsonb, '[]'::jsonb, '["Manual audit batch 001: media and monitoring sources support the BCV Sovereign Gold Platform claim; exfiltration is not confirmed."]'::jsonb, now(), 'Codex manual audit 2026-07-06'),
	('8c78HnmxiRUBx5-hUevvP', false, 'https://x.com/BlackHexBrother/status/2066171553574785415', '["official_confirmation", "independent_dataset_validation", "exact_system_mapping", "initial_access_vector"]'::jsonb, '["source does not explicitly mention samath.gob.ve; SAMATH/Heres kept as contextual mapping only"]'::jsonb, '["Manual audit batch 001: retain as low-confidence actor claim tied to Heres/Bolivar tax administration context."]'::jsonb, now(), 'Codex manual audit 2026-07-06'),
	('tu67M26YKuaan8PUYVc5t', false, 'https://x.com/DarkWebInformer/status/2065179010724753674', '["official_confirmation", "independent_dataset_validation", "initial_access_vector"]'::jsonb, '[]'::jsonb, '["Manual audit batch 001: public evidence supports a bundled payroll claim with specific Education, Defense and Health counts."]'::jsonb, now(), 'Codex manual audit 2026-07-06'),
	('mSbWQM0bLBm_nDhFKDGFT', false, 'https://hacknotice.com/2026/06/08/database-l4tamfuck3rs-bd-intt-venezuela-2026-788k-records-national-transit-registry/', '["official_confirmation", "independent_dataset_validation", "initial_access_vector"]'::jsonb, '[]'::jsonb, '["Manual audit batch 001: forum and HackNotice sources support the INTT 788k national transit registry claim; no official confirmation was found."]'::jsonb, now(), 'Codex manual audit 2026-07-06')
ON CONFLICT (incident_id) DO UPDATE SET
	has_official_statement = EXCLUDED.has_official_statement,
	strongest_source_url = EXCLUDED.strongest_source_url,
	missing_evidence_items = EXCLUDED.missing_evidence_items,
	conflicting_evidence_items = EXCLUDED.conflicting_evidence_items,
	analyst_notes = EXCLUDED.analyst_notes,
	verified_at = EXCLUDED.verified_at,
	verified_by = EXCLUDED.verified_by,
	updated_at = now();

WITH touched_incidents(id) AS (
	VALUES
		('tax-stamp-malconguerra2-2026-07-03'),
		('inces-j1nx5-data-sale-2026-06-24'),
		('banavih-dataset-sale-2026-06-23'),
		('mppsp-l4tamfuck3r-2026-06-22'),
		('siverc-malconguerra2-2026-06-22'),
		('mining-ministry-l4tamfuck3r-2026-06-21'),
		('YG6r6aiURg85ffqxLrVbe'),
		('8c78HnmxiRUBx5-hUevvP'),
		('tu67M26YKuaan8PUYVc5t'),
		('mSbWQM0bLBm_nDhFKDGFT')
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
