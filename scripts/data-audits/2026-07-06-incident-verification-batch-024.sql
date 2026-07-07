BEGIN;

-- Manual audit batch 024.
-- Scope: .tmp/manual-incident-audit/batch-024.json.

UPDATE victims
SET criticality = 'important', public_service = false, updated_at = now()
WHERE id IN (
	'victim-cazadores-fake-news',
	'victim-correo-del-caroni',
	'5ii4xkkSNYrE360oh-rt9',
	'victim-melanio-escobar',
	'victim-qpev'
);

-- Digitel/Medusa is ransomware/extortion, not generic unauthorized content
-- modification.
UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'high',
	rationale = 'Medusa ransomware/extortion claim and subsequent data publication are reported by multiple sources.',
	source_id = 'UBLwdep6BecxoOsn_jLHA',
	updated_at = now()
WHERE incident_id = 'AB3sc5BlpziNZ5XiZm5mT' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Ransomware/extortion incident; initial access vector not public.',
	confidence_level = 'unknown',
	source_id = 'UBLwdep6BecxoOsn_jLHA',
	updated_at = now()
WHERE incident_id = 'AB3sc5BlpziNZ5XiZm5mT' AND is_primary = true;

-- Smartmatic-attributed electoral-data claim is disputed by Smartmatic.
UPDATE incidents
SET
	incident_status = 'disputed',
	verification_status = 'disputed',
	description = 'Un actor anonimo difundio capturas que supuestamente mostraban datos del sistema electoral venezolano con referencias a Smartmatic. Smartmatic nego la autenticidad y la atribucion, senalando que no presta servicios electorales en Venezuela desde 2017 y que no tuvo acceso al REP. El registro se conserva como reclamo disputado, no como brecha confirmada.',
	updated_at = now()
WHERE id = 'ZOwEqnbK63nHE7LiUxpR8';

UPDATE incident_classifications
SET
	category = 'undetermined',
	subcategory = 'disputed_breach_claim',
	confidence_level = 'low',
	rationale = 'The alleged leak is explicitly denied by Smartmatic and no independent validation of the dataset was found.',
	source_id = 'sgB_2Jq_NMeXg6F6wdJ_k',
	updated_at = now()
WHERE incident_id = 'ZOwEqnbK63nHE7LiUxpR8' AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	data_impacted = NULL,
	people_impacted = NULL,
	confidentiality_impacted = NULL,
	integrity_impacted = false,
	systems_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = '["electoral_data_claimed", "disputed_smartmatic_dataset"]'::jsonb,
	exposed_file_types = '["screenshot"]'::jsonb,
	affected_system_types = '["electoral_system_claimed"]'::jsonb,
	impact_description = 'Disputed dark-web claim; Smartmatic denied authenticity and connection to its systems. No service disruption or verified data exposure.',
	updated_at = now()
WHERE incident_id = 'ZOwEqnbK63nHE7LiUxpR8';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'none',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'unknown',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'Potentially sensitive if true, but the claim is disputed and unvalidated.',
	updated_at = now()
WHERE incident_id = 'ZOwEqnbK63nHE7LiUxpR8';

-- Melanio Escobar manipulated video: content/integrity abuse, not an
-- uncategorized incident.
UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'unauthorised_modification_of_information',
	confidence_level = 'high',
	rationale = 'Documented manipulation of a journalist video to discredit him.',
	source_id = 'audit-src-melanio-escobar-manipulated-video-2023-11-28-1',
	updated_at = now()
WHERE incident_id = 'melanio-escobar-manipulated-video-2023-11-28' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'impersonation_spoofing',
	vector_detail = 'Manipulated media/content amplification to discredit a journalist.',
	confidence_level = 'high',
	source_id = 'audit-src-melanio-escobar-manipulated-video-2023-11-28-1',
	updated_at = now()
WHERE incident_id = 'melanio-escobar-manipulated-video-2023-11-28' AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	data_impacted = false,
	people_impacted = true,
	systems_impacted = false,
	impact_description = 'Manipulated video harmed content integrity and targeted the journalist reputationally; no system compromise or data leak.',
	updated_at = now()
WHERE incident_id = 'melanio-escobar-manipulated-video-2023-11-28';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'none',
	information_impact = 'integrity_loss',
	recoverability = 'unknown',
	affected_scope = 'single_user',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Reputational/content-integrity attack against a journalist, not technical service compromise.',
	updated_at = now()
WHERE incident_id = 'melanio-escobar-manipulated-video-2023-11-28';

-- WhatsApp code-theft impersonation uses impersonation/spoofing vector.
UPDATE incident_vectors
SET
	vector = 'impersonation_spoofing',
	vector_detail = 'WhatsApp impersonation used to request verification codes.',
	confidence_level = 'high',
	updated_at = now()
WHERE incident_id IN ('qpev-whatsapp-phishing-2023-08-16', 'correo-caroni-whatsapp-phishing-2023-08-14') AND is_primary = true;

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'credentials',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Documented impersonation attempt to obtain WhatsApp verification codes.',
	updated_at = now()
WHERE incident_id IN ('qpev-whatsapp-phishing-2023-08-16', 'correo-caroni-whatsapp-phishing-2023-08-14');

-- Media DDoS incidents: documented, but not critical-service degradation.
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
	rationale = 'Documented media/civil-society website DDoS, with limited availability impact and no data compromise.',
	updated_at = now()
WHERE incident_id IN ('la-gran-aldea-ddos-2023-11-23', 'cazadores-fake-news-ddos-2023-09-14');

-- GlorySec defacements remain visible defacement/integrity incidents; make
-- impacts explicit and remove implied data exposure.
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
	impact_description = 'Public website defacement/integrity incident; no confirmed data exposure or sustained outage.',
	updated_at = now()
WHERE incident_id IN ('1ouGjKkO9kM_2JneFNrs9', 'EwWcUg5YIegfIpO7gTf0p', 'QoTNQH-qD5yafVso8todO');

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = CASE incident_id WHEN 'EwWcUg5YIegfIpO7gTf0p' THEN 'high'::confidence_level ELSE 'medium'::confidence_level END,
	rationale = 'Website defacement with no confirmed data exposure, financial loss, or critical service impact.',
	updated_at = now()
WHERE incident_id IN ('1ouGjKkO9kM_2JneFNrs9', 'EwWcUg5YIegfIpO7gTf0p', 'QoTNQH-qD5yafVso8todO');

COMMIT;
