BEGIN;

-- Manual audit batch 034.
-- Scope: .tmp/manual-incident-audit/batch-034.json.

-- Victim normalization for civil-society/media/political entities.
UPDATE victims
SET
	criticality = 'important',
	public_service = false,
	updated_at = now()
WHERE id IN ('victim-mud-unidadvenezuela-ve', 'Yz4N0BjBXaELYh0K6-Xyx', 'victim-correo-del-caroni');

UPDATE incident_victims
SET
	criticality = 'important',
	public_service = false,
	updated_at = now()
WHERE victim_id IN ('victim-mud-unidadvenezuela-ve', 'Yz4N0BjBXaELYh0K6-Xyx', 'victim-correo-del-caroni');

-- Remaining The Binary Guardians per-target portal records.
UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'website_defacement_or_dns_redirection',
	confidence_level = CASE incident_id
		WHEN 'tbguardians-ciara-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-antv-2017-07-31' THEN 'medium'::confidence_level
		WHEN 'tbguardians-mppeuct-2017-07-31' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	rationale = 'Public reporting links the target to The Binary Guardians website defacement/redirection campaign. No source confirms data theft or internal system compromise for this specific target.',
	source_id = CASE incident_id
		WHEN 'tbguardians-ciara-2017-08-07' THEN 'tbguardians-ciara-2017-08-07-source-1'
		WHEN 'tbguardians-vtv-2017-07-31' THEN 'tbguardians-vtv-2017-07-31-source-1'
		WHEN 'tbguardians-antv-2017-07-31' THEN 'tbguardians-antv-2017-07-31-source-2'
		WHEN 'tbguardians-mppeuct-2017-07-31' THEN 'tbguardians-mppeuct-2017-07-31-source-1'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN ('tbguardians-ciara-2017-08-07', 'tbguardians-vtv-2017-07-31', 'tbguardians-antv-2017-07-31', 'tbguardians-mppeuct-2017-07-31') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Website defacement/redirection or public portal outage during The Binary Guardians campaign; exact method varied or is not public.',
	confidence_level = 'medium',
	source_id = CASE incident_id
		WHEN 'tbguardians-ciara-2017-08-07' THEN 'tbguardians-ciara-2017-08-07-source-1'
		WHEN 'tbguardians-vtv-2017-07-31' THEN 'tbguardians-vtv-2017-07-31-source-1'
		WHEN 'tbguardians-antv-2017-07-31' THEN 'tbguardians-antv-2017-07-31-source-2'
		WHEN 'tbguardians-mppeuct-2017-07-31' THEN 'tbguardians-mppeuct-2017-07-31-source-1'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN ('tbguardians-ciara-2017-08-07', 'tbguardians-vtv-2017-07-31', 'tbguardians-antv-2017-07-31', 'tbguardians-mppeuct-2017-07-31') AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = false,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = '["public_website", "dns_resolution_or_web_redirection"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'tbguardians-ciara-2017-08-07' THEN 'CIARA/ciara.gov.ve was listed by IT Projects as affected in The Binary Guardians campaign. Evidence is single-source/campaign-list based, without direct victim confirmation or data exposure.'
		WHEN 'tbguardians-vtv-2017-07-31' THEN 'VTV/vtv.gob.ve was reported unavailable/affected during The Binary Guardians post-Constituent-election activity. No data exposure or internal compromise was reported.'
		WHEN 'tbguardians-antv-2017-07-31' THEN 'ANTV was listed by PanAm Post/Espacio Publico as affected during The Binary Guardians activity. Evidence is campaign-list based and does not confirm data exposure.'
		ELSE 'MPPEUCT/mppeuct.gob.ve was listed by Espacio Publico/PanAm Post as affected during The Binary Guardians activity. No data exposure or internal compromise was reported.'
	END,
	updated_at = now()
WHERE incident_id IN ('tbguardians-ciara-2017-08-07', 'tbguardians-vtv-2017-07-31', 'tbguardians-antv-2017-07-31', 'tbguardians-mppeuct-2017-07-31');

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN 'tbguardians-vtv-2017-07-31' THEN 'medium'::incident_severity_level ELSE 'low'::incident_severity_level END,
	functional_impact = CASE incident_id WHEN 'tbguardians-vtv-2017-07-31' THEN 'degraded_non_critical'::functional_impact ELSE 'minimal'::functional_impact END,
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = CASE incident_id WHEN 'tbguardians-vtv-2017-07-31' THEN 'potential'::critical_service_impact ELSE 'none'::critical_service_impact END,
	public_confidence_impact = CASE incident_id WHEN 'tbguardians-vtv-2017-07-31' THEN 'limited'::public_confidence_impact ELSE 'none'::public_confidence_impact END,
	confidence_level = CASE incident_id WHEN 'tbguardians-vtv-2017-07-31' THEN 'high'::confidence_level ELSE 'medium'::confidence_level END,
	rationale = 'Website defacement/redirection or public portal outage in a public campaign; no confirmed data exposure, internal compromise, or lasting service outage for the individual target.',
	updated_at = now()
WHERE incident_id IN ('tbguardians-ciara-2017-08-07', 'tbguardians-vtv-2017-07-31', 'tbguardians-antv-2017-07-31', 'tbguardians-mppeuct-2017-07-31');

UPDATE incident_attackers
SET
	attribution_confidence = CASE incident_id WHEN 'tbguardians-vtv-2017-07-31' THEN 'high'::confidence_level ELSE 'medium'::confidence_level END,
	attribution_basis = 'actor_claim',
	claim_source_id = CASE incident_id
		WHEN 'tbguardians-ciara-2017-08-07' THEN 'tbguardians-ciara-2017-08-07-source-1'
		WHEN 'tbguardians-vtv-2017-07-31' THEN 'tbguardians-vtv-2017-07-31-source-1'
		WHEN 'tbguardians-antv-2017-07-31' THEN 'tbguardians-antv-2017-07-31-source-2'
		WHEN 'tbguardians-mppeuct-2017-07-31' THEN 'tbguardians-mppeuct-2017-07-31-source-1'
		ELSE claim_source_id
	END,
	updated_at = now()
WHERE incident_id IN ('tbguardians-ciara-2017-08-07', 'tbguardians-vtv-2017-07-31', 'tbguardians-antv-2017-07-31', 'tbguardians-mppeuct-2017-07-31');

-- MUD / Unidad Venezuela defacements are separate from the government-site
-- Binary Guardians campaign.
UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'website_defacement',
	confidence_level = 'high',
	rationale = 'Public reports and rights/digital-freedom chronology document defacement of the Unidad Venezuela public site; no evidence links it to internal compromise.',
	source_id = CASE incident_id
		WHEN 'mud-unidadvenezuela-defacement-2017-07-29' THEN 'mud-unidadvenezuela-defacement-2017-07-29-source-2'
		ELSE 'mud-unidadvenezuela-defacement-2017-08-06-source-3'
	END,
	updated_at = now()
WHERE incident_id IN ('mud-unidadvenezuela-defacement-2017-07-29', 'mud-unidadvenezuela-defacement-2017-08-06') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Website defacement of unidadvenezuela.org; exact initial access method is not public.',
	confidence_level = 'medium',
	source_id = CASE incident_id
		WHEN 'mud-unidadvenezuela-defacement-2017-07-29' THEN 'mud-unidadvenezuela-defacement-2017-07-29-source-2'
		ELSE 'mud-unidadvenezuela-defacement-2017-08-06-source-3'
	END,
	updated_at = now()
WHERE incident_id IN ('mud-unidadvenezuela-defacement-2017-07-29', 'mud-unidadvenezuela-defacement-2017-08-06') AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = false,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = '["public_website"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'mud-unidadvenezuela-defacement-2017-07-29' THEN 'Unidad Venezuela/MUD public website was defaced before the Constituent Assembly election. No public evidence indicates data exposure or internal compromise.'
		ELSE 'Unidad Venezuela/MUD public website was defaced again on August 6, 2017. No public evidence indicates data exposure or internal compromise.'
	END,
	updated_at = now()
WHERE incident_id IN ('mud-unidadvenezuela-defacement-2017-07-29', 'mud-unidadvenezuela-defacement-2017-08-06');

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Public website defacement of political coalition site; no data exposure or critical-service impact.',
	updated_at = now()
WHERE incident_id IN ('mud-unidadvenezuela-defacement-2017-07-29', 'mud-unidadvenezuela-defacement-2017-08-06');

-- CNE July 2017: website defacement plus official Twitter takeover.
UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'website_defacement_and_social_media_account_takeover',
	confidence_level = 'high',
	rationale = 'Multiple sources document CNE website defacement/outage and takeover of the official Twitter account by The Binary Guardians.',
	source_id = 'pOqGFSJ92PfL0oS1_h-xd',
	updated_at = now()
WHERE incident_id = '4HlvGdU617QavQC3F1knn' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Website defacement plus official Twitter account takeover; exact initial access method is not public.',
	confidence_level = 'medium',
	source_id = 'pOqGFSJ92PfL0oS1_h-xd',
	updated_at = now()
WHERE incident_id = '4HlvGdU617QavQC3F1knn' AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = '["public_website", "twitter_account", "electoral_information_channel"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'The CNE website was defaced/unavailable and the official Twitter account was taken over to publish electoral-fraud messages after the Constituent Assembly election. No data exfiltration was reported.',
	updated_at = now()
WHERE incident_id = '4HlvGdU617QavQC3F1knn';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'degraded_critical',
	information_impact = 'integrity_loss',
	recoverability = 'supplemented',
	affected_scope = 'multiple_systems',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'significant',
	confidence_level = 'high',
	rationale = 'Confirmed integrity and availability impact on electoral authority website and official social channel during a high-salience election context.',
	updated_at = now()
WHERE incident_id = '4HlvGdU617QavQC3F1knn';

UPDATE incident_attackers
SET
	attribution_confidence = 'high',
	attribution_basis = 'actor_claim',
	claim_source_id = 'pOqGFSJ92PfL0oS1_h-xd',
	updated_at = now()
WHERE incident_id = '4HlvGdU617QavQC3F1knn';

-- TeamHDP / Carnet de la Patria.
UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector to the Carnet de la Patria/Patria platform was not public.',
	confidence_level = 'unknown',
	source_id = 'H2hx0b0ZSZ59ycmnKmUBT',
	updated_at = now()
WHERE incident_id = '2eCgRljE7emYUP6n_Jzim' AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = true,
	confidentiality_impacted = true,
	integrity_impacted = true,
	availability_impacted = NULL,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = false,
	service_disrupted = false,
	affected_system_types = '["carnet_de_la_patria_platform", "beneficiary_database", "affiliation_records"]'::jsonb,
	exposed_data_types = '["national_id", "phone_numbers", "email_addresses", "twitter_accounts", "home_addresses", "political_affiliation_or_participation", "officials_personal_data"]'::jsonb,
	impact_description = 'TeamHDP/#LaListaJustin publicly showed personal data from the Carnet de la Patria/Patria system and claimed database modifications/anulled affiliations of officials. Public reporting also noted Maduro''s card appeared as nonexistent/anulled on television.',
	updated_at = now()
WHERE incident_id = '2eCgRljE7emYUP6n_Jzim';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'degraded_critical',
	information_impact = 'sensitive_personal_data',
	recoverability = 'supplemented',
	affected_scope = 'multiple_users',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'significant',
	confidence_level = 'high',
	rationale = 'Confirmed sensitive personal-data exposure and claimed/visible integrity impact on a state social-benefits identity platform.',
	updated_at = now()
WHERE incident_id = '2eCgRljE7emYUP6n_Jzim';

UPDATE incident_attackers
SET
	attribution_confidence = 'high',
	attribution_basis = 'actor_claim',
	claim_source_id = 'H2hx0b0ZSZ59ycmnKmUBT',
	updated_at = now()
WHERE incident_id = '2eCgRljE7emYUP6n_Jzim';

-- COFAVIC / Correo del Caroni availability incidents.
UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'website_outage_or_take_down',
	confidence_level = 'high',
	rationale = CASE incident_id
		WHEN 'Fa_h1SB76ewehMBM1payZ' THEN 'Front Line Defenders/PROVEA document COFAVIC website unavailability during attacks in December 2016 and March 2017.'
		ELSE 'Media reporting documents Correo del Caroni taking its portal offline after a cyberattack, with at least 17 hours of downtime.'
	END,
	source_id = CASE incident_id
		WHEN 'Fa_h1SB76ewehMBM1payZ' THEN 'HxhqfQQJHdDKuG1goV4nY'
		ELSE 'audit-src-correo-caroni-webattack-2017-03-10-2'
	END,
	updated_at = now()
WHERE incident_id IN ('Fa_h1SB76ewehMBM1payZ', 'correo-caroni-webattack-2017-03-10') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Website attack/outage; exact technical method is not public.',
	confidence_level = 'unknown',
	source_id = CASE incident_id
		WHEN 'Fa_h1SB76ewehMBM1payZ' THEN 'HxhqfQQJHdDKuG1goV4nY'
		ELSE 'audit-src-correo-caroni-webattack-2017-03-10-2'
	END,
	updated_at = now()
WHERE incident_id IN ('Fa_h1SB76ewehMBM1payZ', 'correo-caroni-webattack-2017-03-10') AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = false,
	availability_impacted = true,
	data_impacted = false,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = CASE incident_id
		WHEN 'Fa_h1SB76ewehMBM1payZ' THEN '["ngo_website", "web_admin_access"]'::jsonb
		ELSE '["news_website", "web_server"]'::jsonb
	END,
	exposed_data_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'Fa_h1SB76ewehMBM1payZ' THEN 'COFAVIC website was inaccessible to staff for about four hours on March 20, 2017, with a prior December 2016 outage also reported. No data exfiltration was reported.'
		ELSE 'Correo del Caroni took its portal offline after a cyberattack on March 10, 2017; reporting notes at least 17 hours offline. No data exfiltration was reported.'
	END,
	updated_at = now()
WHERE incident_id IN ('Fa_h1SB76ewehMBM1payZ', 'correo-caroni-webattack-2017-03-10');

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN 'correo-caroni-webattack-2017-03-10' THEN 'medium'::incident_severity_level ELSE 'low'::incident_severity_level END,
	functional_impact = CASE incident_id WHEN 'correo-caroni-webattack-2017-03-10' THEN 'denial_non_critical'::functional_impact ELSE 'minimal'::functional_impact END,
	information_impact = 'none',
	recoverability = 'regular',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Website availability incident against NGO/media target; no data exposure or critical-service disruption.',
	updated_at = now()
WHERE incident_id IN ('Fa_h1SB76ewehMBM1payZ', 'correo-caroni-webattack-2017-03-10');

UPDATE incident_attackers
SET
	incident_role = 'unknown',
	attribution_confidence = 'low',
	attribution_basis = 'media_report',
	claim_source_id = CASE incident_id
		WHEN 'Fa_h1SB76ewehMBM1payZ' THEN 'HxhqfQQJHdDKuG1goV4nY'
		ELSE 'audit-src-correo-caroni-webattack-2017-03-10-2'
	END,
	updated_at = now()
WHERE incident_id IN ('Fa_h1SB76ewehMBM1payZ', 'correo-caroni-webattack-2017-03-10');

COMMIT;
