BEGIN;

-- Manual audit batch 021.
-- Scope: .tmp/manual-incident-audit/batch-021.json.

UPDATE victims
SET criticality = 'important', public_service = false, updated_at = now()
WHERE id = 'isbhFbw6f6cNqXc5JIttA'; -- Televen

-- Strongly supported availability incidents.
UPDATE incidents
SET
	verification_status = CASE id
		WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN 'verified'::verification_status
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'verified'::verification_status
		ELSE 'partially_verified'::verification_status
	END,
	description = CASE id
		WHEN 'TOOkbj2cZAwK894SMniaH' THEN 'Televen reporto que su senal digital abierta estaba fuera del aire y medios locales publicaron que Anonymous se atribuyo el ataque. La interrupcion del servicio esta respaldada por reporte publico, pero la causalidad DDoS no tiene validacion tecnica independiente.'
		WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN 'El gobierno venezolano, a traves del ministro de Transporte/Ramon Velasquez Araguayan, denuncio un ciberataque de Anonymous contra Conviasa. Reportes oficiales y medios indican que el sitio/plataforma estuvo fuera de linea, que la informacion fue resguardada y que la operatividad de vuelos se mantuvo.'
		WHEN 'F6z03694W4m6BfsCNY8Yf' THEN 'AnonymousVene10 reclamo la caida de mp.gob.ve y medios como El Estimulo/El Nacional listaron al Ministerio Publico entre paginas gubernamentales caidas. No hay validacion forense ni datos comprometidos confirmados.'
		WHEN '_a-UuLUjQohAGu5eJZQOv' THEN 'SENIAT fue nombrado por medios en la ola de paginas gubernamentales caidas atribuida a Anonymous/Cyber Hunters. El soporte es disponibilidad de subdominios/portal; no hay declaracion tecnica de SENIAT ni datos comprometidos.'
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'El portal de antecedentes penales del MPPRIJP estuvo caido desde inicios de agosto de 2024, segun El Diario, y Anonymous reclamo ataques contra dominios del ministerio. El impacto confirmado es indisponibilidad del servicio digital, sin evidencia de fuga de datos.'
		WHEN 'laFbAljfAswiIYmvspnoK' THEN 'YourAnonTV reclamo un DDoS contra asambleanacional.gob.ve el 1 de agosto de 2024 y El Vigilante Web lo incluyo entre paginas caidas. No hay declaracion de la Asamblea para este evento especifico ni datos comprometidos.'
		WHEN 'v42LSGfpbVEBlqV9138Mb' THEN 'CyberHunters/Anonymous reclamaron ataques contra cicpc.gob.ve y medios incluyeron al CICPC entre sitios gubernamentales caidos. No hay evidencia de exfiltracion asociada a este registro de disponibilidad.'
		WHEN 'K5lIn4nmB07XeeUzyCi7S' THEN 'MPPRE fue nombrado en fuentes de contexto de #OpVenezuela, pero no se encontro declaracion oficial ni medicion independiente de outage. Se conserva como reclamo parcialmente soportado de disponibilidad.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN (
	'TOOkbj2cZAwK894SMniaH',
	'ouYF7Tgq8eNV7ELw2xNY7',
	'F6z03694W4m6BfsCNY8Yf',
	'_a-UuLUjQohAGu5eJZQOv',
	'z1UOTv9AWk0dA6BlG_-sY',
	'laFbAljfAswiIYmvspnoK',
	'v42LSGfpbVEBlqV9138Mb',
	'K5lIn4nmB07XeeUzyCi7S'
);

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = CASE incident_id
		WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN 'outage'
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'outage'
		WHEN 'TOOkbj2cZAwK894SMniaH' THEN 'outage'
		ELSE 'service_disruption_claim'
	END,
	confidence_level = CASE incident_id
		WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN 'high'::confidence_level
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'high'::confidence_level
		ELSE 'medium'::confidence_level
	END,
	rationale = 'Public sources support availability impact; no data compromise is confirmed.',
	source_id = CASE incident_id
		WHEN 'TOOkbj2cZAwK894SMniaH' THEN '9LdPCJG8gUNXnTNUrQqyq'
		WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN 'OL-nNpBhi29JThpcb16U9'
		WHEN 'F6z03694W4m6BfsCNY8Yf' THEN 'KoeQeHHhVYjJwvZ1qInKW'
		WHEN '_a-UuLUjQohAGu5eJZQOv' THEN 'gz6cKzQgwJ9rIgy-nEVMx'
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'gGwlppJFSJkdBQF0sDNkW'
		WHEN 'laFbAljfAswiIYmvspnoK' THEN 'lvYHXu_s9dRUBKRPyBrcv'
		WHEN 'v42LSGfpbVEBlqV9138Mb' THEN 'g_aerHIyvqWfrJ-IzJJLC'
		WHEN 'K5lIn4nmB07XeeUzyCi7S' THEN '-2GzWSGiTFBQ_llaKQbwI'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'TOOkbj2cZAwK894SMniaH',
	'ouYF7Tgq8eNV7ELw2xNY7',
	'F6z03694W4m6BfsCNY8Yf',
	'_a-UuLUjQohAGu5eJZQOv',
	'z1UOTv9AWk0dA6BlG_-sY',
	'laFbAljfAswiIYmvspnoK',
	'v42LSGfpbVEBlqV9138Mb',
	'K5lIn4nmB07XeeUzyCi7S'
) AND is_primary = true;

UPDATE incident_vectors
SET
	vector = CASE incident_id
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'unknown'::incident_vector
		ELSE 'attrition'::incident_vector
	END,
	vector_detail = CASE incident_id
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'Service outage confirmed; DDoS attribution comes from actor claim.'
		ELSE 'Availability attack/DDoS claimed or reported during #OpVenezuela; detailed traffic telemetry not public.'
	END,
	confidence_level = CASE incident_id
		WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN 'high'::confidence_level
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'medium'::confidence_level
		ELSE 'medium'::confidence_level
	END,
	updated_at = now()
WHERE incident_id IN (
	'TOOkbj2cZAwK894SMniaH',
	'ouYF7Tgq8eNV7ELw2xNY7',
	'F6z03694W4m6BfsCNY8Yf',
	'_a-UuLUjQohAGu5eJZQOv',
	'z1UOTv9AWk0dA6BlG_-sY',
	'laFbAljfAswiIYmvspnoK',
	'v42LSGfpbVEBlqV9138Mb',
	'K5lIn4nmB07XeeUzyCi7S'
) AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = CASE incident_id WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN true ELSE false END,
	confidentiality_impacted = false,
	integrity_impacted = false,
	systems_impacted = true,
	availability_impacted = true,
	service_disrupted = true,
	service_availability_impacted = true,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = CASE incident_id
		WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN '["airline_public_website", "airline_it_platform"]'::jsonb
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN '["criminal_records_request_portal"]'::jsonb
		ELSE '["public_website_or_portal"]'::jsonb
	END,
	impact_description = CASE incident_id
		WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN 'Conviasa site/platform outage was officially denounced; flight operations and data confidentiality were reported as preserved.'
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'Criminal-records portal outage was publicly reported from early August; no data exposure confirmed.'
		WHEN 'TOOkbj2cZAwK894SMniaH' THEN 'Televen digital/open signal interruption was reported; cyber causality remains based on Anonymous claim.'
		ELSE 'Availability impact reported or claimed for a public site/portal; no data exposure confirmed.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'TOOkbj2cZAwK894SMniaH',
	'ouYF7Tgq8eNV7ELw2xNY7',
	'F6z03694W4m6BfsCNY8Yf',
	'_a-UuLUjQohAGu5eJZQOv',
	'z1UOTv9AWk0dA6BlG_-sY',
	'laFbAljfAswiIYmvspnoK',
	'v42LSGfpbVEBlqV9138Mb',
	'K5lIn4nmB07XeeUzyCi7S'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'high'::incident_severity_level
		ELSE 'medium'::incident_severity_level
	END,
	functional_impact = CASE incident_id
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'degraded_critical'::functional_impact
		ELSE 'degraded_non_critical'::functional_impact
	END,
	information_impact = 'none',
	recoverability = CASE incident_id WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN 'supplemented'::recoverability ELSE 'unknown'::recoverability END,
	affected_scope = CASE incident_id WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'multiple_users'::affected_scope ELSE 'organization'::affected_scope END,
	critical_service_impact = CASE incident_id WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'degraded'::critical_service_impact ELSE 'potential'::critical_service_impact END,
	public_confidence_impact = CASE incident_id WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'moderate'::public_confidence_impact ELSE 'limited'::public_confidence_impact END,
	confidence_level = CASE incident_id
		WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN 'high'::confidence_level
		WHEN 'z1UOTv9AWk0dA6BlG_-sY' THEN 'high'::confidence_level
		ELSE 'medium'::confidence_level
	END,
	rationale = 'Availability impact only; no confirmed data compromise.',
	updated_at = now()
WHERE incident_id IN (
	'TOOkbj2cZAwK894SMniaH',
	'ouYF7Tgq8eNV7ELw2xNY7',
	'F6z03694W4m6BfsCNY8Yf',
	'_a-UuLUjQohAGu5eJZQOv',
	'z1UOTv9AWk0dA6BlG_-sY',
	'laFbAljfAswiIYmvspnoK',
	'v42LSGfpbVEBlqV9138Mb',
	'K5lIn4nmB07XeeUzyCi7S'
);

-- Weak/mismatched actor-only records.
UPDATE incidents
SET
	verification_status = 'unverified',
	description = CASE id
		WHEN 'Fa9VLCaHV-Kxy55gRytle' THEN 'AnonGTReloaded reclamo un DDoS contra aviacion.mil.ve/AMB el 2 de agosto de 2024. No se encontro fuente independiente, declaracion oficial, medicion de outage ni datos comprometidos.'
		WHEN 'rQcv0TIwPnLhQtSvBLPaq' THEN 'Grupo Updrone aparece en un listado de sitios supuestamente tumbados, pero el post actor enlazado es anterior a agosto de 2024 y no valida este incidente. No se encontro confirmacion independiente de outage.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN ('Fa9VLCaHV-Kxy55gRytle', 'rQcv0TIwPnLhQtSvBLPaq');

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'distributed_denial_of_service',
	confidence_level = 'low',
	rationale = 'Actor-only or mismatched-source claim; no independent target-specific validation found.',
	source_id = CASE incident_id WHEN 'Fa9VLCaHV-Kxy55gRytle' THEN 'vGyjTzjf5Y-b8XJHOuu1n' ELSE 'llTt2-t7JODGl7wkwGND8' END,
	updated_at = now()
WHERE incident_id IN ('Fa9VLCaHV-Kxy55gRytle', 'rQcv0TIwPnLhQtSvBLPaq') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Claimed DDoS/TangoDown activity; no independent target-specific telemetry found.',
	confidence_level = 'low',
	updated_at = now()
WHERE incident_id IN ('Fa9VLCaHV-Kxy55gRytle', 'rQcv0TIwPnLhQtSvBLPaq') AND is_primary = true;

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
	impact_description = 'Unverified DDoS/takedown claim; no independent outage, duration, or data exposure validation found.',
	updated_at = now()
WHERE incident_id IN ('Fa9VLCaHV-Kxy55gRytle', 'rQcv0TIwPnLhQtSvBLPaq');

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN 'Fa9VLCaHV-Kxy55gRytle' THEN 'medium'::incident_severity_level ELSE 'low'::incident_severity_level END,
	functional_impact = 'unknown',
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = CASE incident_id WHEN 'Fa9VLCaHV-Kxy55gRytle' THEN 'potential'::critical_service_impact ELSE 'none'::critical_service_impact END,
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Weak target-specific evidence; severity reflects target sensitivity, not confirmed impact.',
	updated_at = now()
WHERE incident_id IN ('Fa9VLCaHV-Kxy55gRytle', 'rQcv0TIwPnLhQtSvBLPaq');

UPDATE incident_attackers
SET
	attribution_confidence = CASE incident_id WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN 'medium'::confidence_level ELSE 'low'::confidence_level END,
	attribution_basis = CASE incident_id WHEN 'ouYF7Tgq8eNV7ELw2xNY7' THEN 'victim_statement'::attribution_basis ELSE 'actor_claim'::attribution_basis END,
	updated_at = now()
WHERE incident_id IN (
	'TOOkbj2cZAwK894SMniaH',
	'ouYF7Tgq8eNV7ELw2xNY7',
	'F6z03694W4m6BfsCNY8Yf',
	'_a-UuLUjQohAGu5eJZQOv',
	'z1UOTv9AWk0dA6BlG_-sY',
	'laFbAljfAswiIYmvspnoK',
	'v42LSGfpbVEBlqV9138Mb',
	'K5lIn4nmB07XeeUzyCi7S',
	'Fa9VLCaHV-Kxy55gRytle',
	'rQcv0TIwPnLhQtSvBLPaq'
);

COMMIT;
