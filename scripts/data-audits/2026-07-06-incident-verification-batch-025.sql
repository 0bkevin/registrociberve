BEGIN;

-- Manual audit batch 025.
-- Scope: .tmp/manual-incident-audit/batch-025.json.

UPDATE victims
SET criticality = 'important', public_service = false, updated_at = now()
WHERE id IN (
	'victim-el-nacional',
	'BAGCEL0H0arT6PwC69k3q',
	'victim-joel-dullroy',
	'victim-laura-clisanchez',
	'victim-radio-fe-alegria-noticias',
	'victim-rdn-venezuela'
);

-- GENICA/8BASE is ransomware/extortion.
UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = '8BASE listed General de Alimentos Nisa/GENICA on ransomware tracking sources; victim confirmation and impact scope are absent.',
	source_id = 'D56vwkUaY9Rm-XWvIoxuB',
	updated_at = now()
WHERE incident_id = 'vT6v3obnUnH4c1alcyngv' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Ransomware/extortion listing; initial access vector not public.',
	confidence_level = 'unknown',
	source_id = 'D56vwkUaY9Rm-XWvIoxuB',
	updated_at = now()
WHERE incident_id = 'vT6v3obnUnH4c1alcyngv' AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = true,
	people_impacted = NULL,
	confidentiality_impacted = true,
	integrity_impacted = NULL,
	systems_impacted = NULL,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = '["corporate_data_claimed"]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '[]'::jsonb,
	impact_description = '8BASE/ransomware tracking sources list GENICA as a victim. Data exposure is claimed, but no official confirmation, dump validation, or operational impact details were found.',
	updated_at = now()
WHERE incident_id = 'vT6v3obnUnH4c1alcyngv';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'proprietary_data',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Ransomware listing/data claim, but no confirmed service impact or validated data publication.',
	updated_at = now()
WHERE incident_id = 'vT6v3obnUnH4c1alcyngv';

-- SENCAMER and Conviasa remain public defacement/integrity claims.
UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website"]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'vzT55FukOj3wYLicagotp' THEN 'TeamHDP/SENCAMER hack or defacement claim is publicly reported; no data exposure or material service impact confirmed.'
		ELSE 'TeamHDP/Conviasa defacement is publicly reported; no data exposure or material service impact confirmed.'
	END,
	updated_at = now()
WHERE incident_id IN ('vzT55FukOj3wYLicagotp', '1trkXlpreSA-tiAAfFA5u');

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = CASE incident_id WHEN '1trkXlpreSA-tiAAfFA5u' THEN 'potential'::critical_service_impact ELSE 'none'::critical_service_impact END,
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Public defacement/integrity claim with no confirmed data exposure or broader operational impact.',
	updated_at = now()
WHERE incident_id IN ('vzT55FukOj3wYLicagotp', '1trkXlpreSA-tiAAfFA5u');

-- WhatsApp verification-code phishing / social impersonation.
UPDATE incident_vectors
SET
	vector = 'impersonation_spoofing',
	vector_detail = CASE incident_id
		WHEN 'joel-dullroy-impersonation-2023-05-15' THEN 'Fake profile/photo impersonation of the journalist.'
		WHEN 'laura-clisanchez-impersonation-2023-05-15' THEN 'Fake email/messages and screenshots used to impersonate or discredit the journalist.'
		WHEN 'laura-clisanchez-impersonation-2023-06-19' THEN 'Instagram impersonation/defamation account.'
		ELSE 'WhatsApp impersonation used to request verification codes.'
	END,
	confidence_level = 'high',
	updated_at = now()
WHERE incident_id IN (
	'radio-fe-alegria-whatsapp-phishing-2023-08-14',
	'rdn-whatsapp-phishing-2023-07-21',
	'el-nacional-whatsapp-phishing-2023-06-12',
	'el-pitazo-whatsapp-phishing-2023-05-26',
	'joel-dullroy-impersonation-2023-05-15',
	'laura-clisanchez-impersonation-2023-05-15',
	'laura-clisanchez-impersonation-2023-06-19'
) AND is_primary = true;

UPDATE incident_impacts
SET
	systems_impacted = false,
	confidentiality_impacted = CASE
		WHEN incident_id IN (
			'radio-fe-alegria-whatsapp-phishing-2023-08-14',
			'rdn-whatsapp-phishing-2023-07-21',
			'el-nacional-whatsapp-phishing-2023-06-12',
			'el-pitazo-whatsapp-phishing-2023-05-26'
		) THEN true
		ELSE false
	END,
	integrity_impacted = CASE
		WHEN incident_id IN (
			'joel-dullroy-impersonation-2023-05-15',
			'laura-clisanchez-impersonation-2023-05-15',
			'laura-clisanchez-impersonation-2023-06-19'
		) THEN true
		ELSE false
	END,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = CASE
		WHEN incident_id IN (
			'joel-dullroy-impersonation-2023-05-15',
			'laura-clisanchez-impersonation-2023-05-15',
			'laura-clisanchez-impersonation-2023-06-19'
		) THEN 'Identity impersonation/defamation targeting a journalist; no technical system compromise confirmed.'
		ELSE 'Media identity was impersonated to request WhatsApp verification codes; no confirmed system compromise.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'radio-fe-alegria-whatsapp-phishing-2023-08-14',
	'rdn-whatsapp-phishing-2023-07-21',
	'el-nacional-whatsapp-phishing-2023-06-12',
	'el-pitazo-whatsapp-phishing-2023-05-26',
	'joel-dullroy-impersonation-2023-05-15',
	'laura-clisanchez-impersonation-2023-05-15',
	'laura-clisanchez-impersonation-2023-06-19'
);

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'none',
	information_impact = CASE
		WHEN incident_id IN (
			'joel-dullroy-impersonation-2023-05-15',
			'laura-clisanchez-impersonation-2023-05-15',
			'laura-clisanchez-impersonation-2023-06-19'
		) THEN 'integrity_loss'::information_impact
		ELSE 'credentials'::information_impact
	END,
	recoverability = 'unknown',
	affected_scope = CASE
		WHEN incident_id IN (
			'joel-dullroy-impersonation-2023-05-15',
			'laura-clisanchez-impersonation-2023-05-15',
			'laura-clisanchez-impersonation-2023-06-19'
		) THEN 'single_user'::affected_scope
		ELSE 'organization'::affected_scope
	END,
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Documented impersonation/phishing attempt; no confirmed service disruption.',
	updated_at = now()
WHERE incident_id IN (
	'radio-fe-alegria-whatsapp-phishing-2023-08-14',
	'rdn-whatsapp-phishing-2023-07-21',
	'el-nacional-whatsapp-phishing-2023-06-12',
	'el-pitazo-whatsapp-phishing-2023-05-26',
	'joel-dullroy-impersonation-2023-05-15',
	'laura-clisanchez-impersonation-2023-05-15',
	'laura-clisanchez-impersonation-2023-06-19'
);

COMMIT;
