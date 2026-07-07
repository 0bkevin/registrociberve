BEGIN;

-- Manual audit batch 026.
-- Scope: .tmp/manual-incident-audit/batch-026.json.

UPDATE victims
SET criticality = 'important', public_service = false, updated_at = now()
WHERE id IN ('victim-alertas24', 'victim-diario-panorama', 'FONXradYkhkYiqwTxqjJx');

-- Ransomware/extortion listings.
UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = CASE incident_id WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN 'high'::confidence_level ELSE 'medium'::confidence_level END,
	rationale = 'Ransomware/extortion listing or leak-site claim; impact scope varies by public validation.',
	source_id = CASE incident_id
		WHEN '1FsLg8H5Atweongg5j7wV' THEN 'gWZIbcL4A1oUnuwKbiqLq'
		WHEN 'GJsVEnOBA9CbIpL6nTfIK' THEN 'AtVec7wQk1ds-xNgdCvKs'
		WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN 'TjtJ6mrWsCne5ckk9O8SQ'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN ('1FsLg8H5Atweongg5j7wV', 'GJsVEnOBA9CbIpL6nTfIK', 'H7-w_sd3CWLwpIxDYXrnv') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Ransomware/extortion claim; initial access vector not public.',
	confidence_level = 'unknown',
	updated_at = now()
WHERE incident_id IN ('1FsLg8H5Atweongg5j7wV', 'GJsVEnOBA9CbIpL6nTfIK', 'H7-w_sd3CWLwpIxDYXrnv') AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = CASE incident_id WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN true ELSE NULL END,
	data_impacted = true,
	people_impacted = CASE incident_id WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN true ELSE NULL END,
	confidentiality_impacted = true,
	integrity_impacted = NULL,
	systems_impacted = NULL,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = CASE incident_id
		WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN '["identity_documents", "tax_documents", "insurance_requests", "internal_bank_documents"]'::jsonb
		WHEN 'GJsVEnOBA9CbIpL6nTfIK' THEN '["insurance_documents_claimed", "identity_documents_claimed", "tax_documents_claimed", "financial_documents_claimed"]'::jsonb
		ELSE '["corporate_data_claimed"]'::jsonb
	END,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN 'LockBit listed Banco de Venezuela and later reporting reviewed published files. Bank denied platform compromise in April; data publication was reported later by media.'
		WHEN 'GJsVEnOBA9CbIpL6nTfIK' THEN 'ALPHV/BlackCat leak-site and trackers claim confidential data theft from La Occidental; no official victim confirmation or forensic validation found.'
		ELSE 'Royal ransomware listing for Ferreteria EPA; no official victim confirmation, data validation, or service impact details found.'
	END,
	updated_at = now()
WHERE incident_id IN ('1FsLg8H5Atweongg5j7wV', 'GJsVEnOBA9CbIpL6nTfIK', 'H7-w_sd3CWLwpIxDYXrnv');

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN 'high'::incident_severity_level ELSE 'medium'::incident_severity_level END,
	functional_impact = 'unknown',
	information_impact = CASE incident_id WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN 'sensitive_personal_data'::information_impact ELSE 'proprietary_data'::information_impact END,
	recoverability = 'extended',
	affected_scope = CASE incident_id WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN 'multiple_users'::affected_scope ELSE 'organization'::affected_scope END,
	critical_service_impact = CASE incident_id WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN 'potential'::critical_service_impact ELSE 'none'::critical_service_impact END,
	public_confidence_impact = CASE incident_id WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN 'moderate'::public_confidence_impact ELSE 'limited'::public_confidence_impact END,
	confidence_level = CASE incident_id WHEN 'H7-w_sd3CWLwpIxDYXrnv' THEN 'high'::confidence_level ELSE 'medium'::confidence_level END,
	rationale = 'Ransomware/extortion claim; confidence and severity are higher where media reported published files.',
	updated_at = now()
WHERE incident_id IN ('1FsLg8H5Atweongg5j7wV', 'GJsVEnOBA9CbIpL6nTfIK', 'H7-w_sd3CWLwpIxDYXrnv');

-- Sistema Patria separate leak claim.
UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Claimed misconfiguration exposing accounts/data.',
	confidence_level = 'medium',
	source_id = 'Gm4nRmn3ElIUz5gQXrOGb',
	updated_at = now()
WHERE incident_id = 'Hfe-CbghBy43rhmmfR1mw' AND is_primary = true;

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'sensitive_personal_data',
	recoverability = 'unknown',
	affected_scope = 'multiple_users',
	critical_service_impact = 'potential',
	public_confidence_impact = 'significant',
	confidence_level = 'medium',
	rationale = 'Public media preserve a 90,000-account Patria data claim, but there is no official confirmation.',
	updated_at = now()
WHERE incident_id = 'Hfe-CbghBy43rhmmfR1mw';

-- Ministerio Publico defacement: remove duplicated Patria leak impact from this
-- incident, which is already represented separately.
UPDATE incidents
SET
	description = 'El 4 de mayo de 2023 atacantes alteraron la pagina web del Ministerio Publico con mensajes politicos y referencias a TeamHDP/Sistem Fail. Medios corroboraron el defacement. El reclamo de 90.000 cuentas del Sistema Patria se conserva en un registro separado.',
	updated_at = now()
WHERE id = 'gA28R8GIKXbbXHuY5xZIl';

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = true,
	service_disrupted = true,
	service_availability_impacted = true,
	exposed_record_count = NULL,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website"]'::jsonb,
	impact_description = 'Ministerio Publico website defacement with political messages. The claimed Patria data exposure is tracked separately and is not confirmed as Ministerio Publico data.',
	updated_at = now()
WHERE incident_id = 'gA28R8GIKXbbXHuY5xZIl';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'integrity_loss',
	recoverability = 'supplemented',
	affected_scope = 'single_system',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Confirmed public website defacement; Patria data claim is separate.',
	updated_at = now()
WHERE incident_id = 'gA28R8GIKXbbXHuY5xZIl';

-- TeleSUR defacement confirmed by outlet/media; no data leak.
UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Compromised publishing account or web content-management access.',
	confidence_level = 'high',
	source_id = 'PgCLQ8rGGTAcCMBAjOJuX',
	updated_at = now()
WHERE incident_id = 'okXI2zOvXk-o1qPBtdR6l' AND is_primary = true;

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Confirmed short-lived content integrity incident via publishing account; no data exposure.',
	updated_at = now()
WHERE incident_id = 'okXI2zOvXk-o1qPBtdR6l';

-- Aporrea DDoS: documented civil-society/media site outage, not critical
-- service degradation.
UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Documented DDoS against media/civil-society portal; no data compromise.',
	updated_at = now()
WHERE incident_id = 'aporrea-ddos-2023-05-07';

-- Impersonation/content-abuse cases.
UPDATE incident_vectors
SET
	vector = 'impersonation_spoofing',
	vector_detail = CASE incident_id
		WHEN 'diario-panorama-domain-impersonation-2023-05-03' THEN 'Domain/brand impersonation affecting the outlet identity and availability.'
		WHEN 'alertas24-whatsapp-impersonation-2023-04-20' THEN 'WhatsApp impersonation used to circulate false information.'
		ELSE 'False copyright/plagiarism complaint using impersonated identity to restrict content.'
	END,
	confidence_level = 'high',
	updated_at = now()
WHERE incident_id IN (
	'diario-panorama-domain-impersonation-2023-05-03',
	'alertas24-whatsapp-impersonation-2023-04-20',
	'el-nacional-false-copyright-restriction-2023-03-06'
) AND is_primary = true;

UPDATE incident_classifications
SET
	category = CASE incident_id WHEN 'alertas24-whatsapp-impersonation-2023-04-20' THEN 'information_content_security'::incident_classification_category ELSE 'fraud'::incident_classification_category END,
	subcategory = CASE incident_id WHEN 'alertas24-whatsapp-impersonation-2023-04-20' THEN 'unauthorised_modification_of_information' ELSE 'phishing' END,
	rationale = CASE incident_id WHEN 'alertas24-whatsapp-impersonation-2023-04-20' THEN 'Brand impersonation used to circulate false information, not credential theft.' ELSE rationale END,
	updated_at = now()
WHERE incident_id IN ('diario-panorama-domain-impersonation-2023-05-03','alertas24-whatsapp-impersonation-2023-04-20','el-nacional-false-copyright-restriction-2023-03-06') AND is_primary = true;

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = CASE incident_id WHEN 'alertas24-whatsapp-impersonation-2023-04-20' THEN 'none'::functional_impact ELSE 'degraded_non_critical'::functional_impact END,
	information_impact = 'integrity_loss',
	recoverability = 'supplemented',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Documented impersonation/content-abuse incident affecting media identity or availability, with no confirmed data compromise.',
	updated_at = now()
WHERE incident_id IN ('diario-panorama-domain-impersonation-2023-05-03','alertas24-whatsapp-impersonation-2023-04-20','el-nacional-false-copyright-restriction-2023-03-06');

COMMIT;
