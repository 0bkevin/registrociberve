BEGIN;

-- Manual audit batch 011.
-- Scope: incidents in .tmp/manual-incident-audit/batch-011.json.
-- Ransomware/leak-site entries remain claims unless public evidence confirms encryption,
-- outage, exfiltration, or data authenticity.

UPDATE incident_classifications
SET
	confidence_level = 'medium',
	rationale = 'The DarkForums source supports a notalive database claim against Gobierno Bolivariano de Venezuela, but no official confirmation or independent validation was found.',
	source_id = 'Ln2-z5vZlHF_OtDkHZR6p',
	updated_at = now()
WHERE incident_id = 'pcsfoOIJN7m2d4mOfQzfZ'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	data_impacted = true,
	confidentiality_impacted = true,
	impact_description = 'DarkForums actor claim advertises a database attributed to Gobierno Bolivariano de Venezuela. Public evidence reviewed supports the existence of the claim, not dataset authenticity, source system, affected people, or operational disruption.',
	updated_at = now()
WHERE incident_id = 'pcsfoOIJN7m2d4mOfQzfZ';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Government database claim could be sensitive if authentic, but available evidence is a single actor/forum claim without official or technical validation.',
	updated_at = now()
WHERE incident_id = 'pcsfoOIJN7m2d4mOfQzfZ';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established; public evidence is limited to a forum database claim.',
	confidence_level = 'low',
	source_id = 'Ln2-z5vZlHF_OtDkHZR6p',
	updated_at = now()
WHERE incident_id = 'pcsfoOIJN7m2d4mOfQzfZ'
	AND is_primary = true;

UPDATE incident_classifications
SET
	category = 'fraud',
	subcategory = 'unauthorised_financial_transaction',
	confidence_level = 'high',
	rationale = 'Notitarde and the mayoral statement describe unauthorized cyber-enabled access to the official municipal bank account and financial resource theft, not a data leak.',
	source_id = 'fCWFBrhph2hocKhVcuTT1',
	updated_at = now()
WHERE incident_id = 'KddkP6mISkqkJQgIZhvs3'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	systems_impacted = true,
	money_impacted = true,
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = false,
	service_disrupted = false,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'The mayoral statement and local reporting describe a cyberattack against the official bank account of the Montalban municipality with theft of municipal funds and an active prosecutor investigation. No public evidence of personal-data exposure or service outage was found.',
	updated_at = now()
WHERE incident_id = 'KddkP6mISkqkJQgIZhvs3';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Official/local sources support unauthorized financial loss from a municipal bank account. Impact is financial and integrity-related, not a confidentiality/data-leak incident.',
	updated_at = now()
WHERE incident_id = 'KddkP6mISkqkJQgIZhvs3';

UPDATE incident_verifications
SET
	has_official_statement = true,
	strongest_source_url = 'https://instagram.com/alcaldiade_montalban/p/DNiYdFQuFrw',
	missing_evidence_items = '["Exact amount stolen from the municipal bank account was not found in public sources.", "Initial access vector was not publicly identified."]'::jsonb,
	conflicting_evidence_items = '[]'::jsonb,
	updated_at = now()
WHERE incident_id = 'KddkP6mISkqkJQgIZhvs3';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Public sources support a The Gentlemen ransomware/leak-site claim against Venezuela Re; no evidence confirms encryption, outage, or data authenticity.',
	source_id = 'efiVu5s5T3mO3BMRwbKZu',
	updated_at = now()
WHERE incident_id = 'wcAQHylD5wbWVfmaup-69'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = true,
	systems_impacted = false,
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	impact_description = 'The Gentlemen listed Venezuela Re as a claimed victim. Public evidence supports the ransomware/leak-site claim, but no official confirmation, encryption, outage, or validated leaked data was found.',
	updated_at = now()
WHERE incident_id = 'wcAQHylD5wbWVfmaup-69';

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
	rationale = 'Ransomware/leak-site claim against an insurer is publicly reported, but data authenticity, encryption and business impact remain unconfirmed.',
	updated_at = now()
WHERE incident_id = 'wcAQHylD5wbWVfmaup-69';

UPDATE incident_attackers
SET
	claim_source_id = 'efiVu5s5T3mO3BMRwbKZu',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'thegentlemen',
	updated_at = now()
WHERE incident_id = 'wcAQHylD5wbWVfmaup-69';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'service_disruption_claim',
	confidence_level = 'low',
	rationale = 'The public social report attributes a CANTV service-blocking claim to CyberTeam. No independent evidence or official confirmation of outage was found.',
	source_id = 'ao2IdKXuOVfq2T68t2K0y',
	updated_at = now()
WHERE incident_id = 'W0C0xpPx9zGgWKjdL7i0G'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = NULL,
	exfiltration_confirmed = false,
	data_impacted = NULL,
	systems_impacted = true,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = true,
	service_disrupted = false,
	service_availability_impacted = true,
	impact_description = 'Single public social report attributes to CyberTeam a claimed CANTV service-blocking incident. The source does not independently confirm outage scope, duration, technical method, or data exposure.',
	updated_at = now()
WHERE incident_id = 'W0C0xpPx9zGgWKjdL7i0G';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'unknown',
	recoverability = 'unknown',
	affected_scope = 'unknown',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Telecom-service impact would be important if authentic, but public evidence is limited to a low-confidence social report.',
	updated_at = now()
WHERE incident_id = 'W0C0xpPx9zGgWKjdL7i0G';

UPDATE incident_attackers
SET
	claim_source_id = 'ao2IdKXuOVfq2T68t2K0y',
	attribution_basis = 'media_report',
	attribution_confidence = 'low',
	updated_at = now()
WHERE incident_id = 'W0C0xpPx9zGgWKjdL7i0G';

UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'unauthorised_modification_of_information',
	confidence_level = 'medium',
	rationale = 'The available public source supports a CyberTeam defacement/modification claim against MPPRE, but no official or independent technical validation was found.',
	source_id = 'vly8iob90Fuf6M27AisJc',
	updated_at = now()
WHERE incident_id = 'bI76alojvvyLk_tcPhHe_'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = true,
	systems_impacted = true,
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = false,
	service_disrupted = false,
	impact_description = 'Public social reporting supports a CyberTeam defacement/unauthorized modification claim against MPPRE. No public source confirms data exposure, service disruption, or technical details.',
	updated_at = now()
WHERE incident_id = 'bI76alojvvyLk_tcPhHe_';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'integrity_loss',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'The claim concerns public-facing government content/integrity impact, not confirmed data leakage or service outage.',
	updated_at = now()
WHERE incident_id = 'bI76alojvvyLk_tcPhHe_';

UPDATE incident_attackers
SET
	claim_source_id = 'vly8iob90Fuf6M27AisJc',
	attribution_basis = 'media_report',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = 'bI76alojvvyLk_tcPhHe_';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Public reporting describes a Qilin ransomware claim against BNC with platform availability issues reported around the same period. Data exfiltration and encryption remain unconfirmed.',
	source_id = '3nKxD9O3pD47L1ZMtqoIi',
	updated_at = now()
WHERE incident_id = 'AdGPxFaW1lzp3ODk2XZFQ'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	data_impacted = true,
	systems_impacted = true,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = true,
	service_disrupted = true,
	service_availability_impacted = true,
	exposed_data_types = '["sensitive_data_unspecified"]'::jsonb,
	impact_description = 'Public media and social sources report a Qilin ransomware claim against BNC and platform-service failures around July 2025. Public evidence does not confirm encryption, validated exfiltration, or specific leaked data categories.',
	updated_at = now()
WHERE incident_id = 'AdGPxFaW1lzp3ODk2XZFQ';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'degraded_critical',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'A ransomware claim against a bank plus reported online-banking failures justifies high severity, while data exposure and encryption remain unconfirmed.',
	updated_at = now()
WHERE incident_id = 'AdGPxFaW1lzp3ODk2XZFQ';

UPDATE incident_attackers
SET
	claim_source_id = '3nKxD9O3pD47L1ZMtqoIi',
	attribution_basis = 'media_report',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'qilin',
	updated_at = now()
WHERE incident_id = 'AdGPxFaW1lzp3ODk2XZFQ';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Public ransomware trackers and reporting support a J Group claim against Venezolana de Pinturas; no official confirmation, encryption, outage or validated leaked data was found.',
	source_id = 'lQw1JiD74s8V-6LN5e_Fs',
	updated_at = now()
WHERE incident_id = 'xOkfzaH2hlJhkrEkMEFh0'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = true,
	systems_impacted = false,
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	impact_description = 'J Group listed Venezolana de Pinturas as a ransomware/leak-site victim. Public sources support the claim, but do not confirm encryption, outage, or data authenticity.',
	updated_at = now()
WHERE incident_id = 'xOkfzaH2hlJhkrEkMEFh0';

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
	rationale = 'Ransomware/leak-site claim is public but operational disruption and data contents are not validated.',
	updated_at = now()
WHERE incident_id = 'xOkfzaH2hlJhkrEkMEFh0';

UPDATE incident_attackers
SET
	claim_source_id = 'lQw1JiD74s8V-6LN5e_Fs',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'j_group',
	updated_at = now()
WHERE incident_id = 'xOkfzaH2hlJhkrEkMEFh0';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Hackmanac and ransomware tracker sources support a J Group ransomware/leak-site claim against Daycohost; no official confirmation, encryption, outage or validated leaked data was found.',
	source_id = 'BNY1yKo078NwWcZWM3d6T',
	updated_at = now()
WHERE incident_id = '7yMwfsCCQqnhIiKY5JvdB'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = true,
	systems_impacted = false,
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	impact_description = 'J Group listed Daycohost/Dayco Telecom as a ransomware/leak-site victim. Public sources support the claim, but do not confirm encryption, outage, or data authenticity.',
	updated_at = now()
WHERE incident_id = '7yMwfsCCQqnhIiKY5JvdB';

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
	rationale = 'Ransomware/leak-site claim affects a hosting/telecom provider, but public evidence does not confirm outage, encryption, or data authenticity.',
	updated_at = now()
WHERE incident_id = '7yMwfsCCQqnhIiKY5JvdB';

UPDATE incident_attackers
SET
	claim_source_id = 'BNY1yKo078NwWcZWM3d6T',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'j_group',
	updated_at = now()
WHERE incident_id = '7yMwfsCCQqnhIiKY5JvdB';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Ransomware.live, Breachsense, Hackmanac and HookPhish support a NightSpire ransomware/leak-site claim against BranchCore; public evidence does not confirm encryption, outage, or data authenticity.',
	source_id = 'Hb3Gbm-TRnHLSxMrhv6NE',
	updated_at = now()
WHERE incident_id = 'jAN7GShavOfRnOERLhoe4'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = true,
	systems_impacted = false,
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	impact_description = 'NightSpire listed BranchCore Technology C.A. as a ransomware/leak-site victim. Multiple trackers and security summaries support the claim, but do not confirm encryption, outage, or data authenticity.',
	updated_at = now()
WHERE incident_id = 'jAN7GShavOfRnOERLhoe4';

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
	rationale = 'Public sources support a NightSpire ransomware/leak-site claim, but not validated leaked data, encryption, service disruption, or material impact.',
	updated_at = now()
WHERE incident_id = 'jAN7GShavOfRnOERLhoe4';

UPDATE incident_attackers
SET
	claim_source_id = 'Hb3Gbm-TRnHLSxMrhv6NE',
	attribution_basis = 'researcher_assessment',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'nightspire',
	updated_at = now()
WHERE incident_id = 'jAN7GShavOfRnOERLhoe4';

WITH touched_incidents(id) AS (
	VALUES
		('pcsfoOIJN7m2d4mOfQzfZ'),
		('KddkP6mISkqkJQgIZhvs3'),
		('wcAQHylD5wbWVfmaup-69'),
		('W0C0xpPx9zGgWKjdL7i0G'),
		('bI76alojvvyLk_tcPhHe_'),
		('AdGPxFaW1lzp3ODk2XZFQ'),
		('xOkfzaH2hlJhkrEkMEFh0'),
		('7yMwfsCCQqnhIiKY5JvdB'),
		('jAN7GShavOfRnOERLhoe4')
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
