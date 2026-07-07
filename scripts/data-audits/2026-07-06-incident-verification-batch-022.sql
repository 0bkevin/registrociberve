BEGIN;

-- Manual audit batch 022.
-- Scope: .tmp/manual-incident-audit/batch-022.json.

UPDATE victims
SET criticality = 'important', public_service = false, updated_at = now()
WHERE id = 'ym-kccASQfqxn9gYbGDQ_'; -- Resultados con Vzla / Comando Con Venezuela

-- Well-supported availability/censorship records.
UPDATE incidents
SET
	verification_status = CASE id
		WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'verified'::verification_status
		WHEN 'IbISe63LmwqifGSslOdws' THEN 'verified'::verification_status
		ELSE 'partially_verified'::verification_status
	END,
	description = CASE id
		WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'Comando Con Venezuela denuncio haber mitigado mas de 44 millones de ataques en 24 horas contra resultadosconvzla.com mientras recibia mas de 32 millones de consultas. Varios medios preservan la denuncia. De forma separada, VE sin Filtro documento bloqueo del sitio por proveedores venezolanos mediante DNS/HTTP(S).'
		WHEN 'IbISe63LmwqifGSslOdws' THEN 'Fuentes oficiales/medios reportaron ataques contra presidencia.gob.ve durante la ola postelectoral de #OpVenezuela. El impacto soportado es disponibilidad del sitio web de la Presidencia; no hay evidencia de datos comprometidos.'
		WHEN 'iDKUp2AqJZ74hN_hRyyTQ' THEN 'Plataforma Patria fue mencionada en reportes de la campana #OpVenezuela/Cyber Hunters. La evidencia soporta reclamos de disponibilidad contra patria.org.ve, pero no confirma datos comprometidos ni duracion tecnica.'
		WHEN 'ztT5VUv3wIZMP1LfBXDkV' THEN 'AnonymousVene10 reclamo un DDoS contra TSJ y medios lo ubicaron dentro de la ola de sitios caidos. Persiste incertidumbre sobre el dominio exacto (tsj.gov.ve en la evidencia frente a tsj.gob.ve como dominio oficial).'
		WHEN 'iokDDdcnSNeqTLe9VmXjx' THEN 'UCS/ucs.gob.ve aparece en listados de sitios presuntamente caidos durante #OpVenezuela. No hay declaracion de la universidad ni evidencia de datos comprometidos.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN (
	'bmSXVuWY5VBnF6U9yJtf-',
	'IbISe63LmwqifGSslOdws',
	'iDKUp2AqJZ74hN_hRyyTQ',
	'ztT5VUv3wIZMP1LfBXDkV',
	'iokDDdcnSNeqTLe9VmXjx'
);

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = CASE incident_id
		WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'distributed_denial_of_service'
		WHEN 'IbISe63LmwqifGSslOdws' THEN 'distributed_denial_of_service'
		ELSE 'service_disruption_claim'
	END,
	confidence_level = CASE incident_id
		WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'high'::confidence_level
		WHEN 'IbISe63LmwqifGSslOdws' THEN 'high'::confidence_level
		ELSE 'medium'::confidence_level
	END,
	rationale = 'Public sources support availability impact or claim; no data compromise is confirmed.',
	source_id = CASE incident_id
		WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'JneW64xEUnCq9aOgz3WWn'
		WHEN 'IbISe63LmwqifGSslOdws' THEN 'uRWr7zku3q0MFm4L5ZUXP'
		WHEN 'iDKUp2AqJZ74hN_hRyyTQ' THEN 'NKbm8O3q8q7cYKlPA-ct6'
		WHEN 'ztT5VUv3wIZMP1LfBXDkV' THEN 'IlyXdpb8Xr_DDMvOVNrSa'
		WHEN 'iokDDdcnSNeqTLe9VmXjx' THEN 'zU_-OFRzAiRkYp79-qBmV'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'bmSXVuWY5VBnF6U9yJtf-',
	'IbISe63LmwqifGSslOdws',
	'iDKUp2AqJZ74hN_hRyyTQ',
	'ztT5VUv3wIZMP1LfBXDkV',
	'iokDDdcnSNeqTLe9VmXjx'
) AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = CASE incident_id
		WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'Victim-stated high-volume attack plus separate ISP blocking/censorship documented by VE sin Filtro.'
		ELSE 'Availability attack/DDoS claimed or reported during #OpVenezuela; detailed traffic telemetry not public.'
	END,
	confidence_level = CASE incident_id
		WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'high'::confidence_level
		WHEN 'IbISe63LmwqifGSslOdws' THEN 'high'::confidence_level
		ELSE 'medium'::confidence_level
	END,
	updated_at = now()
WHERE incident_id IN (
	'bmSXVuWY5VBnF6U9yJtf-',
	'IbISe63LmwqifGSslOdws',
	'iDKUp2AqJZ74hN_hRyyTQ',
	'ztT5VUv3wIZMP1LfBXDkV',
	'iokDDdcnSNeqTLe9VmXjx'
) AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = CASE incident_id WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN true ELSE false END,
	confidentiality_impacted = false,
	integrity_impacted = false,
	systems_impacted = true,
	availability_impacted = true,
	service_disrupted = CASE incident_id WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN false ELSE true END,
	service_availability_impacted = true,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = CASE incident_id
		WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN '["election_results_public_website", "internet_access_blocking"]'::jsonb
		ELSE '["public_website_or_portal"]'::jsonb
	END,
	impact_description = CASE incident_id
		WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'Victim reported mitigating more than 44M attacks and keeping the site up; separate ISP blocking affected accessibility inside Venezuela.'
		ELSE 'Availability impact or claim against public website/portal; no data exposure confirmed.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'bmSXVuWY5VBnF6U9yJtf-',
	'IbISe63LmwqifGSslOdws',
	'iDKUp2AqJZ74hN_hRyyTQ',
	'ztT5VUv3wIZMP1LfBXDkV',
	'iokDDdcnSNeqTLe9VmXjx'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id
		WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'high'::incident_severity_level
		ELSE 'medium'::incident_severity_level
	END,
	functional_impact = CASE incident_id
		WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'minimal'::functional_impact
		ELSE 'degraded_non_critical'::functional_impact
	END,
	information_impact = 'none',
	recoverability = CASE incident_id WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'supplemented'::recoverability ELSE 'unknown'::recoverability END,
	affected_scope = CASE incident_id WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'national'::affected_scope ELSE 'organization'::affected_scope END,
	critical_service_impact = CASE incident_id WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'potential'::critical_service_impact ELSE 'potential'::critical_service_impact END,
	public_confidence_impact = CASE incident_id WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'significant'::public_confidence_impact ELSE 'limited'::public_confidence_impact END,
	confidence_level = CASE incident_id WHEN 'bmSXVuWY5VBnF6U9yJtf-' THEN 'high'::confidence_level ELSE 'medium'::confidence_level END,
	rationale = 'Availability/accessibility impact only; no confirmed data compromise.',
	updated_at = now()
WHERE incident_id IN (
	'bmSXVuWY5VBnF6U9yJtf-',
	'IbISe63LmwqifGSslOdws',
	'iDKUp2AqJZ74hN_hRyyTQ',
	'ztT5VUv3wIZMP1LfBXDkV',
	'iokDDdcnSNeqTLe9VmXjx'
);

-- INPSASEL: official statement confirms cyberattacks and warns information
-- published on the portal in the window was not official. This supports
-- website/integrity impact, not a validated BreachForums database leak.
UPDATE incidents
SET
	verification_status = 'verified',
	title = 'MPPPST confirma ataques ciberneticos contra el portal de INPSASEL',
	description = 'El MPPPST informo el 31 de julio de 2024 que el portal de INPSASEL sufrio ataques informaticos entre el 30 y 31 de julio y advirtio que toda informacion publicada en el portal durante esa ventana no era oficial. No se encontro fuente publica suficiente para confirmar una base de datos de 1.356 filas o una filtracion validada.',
	updated_at = now()
WHERE id = '3JnpV19wMCxKSjcw4DnaP';

UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'unauthorised_modification_of_information',
	confidence_level = 'high',
	rationale = 'Official statement warns portal content published during the attack window was not official, supporting integrity/content impact.',
	source_id = 'x5WbbC9JlmvABL_Oy2T1P',
	updated_at = now()
WHERE incident_id = '3JnpV19wMCxKSjcw4DnaP' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Attack against public web portal; specific method not disclosed by MPPPST.',
	confidence_level = 'medium',
	source_id = 'x5WbbC9JlmvABL_Oy2T1P',
	updated_at = now()
WHERE incident_id = '3JnpV19wMCxKSjcw4DnaP' AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	integrity_impacted = true,
	systems_impacted = true,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = NULL,
	exposed_record_count = NULL,
	affected_person_count = NULL,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["public_web_portal"]'::jsonb,
	impact_description = 'Official MPPPST statement confirms cyberattacks and warns that information published on the INPSASEL portal during July 30-31 was not official. No database leak was publicly validated.',
	updated_at = now()
WHERE incident_id = '3JnpV19wMCxKSjcw4DnaP';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Officially confirmed web/content integrity issue; no confirmed data exfiltration.',
	updated_at = now()
WHERE incident_id = '3JnpV19wMCxKSjcw4DnaP';

-- Military database leak claim remains high sensitivity but unconfirmed.
UPDATE incidents
SET
	verification_status = 'partially_verified',
	description = 'El actor Valerie reclamo la filtracion de una base de datos militar venezolana de 82,8 MB con mas de un millon de registros de personal militar/gubernamental. HackerDose y otros medios preservan el reclamo; la autenticidad del dump, el recuento exacto y el sistema de origen no fueron validados oficialmente.',
	updated_at = now()
WHERE id = '0kku5JSXz6cQz0XuoRoAD';

UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'leak_of_confidential_information',
	confidence_level = 'medium',
	rationale = 'Multiple public sources preserve the military database leak claim, but official/forensic validation is absent.',
	source_id = 'qcyapf4L6P9LMbbZaO0bS',
	updated_at = now()
WHERE incident_id = '0kku5JSXz6cQz0XuoRoAD' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Claimed database leak; initial access vector not established publicly.',
	confidence_level = 'unknown',
	source_id = 'qcyapf4L6P9LMbbZaO0bS',
	updated_at = now()
WHERE incident_id = '0kku5JSXz6cQz0XuoRoAD' AND is_primary = true;

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'potential',
	public_confidence_impact = 'significant',
	confidence_level = 'medium',
	rationale = 'Large military/personnel database leak is publicly claimed and reported, but not officially/forensically validated.',
	updated_at = now()
WHERE incident_id = '0kku5JSXz6cQz0XuoRoAD';

-- Weak actor-only DDoS records and duplicate DGCIM DDoS record.
UPDATE incidents
SET
	verification_status = 'unverified',
	description = CASE id
		WHEN '6fGx1zfSylVhFQbf8ODGM' THEN 'AnonymousVzla reclamo por Telegram que app.venapp.com fue derribado el 31 de julio de 2024. No se encontro telemetria independiente, declaracion oficial ni impacto verificado.'
		WHEN 'pQcmzVHdaOhBiJ1COLl7h' THEN 'AnonymousVzla reclamo por Telegram que carabobo.gob.ve fue derribado el 31 de julio de 2024. No se encontro confirmacion independiente ni medicion de indisponibilidad.'
		WHEN 'HnIzthKUDRFGqHVgqWILO' THEN 'Este registro de DDoS contra DGCIM se apoya principalmente en fuentes sobre una filtracion DGCIM/CNE/SEBIN y en contexto amplio de #OpVenezuela. No se encontro validacion target-specific de outage DGCIM para este registro; la filtracion se trata en registros separados.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN ('6fGx1zfSylVhFQbf8ODGM', 'pQcmzVHdaOhBiJ1COLl7h', 'HnIzthKUDRFGqHVgqWILO');

UPDATE incident_classifications
SET
	category = CASE incident_id WHEN 'HnIzthKUDRFGqHVgqWILO' THEN 'undetermined'::incident_classification_category ELSE 'availability'::incident_classification_category END,
	subcategory = CASE incident_id WHEN 'HnIzthKUDRFGqHVgqWILO' THEN 'unconfirmed_actor_claim' ELSE 'distributed_denial_of_service' END,
	confidence_level = 'low',
	rationale = 'Actor-only, Telegram-only, or conflated campaign/leak evidence; no independent target-specific outage validation.',
	updated_at = now()
WHERE incident_id IN ('6fGx1zfSylVhFQbf8ODGM', 'pQcmzVHdaOhBiJ1COLl7h', 'HnIzthKUDRFGqHVgqWILO') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = CASE incident_id WHEN 'HnIzthKUDRFGqHVgqWILO' THEN 'unknown'::incident_vector ELSE 'attrition'::incident_vector END,
	vector_detail = 'Unverified claim; no independent target-specific telemetry found.',
	confidence_level = 'low',
	updated_at = now()
WHERE incident_id IN ('6fGx1zfSylVhFQbf8ODGM', 'pQcmzVHdaOhBiJ1COLl7h', 'HnIzthKUDRFGqHVgqWILO') AND is_primary = true;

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
	affected_system_types = '["public_website_or_service"]'::jsonb,
	impact_description = 'Unverified claim; no independent outage, duration, service impact, or data exposure validation found for this record.',
	updated_at = now()
WHERE incident_id IN ('6fGx1zfSylVhFQbf8ODGM', 'pQcmzVHdaOhBiJ1COLl7h', 'HnIzthKUDRFGqHVgqWILO');

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN 'HnIzthKUDRFGqHVgqWILO' THEN 'medium'::incident_severity_level ELSE 'low'::incident_severity_level END,
	functional_impact = 'unknown',
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = CASE incident_id WHEN 'HnIzthKUDRFGqHVgqWILO' THEN 'potential'::critical_service_impact ELSE 'none'::critical_service_impact END,
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Weak or conflated source support; severity reflects target sensitivity, not confirmed impact.',
	updated_at = now()
WHERE incident_id IN ('6fGx1zfSylVhFQbf8ODGM', 'pQcmzVHdaOhBiJ1COLl7h', 'HnIzthKUDRFGqHVgqWILO');

COMMIT;
