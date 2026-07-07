BEGIN;

-- Manual audit batch 019.
-- Scope: incidents in .tmp/manual-incident-audit/batch-019.json.

-- Victim metadata refinements.
UPDATE victims
SET
	criticality = 'important',
	public_service = true,
	updated_at = now()
WHERE id IN (
	'fa0EG-oGLpWj8xicIGS2a', -- TVES
	'hN2tZGXVItQW4XikNPQ9d'  -- VTV
);

UPDATE victims
SET
	victim_kind = 'platform',
	criticality = 'critical',
	public_service = true,
	updated_at = now()
WHERE id = 'xZJjCeJ5S4oB1raUfGPA_'; -- Sistema de Gestion de Combustible

UPDATE incident_victims
SET
	incident_victim_role = 'direct_victim',
	updated_at = now()
WHERE incident_id = 'jij-WkePpLZNm6fcbuDmE'
	AND victim_id = 'FVGGJNz-QZJ5VuDrtc8p7';

-- VTV: public reporting supports website outage; no data compromise.
UPDATE incidents
SET
	verification_status = 'partially_verified',
	description = 'El 8 de agosto de 2024 usuarios y medios venezolanos reportaron la caida del portal vtv.gob.ve de Venezolana de Television, y cuentas Anonymous se atribuyeron el bloqueo de la plataforma. No se encontro declaracion tecnica de VTV ni medicion independiente de duracion, pero la caida fue reportada publicamente. No hay evidencia de datos comprometidos.',
	updated_at = now()
WHERE id = 'QiWTnt3SIbbREle1aoa5r';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'outage',
	confidence_level = 'medium',
	rationale = 'Noticia y Punto/Noticia al Dia reportaron la caida de vtv.gob.ve y la atribucion reclamada por Anonymous; no hay reporte tecnico independiente.',
	source_id = 'vtv_noticiaypunto_20240809',
	updated_at = now()
WHERE incident_id = 'QiWTnt3SIbbREle1aoa5r'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Ataque de disponibilidad atribuido publicamente a Anonymous; no se publico telemetria tecnica.',
	confidence_level = 'medium',
	source_id = 'vtv_noticiaypunto_20240809',
	updated_at = now()
WHERE incident_id = 'QiWTnt3SIbbREle1aoa5r'
	AND is_primary = true;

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
	service_disrupted = true,
	service_availability_impacted = true,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website"]'::jsonb,
	impact_description = 'Medios reportaron la caida del portal vtv.gob.ve el 8 de agosto de 2024 y que Anonymous se atribuyo el bloqueo. No se confirmo filtracion de datos, dano permanente ni duracion exacta.',
	updated_at = now()
WHERE incident_id = 'QiWTnt3SIbbREle1aoa5r';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'regular',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Website outage of a state broadcaster was publicly reported, but no data compromise or prolonged operational damage was confirmed.',
	updated_at = now()
WHERE incident_id = 'QiWTnt3SIbbREle1aoa5r';

-- CANTV: directly named in government/technical reporting as core DDoS target.
UPDATE incidents
SET
	verification_status = 'verified',
	description = 'Tras las elecciones del 28 de julio de 2024, CANTV fue nombrada por fuentes basadas en declaraciones oficiales como una de las plataformas estatales afectadas por ataques DDoS. Los reportes indican que enlaces internacionales y servidores estatales recibieron trafico anomalo, con un incidente hacia CANTV que superaba varias veces la capacidad habitual. No hay evidencia publica de fuga de datos.',
	updated_at = now()
WHERE id = 'jij-WkePpLZNm6fcbuDmE';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'distributed_denial_of_service',
	confidence_level = 'high',
	rationale = 'Fuentes basadas en declaraciones oficiales y contexto tecnico nombran a CANTV y describen DDoS contra infraestructura/enlaces estatales.',
	source_id = '0AZMzv_M-xW_Wua_o5iVl',
	updated_at = now()
WHERE incident_id = 'jij-WkePpLZNm6fcbuDmE'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'DDoS contra infraestructura/enlaces de telecomunicaciones estatales.',
	confidence_level = 'high',
	source_id = '0AZMzv_M-xW_Wua_o5iVl',
	updated_at = now()
WHERE incident_id = 'jij-WkePpLZNm6fcbuDmE'
	AND is_primary = true;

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
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["telecommunications_network", "internet_links", "state_platform_servers"]'::jsonb,
	impact_description = 'CANTV fue nombrada en reportes sobre ataques DDoS a infraestructura estatal y enlaces internacionales. El impacto confirmado es disponibilidad/degradacion de infraestructura digital; no se confirmo exposicion de datos.',
	updated_at = now()
WHERE incident_id = 'jij-WkePpLZNm6fcbuDmE';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'degraded_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'national',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'significant',
	confidence_level = 'high',
	rationale = 'CANTV is national telecommunications infrastructure; public reporting supports DDoS/degradation, while data compromise is not confirmed.',
	updated_at = now()
WHERE incident_id = 'jij-WkePpLZNm6fcbuDmE';

UPDATE incident_attackers
SET
	attribution_confidence = 'medium',
	attribution_basis = 'media_report',
	claim_source_id = '0AZMzv_M-xW_Wua_o5iVl',
	updated_at = now()
WHERE incident_id = 'jij-WkePpLZNm6fcbuDmE';

-- ABAE: named in page-down lists and a weak official/social snippet; keep as
-- partially verified website availability, not broader operational impact.
UPDATE incidents
SET
	verification_status = 'partially_verified',
	description = 'ABAE/abae.gob.ve fue nombrada en listas publicas de paginas caidas durante #OpVenezuela y en un registro oficial/social de Mincyt sobre ciberataques. La evidencia respalda una afectacion del portal web, pero no confirma impacto sobre operaciones espaciales, perdida de datos ni duracion precisa.',
	updated_at = now()
WHERE id = 'F1hvIk3Wg50zmMramqEme';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'outage',
	confidence_level = 'medium',
	rationale = 'ABAE/abae.gob.ve aparece en listados de paginas caidas y en contexto oficial/social de Mincyt, but no technical telemetry or victim incident report was found.',
	source_id = 'glHZ1rz_BxqGJ65ZXQIRx',
	updated_at = now()
WHERE incident_id = 'F1hvIk3Wg50zmMramqEme'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Website availability attack claimed/listed during #OpVenezuela; no detailed telemetry published.',
	confidence_level = 'medium',
	source_id = 'glHZ1rz_BxqGJ65ZXQIRx',
	updated_at = now()
WHERE incident_id = 'F1hvIk3Wg50zmMramqEme'
	AND is_primary = true;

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
	service_disrupted = true,
	service_availability_impacted = true,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website"]'::jsonb,
	impact_description = 'ABAE/abae.gob.ve was listed among downed pages during #OpVenezuela. The supported impact is website availability only; no data exposure or space-operations impact is confirmed.',
	updated_at = now()
WHERE incident_id = 'F1hvIk3Wg50zmMramqEme';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Public website availability was supported, but no mission/system impact or data compromise was confirmed.',
	updated_at = now()
WHERE incident_id = 'F1hvIk3Wg50zmMramqEme';

-- MPPST: local check-host evidence supports website outage, but DDoS cause is
-- only actor attribution.
UPDATE incidents
SET
	verification_status = 'partially_verified',
	description = 'AnonGTReloaded reclamo un ataque contra mpppst.gob.ve el 5 de agosto de 2024. La evidencia local de check-host muestra timeouts desde varias ubicaciones, consistente con indisponibilidad del sitio durante la ventana del reclamo. No hay confirmacion oficial ni tecnica independiente de que la causa fuera DDoS, y no se reclamo ni confirmo exfiltracion.',
	updated_at = now()
WHERE id = 'OQahJKIpNQu2ZtNlc2LY5';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'outage',
	confidence_level = 'medium',
	rationale = 'Local check-host evidence supports website unavailability; DDoS attribution rests on actor claim only.',
	source_id = '2tDA1kNaIFqsAEh_qg5sL',
	updated_at = now()
WHERE incident_id = 'OQahJKIpNQu2ZtNlc2LY5'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Website outage with DDoS attribution claimed by actor; no independent traffic telemetry.',
	confidence_level = 'low',
	source_id = '2tDA1kNaIFqsAEh_qg5sL',
	updated_at = now()
WHERE incident_id = 'OQahJKIpNQu2ZtNlc2LY5'
	AND is_primary = true;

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
	service_disrupted = true,
	service_availability_impacted = true,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website"]'::jsonb,
	impact_description = 'Local check-host evidence is consistent with mpppst.gob.ve outage during the claim window. No data exposure was claimed or confirmed, and DDoS attribution remains low-confidence actor attribution.',
	updated_at = now()
WHERE incident_id = 'OQahJKIpNQu2ZtNlc2LY5';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'regular',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Website outage is supported by local check evidence; no critical labor service interruption or data compromise is confirmed.',
	updated_at = now()
WHERE incident_id = 'OQahJKIpNQu2ZtNlc2LY5';

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	claim_source_id = '2tDA1kNaIFqsAEh_qg5sL',
	updated_at = now()
WHERE incident_id = 'OQahJKIpNQu2ZtNlc2LY5';

-- Actor-only / weak-index records.
UPDATE incidents
SET
	verification_status = 'unverified',
	description = CASE id
		WHEN 'S0g7rEt8ONiUsG1p7zbUn' THEN 'AnonymousVene10 reclamo un DDoS contra TVES/tves.gob.ve el 9 de agosto de 2024. La fuente adicional solo contextualiza la campana y no nombra TVES; no se encontro validacion independiente de outage, duracion ni datos comprometidos.'
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'VenariX replico un reclamo de Anonymous sobre supuesto hackeo del Sistema de Gestion de Combustible/sisgeccom.org.ve. La evidencia publica no valida acceso, exfiltracion, modificacion ni interrupcion operacional; se conserva como reclamo no verificado de compromiso de una plataforma critica.'
		WHEN 'auiyx7h1shYu4_2vVqrYG' THEN 'VenariX reporto un reclamo de Anonymous contra el INPC/BCV. No se encontro fuente oficial, telemetria independiente, outage verificable ni datos comprometidos; la fuente adicional no nombra el INPC.'
		WHEN 'I6-rrPUvtiMBpKpzf8IUp' THEN 'SAIME aparece como objetivo o contexto dentro de la campana #OpVenezuela, pero no hay evidencia publica de acceso no autorizado ni filtracion en agosto de 2024. La filtracion masiva de SAIME de mayo de 2026 es un incidente separado y no debe mezclarse con este registro.'
		WHEN 'FVzEWCx27cBJNMSVK3h21' THEN 'AnonGTReloaded reclamo un DDoS contra cgr.gob.ve/Contraloria General el 5 de agosto de 2024. La fuente adicional contextualiza la campana, pero no se encontro confirmacion oficial, telemetria independiente ni datos comprometidos.'
		WHEN 'rmgcCKxmUpw_legsLYCb9' THEN 'AnonGTReloaded reclamo un DDoS contra tienda.movistar.com.ve el 5 de agosto de 2024. No se encontro declaracion de Movistar, reporte tecnico independiente, impacto a clientes ni datos comprometidos.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN (
	'S0g7rEt8ONiUsG1p7zbUn',
	'qkl4sB9dwLXkDRlrWlHfg',
	'auiyx7h1shYu4_2vVqrYG',
	'I6-rrPUvtiMBpKpzf8IUp',
	'FVzEWCx27cBJNMSVK3h21',
	'rmgcCKxmUpw_legsLYCb9'
);

UPDATE incident_classifications
SET
	category = CASE incident_id
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'undetermined'::incident_classification_category
		WHEN 'I6-rrPUvtiMBpKpzf8IUp' THEN 'undetermined'::incident_classification_category
		ELSE 'availability'::incident_classification_category
	END,
	subcategory = CASE incident_id
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'unconfirmed_actor_claim'
		WHEN 'I6-rrPUvtiMBpKpzf8IUp' THEN 'unconfirmed_actor_claim'
		ELSE 'distributed_denial_of_service'
	END,
	confidence_level = 'low',
	rationale = 'Evidence is actor-only, weak OSINT repost, or broad campaign context; no independent target-specific validation found.',
	source_id = CASE incident_id
		WHEN 'S0g7rEt8ONiUsG1p7zbUn' THEN '44AwM-r1eJvZpsLzPQNIS'
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'MJfJ6cEw6E7hlh6kbtd52'
		WHEN 'auiyx7h1shYu4_2vVqrYG' THEN '_Fp86BTVftQbxT77faVnh'
		WHEN 'I6-rrPUvtiMBpKpzf8IUp' THEN 'ScIF4JjjP3U2AbeFU8zwq'
		WHEN 'FVzEWCx27cBJNMSVK3h21' THEN '5gdmr-VimxcgerC2rfP5_'
		WHEN 'rmgcCKxmUpw_legsLYCb9' THEN '9GcxZ730zAybfdXStwMUX'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'S0g7rEt8ONiUsG1p7zbUn',
	'qkl4sB9dwLXkDRlrWlHfg',
	'auiyx7h1shYu4_2vVqrYG',
	'I6-rrPUvtiMBpKpzf8IUp',
	'FVzEWCx27cBJNMSVK3h21',
	'rmgcCKxmUpw_legsLYCb9'
)
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = CASE incident_id
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'unknown'::incident_vector
		WHEN 'I6-rrPUvtiMBpKpzf8IUp' THEN 'unknown'::incident_vector
		ELSE 'attrition'::incident_vector
	END,
	vector_detail = CASE incident_id
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'No validated intrusion/access vector; public evidence is an OSINT repost of an actor claim.'
		WHEN 'I6-rrPUvtiMBpKpzf8IUp' THEN 'No validated attack vector or compromise for this August 2024 record.'
		ELSE 'Claimed DDoS/TangoDown activity; no independent target-specific telemetry found.'
	END,
	confidence_level = 'low',
	source_id = CASE incident_id
		WHEN 'S0g7rEt8ONiUsG1p7zbUn' THEN '44AwM-r1eJvZpsLzPQNIS'
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'MJfJ6cEw6E7hlh6kbtd52'
		WHEN 'auiyx7h1shYu4_2vVqrYG' THEN '_Fp86BTVftQbxT77faVnh'
		WHEN 'I6-rrPUvtiMBpKpzf8IUp' THEN 'ScIF4JjjP3U2AbeFU8zwq'
		WHEN 'FVzEWCx27cBJNMSVK3h21' THEN '5gdmr-VimxcgerC2rfP5_'
		WHEN 'rmgcCKxmUpw_legsLYCb9' THEN '9GcxZ730zAybfdXStwMUX'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'S0g7rEt8ONiUsG1p7zbUn',
	'qkl4sB9dwLXkDRlrWlHfg',
	'auiyx7h1shYu4_2vVqrYG',
	'I6-rrPUvtiMBpKpzf8IUp',
	'FVzEWCx27cBJNMSVK3h21',
	'rmgcCKxmUpw_legsLYCb9'
)
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = CASE incident_id
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN true
		ELSE false
	END,
	exfiltration_confirmed = false,
	data_impacted = NULL,
	people_impacted = false,
	confidentiality_impacted = NULL,
	integrity_impacted = false,
	systems_impacted = NULL,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = NULL,
	exposed_data_types = CASE incident_id
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN '["fuel_management_system_access_claimed"]'::jsonb
		ELSE '[]'::jsonb
	END,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = CASE incident_id
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN '["fuel_management_platform_claimed"]'::jsonb
		ELSE '["public_website"]'::jsonb
	END,
	impact_description = CASE incident_id
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'Unverified claim of access to the fuel-management platform. No exfiltration, service disruption, data authenticity, or operational impact was independently validated.'
		WHEN 'I6-rrPUvtiMBpKpzf8IUp' THEN 'No August 2024 SAIME compromise is validated by the listed sources. The 2026 SAIME leak is separate and should not be attributed to this record.'
		ELSE 'Actor-only or weak OSINT DDoS claim. No independent target-specific outage validation, data exposure, operational damage, or duration was found.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'S0g7rEt8ONiUsG1p7zbUn',
	'qkl4sB9dwLXkDRlrWlHfg',
	'auiyx7h1shYu4_2vVqrYG',
	'I6-rrPUvtiMBpKpzf8IUp',
	'FVzEWCx27cBJNMSVK3h21',
	'rmgcCKxmUpw_legsLYCb9'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'high'::incident_severity_level
		WHEN 'I6-rrPUvtiMBpKpzf8IUp' THEN 'medium'::incident_severity_level
		ELSE 'low'::incident_severity_level
	END,
	functional_impact = 'unknown',
	information_impact = CASE incident_id
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'suspected'::information_impact
		ELSE 'none'::information_impact
	END,
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = CASE incident_id
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'potential'::critical_service_impact
		WHEN 'I6-rrPUvtiMBpKpzf8IUp' THEN 'potential'::critical_service_impact
		ELSE 'none'::critical_service_impact
	END,
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Severity is potential/sensitivity-driven; target-specific impact is not independently confirmed.',
	updated_at = now()
WHERE incident_id IN (
	'S0g7rEt8ONiUsG1p7zbUn',
	'qkl4sB9dwLXkDRlrWlHfg',
	'auiyx7h1shYu4_2vVqrYG',
	'I6-rrPUvtiMBpKpzf8IUp',
	'FVzEWCx27cBJNMSVK3h21',
	'rmgcCKxmUpw_legsLYCb9'
);

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	claim_source_id = CASE incident_id
		WHEN 'S0g7rEt8ONiUsG1p7zbUn' THEN '44AwM-r1eJvZpsLzPQNIS'
		WHEN 'qkl4sB9dwLXkDRlrWlHfg' THEN 'MJfJ6cEw6E7hlh6kbtd52'
		WHEN 'auiyx7h1shYu4_2vVqrYG' THEN '_Fp86BTVftQbxT77faVnh'
		WHEN 'I6-rrPUvtiMBpKpzf8IUp' THEN 'ScIF4JjjP3U2AbeFU8zwq'
		WHEN 'FVzEWCx27cBJNMSVK3h21' THEN '5gdmr-VimxcgerC2rfP5_'
		WHEN 'rmgcCKxmUpw_legsLYCb9' THEN '9GcxZ730zAybfdXStwMUX'
		ELSE claim_source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'S0g7rEt8ONiUsG1p7zbUn',
	'qkl4sB9dwLXkDRlrWlHfg',
	'auiyx7h1shYu4_2vVqrYG',
	'I6-rrPUvtiMBpKpzf8IUp',
	'FVzEWCx27cBJNMSVK3h21',
	'rmgcCKxmUpw_legsLYCb9'
);

COMMIT;
