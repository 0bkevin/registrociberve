BEGIN;

-- Manual audit batch 016.
-- Scope: incidents in .tmp/manual-incident-audit/batch-016.json.
-- Notes:
-- - Official/public reporting supports several August 2024 public-sector
--   availability incidents, but usually not data compromise.
-- - Actor-only DDoS claims remain low confidence when no victim statement,
--   outage telemetry, or named official report was found.

-- MPPD: Cazadores de Fake News treats the prominent "Anonymous" material as
-- uncertain and likely manipulable; the current record overstated outage and
-- verified leak impact.
UPDATE incidents
SET
	incident_status = 'disputed',
	verification_status = 'disputed',
	title = 'Anonymous reclama supuesta filtracion vinculada al Ministerio del Poder Popular para la Defensa (MPPD)',
	description = 'En agosto de 2024, cuentas atribuidas a Anonymous difundieron una supuesta conversacion entre Nicolas Maduro, Vladimir Padrino Lopez y Diosdado Cabello, junto con una resolucion del Ministerio de la Defensa sobre cambios de mando. Cazadores de Fake News documento que la conversacion tenia origen incierto, podia haber sido falsificada y no probaba una interceptacion o intrusion. No se encontro evidencia publica independiente de que el portal del MPPD hubiera sido desactivado ni de una exfiltracion verificada.',
	updated_at = now()
WHERE id = '9ASyjgkTVnfbc4jpnSn2f';

UPDATE incident_evidence_sources
SET
	evidence_purpose = 'contradiction',
	confidence_level = 'high',
	supported_claims = '["contradice autenticidad de la supuesta conversacion", "documenta origen incierto del material", "no valida intrusion ni interrupcion del MPPD"]'::jsonb,
	uncertainty_explanation = 'La fuente verifica la existencia de la narrativa publica, pero advierte que la supuesta conversacion pudo ser falsificada y no confirma una intrusion.',
	updated_at = now()
WHERE id = 'c5KopYTLe0sKVZxFZHY_D';

UPDATE incident_classifications
SET
	category = 'undetermined',
	subcategory = 'disputed_breach_claim',
	confidence_level = 'low',
	rationale = 'La evidencia publica sostiene una publicacion atribuida a Anonymous, pero la pieza central fue cuestionada por verificacion local y no confirma intrusion, outage ni exfiltracion.',
	source_id = 'c5KopYTLe0sKVZxFZHY_D',
	updated_at = now()
WHERE incident_id = '9ASyjgkTVnfbc4jpnSn2f'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'No se establecio vector tecnico; el material publico es un reclamo de filtracion disputado.',
	confidence_level = 'low',
	source_id = 'c5KopYTLe0sKVZxFZHY_D',
	updated_at = now()
WHERE incident_id = '9ASyjgkTVnfbc4jpnSn2f'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	data_impacted = NULL,
	people_impacted = false,
	confidentiality_impacted = NULL,
	systems_impacted = false,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = '["government_document_claimed", "disputed_conversation_transcript"]'::jsonb,
	exposed_file_types = '["image", "document"]'::jsonb,
	affected_system_types = '[]'::jsonb,
	impact_description = 'El impacto confirmado se limita a la circulacion publica de material atribuido a Anonymous. Cazadores de Fake News cuestiona la autenticidad de la supuesta conversacion y no se encontro validacion independiente de intrusion, desactivacion del sitio del MPPD ni exfiltracion verificable.',
	updated_at = now()
WHERE incident_id = '9ASyjgkTVnfbc4jpnSn2f';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'none',
	information_impact = 'suspected',
	recoverability = 'regular',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'El reclamo publico es disputado y no hay evidencia de afectacion funcional ni filtracion autenticada.',
	updated_at = now()
WHERE incident_id = '9ASyjgkTVnfbc4jpnSn2f';

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id = '9ASyjgkTVnfbc4jpnSn2f';

-- CEOFANBVE / Fuerzas Armadas: keep as a claimed military-document leak, not
-- a confirmed system compromise or availability incident.
INSERT INTO incident_victims (
	incident_id,
	victim_id,
	incident_victim_role,
	created_at,
	updated_at
)
VALUES (
	'myZNaYd_6UdR73jF7T73K',
	'T_tRxcmrwVj84ZFTbSbIJ',
	'direct_victim',
	now(),
	now()
)
ON CONFLICT (incident_id, victim_id) DO UPDATE
SET
	incident_victim_role = EXCLUDED.incident_victim_role,
	updated_at = now();

UPDATE incidents
SET
	description = 'En agosto de 2024, cuentas vinculadas a Cyber Hunters/Anonymous e Ilasan Kurosaki afirmaron haber obtenido y publicado documentos confidenciales de la Fuerza Armada/Armada Bolivariana venezolana. La prensa replico la existencia del reclamo y de imagenes del material, pero no se encontro confirmacion oficial ni validacion forense independiente del acceso no autorizado. El registro se conserva como filtracion militar reclamada, sin impacto de disponibilidad confirmado.',
	updated_at = now()
WHERE id = 'myZNaYd_6UdR73jF7T73K';

UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'leak_of_confidential_information',
	confidence_level = 'medium',
	rationale = 'La prensa regional reporto documentos militares presuntamente expuestos por Cyber Hunters/Anonymous, pero la intrusion y el alcance de los documentos no estan confirmados por fuente oficial o forense.',
	source_id = 'BP7C1JVd5y9PwnuLz96Xa',
	updated_at = now()
WHERE incident_id = 'myZNaYd_6UdR73jF7T73K'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'El vector de acceso no fue documentado publicamente; solo existe reclamo de actor y cobertura de prensa sobre documentos publicados.',
	confidence_level = 'low',
	source_id = 'EwUR-Ijnku906SVOS2Jl3',
	updated_at = now()
WHERE incident_id = 'myZNaYd_6UdR73jF7T73K'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = true,
	people_impacted = false,
	confidentiality_impacted = true,
	systems_impacted = NULL,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = '["military_documents_claimed", "procurement_information_claimed"]'::jsonb,
	exposed_file_types = '["document", "image"]'::jsonb,
	affected_system_types = '[]'::jsonb,
	impact_description = 'Cyber Hunters/Anonymous e Ilasan Kurosaki reclamaron haber expuesto documentos de la Fuerza Armada/Armada Bolivariana. La cobertura de prensa respalda la existencia del reclamo y del material mostrado, pero no confirma forensicamente la intrusion, el origen exacto de los archivos ni una afectacion de sistemas o servicios.',
	updated_at = now()
WHERE incident_id = 'myZNaYd_6UdR73jF7T73K';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'government_sensitive',
	recoverability = 'regular',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'La sensibilidad potencial es alta por tratarse de documentos militares reclamados, pero la evidencia publica no confirma el acceso tecnico ni una interrupcion operativa.',
	updated_at = now()
WHERE incident_id = 'myZNaYd_6UdR73jF7T73K';

-- Tiendas Macuto: ransomware/extortion listing, not unauthorised modification
-- of information. Public evidence supports the actor listing and 300GB claim,
-- not service disruption or confirmed publication.
UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Brain Cipher listed Tiendas Macuto on its extortion site and trackers reported the ransomware claim, including an alleged 300GB theft. No victim confirmation was found.',
	source_id = '8jC1UyX7Lbjm2UMy4kYoz',
	updated_at = now()
WHERE incident_id = 'R3HWcvv3MTLJ9jJkTagiF'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Ransomware/extortion claim; initial access vector was not disclosed.',
	confidence_level = 'unknown',
	source_id = '8jC1UyX7Lbjm2UMy4kYoz',
	updated_at = now()
WHERE incident_id = 'R3HWcvv3MTLJ9jJkTagiF'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = true,
	people_impacted = NULL,
	confidentiality_impacted = true,
	systems_impacted = NULL,
	integrity_impacted = false,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = '["corporate_data_claimed"]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '[]'::jsonb,
	impact_description = 'Brain Cipher reclamo el robo de 300GB de datos corporativos de Tiendas Macuto y amenazo con publicarlos. CCInfo y Hackmanac respaldan la existencia del reclamo/listing, pero no se encontro confirmacion oficial de la victima, validacion independiente del contenido ni evidencia publica de interrupcion operativa.',
	updated_at = now()
WHERE incident_id = 'R3HWcvv3MTLJ9jJkTagiF';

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
	rationale = 'La extorsion por ransomware y robo de datos esta respaldada por trackers, pero el alcance real y la publicacion de datos no estan confirmados por la victima.',
	updated_at = now()
WHERE incident_id = 'R3HWcvv3MTLJ9jJkTagiF';

UPDATE incident_attackers
SET
	claim_source_id = '8jC1UyX7Lbjm2UMy4kYoz',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id = 'R3HWcvv3MTLJ9jJkTagiF';

-- Bolsa de Valores de Caracas: official victim statement confirms website
-- availability impact and says market operations were not affected.
UPDATE victims
SET
	criticality = 'important',
	public_service = false,
	updated_at = now()
WHERE id = 'Can_64kxo4B9Dm7rumRl8';

UPDATE incidents
SET
	verification_status = 'verified',
	description = 'El 15 de agosto de 2024, la Bolsa de Valores de Caracas informo que su sitio web habia sido objeto de ciberataques que impidieron su funcionamiento normal. La institucion aclaro que las operaciones del mercado de valores no fueron afectadas. AnonymousVene10 tambien reclamo el ataque, pero la atribucion se conserva como reclamo del actor.',
	updated_at = now()
WHERE id = 'aygrHrU0JLPmwCje8YHt9';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'distributed_denial_of_service',
	confidence_level = 'high',
	rationale = 'La victima reconocio ciberataques contra su sitio web y fuentes oficiales/medios la nombran dentro de la ola de ataques; no hay evidencia de compromiso de datos.',
	source_id = 'p_I1BQRiCTLf6mJ4HYHFm',
	updated_at = now()
WHERE incident_id = 'aygrHrU0JLPmwCje8YHt9'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Ataque de disponibilidad contra el sitio web publico; reportado como parte de la ola DDoS posterior a las elecciones.',
	confidence_level = 'high',
	source_id = 'p_I1BQRiCTLf6mJ4HYHFm',
	updated_at = now()
WHERE incident_id = 'aygrHrU0JLPmwCje8YHt9'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	systems_impacted = true,
	integrity_impacted = false,
	availability_impacted = true,
	service_disrupted = true,
	service_availability_impacted = true,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website"]'::jsonb,
	impact_description = 'La BVC confirmo que su sitio web sufrio ciberataques que impidieron el funcionamiento normal del portal, pero aclaro que las operaciones del mercado de valores no fueron afectadas. No hay datos comprometidos confirmados.',
	updated_at = now()
WHERE incident_id = 'aygrHrU0JLPmwCje8YHt9';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'regular',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Impacto confirmado en el portal web de una institucion financiera importante; la propia victima indico que las operaciones del mercado no fueron afectadas.',
	updated_at = now()
WHERE incident_id = 'aygrHrU0JLPmwCje8YHt9';

-- Consejo Federal de Gobierno: official sources name the entity, but do not
-- disclose technical details, duration, or data impact.
UPDATE incident_date_summaries
SET
	primary_timeline_date = '2024-08-15',
	publicly_reported_at = '2024-08-19',
	updated_at = now()
WHERE incident_id = 'lEYcKC9qiUkcrX7Fg-uky';

UPDATE incidents
SET
	description = 'Fuentes oficiales y medios publicos reportaron ataques al Consejo Federal de Gobierno durante el jueves y viernes posteriores al 15 de agosto de 2024, dentro de la ola de ciberataques contra plataformas estatales. No se publicaron detalles tecnicos, duracion, evidencia de datos comprometidos ni una medicion independiente del impacto.',
	updated_at = now()
WHERE id = 'lEYcKC9qiUkcrX7Fg-uky';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'service_disruption_claim',
	confidence_level = 'medium',
	rationale = 'Fuentes oficiales nombran al Consejo Federal de Gobierno dentro de los ataques, pero no especifican vector tecnico ni duracion.',
	source_id = '9Y2YXTozmBsWAOWvLUetL',
	updated_at = now()
WHERE incident_id = 'lEYcKC9qiUkcrX7Fg-uky'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Probable ataque de disponibilidad dentro de la ola #OpVenezuela; vector preciso no publicado.',
	confidence_level = 'medium',
	source_id = '9Y2YXTozmBsWAOWvLUetL',
	updated_at = now()
WHERE incident_id = 'lEYcKC9qiUkcrX7Fg-uky'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	systems_impacted = true,
	integrity_impacted = false,
	availability_impacted = true,
	service_disrupted = false,
	service_availability_impacted = true,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website_or_platform"]'::jsonb,
	impact_description = 'Reportes oficiales nombran al Consejo Federal de Gobierno entre las plataformas atacadas. El impacto verificable es una afectacion de disponibilidad reportada a nivel institucional; no hay evidencia de fuga de datos ni detalles publicos de duracion o alcance tecnico.',
	updated_at = now()
WHERE incident_id = 'lEYcKC9qiUkcrX7Fg-uky';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Entidad gubernamental nombrada en reportes oficiales, sin datos publicos sobre indisponibilidad prolongada, perdida de informacion o interrupcion de un servicio critico especifico.',
	updated_at = now()
WHERE incident_id = 'lEYcKC9qiUkcrX7Fg-uky';

-- Asamblea Nacional: official statement confirms page cyberattack/suspension.
UPDATE incidents
SET
	verification_status = 'verified',
	title = 'Asamblea Nacional denuncia ciberataque contra su pagina web',
	description = 'La Asamblea Nacional de Venezuela denuncio publicamente que su pagina web fue objeto de un ciberataque y que publicaria sus notas en Telegram mientras el portal permanecia suspendido. White_Hunters/Anonymous habia reclamado un ataque contra dominios asociados dias antes. No hay evidencia publica de fuga de datos.',
	updated_at = now()
WHERE id = 'AMN_9Kh_Cdq_iNnJFM9Ww';

UPDATE incident_date_summaries
SET
	primary_timeline_date = '2024-08-16',
	publicly_reported_at = '2024-08-16',
	updated_at = now()
WHERE incident_id = 'AMN_9Kh_Cdq_iNnJFM9Ww';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'outage',
	confidence_level = 'high',
	rationale = 'La victima denuncio un ciberataque contra su pagina web y suspension del portal; la modalidad DDoS procede de reclamos de actor y contexto de la ola de ataques.',
	source_id = 'u7dTpwSdRfL4t_oY48GQu',
	updated_at = now()
WHERE incident_id = 'AMN_9Kh_Cdq_iNnJFM9Ww'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Ciberataque de disponibilidad contra pagina web publica; actor y contexto lo vinculan a DDoS/#OpVenezuela.',
	confidence_level = 'medium',
	source_id = 'ZmjIy83ntYmooZ5WZiGPv',
	updated_at = now()
WHERE incident_id = 'AMN_9Kh_Cdq_iNnJFM9Ww'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	systems_impacted = true,
	integrity_impacted = false,
	availability_impacted = true,
	service_disrupted = true,
	service_availability_impacted = true,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website"]'::jsonb,
	impact_description = 'La Asamblea Nacional confirmo que su pagina web fue objeto de un ciberataque y se encontraba suspendida, por lo que usaria Telegram para sus publicaciones. No hay indicios publicos de compromiso de datos.',
	updated_at = now()
WHERE incident_id = 'AMN_9Kh_Cdq_iNnJFM9Ww';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'regular',
	affected_scope = 'organization',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'La disponibilidad del portal legislativo fue afectada y confirmada publicamente, pero no se reportaron perdida de datos ni interrupcion total de funciones legislativas.',
	updated_at = now()
WHERE incident_id = 'AMN_9Kh_Cdq_iNnJFM9Ww';

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id = 'AMN_9Kh_Cdq_iNnJFM9Ww';

-- BANAVIH: fix a SAPI actor-claim source that was attached to this incident,
-- then keep BANAVIH as officially named in the broad government attack list.
UPDATE incident_evidence_sources
SET
	incident_id = 'QwSu217YhKyZ1zsGiEx9k',
	display_order = 3,
	evidence_purpose = 'primary',
	confidence_level = 'low',
	supported_claims = '["actor claim names webpi.sapi.gob.ve", "date of claim"]'::jsonb,
	uncertainty_explanation = 'Source names SAPI/WebPI, not BANAVIH; moved during manual audit. It supports an actor claim but not independent outage validation.',
	updated_at = now()
WHERE id = 'PuLu9cnVRAt2WC00uwfLg';

UPDATE incidents
SET
	description = 'BANAVIH fue nombrado por fuentes oficiales y medios dentro de las instituciones venezolanas que recibieron ciberataques durante la ola posterior a las elecciones de julio de 2024. White_Hunters tambien reclamo un ataque contra banavih.gob.ve. No se encontro una declaracion propia de BANAVIH, medicion de indisponibilidad, datos comprometidos ni perdida material.',
	updated_at = now()
WHERE id = 'CcSOrlgfwmiLScnEm9Fg8';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'service_disruption_claim',
	confidence_level = 'medium',
	rationale = 'BANAVIH aparece en listados oficiales de instituciones atacadas y existe un reclamo de actor contra banavih.gob.ve, pero no hay validacion independiente de outage.',
	source_id = 'eA5qMjDgsbcouf7BZAuWi',
	updated_at = now()
WHERE incident_id = 'CcSOrlgfwmiLScnEm9Fg8'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Reclamo de DDoS/ataque de disponibilidad contra portal publico; impacto no medido publicamente.',
	confidence_level = 'medium',
	source_id = 'jxLE8Ek01L0HL3hR9LCAA',
	updated_at = now()
WHERE incident_id = 'CcSOrlgfwmiLScnEm9Fg8'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	systems_impacted = true,
	integrity_impacted = false,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = NULL,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website"]'::jsonb,
	impact_description = 'BANAVIH fue nombrado en reportes oficiales de instituciones atacadas y en un reclamo de actor. No se encontro confirmacion especifica de indisponibilidad, duracion, datos comprometidos ni afectacion al servicio habitacional/financiero.',
	updated_at = now()
WHERE incident_id = 'CcSOrlgfwmiLScnEm9Fg8';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Institucion publica esencial nombrada en fuentes oficiales, pero sin evidencia granular de impacto operacional o informacion comprometida.',
	updated_at = now()
WHERE incident_id = 'CcSOrlgfwmiLScnEm9Fg8';

-- SAPI: now has the moved SAPI/WebPI actor claim, but remains unverified for
-- outage because evidence does not independently establish service impact.
UPDATE incidents
SET
	verification_status = 'unverified',
	description = 'Cuentas de Anonymous/Cyber Hunters reclamaron un ataque contra webpi.sapi.gob.ve, el sistema WebPI del Servicio Autonomo de Propiedad Intelectual. Un informe posterior sobre acceso a informacion publica menciona el dominio en el contexto de disponibilidad de plataformas estatales, pero no se encontro declaracion de SAPI, telemetria independiente ni confirmacion de indisponibilidad o perdida de datos.',
	updated_at = now()
WHERE id = 'QwSu217YhKyZ1zsGiEx9k';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'distributed_denial_of_service',
	confidence_level = 'low',
	rationale = 'El soporte target-specific es principalmente un reclamo de actor sobre webpi.sapi.gob.ve; el informe externo no confirma de forma independiente un outage en la fecha del reclamo.',
	source_id = 'PuLu9cnVRAt2WC00uwfLg',
	updated_at = now()
WHERE incident_id = 'QwSu217YhKyZ1zsGiEx9k'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'DDoS reclamado contra el subdominio WebPI; sin telemetria u outage independiente.',
	confidence_level = 'low',
	source_id = 'PuLu9cnVRAt2WC00uwfLg',
	updated_at = now()
WHERE incident_id = 'QwSu217YhKyZ1zsGiEx9k'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	systems_impacted = NULL,
	integrity_impacted = false,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = NULL,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_web_service"]'::jsonb,
	impact_description = 'El reclamo de ataque contra WebPI/SAPI es target-specific, pero no hay confirmacion independiente de indisponibilidad, duracion, perdida de datos ni impacto material.',
	updated_at = now()
WHERE incident_id = 'QwSu217YhKyZ1zsGiEx9k';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'unknown',
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'single_system',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Reclamo target-specific contra un servicio publico digital, sin evidencia publica de outage sostenido ni afectacion de informacion.',
	updated_at = now()
WHERE incident_id = 'QwSu217YhKyZ1zsGiEx9k';

UPDATE incident_attackers
SET
	claim_source_id = 'PuLu9cnVRAt2WC00uwfLg',
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id = 'QwSu217YhKyZ1zsGiEx9k';

-- MINPET remains actor-only target-specific evidence.
UPDATE incidents
SET
	verification_status = 'unverified',
	description = 'AnonGTReloaded/Anonymous Guatemala reclamo un ataque contra el Ministerio del Poder Popular de Petroleo/minpet.gob.ve el 13 de agosto de 2024. La cobertura disponible sobre #OpVenezuela no confirma de forma independiente este objetivo especifico, la indisponibilidad del portal ni impacto sobre operaciones petroleras.',
	updated_at = now()
WHERE id = 'gLxDR5Lzp9LNGeVF1u9rx';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'distributed_denial_of_service',
	confidence_level = 'low',
	rationale = 'El unico soporte target-specific es un reclamo de actor; las fuentes de contexto no nombran MINPET ni validan el impacto.',
	source_id = 'ReYGTpxsvgr1yPnjgRYc-',
	updated_at = now()
WHERE incident_id = 'gLxDR5Lzp9LNGeVF1u9rx'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'DDoS reclamado contra minpet.gob.ve; no validado independientemente.',
	confidence_level = 'low',
	source_id = 'ReYGTpxsvgr1yPnjgRYc-',
	updated_at = now()
WHERE incident_id = 'gLxDR5Lzp9LNGeVF1u9rx'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	systems_impacted = NULL,
	integrity_impacted = false,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = NULL,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_website"]'::jsonb,
	impact_description = 'El ataque a MINPET/minpet.gob.ve permanece como reclamo de actor. No se encontro confirmacion oficial, medicion de outage, datos comprometidos ni afectacion de operaciones petroleras.',
	updated_at = now()
WHERE incident_id = 'gLxDR5Lzp9LNGeVF1u9rx';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'unknown',
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Objetivo energetico sensible, pero la evidencia target-specific no pasa de reclamo de actor y no prueba interrupcion ni dano.',
	updated_at = now()
WHERE incident_id = 'gLxDR5Lzp9LNGeVF1u9rx';

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id = 'gLxDR5Lzp9LNGeVF1u9rx';

-- PDVSA: named in official/broad reporting, but no data compromise or
-- production disruption is publicly established for this individual record.
UPDATE incidents
SET
	description = 'PDVSA fue nombrada por fuentes oficiales y medios dentro de la ola de ciberataques contra plataformas estatales venezolanas posteriores a las elecciones del 28 de julio de 2024. La informacion publica apunta principalmente a ataques de disponibilidad/DDoS contra plataformas digitales, pero no confirma fuga de datos, interrupcion de produccion petrolera ni perdida material.',
	updated_at = now()
WHERE id = 'VByz7ekOn7CLSRN3UAkeO';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'service_disruption_claim',
	confidence_level = 'medium',
	rationale = 'Fuentes oficiales y medios nombran PDVSA dentro de los ataques a plataformas estatales; no hay detalles publicos suficientes para confirmar un DDoS target-specific en el portal o una afectacion operacional.',
	source_id = 'EsV7tTWRJl1Zd_MJ59kxt',
	updated_at = now()
WHERE incident_id = 'VByz7ekOn7CLSRN3UAkeO'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Ataque de disponibilidad reportado dentro de la ola #OpVenezuela; modalidad exacta para PDVSA no publicada.',
	confidence_level = 'medium',
	source_id = 'EsV7tTWRJl1Zd_MJ59kxt',
	updated_at = now()
WHERE incident_id = 'VByz7ekOn7CLSRN3UAkeO'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	systems_impacted = true,
	integrity_impacted = false,
	availability_impacted = true,
	service_disrupted = false,
	service_availability_impacted = true,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_platform_or_service"]'::jsonb,
	impact_description = 'PDVSA aparece en reportes oficiales sobre instituciones atacadas durante la ola postelectoral. El impacto verificable es disponibilidad de plataformas digitales a nivel de reporte oficial agregado; no hay evidencia publica de datos comprometidos, afectacion de produccion o dano material.',
	updated_at = now()
WHERE incident_id = 'VByz7ekOn7CLSRN3UAkeO';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'PDVSA es infraestructura critica, pero el registro individual solo esta respaldado por reportes agregados y no confirma interrupcion de operaciones petroleras.',
	updated_at = now()
WHERE incident_id = 'VByz7ekOn7CLSRN3UAkeO';

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id = 'VByz7ekOn7CLSRN3UAkeO';

COMMIT;
