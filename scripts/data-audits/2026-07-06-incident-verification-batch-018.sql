BEGIN;

-- Manual audit batch 018.
-- Scope: incidents in .tmp/manual-incident-audit/batch-018.json.
-- Main correction: separate broad #OpVenezuela context from target-specific
-- validation. Most records in this batch remain actor-only takedown claims.

-- Correct obviously mismatched source categories for X posts and campaign-only
-- research context.
UPDATE incident_evidence_sources
SET
	source_category = 'threat_actor_claim',
	evidence_purpose = 'primary',
	confidence_level = 'low',
	uncertainty_explanation = 'X actor/social claim; supports the public claim but not independent outage validation.',
	updated_at = now()
WHERE id IN (
	'ncIug5tzL3Ik4PW4LSwd5',
	'5uACWf_En9ZUvur7Juq8I'
);

UPDATE incident_evidence_sources
SET
	source_category = 'security_research',
	evidence_purpose = 'context',
	confidence_level = 'medium',
	uncertainty_explanation = 'Check Point supports the broader #OpVenezuela campaign and actor set; it does not independently validate this exact target/outage.',
	updated_at = now()
WHERE id IN (
	'yr87WdC7_oRXZQYsjhRGG',
	'a0FN8wG12thR9qPUyH8Uh'
);

-- Victim metadata corrections.
UPDATE victims
SET
	criticality = 'important',
	public_service = false,
	updated_at = now()
WHERE id = '9gFyPdB_-vlWcDMEbxqSb'; -- Tarek William Saab as a person/website target

-- PSUV: better represented as a claimed party/database compromise, not a
-- confirmed DDoS outage.
UPDATE incidents
SET
	verification_status = 'unverified',
	title = 'Anonymous reclama supuesta vulneracion de base de datos del PSUV',
	description = 'Fuentes afines a Anonymous y medios partidistas replicaron en agosto de 2024 un reclamo de vulneracion o exposicion de datos vinculados al Partido Socialista Unido de Venezuela (PSUV). La evidencia publica disponible no confirma forensicamente el acceso, la base de datos, el volumen o la autenticidad de los datos. No se encontro confirmacion independiente de DDoS contra el sitio del PSUV.',
	updated_at = now()
WHERE id = 'hAsK2KN8_jZWSVyXbT7bv';

UPDATE incident_classifications
SET
	category = 'undetermined',
	subcategory = 'unconfirmed_actor_claim',
	confidence_level = 'low',
	rationale = 'Las fuentes replican reclamos de Anonymous sobre datos o sitios vinculados al PSUV, pero no validan de forma independiente la intrusión ni un DDoS.',
	source_id = 'q8Ggqu8_TUPYOtLa9yOl0',
	updated_at = now()
WHERE incident_id = 'hAsK2KN8_jZWSVyXbT7bv'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'No se establecio vector tecnico; las fuentes publicas son reclamos y agregadores de baja confianza.',
	confidence_level = 'low',
	source_id = 'q8Ggqu8_TUPYOtLa9yOl0',
	updated_at = now()
WHERE incident_id = 'hAsK2KN8_jZWSVyXbT7bv'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	data_impacted = NULL,
	people_impacted = NULL,
	confidentiality_impacted = NULL,
	systems_impacted = NULL,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = '["party_database_claimed", "personal_details_claimed"]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["party_database_claimed"]'::jsonb,
	impact_description = 'El registro se conserva como reclamo no verificado de compromiso o filtracion de datos del PSUV. No se encontro confirmacion independiente del acceso, autenticidad de datos, volumen de registros ni interrupcion de disponibilidad.',
	updated_at = now()
WHERE incident_id = 'hAsK2KN8_jZWSVyXbT7bv';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Potentially sensitive party/person data is claimed, but the record lacks independent validation.',
	updated_at = now()
WHERE incident_id = 'hAsK2KN8_jZWSVyXbT7bv';

UPDATE incident_attackers
SET
	claim_source_id = 'q8Ggqu8_TUPYOtLa9yOl0',
	attribution_confidence = 'low',
	attribution_basis = 'media_report',
	updated_at = now()
WHERE incident_id = 'hAsK2KN8_jZWSVyXbT7bv';

-- Movilnet: named in broad official/reporting context as part of the attack
-- wave, but the exact portal/app outage remains unmeasured.
UPDATE incidents
SET
	verification_status = 'partially_verified',
	description = 'AnonGTReloaded/Anonymous Guatemala reclamo un DDoS contra Movilnet el 10 de agosto de 2024. Fuentes de contexto sobre la ola #OpVenezuela y reportes basados en autoridades venezolanas nombran a Movilnet/Cantv entre las plataformas estatales afectadas, pero no se encontro telemetria independiente, declaracion tecnica de Movilnet ni confirmacion granular del dominio, duracion o impacto en clientes.',
	updated_at = now()
WHERE id = '_ydtE4S4mOxAvZjoUaqrm';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'service_disruption_claim',
	confidence_level = 'medium',
	rationale = 'Movilnet aparece en fuentes de contexto sobre plataformas estatales afectadas, pero el DDoS exacto contra dominio/portal no esta validado tecnicamente.',
	source_id = 'K2-P3mxcMvPy0O2txbAq2',
	updated_at = now()
WHERE incident_id = '_ydtE4S4mOxAvZjoUaqrm'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Ataque de disponibilidad reclamado dentro de #OpVenezuela; sin medicion tecnica target-specific.',
	confidence_level = 'medium',
	source_id = 'K2-P3mxcMvPy0O2txbAq2',
	updated_at = now()
WHERE incident_id = '_ydtE4S4mOxAvZjoUaqrm'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = NULL,
	confidentiality_impacted = false,
	integrity_impacted = false,
	systems_impacted = true,
	availability_impacted = true,
	service_disrupted = false,
	service_availability_impacted = true,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["telecommunications_public_portal_or_service"]'::jsonb,
	impact_description = 'Movilnet fue nombrada en fuentes de contexto de la ola de ataques contra plataformas estatales. El impacto soportado es una afectacion de disponibilidad reportada a nivel agregado; no se confirmo interrupcion a clientes, perdida de datos ni duracion.',
	updated_at = now()
WHERE incident_id = '_ydtE4S4mOxAvZjoUaqrm';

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
	rationale = 'Telecomunicacion estatal esencial, but the available evidence is aggregated campaign reporting plus actor claim, not a measured customer outage.',
	updated_at = now()
WHERE incident_id = '_ydtE4S4mOxAvZjoUaqrm';

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	claim_source_id = 'mNngRL5oi4u3719VIgSU2',
	updated_at = now()
WHERE incident_id = '_ydtE4S4mOxAvZjoUaqrm';

-- Remaining actor-only DDoS/takedown claims.
UPDATE incidents
SET
	verification_status = 'unverified',
	description = CASE id
		WHEN '-k2Fh_FSvb55wDs3ndX5O' THEN 'AnonGTReloaded/White_Hunters/WorldsAnOnymoGt reclamaron un DDoS contra la Alcaldia Bolivariana del Municipio San Fernando el 10 de agosto de 2024. La evidencia publica es actor/social; no se encontro declaracion municipal, telemetria independiente, duracion ni datos comprometidos.'
		WHEN 'Qnj6u3vQ3OjZQuMJ_pcsd' THEN 'White_Hunters reclamo un DDoS contra la Embajada de Venezuela en Polonia/venez.pl el 10 de agosto de 2024. La fuente adicional solo contextualiza la campana y no nombra a la embajada; no se confirmo outage ni datos comprometidos.'
		WHEN 'TVU6TIOtdikqIEgDOSz9_' THEN 'YourAnonHunters reclamo un DDoS contra mppef.gob.ve/Ministerio de Economia, Finanzas y Comercio Exterior. La fuente adicional no nombra al ministerio; no se encontro confirmacion independiente de indisponibilidad, duracion ni datos comprometidos.'
		WHEN 'WZYm6RNXHoKdCgg3r-V9r' THEN 'White_Hunters reclamo un DDoS contra austria.gob.ve/Embajada de Venezuela en Austria. No se encontro fuente independiente que valide el impacto o autenticidad del reclamo.'
		WHEN 'ZsERpd3VKAHBNI88y0VC5' THEN 'MS BOTNET Cyberhunter reclamo un DDoS contra tarekwilliamsaab.com. Check Point respalda la campana #OpVenezuela, pero no valida este objetivo exacto; no se confirmo outage ni datos comprometidos.'
		WHEN 'cTc8wvbkLsG_FDGy5Rb6W' THEN 'MS BOTNET Cyberhunter reclamo un DDoS contra tachira.gob.ve/Gobernacion del Estado Tachira. La fuente adicional no nombra al objetivo; no se confirmo outage ni datos comprometidos.'
		WHEN 'gnN0kBdyfjg6P13qhskqI' THEN 'MS BOTNET Cyberhunter reclamo un DDoS contra cnti.gob.ve/CNTI. Check Point respalda la campana #OpVenezuela y sus actores, pero no valida este objetivo exacto; no se confirmo outage ni datos comprometidos.'
		WHEN 'jzaglp8RASnBbnh6Cgydp' THEN 'White_Hunters/Cyber Hunters reclamo un DDoS contra el Consulado General de Venezuela en Madrid. La evidencia target-specific es el reclamo del actor archivado; no se encontro confirmacion consular ni telemetria independiente.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN (
	'-k2Fh_FSvb55wDs3ndX5O',
	'Qnj6u3vQ3OjZQuMJ_pcsd',
	'TVU6TIOtdikqIEgDOSz9_',
	'WZYm6RNXHoKdCgg3r-V9r',
	'ZsERpd3VKAHBNI88y0VC5',
	'cTc8wvbkLsG_FDGy5Rb6W',
	'gnN0kBdyfjg6P13qhskqI',
	'jzaglp8RASnBbnh6Cgydp'
);

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'distributed_denial_of_service',
	confidence_level = 'low',
	rationale = 'Target-specific evidence is an actor claim; available external sources are campaign context or do not independently validate this outage.',
	source_id = CASE incident_id
		WHEN '-k2Fh_FSvb55wDs3ndX5O' THEN 'bi_DYnfKSItCxnGiOQsoV'
		WHEN 'Qnj6u3vQ3OjZQuMJ_pcsd' THEN 'ij8JYQ-yeOkU7to1OjAZS'
		WHEN 'TVU6TIOtdikqIEgDOSz9_' THEN '0VOn8wgy84kDTVOpip1kw'
		WHEN 'WZYm6RNXHoKdCgg3r-V9r' THEN 'kPTeZtNp0RuJi8KU20CLN'
		WHEN 'ZsERpd3VKAHBNI88y0VC5' THEN 'Vm5DI72VvwPmPm8u7d8Bm'
		WHEN 'cTc8wvbkLsG_FDGy5Rb6W' THEN 'C52C-Tw72D3qPRbjqQPz6'
		WHEN 'gnN0kBdyfjg6P13qhskqI' THEN 'CIoIqoo-T69KjDZsK-fBg'
		WHEN 'jzaglp8RASnBbnh6Cgydp' THEN 'vF0fyZg45i9Dao-iT5QG3'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'-k2Fh_FSvb55wDs3ndX5O',
	'Qnj6u3vQ3OjZQuMJ_pcsd',
	'TVU6TIOtdikqIEgDOSz9_',
	'WZYm6RNXHoKdCgg3r-V9r',
	'ZsERpd3VKAHBNI88y0VC5',
	'cTc8wvbkLsG_FDGy5Rb6W',
	'gnN0kBdyfjg6P13qhskqI',
	'jzaglp8RASnBbnh6Cgydp'
)
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Claimed DDoS/TangoDown activity; no independent target-specific telemetry found.',
	confidence_level = 'low',
	source_id = CASE incident_id
		WHEN '-k2Fh_FSvb55wDs3ndX5O' THEN 'bi_DYnfKSItCxnGiOQsoV'
		WHEN 'Qnj6u3vQ3OjZQuMJ_pcsd' THEN 'ij8JYQ-yeOkU7to1OjAZS'
		WHEN 'TVU6TIOtdikqIEgDOSz9_' THEN '0VOn8wgy84kDTVOpip1kw'
		WHEN 'WZYm6RNXHoKdCgg3r-V9r' THEN 'kPTeZtNp0RuJi8KU20CLN'
		WHEN 'ZsERpd3VKAHBNI88y0VC5' THEN 'Vm5DI72VvwPmPm8u7d8Bm'
		WHEN 'cTc8wvbkLsG_FDGy5Rb6W' THEN 'C52C-Tw72D3qPRbjqQPz6'
		WHEN 'gnN0kBdyfjg6P13qhskqI' THEN 'CIoIqoo-T69KjDZsK-fBg'
		WHEN 'jzaglp8RASnBbnh6Cgydp' THEN 'vF0fyZg45i9Dao-iT5QG3'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'-k2Fh_FSvb55wDs3ndX5O',
	'Qnj6u3vQ3OjZQuMJ_pcsd',
	'TVU6TIOtdikqIEgDOSz9_',
	'WZYm6RNXHoKdCgg3r-V9r',
	'ZsERpd3VKAHBNI88y0VC5',
	'cTc8wvbkLsG_FDGy5Rb6W',
	'gnN0kBdyfjg6P13qhskqI',
	'jzaglp8RASnBbnh6Cgydp'
)
	AND is_primary = true;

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
	impact_description = 'Actor-only DDoS/takedown claim. No independent target-specific outage validation, data exposure, operational damage, or duration was found.',
	updated_at = now()
WHERE incident_id IN (
	'-k2Fh_FSvb55wDs3ndX5O',
	'Qnj6u3vQ3OjZQuMJ_pcsd',
	'TVU6TIOtdikqIEgDOSz9_',
	'WZYm6RNXHoKdCgg3r-V9r',
	'ZsERpd3VKAHBNI88y0VC5',
	'cTc8wvbkLsG_FDGy5Rb6W',
	'gnN0kBdyfjg6P13qhskqI',
	'jzaglp8RASnBbnh6Cgydp'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id
		WHEN 'WZYm6RNXHoKdCgg3r-V9r' THEN 'low'::incident_severity_level
		WHEN 'ZsERpd3VKAHBNI88y0VC5' THEN 'low'::incident_severity_level
		ELSE 'medium'::incident_severity_level
	END,
	functional_impact = 'unknown',
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = CASE incident_id
		WHEN 'WZYm6RNXHoKdCgg3r-V9r' THEN 'potential'::critical_service_impact
		WHEN 'ZsERpd3VKAHBNI88y0VC5' THEN 'none'::critical_service_impact
		ELSE 'potential'::critical_service_impact
	END,
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Actor-only target-specific claim; severity is mostly driven by the sensitivity of the public/government target, not by confirmed impact.',
	updated_at = now()
WHERE incident_id IN (
	'-k2Fh_FSvb55wDs3ndX5O',
	'Qnj6u3vQ3OjZQuMJ_pcsd',
	'TVU6TIOtdikqIEgDOSz9_',
	'WZYm6RNXHoKdCgg3r-V9r',
	'ZsERpd3VKAHBNI88y0VC5',
	'cTc8wvbkLsG_FDGy5Rb6W',
	'gnN0kBdyfjg6P13qhskqI',
	'jzaglp8RASnBbnh6Cgydp'
);

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	claim_source_id = CASE incident_id
		WHEN '-k2Fh_FSvb55wDs3ndX5O' THEN 'bi_DYnfKSItCxnGiOQsoV'
		WHEN 'Qnj6u3vQ3OjZQuMJ_pcsd' THEN 'ij8JYQ-yeOkU7to1OjAZS'
		WHEN 'TVU6TIOtdikqIEgDOSz9_' THEN '0VOn8wgy84kDTVOpip1kw'
		WHEN 'WZYm6RNXHoKdCgg3r-V9r' THEN 'kPTeZtNp0RuJi8KU20CLN'
		WHEN 'ZsERpd3VKAHBNI88y0VC5' THEN 'Vm5DI72VvwPmPm8u7d8Bm'
		WHEN 'cTc8wvbkLsG_FDGy5Rb6W' THEN 'C52C-Tw72D3qPRbjqQPz6'
		WHEN 'gnN0kBdyfjg6P13qhskqI' THEN 'CIoIqoo-T69KjDZsK-fBg'
		WHEN 'jzaglp8RASnBbnh6Cgydp' THEN 'vF0fyZg45i9Dao-iT5QG3'
		ELSE claim_source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'-k2Fh_FSvb55wDs3ndX5O',
	'Qnj6u3vQ3OjZQuMJ_pcsd',
	'TVU6TIOtdikqIEgDOSz9_',
	'WZYm6RNXHoKdCgg3r-V9r',
	'ZsERpd3VKAHBNI88y0VC5',
	'cTc8wvbkLsG_FDGy5Rb6W',
	'gnN0kBdyfjg6P13qhskqI',
	'jzaglp8RASnBbnh6Cgydp'
);

COMMIT;
