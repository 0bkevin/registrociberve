BEGIN;

-- Manual/agent audit integration for batches 005 and 007.
-- Ransomware trackers and leak-site mirrors are treated as claims unless official/victim
-- statements or independent technical validation confirm encryption, outage, or data authenticity.

-- Batch 005.
UPDATE incident_impacts
SET
	people_impacted = NULL,
	impact_description = 'Coinbase Cartel/tracker sources list Dronena (dronena.com) as a claimed victim on 2026-03-30; no official statement, leaked dataset, affected people, operational disruption, or exfiltration confirmation was found.',
	updated_at = now()
WHERE incident_id = 'iG5c-PpJ63AE7o-JqR5e1';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Public evidence supports a ransomware/extortion tracker listing only. No official statement, validated leak, outage, or affected-person evidence was found.',
	updated_at = now()
WHERE incident_id = 'iG5c-PpJ63AE7o-JqR5e1';

DELETE FROM incident_evidence_sources
WHERE id = 'arCd-g-tRyxg-oHTOTkwb';

UPDATE incidents
SET
	verification_status = 'unverified',
	updated_at = now()
WHERE id = 's-PhzpICS_APwyswtsr5w';

UPDATE incident_impacts
SET
	data_impacted = NULL,
	people_impacted = NULL,
	confidentiality_impacted = NULL,
	impact_description = 'Only a secondary ransomware tracker lists Pastas Allegri as an Orion claimed victim on 2026-03-29; no official statement, independent report, leaked dataset, or operational impact was found.',
	updated_at = now()
WHERE incident_id = 's-PhzpICS_APwyswtsr5w';

UPDATE incident_evidence_sources
SET
	evidence_purpose = 'context',
	confidence_level = 'low',
	uncertainty_explanation = 'Single secondary tracker entry; no official statement, independent reporting, leaked dataset validation, or operational impact evidence was found.',
	updated_at = now()
WHERE id = 'jBKBgEdfgqks-jl9B9lcA';

UPDATE incident_severity_assessments
SET
	severity_level = 'unknown',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'unknown',
	confidence_level = 'low',
	rationale = 'Severity cannot be assessed beyond a low-confidence secondary ransomware tracker listing.',
	updated_at = now()
WHERE incident_id = 's-PhzpICS_APwyswtsr5w';

UPDATE incident_date_summaries
SET
	attacker_claimed_at = '2026-03-26',
	updated_at = now()
WHERE incident_id = '-9k73TT5P0vWbzEre0PY-';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'The public evidence supports a The Gentlemen ransomware/leak-site claim and threat to publish data, not confirmed unauthorized modification, encryption, or outage.',
	source_id = 'oC5QtV-ATtcZPjor504uR',
	updated_at = now()
WHERE incident_id = '-9k73TT5P0vWbzEre0PY-'
	AND is_primary = true;

UPDATE incident_impacts
SET
	systems_impacted = false,
	integrity_impacted = false,
	availability_impacted = false,
	confidentiality_impacted = true,
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	impact_description = 'The Gentlemen listed C.H. Express/chxpress.com.ve and threatened disclosure; no public evidence confirms leaked data, encryption, service disruption, or material loss.',
	updated_at = now()
WHERE incident_id = '-9k73TT5P0vWbzEre0PY-';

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
	rationale = 'Public ransomware/leak-site tracking supports a The Gentlemen claim, but not encryption, outage, validated leaked data, or material impact.',
	updated_at = now()
WHERE incident_id = '-9k73TT5P0vWbzEre0PY-';

UPDATE incident_attackers
SET
	claim_source_id = 'oC5QtV-ATtcZPjor504uR',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'thegentlemen',
	updated_at = now()
WHERE incident_id = '-9k73TT5P0vWbzEre0PY-';

UPDATE incident_impacts
SET
	exposed_data_types = '["passports", "national_ids", "payment_history", "credit_card_data", "travel_records", "affiliate_agent_information"]'::jsonb,
	impact_description = 'Public media reports citing VECERT say malconguerra2 claimed a QuoVadis leak of more than 43,000 records, including 23,362 clients and sensitive travel/payment identity data. QuoVadis did not issue an official confirmation in the reviewed sources.',
	updated_at = now()
WHERE incident_id = 'Z0HiCp8XQUAwE2ppKVhLQ';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	information_impact = 'sensitive_personal_data',
	affected_scope = 'multiple_users',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'The claim involves passport, national-ID, travel, payment-history and credit-card data for a travel platform, but remains unconfirmed by the victim.',
	updated_at = now()
WHERE incident_id = 'Z0HiCp8XQUAwE2ppKVhLQ';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Evidence supports a The Gentlemen threat to publish CEACA data, not confirmed information modification, encryption, or operational disruption.',
	source_id = 'abdAiGjRFFn7nflnKQwNz',
	updated_at = now()
WHERE incident_id = 'mBbxRG7QfiiMi5_7OY6UD'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	confidentiality_impacted = true,
	systems_impacted = false,
	integrity_impacted = false,
	availability_impacted = false,
	impact_description = 'The Gentlemen claimed CEACA and threatened to publish sensitive healthcare data; no official statement, confirmed leak, encryption, or operational disruption was found.',
	updated_at = now()
WHERE incident_id = 'mBbxRG7QfiiMi5_7OY6UD';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Healthcare ransomware/leak-site claim is publicly corroborated, but leaked data, encryption, outage, and victim confirmation remain unverified.',
	updated_at = now()
WHERE incident_id = 'mBbxRG7QfiiMi5_7OY6UD';

UPDATE incident_attackers
SET
	claim_source_id = 'abdAiGjRFFn7nflnKQwNz',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'thegentlemen',
	updated_at = now()
WHERE incident_id = 'mBbxRG7QfiiMi5_7OY6UD';

UPDATE incident_impacts
SET
	exposed_record_count = 56879,
	affected_person_count = 56879,
	exposed_data_types = '["passports", "national_ids", "credit_card_data", "payment_history", "travel_records", "agency_agent_records", "identity_document_images"]'::jsonb,
	impact_description = 'Media reports citing VECERT describe a claimed 1 GB BT Travel Venezuela leak affecting 56,879 clients, 36,614 travel-history records, and 2,207 agencies/agents. No official BT Travel confirmation or independent forensic validation was found.',
	updated_at = now()
WHERE incident_id = 'zkrb6VuxAWwoUb9IMsUYg';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	information_impact = 'sensitive_personal_data',
	affected_scope = 'multiple_users',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'The public claim involves passports, IDs, credit-card/payment data and travel records. Multiple public reports corroborate the claim, but no official or forensic confirmation was found.',
	updated_at = now()
WHERE incident_id = 'zkrb6VuxAWwoUb9IMsUYg';

UPDATE incident_date_summaries
SET
	primary_timeline_date = '2026-03-21',
	attacker_claimed_at = '2026-03-21',
	publicly_reported_at = '2026-03-22',
	updated_at = now()
WHERE incident_id = 'rtCGQ9FrPXuD-ZK0-OJkF';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Evidence supports a LockBit 5 leak-site claim/threat, not confirmed information modification, encryption, or service disruption.',
	source_id = 'srcEl8nau4uU0gZNol9gI',
	updated_at = now()
WHERE incident_id = 'rtCGQ9FrPXuD-ZK0-OJkF'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	confidentiality_impacted = true,
	systems_impacted = false,
	integrity_impacted = false,
	availability_impacted = false,
	impact_description = 'LockBit 5 claimed Toncan Digital/toncandigital.com and threatened publication of company data; no official confirmation, published dataset validation, encryption, or service disruption was found.',
	updated_at = now()
WHERE incident_id = 'rtCGQ9FrPXuD-ZK0-OJkF';

UPDATE incident_evidence_sources
SET
	title = 'LockBit 5 Targets Toncan Digital in Venezuela',
	publisher_name = 'DeXpose',
	published_at = '2026-03-22',
	source_category = 'security_research',
	updated_at = now()
WHERE id = 'srcEl8nau4uU0gZNol9gI';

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
	rationale = 'Public sources support a LockBit 5 claim, but not validated exfiltration, encryption, outage, or material impact.',
	updated_at = now()
WHERE incident_id = 'rtCGQ9FrPXuD-ZK0-OJkF';

UPDATE incident_attackers
SET
	claim_source_id = 'srcEl8nau4uU0gZNol9gI',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'lockbit5',
	updated_at = now()
WHERE incident_id = 'rtCGQ9FrPXuD-ZK0-OJkF';

UPDATE incidents
SET
	title = 'FreshTools lista cuentas cPanel/Webmail atribuidas a Portillo Seguros',
	description = 'El 13 de marzo de 2026, una publicacion publica y el indice VECERT mostraban una entrada de FreshTools/freshtools sobre 7 cuentas cPanel/Webmail atribuidas a Portillo Seguros. La evidencia publica documenta la existencia del reclamo, no la autenticidad de las credenciales ni un compromiso confirmado.',
	updated_at = now()
WHERE id = 'rZcWQDlO4Uw_m-0Lfb39-';

UPDATE incident_date_summaries
SET
	primary_timeline_date = '2026-03-13',
	attacker_claimed_at = '2026-03-13',
	publicly_reported_at = '2026-03-13',
	updated_at = now()
WHERE incident_id = 'rZcWQDlO4Uw_m-0Lfb39-';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exposed_record_count = 7,
	exposed_data_types = '["credentials", "cpanel_accounts", "webmail_accounts"]'::jsonb,
	people_impacted = false,
	impact_description = 'FreshTools/VECERT-derived public evidence supports only a claim/listing of 7 cPanel/Webmail accounts; no official statement or independent validation confirms the credentials or compromise.',
	updated_at = now()
WHERE incident_id = 'rZcWQDlO4Uw_m-0Lfb39-';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'unknown',
	information_impact = 'credentials',
	recoverability = 'unknown',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'The public evidence supports only a low-confidence credential listing claim for seven cPanel/Webmail accounts.',
	updated_at = now()
WHERE incident_id = 'rZcWQDlO4Uw_m-0Lfb39-';

UPDATE incident_attackers
SET
	incident_role = 'facilitator',
	claim_source_id = '_8uNb3mddiAKP-r76KfUk',
	attribution_basis = 'media_report',
	attribution_confidence = 'low',
	observed_summary = 'FreshTools is treated as the listing/marketplace source for the credential claim, not as independently confirmed initial-access actor.',
	updated_at = now()
WHERE incident_id = 'rZcWQDlO4Uw_m-0Lfb39-';

UPDATE incident_verifications
SET
	verified_at = NULL,
	missing_evidence_items = '["No official victim statement found.", "No independent validation of the listed cPanel/Webmail credentials found."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'rZcWQDlO4Uw_m-0Lfb39-';

UPDATE incidents
SET
	incident_status = 'resolved',
	verification_status = 'verified',
	updated_at = now()
WHERE id = 'UacgPE1qSXFFVjeMZhRG0';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2026-03-09',
	updated_at = now()
WHERE incident_id = 'UacgPE1qSXFFVjeMZhRG0';

UPDATE incident_impacts
SET
	exposed_data_types = '["full_names", "profile_photos"]'::jsonb,
	impact_description = 'Yummy/Vicente Zavarce confirmed a limited breach involving names and profile photos of about 30,000 drivers, detected on 2026-03-08 and corrected. Reviewed sources do not confirm financial data, IDs, phones, addresses, emails, passwords, trip data, or transaction data exposure.',
	updated_at = now()
WHERE incident_id = 'UacgPE1qSXFFVjeMZhRG0';

UPDATE incident_verifications
SET
	has_official_statement = true,
	strongest_source_url = 'https://elpitazo.net/tecnologia/yummy-confirma-filtracion-de-fotos-y-nombres-de-30-000-conductores',
	missing_evidence_items = '["No public evidence confirming financial data, IDs, phones, addresses, emails, passwords, trip data, or transaction data exposure."]'::jsonb,
	conflicting_evidence_items = '["Company framing emphasized attempted extraction/limited data while media and civil-society reporting described a confirmed limited exposure of names and profile photos."]'::jsonb,
	verified_at = now(),
	verified_by = 'Codex manual audit 2026-07-06',
	updated_at = now()
WHERE incident_id = 'UacgPE1qSXFFVjeMZhRG0';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'none',
	information_impact = 'personal_data',
	recoverability = 'regular',
	affected_scope = 'multiple_users',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Official/company-linked reporting confirms a limited exposure of names and profile photos for about 30,000 drivers, corrected without confirmed sensitive financial, identity, trip, or transaction data exposure.',
	updated_at = now()
WHERE incident_id = 'UacgPE1qSXFFVjeMZhRG0';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2026-03-09',
	updated_at = now()
WHERE incident_id = 'Dj2983SV_VggJW0pMwmnR';

UPDATE incident_impacts
SET
	exposed_data_types = '["credentials", "email_addresses", "phone_numbers", "tax_ids", "physical_addresses", "geolocation", "payment_data", "commission_records", "business_affiliate_records"]'::jsonb,
	affected_person_count = NULL,
	impact_description = 'Public reports attribute to GordonFreeman a claimed Rapikom leak of about 5,000 business/affiliate records including credentials, contact data, RIF/tax identifiers, addresses/geolocation, payment and commission details. No official RAPIKOM confirmation or independent forensic validation was found.',
	updated_at = now()
WHERE incident_id = 'Dj2983SV_VggJW0pMwmnR';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'credentials',
	recoverability = 'unknown',
	affected_scope = 'multiple_users',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'The claim includes credentials, tax IDs, contact/geolocation, payment and commission data for business affiliates. It remains public reporting without official RAPIKOM confirmation.',
	updated_at = now()
WHERE incident_id = 'Dj2983SV_VggJW0pMwmnR';

UPDATE incident_attackers
SET
	claim_source_id = 'bNGjMdINdbYsWYwH9VzIo',
	attribution_basis = 'media_report',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = 'Dj2983SV_VggJW0pMwmnR';

-- Batch 007.
UPDATE incident_date_summaries
SET
	attacker_claimed_at = NULL,
	publicly_reported_at = '2026-01-21',
	primary_timeline_date = '2026-01-21',
	updated_at = now()
WHERE incident_id = '3sqsQ-94sXGTy_n3wg0Vh';

UPDATE incident_verifications
SET
	missing_evidence_items = '["No official CICPC confirmation found.", "No independent technical validation of the alleged dataset found.", "The listed public evidence supports a 2026-01-21 public report date, not 2026-01-20."]'::jsonb,
	updated_at = now()
WHERE incident_id = '3sqsQ-94sXGTy_n3wg0Vh';

UPDATE incident_date_summaries
SET
	attacker_claimed_at = '2026-01-17',
	publicly_reported_at = '2026-01-17',
	primary_timeline_date = '2026-01-17',
	updated_at = now()
WHERE incident_id = 'Sn0Bjgf3qBb0yHMdJUQSi';

UPDATE incident_impacts
SET
	exposed_record_count = 546743,
	exposed_file_types = '["pdf", "jpg"]'::jsonb,
	impact_description = 'DarkForums actor post claims 500GB of INTT driver-license material, including 546,743 PDF records and 120GB of JPG files. Authenticity is not independently confirmed.',
	updated_at = now()
WHERE incident_id = 'Sn0Bjgf3qBb0yHMdJUQSi';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://darkforums.ru/Thread-Document-VENEZUELA-INTT-500GB-National-Institute-of-Land-Transportation-16-01-2026',
	missing_evidence_items = '["No official INTT confirmation found.", "No independent technical validation of the dataset found."]'::jsonb,
	conflicting_evidence_items = '["Actor materials refer to 2026-01-16 as the leak/document date; the public DarkForums post is dated 2026-01-17."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'Sn0Bjgf3qBb0yHMdJUQSi';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Xcitium reports a Nova/RALord ransomware-claim listing against Cisneros Group; public evidence does not confirm encryption, outage, or data authenticity.',
	source_id = 'hYzB829cbnTB9UrHkKHK6',
	updated_at = now()
WHERE incident_id = '6OU7kNt2-w73Di7TIs9li'
	AND is_primary = true;

UPDATE victims
SET
	public_service = false,
	criticality = 'important',
	updated_at = now()
WHERE id = 'aZhbqIAvq6bMyamU5sETp';

UPDATE incident_victims
SET
	public_service = false,
	criticality = 'important',
	updated_at = now()
WHERE incident_id = '6OU7kNt2-w73Di7TIs9li';

UPDATE incident_impacts
SET
	service_disrupted = false,
	data_impacted = true,
	systems_impacted = true,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	impact_description = 'Nova/RALord publicly claimed access and stolen business information. No official victim confirmation, independent technical validation, confirmed encryption, or outage was found.',
	updated_at = now()
WHERE incident_id = '6OU7kNt2-w73Di7TIs9li';

UPDATE incident_attackers
SET
	claim_source_id = 'hYzB829cbnTB9UrHkKHK6',
	attribution_basis = 'media_report',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'nova_ralord',
	updated_at = now()
WHERE incident_id = '6OU7kNt2-w73Di7TIs9li';

UPDATE incident_verifications
SET
	has_official_statement = true,
	updated_at = now()
WHERE incident_id = 'NhPBnh7eLqkha_YNxgh1j';

UPDATE incidents
SET
	verification_status = 'unverified',
	updated_at = now()
WHERE id = 'I6lWDrc43DlisHCs75Nvd';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2026-01-04',
	primary_timeline_date = '2026-01-04',
	updated_at = now()
WHERE incident_id = 'I6lWDrc43DlisHCs75Nvd';

UPDATE victims
SET
	victim_kind = 'dataset',
	criticality = 'unknown',
	public_service = false,
	updated_at = now()
WHERE id = '_FziUJBVjQTKVZFM2Xz95';

UPDATE incident_victims
SET
	victim_kind = 'dataset',
	incident_victim_role = 'data_subject_group',
	criticality = 'unknown',
	public_service = false,
	updated_at = now()
WHERE incident_id = 'I6lWDrc43DlisHCs75Nvd';

UPDATE incident_impacts
SET
	exposed_data_types = '["credit_card_data_claimed", "personal_information_claimed"]'::jsonb,
	impact_description = 'Only a VECERT Radar social threat-intelligence post supports the claim of 270K Venezuela credit-card and personal-information records. No official victim, named breached organization, or independent validation was found.',
	updated_at = now()
WHERE incident_id = 'I6lWDrc43DlisHCs75Nvd';

UPDATE incident_attackers
SET
	claim_source_id = 'yGOKx7WYUa6PWvSwSL_vK',
	attribution_basis = 'media_report',
	attribution_confidence = 'low',
	updated_at = now()
WHERE incident_id = 'I6lWDrc43DlisHCs75Nvd';

UPDATE incident_verifications
SET
	missing_evidence_items = '["No official victim or breached organization identified.", "No independent validation of the alleged 270K records found."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'I6lWDrc43DlisHCs75Nvd';

UPDATE incident_verifications
SET
	has_official_statement = true,
	updated_at = now()
WHERE incident_id = 'esZJ-HeGTrF-4CoKzRqjS';

UPDATE incident_severity_assessments
SET
	information_impact = 'none',
	rationale = 'Official Venezuelan sources confirm outage/attack allegations and affected infrastructure; independent reporting does not confirm cyber-only causation or U.S. Cyber Command responsibility.',
	updated_at = now()
WHERE incident_id = 'esZJ-HeGTrF-4CoKzRqjS';

UPDATE incident_vectors
SET
	vector = 'improper_usage',
	vector_detail = 'BGP route leak / routing-policy misconfiguration involving CANTV AS8048; not confirmed as attacker initial access.',
	confidence_level = 'high',
	source_id = 'oe7WI8yCaDwcSp-myATp1',
	updated_at = now()
WHERE incident_id = 'Dk8gkWRnjcpCqNnuRGQ7d'
	AND is_primary = true;

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'route_leak',
	confidence_level = 'high',
	rationale = 'Cloudflare technical analysis identifies a BGP route leak likely caused by insufficient export/import routing policy rather than malice.',
	source_id = 'oe7WI8yCaDwcSp-myATp1',
	updated_at = now()
WHERE incident_id = 'Dk8gkWRnjcpCqNnuRGQ7d'
	AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	service_disrupted = false,
	impact_description = 'Validated routing anomaly with potential reachability/degradation impact; no public evidence of confirmed data interception or confirmed customer outage.',
	updated_at = now()
WHERE incident_id = 'Dk8gkWRnjcpCqNnuRGQ7d';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'regular',
	affected_scope = 'sector',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Cloudflare validates a CANTV BGP route leak/routing-policy issue. No confirmed data interception or broad customer outage was found.',
	updated_at = now()
WHERE incident_id = 'Dk8gkWRnjcpCqNnuRGQ7d';

UPDATE incidents
SET
	verification_status = 'partially_verified',
	updated_at = now()
WHERE id = 'jfLw0wzIKIkOI8K-75zz4';

UPDATE incident_classifications
SET
	confidence_level = 'medium',
	rationale = 'DarkForums and HackerAlert support the existence of a malconguerra2 claim against Chacao Police; public sources do not validate the data.',
	source_id = 'NoozHPHt27zgTZTyN00SD',
	updated_at = now()
WHERE incident_id = 'jfLw0wzIKIkOI8K-75zz4'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exposed_data_types = '["police_officer_profile_photos", "signatures", "traffic_tickets", "citizen_personal_data", "payment_qr_codes", "phone_numbers", "email_addresses"]'::jsonb,
	exposed_file_types = '["png", "xlsx", "pdf"]'::jsonb,
	impact_description = 'DarkForums actor post claims 31.7GB of Chacao Police data. HackerAlert mirrors the claim. Data authenticity is not independently validated.',
	updated_at = now()
WHERE incident_id = 'jfLw0wzIKIkOI8K-75zz4';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'The claim involves police/citizen records and potentially sensitive law-enforcement data, but remains unconfirmed by official or technical validation.',
	updated_at = now()
WHERE incident_id = 'jfLw0wzIKIkOI8K-75zz4';

UPDATE incident_verifications
SET
	missing_evidence_items = '["No official Chacao Police confirmation found.", "No independent technical validation of the leaked data found."]'::jsonb,
	conflicting_evidence_items = '[]'::jsonb,
	updated_at = now()
WHERE incident_id = 'jfLw0wzIKIkOI8K-75zz4';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Public sources document a LockBit 5 ransomware/leak-site claim against Comercializadora Construtodo; encryption, outage, and data authenticity are not independently confirmed.',
	source_id = 'EuDuVvJrsSKE1_THDtqgp',
	updated_at = now()
WHERE incident_id = '5mbobIucocoJPCmJpQyus'
	AND is_primary = true;

UPDATE incident_impacts
SET
	service_disrupted = false,
	data_impacted = true,
	systems_impacted = true,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	impact_description = 'LockBit 5 claimed the victim on a leak site. No confirmed encryption, outage, or validated leaked data was found.',
	updated_at = now()
WHERE incident_id = '5mbobIucocoJPCmJpQyus';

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
	rationale = 'Public sources support a LockBit 5 leak-site claim, but no confirmed encryption, outage, or validated leaked data.',
	updated_at = now()
WHERE incident_id = '5mbobIucocoJPCmJpQyus';

UPDATE incident_attackers
SET
	claim_source_id = 'EuDuVvJrsSKE1_THDtqgp',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'lockbit5',
	updated_at = now()
WHERE incident_id = '5mbobIucocoJPCmJpQyus';

UPDATE incident_date_summaries
SET
	attacker_claimed_at = '2025-12-26',
	publicly_reported_at = '2025-12-26',
	primary_timeline_date = '2025-12-26',
	updated_at = now()
WHERE incident_id = 'Tuq7B_DKqCAhKiVneMBFd';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Public sources document a LockBit 5 ransomware/leak-site claim against TEALCA; encryption, outage, and data authenticity are not independently confirmed.',
	source_id = 'N3Lcti56Jfly8Je7OdDsa',
	updated_at = now()
WHERE incident_id = 'Tuq7B_DKqCAhKiVneMBFd'
	AND is_primary = true;

UPDATE incident_impacts
SET
	service_disrupted = false,
	data_impacted = true,
	systems_impacted = true,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	impact_description = 'LockBit 5 claimed TEALCA on a leak site and threatened data publication. No confirmed encryption, outage, or validated leaked data was found.',
	updated_at = now()
WHERE incident_id = 'Tuq7B_DKqCAhKiVneMBFd';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Public sources support a LockBit 5 claim against a logistics company, but no confirmed encryption, outage, or validated leaked data.',
	updated_at = now()
WHERE incident_id = 'Tuq7B_DKqCAhKiVneMBFd';

UPDATE incident_attackers
SET
	claim_source_id = 'N3Lcti56Jfly8Je7OdDsa',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'lockbit5',
	updated_at = now()
WHERE incident_id = 'Tuq7B_DKqCAhKiVneMBFd';

WITH touched_incidents(id) AS (
	VALUES
		('iG5c-PpJ63AE7o-JqR5e1'),
		('s-PhzpICS_APwyswtsr5w'),
		('-9k73TT5P0vWbzEre0PY-'),
		('Z0HiCp8XQUAwE2ppKVhLQ'),
		('mBbxRG7QfiiMi5_7OY6UD'),
		('zkrb6VuxAWwoUb9IMsUYg'),
		('rtCGQ9FrPXuD-ZK0-OJkF'),
		('rZcWQDlO4Uw_m-0Lfb39-'),
		('UacgPE1qSXFFVjeMZhRG0'),
		('Dj2983SV_VggJW0pMwmnR'),
		('3sqsQ-94sXGTy_n3wg0Vh'),
		('Sn0Bjgf3qBb0yHMdJUQSi'),
		('6OU7kNt2-w73Di7TIs9li'),
		('NhPBnh7eLqkha_YNxgh1j'),
		('I6lWDrc43DlisHCs75Nvd'),
		('esZJ-HeGTrF-4CoKzRqjS'),
		('Dk8gkWRnjcpCqNnuRGQ7d'),
		('jfLw0wzIKIkOI8K-75zz4'),
		('5mbobIucocoJPCmJpQyus'),
		('Tuq7B_DKqCAhKiVneMBFd')
),
explicit_translation_ids(record_type, record_id) AS (
	VALUES
		('incident_evidence_source', 'arCd-g-tRyxg-oHTOTkwb'),
		('victim', 'aZhbqIAvq6bMyamU5sETp'),
		('victim', '_FziUJBVjQTKVZFM2Xz95')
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
