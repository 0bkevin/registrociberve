BEGIN;

-- Manual audit batch 023.
-- Scope: .tmp/manual-incident-audit/batch-023.json.

UPDATE victims
SET criticality = 'important', updated_at = now()
WHERE id IN ('0JYt4Yq-9KU2WwtE6TjMu', 'v0YaUI3mLdYg_moue6gfw');

UPDATE incident_victims
SET incident_victim_role = 'direct_victim', updated_at = now()
WHERE incident_id = '-xJr6GFj08-gSOkfw7Obk' AND victim_id = 'FVGGJNz-QZJ5VuDrtc8p7';

-- CNE 28J: strongest technical case in this batch.
UPDATE incidents
SET
	verification_status = 'verified',
	description = 'Team Cymru observo un pico de trafico compatible con DDoS contra la IP que alojaba portales del CNE (SAFE/SICOFPE) durante unos 34 minutos el 28 de julio de 2024. El analisis no sustenta el supuesto hackeo del conteo de votos ni la atribucion oficial a Macedonia del Norte; el impacto confirmado es disponibilidad de portales.',
	updated_at = now()
WHERE id = 'zI5xgWyHPz3Mk4IuJND7X';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'distributed_denial_of_service',
	confidence_level = 'high',
	rationale = 'Team Cymru observed DDoS-like traffic against CNE access portals; no vote-count manipulation was technically substantiated.',
	source_id = 'qHKwZMCKaDmqdfxJq5mD1',
	updated_at = now()
WHERE incident_id = 'zI5xgWyHPz3Mk4IuJND7X' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'DDoS-like traffic spike against CNE access portals, observed by Team Cymru.',
	confidence_level = 'high',
	source_id = 'qHKwZMCKaDmqdfxJq5mD1',
	updated_at = now()
WHERE incident_id = 'zI5xgWyHPz3Mk4IuJND7X' AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = true,
	confidentiality_impacted = false,
	integrity_impacted = false,
	systems_impacted = true,
	availability_impacted = true,
	service_disrupted = true,
	service_availability_impacted = true,
	affected_system_types = '["electoral_access_portals", "public_electoral_web_services"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	impact_description = 'DDoS-like traffic affected CNE access portals for about 34 minutes. No data exfiltration, vote-count manipulation, or Macedonian-origin attack was technically substantiated.',
	updated_at = now()
WHERE incident_id = 'zI5xgWyHPz3Mk4IuJND7X';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'regular',
	affected_scope = 'national',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'significant',
	confidence_level = 'high',
	rationale = 'Election-day availability impact is technically supported; alleged vote-system compromise is not.',
	updated_at = now()
WHERE incident_id = 'zI5xgWyHPz3Mk4IuJND7X';

-- GhostSec/CANTV modems: public claim is detailed but not officially confirmed.
UPDATE incidents
SET
	verification_status = 'partially_verified',
	updated_at = now()
WHERE id = '-xJr6GFj08-gSOkfw7Obk';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'outage',
	confidence_level = 'medium',
	rationale = 'Detailed GhostSec claim and media reporting describe modem disruption via TR-069, but CANTV did not officially confirm the count or scope.',
	source_id = 'GTqb4ruiIQ0_6oxk6N6DA',
	updated_at = now()
WHERE incident_id = '-xJr6GFj08-gSOkfw7Obk' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'other',
	vector_detail = 'Claimed abuse of TR-069/remote modem management and credential/configuration changes.',
	confidence_level = 'medium',
	source_id = 'GTqb4ruiIQ0_6oxk6N6DA',
	updated_at = now()
WHERE incident_id = '-xJr6GFj08-gSOkfw7Obk' AND is_primary = true;

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'multiple_users',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Detailed but actor-sourced modem disruption claim against telecom infrastructure; count and scope not officially confirmed.',
	updated_at = now()
WHERE incident_id = '-xJr6GFj08-gSOkfw7Obk';

-- Farmatodo: confirmed payment/electronic-service outage, attribution uncertain.
UPDATE incidents
SET
	verification_status = 'partially_verified',
	updated_at = now()
WHERE id = 'O740EjEPPUgOUv0LihwoI';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'outage',
	confidence_level = 'medium',
	rationale = 'Public reporting documents payment/electronic service outage; Medusa attribution is secondary and unconfirmed.',
	source_id = '0_pTnioTuKYQfNadoDg3V',
	updated_at = now()
WHERE incident_id = 'O740EjEPPUgOUv0LihwoI' AND is_primary = true;

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'Payment channels were unavailable for hours; no data exposure or ransomware attribution was confirmed by Farmatodo.',
	updated_at = now()
WHERE incident_id = 'O740EjEPPUgOUv0LihwoI';

-- Avelina/Inproceca: ransomware/extortion claim plus official company
-- acknowledgement of a cyberattack.
UPDATE incidents
SET
	verification_status = 'partially_verified',
	description = 'Inproceca/Avelina denuncio un ciberataque ante el CICPC y reportes de trackers atribuyeron el caso a Akira. La evidencia publica respalda un incidente contra la plataforma tecnologica y un listing/claim de ransomware, pero no confirma datos filtrados ni alcance forense.',
	updated_at = now()
WHERE id = 'L86NoJj8HVnZyXKLl0E7O';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Official/company reporting supports cyberattack; trackers list Akira ransomware, but exfiltration/publication is not independently confirmed.',
	source_id = 'HJx4buYYu8DeM32oUOr5R',
	updated_at = now()
WHERE incident_id = 'L86NoJj8HVnZyXKLl0E7O' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Ransomware/extortion claim; initial access vector not public.',
	confidence_level = 'unknown',
	source_id = 'HJx4buYYu8DeM32oUOr5R',
	updated_at = now()
WHERE incident_id = 'L86NoJj8HVnZyXKLl0E7O' AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	data_impacted = NULL,
	people_impacted = NULL,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	systems_impacted = true,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = NULL,
	exposed_data_types = '["corporate_data_claimed"]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["technology_platform"]'::jsonb,
	impact_description = 'Company/media reporting supports a cyberattack against Avelina/Inproceca; Akira attribution/listing is tracker-supported, but data exfiltration and operational scope are not independently confirmed.',
	updated_at = now()
WHERE incident_id = 'L86NoJj8HVnZyXKLl0E7O';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'proprietary_data',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'Ransomware/extortion claim against food producer, but data publication and impact scope are unconfirmed.',
	updated_at = now()
WHERE incident_id = 'L86NoJj8HVnZyXKLl0E7O';

-- GlorySec weak/aggregate campaign records.
UPDATE incidents
SET
	verification_status = CASE id
		WHEN '2bhI3LRJ6nTy07BbhPWuI' THEN 'partially_verified'::verification_status
		WHEN 'A01ZZ1ybmAzWdvwCA1GjZ' THEN 'partially_verified'::verification_status
		ELSE 'unverified'::verification_status
	END,
	description = CASE id
		WHEN 'LAnRXIoRdrXP4aAWAreyh' THEN 'GlorySec afirmo haber distribuido un gusano por USB e infectado mas de 100 empresas en Ciudad Guayana. Trend Micro y Daily Dark Web registran el reclamo, pero no hay lista validada de victimas ni confirmacion independiente del alcance.'
		WHEN 'YvNY4Ytg7xzP5-S27OeHl' THEN 'King Bike aparece como pista/captura dentro de la campana de malware USB de GlorySec, pero no hay evidencia independiente suficiente para confirmar un incidente separado.'
		WHEN '2bhI3LRJ6nTy07BbhPWuI' THEN 'GlorySec reclamo el defacement de Tu Ticket Venezuela dentro de su campana contra sitios venezolanos. Las fuentes preservan el claim/listing; no hay confirmacion de la victima ni fuga de datos.'
		WHEN 'A01ZZ1ybmAzWdvwCA1GjZ' THEN 'GlorySec reivindico tomar mas de 50 sitios venezolanos, principalmente privados. Se conserva como reclamo agregado de campana; no valida que cada sitio listado haya sido comprometido ni que se hayan filtrado datos.'
		WHEN 'KaUxFIx9PHUTIAWyM6l7T' THEN 'GlorySec reclamo acceso al PSUV en abril de 2024. Fuentes de investigacion lo mencionan como caso de estudio/campana, pero no hay validacion independiente de datos filtrados.'
		WHEN 'N7IDaXgWTh6i_gqZASVYK' THEN 'GlorySec/Residual reclamo acceso a sistemas del BCV en abril de 2024. La evidencia publica disponible es principalmente social/media claim y no valida acceso, credenciales ni datos.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN (
	'LAnRXIoRdrXP4aAWAreyh',
	'YvNY4Ytg7xzP5-S27OeHl',
	'2bhI3LRJ6nTy07BbhPWuI',
	'A01ZZ1ybmAzWdvwCA1GjZ',
	'KaUxFIx9PHUTIAWyM6l7T',
	'N7IDaXgWTh6i_gqZASVYK'
);

UPDATE incident_classifications
SET
	category = CASE incident_id
		WHEN 'LAnRXIoRdrXP4aAWAreyh' THEN 'malicious_code'::incident_classification_category
		WHEN 'YvNY4Ytg7xzP5-S27OeHl' THEN 'undetermined'::incident_classification_category
		WHEN 'N7IDaXgWTh6i_gqZASVYK' THEN 'undetermined'::incident_classification_category
		ELSE category
	END,
	subcategory = CASE incident_id
		WHEN 'LAnRXIoRdrXP4aAWAreyh' THEN 'infected_system'
		WHEN 'YvNY4Ytg7xzP5-S27OeHl' THEN 'unconfirmed_actor_claim'
		WHEN 'N7IDaXgWTh6i_gqZASVYK' THEN 'unconfirmed_actor_claim'
		ELSE subcategory
	END,
	confidence_level = CASE incident_id
		WHEN '2bhI3LRJ6nTy07BbhPWuI' THEN 'medium'::confidence_level
		WHEN 'A01ZZ1ybmAzWdvwCA1GjZ' THEN 'medium'::confidence_level
		ELSE 'low'::confidence_level
	END,
	rationale = 'Public sources preserve actor/campaign claims, but victim-specific compromise or data exposure is not independently validated.',
	updated_at = now()
WHERE incident_id IN (
	'LAnRXIoRdrXP4aAWAreyh',
	'YvNY4Ytg7xzP5-S27OeHl',
	'2bhI3LRJ6nTy07BbhPWuI',
	'A01ZZ1ybmAzWdvwCA1GjZ',
	'KaUxFIx9PHUTIAWyM6l7T',
	'N7IDaXgWTh6i_gqZASVYK'
) AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = CASE incident_id WHEN 'KaUxFIx9PHUTIAWyM6l7T' THEN true WHEN 'N7IDaXgWTh6i_gqZASVYK' THEN true ELSE false END,
	exfiltration_confirmed = false,
	data_impacted = CASE incident_id WHEN 'KaUxFIx9PHUTIAWyM6l7T' THEN NULL WHEN 'N7IDaXgWTh6i_gqZASVYK' THEN NULL ELSE false END,
	people_impacted = false,
	confidentiality_impacted = CASE incident_id WHEN 'KaUxFIx9PHUTIAWyM6l7T' THEN NULL WHEN 'N7IDaXgWTh6i_gqZASVYK' THEN NULL ELSE false END,
	integrity_impacted = CASE incident_id WHEN '2bhI3LRJ6nTy07BbhPWuI' THEN true WHEN 'A01ZZ1ybmAzWdvwCA1GjZ' THEN true ELSE NULL END,
	systems_impacted = NULL,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_record_count = NULL,
	exposed_data_types = CASE incident_id WHEN 'KaUxFIx9PHUTIAWyM6l7T' THEN '["party_data_claimed"]'::jsonb WHEN 'N7IDaXgWTh6i_gqZASVYK' THEN '["central_bank_access_or_credentials_claimed"]'::jsonb ELSE '[]'::jsonb END,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = CASE incident_id WHEN 'LAnRXIoRdrXP4aAWAreyh' THEN '["usb_worm_infection_claimed"]'::jsonb WHEN 'YvNY4Ytg7xzP5-S27OeHl' THEN '["instagram_or_endpoint_claimed"]'::jsonb ELSE affected_system_types END,
	impact_description = 'GlorySec/campaign claim preserved; victim-specific compromise, exact scope, and data exposure are not independently validated.',
	updated_at = now()
WHERE incident_id IN (
	'LAnRXIoRdrXP4aAWAreyh',
	'YvNY4Ytg7xzP5-S27OeHl',
	'2bhI3LRJ6nTy07BbhPWuI',
	'A01ZZ1ybmAzWdvwCA1GjZ',
	'KaUxFIx9PHUTIAWyM6l7T',
	'N7IDaXgWTh6i_gqZASVYK'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN 'N7IDaXgWTh6i_gqZASVYK' THEN 'high'::incident_severity_level ELSE 'medium'::incident_severity_level END,
	functional_impact = 'unknown',
	information_impact = CASE incident_id WHEN 'N7IDaXgWTh6i_gqZASVYK' THEN 'government_sensitive'::information_impact WHEN 'KaUxFIx9PHUTIAWyM6l7T' THEN 'suspected'::information_impact ELSE 'none'::information_impact END,
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = CASE incident_id WHEN 'N7IDaXgWTh6i_gqZASVYK' THEN 'potential'::critical_service_impact ELSE 'none'::critical_service_impact END,
	public_confidence_impact = 'limited',
	confidence_level = CASE incident_id WHEN '2bhI3LRJ6nTy07BbhPWuI' THEN 'medium'::confidence_level WHEN 'A01ZZ1ybmAzWdvwCA1GjZ' THEN 'medium'::confidence_level ELSE 'low'::confidence_level END,
	rationale = 'Campaign or tracker claim with limited independent victim-specific validation.',
	updated_at = now()
WHERE incident_id IN (
	'LAnRXIoRdrXP4aAWAreyh',
	'YvNY4Ytg7xzP5-S27OeHl',
	'2bhI3LRJ6nTy07BbhPWuI',
	'A01ZZ1ybmAzWdvwCA1GjZ',
	'KaUxFIx9PHUTIAWyM6l7T',
	'N7IDaXgWTh6i_gqZASVYK'
);

COMMIT;
