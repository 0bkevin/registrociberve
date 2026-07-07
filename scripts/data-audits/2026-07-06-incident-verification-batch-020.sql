BEGIN;

-- Manual audit batch 020.
-- Scope: .tmp/manual-incident-audit/batch-020.json.

UPDATE victims
SET criticality = 'important', public_service = true, updated_at = now()
WHERE id = 'wyKwnltdPNv_oRCW0x6jz';

-- PCV: direct Dailymotion evidence supports defacement/account takeover, not
-- a data leak.
UPDATE incidents
SET
	verification_status = 'verified',
	description = 'El 5 de agosto de 2024, GlorySec tomo o desfiguro el canal de Dailymotion Tribuna_Popular asociado al Partido Comunista de Venezuela (PCV). La evidencia directa en Dailymotion respalda modificacion no autorizada del canal, no exfiltracion de datos internos.',
	updated_at = now()
WHERE id = 'WCT-x5R_FL84_8GuGwqF_';

UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'unauthorised_modification_of_information',
	confidence_level = 'high',
	rationale = 'Direct Dailymotion evidence shows channel/content defacement by GlorySec.',
	source_id = '6zQ8Op4NYc8eiyp4Oik00',
	updated_at = now()
WHERE incident_id = 'WCT-x5R_FL84_8GuGwqF_' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Third-party video/channel account takeover or defacement; initial access method unknown.',
	confidence_level = 'medium',
	source_id = '6zQ8Op4NYc8eiyp4Oik00',
	updated_at = now()
WHERE incident_id = 'WCT-x5R_FL84_8GuGwqF_' AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	integrity_impacted = true,
	systems_impacted = true,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["third_party_video_channel"]'::jsonb,
	impact_description = 'Verified public defacement/account takeover of a PCV-associated Dailymotion channel; no internal data leak confirmed.',
	updated_at = now()
WHERE incident_id = 'WCT-x5R_FL84_8GuGwqF_';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Confirmed public-channel defacement; no sensitive data compromise.',
	updated_at = now()
WHERE incident_id = 'WCT-x5R_FL84_8GuGwqF_';

-- MPPD and Alcaldia Caracas: support is availability/public-site impact, not a
-- verified data breach.
UPDATE incidents
SET
	verification_status = 'partially_verified',
	title = CASE id
		WHEN 'QytqLv_c8jB6pY3EyC7by' THEN 'Anonymous y Cyber Hunters reclaman caida de sitios de defensa venezolanos'
		ELSE title
	END,
	description = CASE id
		WHEN 'QytqLv_c8jB6pY3EyC7by' THEN 'Anonymous/Cyber Hunters afirmaron haber derribado sitios de las Fuerzas Armadas venezolanas, incluyendo portales de defensa. Publimetro y Notigram replicaron el reclamo como caida de sitios militares/gubernamentales; no se confirmo acceso no autorizado ni filtracion.'
		WHEN 'Q7uresNMeJZxrUY5Re6gR' THEN 'Cuentas Anonymous reclamaron un ataque contra caracas.gob.ve. Efecto Cocuyo/EsPaja verifico que la pagina de la Alcaldia de Caracas no funcionaba durante la revision, pero no determino el tipo de ataque ni confirmo datos comprometidos.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN ('QytqLv_c8jB6pY3EyC7by', 'Q7uresNMeJZxrUY5Re6gR');

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = CASE incident_id
		WHEN 'Q7uresNMeJZxrUY5Re6gR' THEN 'outage'
		ELSE 'service_disruption_claim'
	END,
	confidence_level = 'medium',
	rationale = CASE incident_id
		WHEN 'Q7uresNMeJZxrUY5Re6gR' THEN 'Independent media observed the municipal portal down; attack type was not validated.'
		ELSE 'Media reports support defense-site takedown claims, not unauthorized data access.'
	END,
	source_id = CASE incident_id
		WHEN 'Q7uresNMeJZxrUY5Re6gR' THEN 'NCxGYxbydr2F9Ugo0HE0o'
		ELSE 'RXKlKLQsPMJwrwp9AdknX'
	END,
	updated_at = now()
WHERE incident_id IN ('QytqLv_c8jB6pY3EyC7by', 'Q7uresNMeJZxrUY5Re6gR') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = CASE incident_id
		WHEN 'Q7uresNMeJZxrUY5Re6gR' THEN 'unknown'::incident_vector
		ELSE 'attrition'::incident_vector
	END,
	vector_detail = CASE incident_id
		WHEN 'Q7uresNMeJZxrUY5Re6gR' THEN 'Portal outage observed; DDoS attribution rests on actor claim.'
		ELSE 'Claimed website takedown/DDoS against defense-related portals.'
	END,
	confidence_level = CASE incident_id
		WHEN 'Q7uresNMeJZxrUY5Re6gR' THEN 'low'::confidence_level
		ELSE 'medium'::confidence_level
	END,
	updated_at = now()
WHERE incident_id IN ('QytqLv_c8jB6pY3EyC7by', 'Q7uresNMeJZxrUY5Re6gR') AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	integrity_impacted = false,
	systems_impacted = true,
	availability_impacted = true,
	service_disrupted = CASE incident_id WHEN 'Q7uresNMeJZxrUY5Re6gR' THEN true ELSE false END,
	service_availability_impacted = true,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website_or_portal"]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'Q7uresNMeJZxrUY5Re6gR' THEN 'Caracas municipal portal outage was independently observed; no data exposure or specific DDoS telemetry was confirmed.'
		ELSE 'Supported impact is defense-related public-site availability claim; no data leak or validated unauthorized access found.'
	END,
	updated_at = now()
WHERE incident_id IN ('QytqLv_c8jB6pY3EyC7by', 'Q7uresNMeJZxrUY5Re6gR');

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = CASE incident_id WHEN 'Q7uresNMeJZxrUY5Re6gR' THEN 'degraded_non_critical'::functional_impact ELSE 'unknown'::functional_impact END,
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = CASE incident_id WHEN 'QytqLv_c8jB6pY3EyC7by' THEN 'moderate'::public_confidence_impact ELSE 'limited'::public_confidence_impact END,
	confidence_level = 'medium',
	rationale = 'Public-site availability impact only; no confirmed data compromise.',
	updated_at = now()
WHERE incident_id IN ('QytqLv_c8jB6pY3EyC7by', 'Q7uresNMeJZxrUY5Re6gR');

-- Claimed data exposure/access records. Keep them as public claims, not
-- confirmed breaches.
UPDATE incidents
SET
	verification_status = 'partially_verified',
	description = CASE id
		WHEN 'teamhdp-bancamiga-account-data-claim-2024-08-04' THEN 'TeamHDP/HdpYes afirmo haber revelado datos de al menos 8.000 cuentas de Bancamiga. DataConfirmada y Ciudad Gotica preservan el reclamo, pero no hay confirmacion oficial del banco ni validacion independiente de autenticidad o alcance.'
		WHEN 'teamhdp-tsj-access-claim-2024-08-04' THEN 'TeamHDP/HdpYes publico videos o capturas con aparentes datos de acceso relacionados con sistemas del TSJ. Ciudad Gotica conserva la mencion, pero el post directo no esta disponible y no hay confirmacion oficial ni forense.'
		WHEN 'IV20FXUkmhOG8ktTpCCmv' THEN 'Fuentes de actor y medios reportaron una filtracion atribuida a Anonymous/MS BOTNET/Cyber Hunters con datos clasificados del CNE, SEBIN y DGCIM. Para DGCIM, no se valida forensicamente autenticidad, volumen exacto ni origen.'
		WHEN 'FotKs7RhWfrYbMcY_xkMG' THEN 'AnonymousVene10 y medios afines reclamaron haber comprometido Billetera Movil y expuesto datos personales relacionados con Patria. No se encontro muestra verificable independiente ni confirmacion oficial.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN (
	'teamhdp-bancamiga-account-data-claim-2024-08-04',
	'teamhdp-tsj-access-claim-2024-08-04',
	'IV20FXUkmhOG8ktTpCCmv',
	'FotKs7RhWfrYbMcY_xkMG'
);

UPDATE incident_classifications
SET
	category = CASE incident_id
		WHEN 'teamhdp-tsj-access-claim-2024-08-04' THEN 'intrusion_attempts'::incident_classification_category
		ELSE 'information_content_security'::incident_classification_category
	END,
	subcategory = CASE incident_id
		WHEN 'teamhdp-tsj-access-claim-2024-08-04' THEN 'credential_compromise_claim'
		ELSE 'leak_of_confidential_information'
	END,
	confidence_level = CASE incident_id
		WHEN 'teamhdp-bancamiga-account-data-claim-2024-08-04' THEN 'medium'::confidence_level
		ELSE 'low'::confidence_level
	END,
	rationale = 'Public source preserves the claim, but official confirmation and independent authenticity validation are absent.',
	source_id = CASE incident_id
		WHEN 'teamhdp-bancamiga-account-data-claim-2024-08-04' THEN 'audit-src-teamhdp-bancamiga-account-data-claim-2024-08-04-1'
		WHEN 'teamhdp-tsj-access-claim-2024-08-04' THEN 'audit-src-teamhdp-tsj-access-claim-2024-08-04-1'
		WHEN 'IV20FXUkmhOG8ktTpCCmv' THEN 'PG7LluRlOKcjAcj1VhhtV'
		WHEN 'FotKs7RhWfrYbMcY_xkMG' THEN '4IF2rm1fka8V0y-5fk2KF'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'teamhdp-bancamiga-account-data-claim-2024-08-04',
	'teamhdp-tsj-access-claim-2024-08-04',
	'IV20FXUkmhOG8ktTpCCmv',
	'FotKs7RhWfrYbMcY_xkMG'
) AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = CASE incident_id
		WHEN 'teamhdp-tsj-access-claim-2024-08-04' THEN 'Apparent access/credential claim; access path not published.'
		ELSE 'Claimed data exposure; initial access vector not established publicly.'
	END,
	confidence_level = 'unknown',
	updated_at = now()
WHERE incident_id IN (
	'teamhdp-bancamiga-account-data-claim-2024-08-04',
	'teamhdp-tsj-access-claim-2024-08-04',
	'IV20FXUkmhOG8ktTpCCmv',
	'FotKs7RhWfrYbMcY_xkMG'
) AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	data_impacted = true,
	people_impacted = CASE incident_id WHEN 'teamhdp-tsj-access-claim-2024-08-04' THEN false ELSE NULL END,
	confidentiality_impacted = true,
	integrity_impacted = false,
	systems_impacted = NULL,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_record_count = CASE incident_id WHEN 'teamhdp-bancamiga-account-data-claim-2024-08-04' THEN 8000 ELSE NULL END,
	affected_person_count = NULL,
	exposed_data_types = CASE incident_id
		WHEN 'teamhdp-bancamiga-account-data-claim-2024-08-04' THEN '["bank_account_records_claimed", "online_banking_access_data_claimed"]'::jsonb
		WHEN 'teamhdp-tsj-access-claim-2024-08-04' THEN '["web_system_access_data_claimed", "credentials_claimed"]'::jsonb
		WHEN 'IV20FXUkmhOG8ktTpCCmv' THEN '["government_sensitive_records_claimed", "military_counterintelligence_records_claimed", "personal_identifiers_claimed"]'::jsonb
		WHEN 'FotKs7RhWfrYbMcY_xkMG' THEN '["mobile_wallet_records_claimed", "patria_related_personal_data_claimed", "personal_identifiers_claimed"]'::jsonb
		ELSE exposed_data_types
	END,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = CASE incident_id
		WHEN 'teamhdp-bancamiga-account-data-claim-2024-08-04' THEN '["banking_data_store_claimed"]'::jsonb
		WHEN 'teamhdp-tsj-access-claim-2024-08-04' THEN '["judicial_web_system_claimed"]'::jsonb
		WHEN 'IV20FXUkmhOG8ktTpCCmv' THEN '["military_counterintelligence_database_claimed"]'::jsonb
		WHEN 'FotKs7RhWfrYbMcY_xkMG' THEN '["mobile_wallet_platform_claimed"]'::jsonb
		ELSE affected_system_types
	END,
	impact_description = 'Claimed sensitive data/access exposure preserved from public sources; no official confirmation or independent forensic validation found.',
	updated_at = now()
WHERE incident_id IN (
	'teamhdp-bancamiga-account-data-claim-2024-08-04',
	'teamhdp-tsj-access-claim-2024-08-04',
	'IV20FXUkmhOG8ktTpCCmv',
	'FotKs7RhWfrYbMcY_xkMG'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN 'teamhdp-tsj-access-claim-2024-08-04' THEN 'medium'::incident_severity_level ELSE 'high'::incident_severity_level END,
	functional_impact = 'unknown',
	information_impact = CASE incident_id
		WHEN 'IV20FXUkmhOG8ktTpCCmv' THEN 'government_sensitive'::information_impact
		WHEN 'FotKs7RhWfrYbMcY_xkMG' THEN 'sensitive_personal_data'::information_impact
		ELSE 'credentials'::information_impact
	END,
	recoverability = 'unknown',
	affected_scope = CASE incident_id WHEN 'teamhdp-tsj-access-claim-2024-08-04' THEN 'single_system'::affected_scope ELSE 'multiple_users'::affected_scope END,
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = CASE incident_id WHEN 'teamhdp-bancamiga-account-data-claim-2024-08-04' THEN 'medium'::confidence_level ELSE 'low'::confidence_level END,
	rationale = 'Sensitive information is claimed, but official confirmation and independent forensic validation are absent.',
	updated_at = now()
WHERE incident_id IN (
	'teamhdp-bancamiga-account-data-claim-2024-08-04',
	'teamhdp-tsj-access-claim-2024-08-04',
	'IV20FXUkmhOG8ktTpCCmv',
	'FotKs7RhWfrYbMcY_xkMG'
);

-- Weak/disputed DDoS claims.
UPDATE incidents
SET
	verification_status = CASE id WHEN 'a-jJuKjCJaR8D8DXeV6ON' THEN 'disputed'::verification_status ELSE 'unverified'::verification_status END,
	description = CASE id
		WHEN 'MrCwXMMNRaaUBHlX8KWno' THEN 'AnonymousVene10 reclamo problemas en dominios de CONATEL, pero la fuente de contexto no valida CONATEL como objetivo especifico ni confirma outage independiente.'
		WHEN 'iwmOJ4dBg47DdpZUUZz4K' THEN 'AnonymousVene10 reclamo un DDoS contra telesurtv.net. No se encontro declaracion de TeleSUR, reporte tecnico independiente ni validacion de indisponibilidad.'
		WHEN 'a-jJuKjCJaR8D8DXeV6ON' THEN 'Anonymous reclamo un DDoS contra BANFANB, pero Efecto Cocuyo/EsPaja reporto que el portal estaba funcional durante su revision. El impacto queda disputado/no confirmado.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN ('MrCwXMMNRaaUBHlX8KWno', 'iwmOJ4dBg47DdpZUUZz4K', 'a-jJuKjCJaR8D8DXeV6ON');

UPDATE incident_classifications
SET
	category = CASE incident_id WHEN 'a-jJuKjCJaR8D8DXeV6ON' THEN 'undetermined'::incident_classification_category ELSE 'availability'::incident_classification_category END,
	subcategory = CASE incident_id WHEN 'a-jJuKjCJaR8D8DXeV6ON' THEN 'disputed_breach_claim' ELSE 'distributed_denial_of_service' END,
	confidence_level = 'low',
	rationale = CASE incident_id WHEN 'a-jJuKjCJaR8D8DXeV6ON' THEN 'Actor claim conflicts with later media observation that BANFANB portal was functional.' ELSE 'Actor-only target-specific claim without independent outage validation.' END,
	source_id = CASE incident_id
		WHEN 'MrCwXMMNRaaUBHlX8KWno' THEN '-S3DoSGzIxn1gi6qa5HFr'
		WHEN 'iwmOJ4dBg47DdpZUUZz4K' THEN 'lsi0tt9hG-OSUp3tBTZgj'
		WHEN 'a-jJuKjCJaR8D8DXeV6ON' THEN 'kUOAmYWs3YeKkABn5yXZw'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN ('MrCwXMMNRaaUBHlX8KWno', 'iwmOJ4dBg47DdpZUUZz4K', 'a-jJuKjCJaR8D8DXeV6ON') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = CASE incident_id WHEN 'a-jJuKjCJaR8D8DXeV6ON' THEN 'unknown'::incident_vector ELSE 'attrition'::incident_vector END,
	vector_detail = CASE incident_id WHEN 'a-jJuKjCJaR8D8DXeV6ON' THEN 'Claimed DDoS, but later media observation found portal functional.' ELSE 'Claimed DDoS/TangoDown activity; no independent target-specific telemetry found.' END,
	confidence_level = 'low',
	updated_at = now()
WHERE incident_id IN ('MrCwXMMNRaaUBHlX8KWno', 'iwmOJ4dBg47DdpZUUZz4K', 'a-jJuKjCJaR8D8DXeV6ON') AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	integrity_impacted = false,
	systems_impacted = NULL,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = NULL,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website"]'::jsonb,
	impact_description = CASE incident_id WHEN 'a-jJuKjCJaR8D8DXeV6ON' THEN 'BANFANB outage impact is disputed/unconfirmed; Efecto Cocuyo reported the portal functional during review.' ELSE 'Actor-only DDoS/takedown claim; no independent outage, data exposure, or duration validation found.' END,
	updated_at = now()
WHERE incident_id IN ('MrCwXMMNRaaUBHlX8KWno', 'iwmOJ4dBg47DdpZUUZz4K', 'a-jJuKjCJaR8D8DXeV6ON');

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN 'iwmOJ4dBg47DdpZUUZz4K' THEN 'low'::incident_severity_level ELSE 'medium'::incident_severity_level END,
	functional_impact = 'unknown',
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = CASE incident_id WHEN 'iwmOJ4dBg47DdpZUUZz4K' THEN 'none'::critical_service_impact ELSE 'potential'::critical_service_impact END,
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Claim is weak or disputed; severity is potential/sensitivity-driven, not confirmed impact.',
	updated_at = now()
WHERE incident_id IN ('MrCwXMMNRaaUBHlX8KWno', 'iwmOJ4dBg47DdpZUUZz4K', 'a-jJuKjCJaR8D8DXeV6ON');

UPDATE incident_attackers
SET
	attribution_confidence = CASE incident_id WHEN 'WCT-x5R_FL84_8GuGwqF_' THEN 'high'::confidence_level ELSE 'low'::confidence_level END,
	attribution_basis = CASE incident_id WHEN 'WCT-x5R_FL84_8GuGwqF_' THEN 'technical_evidence'::attribution_basis ELSE attribution_basis END,
	claim_source_id = CASE incident_id
		WHEN 'WCT-x5R_FL84_8GuGwqF_' THEN '6zQ8Op4NYc8eiyp4Oik00'
		WHEN 'teamhdp-bancamiga-account-data-claim-2024-08-04' THEN 'audit-src-teamhdp-bancamiga-account-data-claim-2024-08-04-1'
		WHEN 'teamhdp-tsj-access-claim-2024-08-04' THEN 'audit-src-teamhdp-tsj-access-claim-2024-08-04-1'
		WHEN 'IV20FXUkmhOG8ktTpCCmv' THEN 'PG7LluRlOKcjAcj1VhhtV'
		WHEN 'FotKs7RhWfrYbMcY_xkMG' THEN '4IF2rm1fka8V0y-5fk2KF'
		WHEN 'MrCwXMMNRaaUBHlX8KWno' THEN '-S3DoSGzIxn1gi6qa5HFr'
		WHEN 'iwmOJ4dBg47DdpZUUZz4K' THEN 'lsi0tt9hG-OSUp3tBTZgj'
		WHEN 'a-jJuKjCJaR8D8DXeV6ON' THEN 'tf7SCcAQx-KtUKJ64hfun'
		ELSE claim_source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'WCT-x5R_FL84_8GuGwqF_',
	'teamhdp-bancamiga-account-data-claim-2024-08-04',
	'teamhdp-tsj-access-claim-2024-08-04',
	'IV20FXUkmhOG8ktTpCCmv',
	'FotKs7RhWfrYbMcY_xkMG',
	'MrCwXMMNRaaUBHlX8KWno',
	'iwmOJ4dBg47DdpZUUZz4K',
	'a-jJuKjCJaR8D8DXeV6ON'
);

COMMIT;
