BEGIN;

-- Manual audit batch 017.
-- Scope: incidents in .tmp/manual-incident-audit/batch-017.json.
-- Pattern: distinguish actor-only #OpVenezuela "TangoDown" claims from
-- incidents with victim/official reporting or target-specific media support.

-- Victim metadata corrections for this batch.
UPDATE victims
SET
	criticality = 'important',
	public_service = false,
	updated_at = now()
WHERE id IN (
	'U4ISPza-eKJUJYf20MEbo', -- Ultimas Noticias
	'SF6KfTQnbzsarbJqyjkdO'  -- C.V.G. Bauxilum C.A.
);

UPDATE victims
SET
	criticality = 'important',
	public_service = true,
	updated_at = now()
WHERE id = 'kWR0mlmfl-xjOwKdnCLkl'; -- Radio Miraflores

UPDATE victims
SET
	criticality = 'essential',
	public_service = true,
	updated_at = now()
WHERE id = 'fwnlnmNSaYOuL2jNg_nnm'; -- Metro de Caracas

-- BCV: keep as an unverified access/data claim. The separate BCV availability
-- incident captures the officially reported DDoS/service impact.
UPDATE incidents
SET
	verification_status = 'unverified',
	description = 'El 13 de agosto de 2024, Cyber Hunters afirmo haber tomado control o acceso a sistemas vinculados al Banco Central de Venezuela y estar revisando transacciones, bonos y triangulaciones de pagos. La prensa replico el comunicado del actor y reportes oficiales mencionan al BCV dentro de la ola de ciberataques, pero no se encontro confirmacion oficial o forense de acceso al sistema financiero, exfiltracion de datos, publicacion verificable de registros ni dano operacional asociado a este reclamo.',
	updated_at = now()
WHERE id = 'LJetAACb3KZJYjG8EnCsG';

UPDATE incident_classifications
SET
	category = 'undetermined',
	subcategory = 'unconfirmed_actor_claim',
	confidence_level = 'low',
	rationale = 'El reclamo de acceso a transacciones/bonos del BCV procede del actor y de medios que lo replican; las fuentes oficiales solo respaldan la ola de ataques contra instituciones, no la intrusion financiera.',
	source_id = '49oetK9ZWP5B74vJXTz9k',
	updated_at = now()
WHERE incident_id = 'LJetAACb3KZJYjG8EnCsG'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'El vector tecnico del supuesto acceso al BCV no fue documentado publicamente.',
	confidence_level = 'low',
	source_id = '49oetK9ZWP5B74vJXTz9k',
	updated_at = now()
WHERE incident_id = 'LJetAACb3KZJYjG8EnCsG'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	data_impacted = NULL,
	people_impacted = false,
	confidentiality_impacted = NULL,
	systems_impacted = NULL,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = '["financial_transactions_claimed", "government_bonds_claimed", "payment_routing_claimed"]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = '["financial_system_claimed"]'::jsonb,
	impact_description = 'Cyber Hunters reclamo acceso a informacion financiera del BCV y analisis de transacciones/bonos. La evidencia publica disponible no confirma acceso, exfiltracion, integridad comprometida, publicacion verificable de datos ni afectacion operacional. Existe un registro separado para la disponibilidad del BCV dentro de la ola DDoS.',
	updated_at = now()
WHERE incident_id = 'LJetAACb3KZJYjG8EnCsG';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'significant',
	confidence_level = 'low',
	rationale = 'Si el reclamo fuera cierto implicaria informacion financiera estatal sensible, pero la evidencia es actor/media claim sin validacion independiente.',
	updated_at = now()
WHERE incident_id = 'LJetAACb3KZJYjG8EnCsG';

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	claim_source_id = '49oetK9ZWP5B74vJXTz9k',
	updated_at = now()
WHERE incident_id = 'LJetAACb3KZJYjG8EnCsG';

-- Actor-only or weakly corroborated DDoS claims: retain the claim, remove
-- unconfirmed outage/service impact.
UPDATE incidents
SET
	verification_status = CASE id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'partially_verified'::verification_status
		ELSE 'unverified'::verification_status
	END,
	description = CASE id
		WHEN 'NPFXT8BQ0WR3DUuM1OCRE' THEN 'White_Hunters/Anonymous reclamo un ataque DDoS contra ultimasnoticias.com.ve el 12 de agosto de 2024. No se encontro declaracion de la victima, medicion independiente de indisponibilidad ni reporte publico target-specific fuera del reclamo del actor.'
		WHEN 'Sugs0S-Q1gVLJoEtpjfEe' THEN 'MS BOTNET Cyberhunter/Anonymous reclamo un DDoS contra C.V.G. Bauxilum C.A. el 11 de agosto de 2024. La fuente adicional disponible solo contextualiza la campana #OpVenezuela y no nombra a Bauxilum; no se confirmo outage, fuga de datos ni afectacion operativa.'
		WHEN '-zL0pKRok8SlnFkptbC-b' THEN 'White_Hunters/Anonymous reclamo un DDoS contra seguridad.cenditel.gob.ve/CENDITEL el 11 de agosto de 2024. La evidencia publica se limita al reclamo del actor y no confirma interrupcion independiente, datos comprometidos ni afectacion de servicios.'
		WHEN 'rjZaBwk1sNtvHcP8tVOnj' THEN 'White_Hunters/Anonymous reclamo un DDoS contra masqueseguridad.info el 11 de agosto de 2024. No se encontro reporte independiente, declaracion de la empresa ni evidencia verificable de indisponibilidad o datos comprometidos.'
		WHEN 'W_gWAMWabOfv-7BwPFR0b' THEN 'MS BOTNET Cyberhunter/Anonymous reclamo un DDoS contra industrias.gob.ve el 11 de agosto de 2024. La fuente adicional solo contextualiza la campana y no nombra al ministerio; no se confirmo outage, fuga de datos ni afectacion operativa.'
		WHEN '4XKtXAr3gHUFGizbrZLXs' THEN 'MS BOTNET Cyberhunter/Anonymous reclamo ataques DDoS contra minhvi.gob.ve el 11 de agosto de 2024. No se encontro confirmacion independiente de caida, duracion, datos comprometidos ni afectacion de servicios de vivienda.'
		WHEN 'kH91YDjCyblj_StzsLj3b' THEN 'MS BOTNET Cyberhunter/Anonymous reclamo un DDoS contra radiomiraflores.net.ve el 11 de agosto de 2024. No se encontro declaracion del medio, reporte tecnico ni validacion independiente de indisponibilidad.'
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'Anonymous/MS BOTNET Cyberhunter reclamo un ataque DDoS contra el Ministerio del Poder Popular para Ciencia y Tecnologia. TecnetOne y fuentes de contexto nombran al ministerio dentro de la ola de sitios derribados, pero no se encontro declaracion tecnica del ministerio, duracion precisa, datos comprometidos ni impacto operacional sostenido.'
		ELSE description
	END,
	updated_at = now()
WHERE id IN (
	'NPFXT8BQ0WR3DUuM1OCRE',
	'Sugs0S-Q1gVLJoEtpjfEe',
	'-zL0pKRok8SlnFkptbC-b',
	'rjZaBwk1sNtvHcP8tVOnj',
	'W_gWAMWabOfv-7BwPFR0b',
	'4XKtXAr3gHUFGizbrZLXs',
	'kH91YDjCyblj_StzsLj3b',
	'-ub4ZgOgjFNhM4rcTwNmS'
);

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'service_disruption_claim'
		ELSE 'distributed_denial_of_service'
	END,
	confidence_level = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'medium'::confidence_level
		ELSE 'low'::confidence_level
	END,
	rationale = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'El ministerio es nombrado en una fuente de seguridad sobre la ola #OpVenezuela, pero el impacto tecnico sigue sin confirmacion primaria.'
		ELSE 'El soporte target-specific es un reclamo de actor; no se encontro declaracion de victima, telemetria o reporte independiente que confirme outage.'
	END,
	source_id = CASE incident_id
		WHEN 'NPFXT8BQ0WR3DUuM1OCRE' THEN 'EpYNMW6hN5c62NRnqO9t_'
		WHEN 'Sugs0S-Q1gVLJoEtpjfEe' THEN '1BeR8-KvkjKrZPpKH6G6v'
		WHEN '-zL0pKRok8SlnFkptbC-b' THEN 'N3293tY7ecoxpFgcfIiTO'
		WHEN 'rjZaBwk1sNtvHcP8tVOnj' THEN 'b3Qtn1sYNvjFCJfmGqBLN'
		WHEN 'W_gWAMWabOfv-7BwPFR0b' THEN 'DTVhLSrkRcB7dh8ciRmVv'
		WHEN '4XKtXAr3gHUFGizbrZLXs' THEN 'pEj6WzpFYn3WQI89MYNo_'
		WHEN 'kH91YDjCyblj_StzsLj3b' THEN 'B3YsQW5OTTs1K119XwnbI'
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'MEMne1Av3G-GIKqu8JzR0'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'NPFXT8BQ0WR3DUuM1OCRE',
	'Sugs0S-Q1gVLJoEtpjfEe',
	'-zL0pKRok8SlnFkptbC-b',
	'rjZaBwk1sNtvHcP8tVOnj',
	'W_gWAMWabOfv-7BwPFR0b',
	'4XKtXAr3gHUFGizbrZLXs',
	'kH91YDjCyblj_StzsLj3b',
	'-ub4ZgOgjFNhM4rcTwNmS'
)
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'DDoS/service-disruption claim within #OpVenezuela; no detailed telemetry was published.'
		ELSE 'Claimed DDoS/TangoDown activity; no independent target-specific telemetry found.'
	END,
	confidence_level = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'medium'::confidence_level
		ELSE 'low'::confidence_level
	END,
	source_id = CASE incident_id
		WHEN 'NPFXT8BQ0WR3DUuM1OCRE' THEN 'EpYNMW6hN5c62NRnqO9t_'
		WHEN 'Sugs0S-Q1gVLJoEtpjfEe' THEN '1BeR8-KvkjKrZPpKH6G6v'
		WHEN '-zL0pKRok8SlnFkptbC-b' THEN 'N3293tY7ecoxpFgcfIiTO'
		WHEN 'rjZaBwk1sNtvHcP8tVOnj' THEN 'b3Qtn1sYNvjFCJfmGqBLN'
		WHEN 'W_gWAMWabOfv-7BwPFR0b' THEN 'DTVhLSrkRcB7dh8ciRmVv'
		WHEN '4XKtXAr3gHUFGizbrZLXs' THEN 'pEj6WzpFYn3WQI89MYNo_'
		WHEN 'kH91YDjCyblj_StzsLj3b' THEN 'B3YsQW5OTTs1K119XwnbI'
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'MEMne1Av3G-GIKqu8JzR0'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'NPFXT8BQ0WR3DUuM1OCRE',
	'Sugs0S-Q1gVLJoEtpjfEe',
	'-zL0pKRok8SlnFkptbC-b',
	'rjZaBwk1sNtvHcP8tVOnj',
	'W_gWAMWabOfv-7BwPFR0b',
	'4XKtXAr3gHUFGizbrZLXs',
	'kH91YDjCyblj_StzsLj3b',
	'-ub4ZgOgjFNhM4rcTwNmS'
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
	systems_impacted = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN true
		ELSE NULL
	END,
	availability_impacted = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN true
		ELSE NULL
	END,
	service_disrupted = false,
	service_availability_impacted = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN true
		ELSE NULL
	END,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	affected_system_types = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN '["public_website_or_platform"]'::jsonb
		ELSE '["public_website"]'::jsonb
	END,
	impact_description = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'Mincyt fue nombrado en una fuente de seguridad como parte de sitios gubernamentales derribados durante #OpVenezuela. No se confirmo duracion, alcance tecnico, perdida de datos ni impacto operacional sostenido.'
		WHEN 'NPFXT8BQ0WR3DUuM1OCRE' THEN 'El reclamo contra Ultimas Noticias permanece actor-only; no hay evidencia independiente de outage ni datos comprometidos.'
		WHEN 'Sugs0S-Q1gVLJoEtpjfEe' THEN 'El reclamo contra C.V.G. Bauxilum permanece actor-only; no hay evidencia independiente de outage, afectacion minera/industrial ni datos comprometidos.'
		WHEN '-zL0pKRok8SlnFkptbC-b' THEN 'El reclamo contra CENDITEL permanece actor-only; no hay evidencia independiente de outage ni datos comprometidos.'
		WHEN 'rjZaBwk1sNtvHcP8tVOnj' THEN 'El reclamo contra Mas Que Seguridad permanece actor-only; no hay evidencia independiente de outage ni datos comprometidos.'
		WHEN 'W_gWAMWabOfv-7BwPFR0b' THEN 'El reclamo contra el Ministerio de Industrias permanece actor-only; no hay evidencia independiente de outage ni datos comprometidos.'
		WHEN '4XKtXAr3gHUFGizbrZLXs' THEN 'El reclamo contra MINHVI permanece actor-only; no hay evidencia independiente de outage ni datos comprometidos.'
		WHEN 'kH91YDjCyblj_StzsLj3b' THEN 'El reclamo contra Radio Miraflores permanece actor-only; no hay evidencia independiente de outage ni datos comprometidos.'
		ELSE impact_description
	END,
	updated_at = now()
WHERE incident_id IN (
	'NPFXT8BQ0WR3DUuM1OCRE',
	'Sugs0S-Q1gVLJoEtpjfEe',
	'-zL0pKRok8SlnFkptbC-b',
	'rjZaBwk1sNtvHcP8tVOnj',
	'W_gWAMWabOfv-7BwPFR0b',
	'4XKtXAr3gHUFGizbrZLXs',
	'kH91YDjCyblj_StzsLj3b',
	'-ub4ZgOgjFNhM4rcTwNmS'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'medium'::incident_severity_level
		WHEN 'Sugs0S-Q1gVLJoEtpjfEe' THEN 'medium'::incident_severity_level
		WHEN 'W_gWAMWabOfv-7BwPFR0b' THEN 'medium'::incident_severity_level
		WHEN '4XKtXAr3gHUFGizbrZLXs' THEN 'medium'::incident_severity_level
		ELSE 'low'::incident_severity_level
	END,
	functional_impact = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'degraded_non_critical'::functional_impact
		ELSE 'unknown'::functional_impact
	END,
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'potential'::critical_service_impact
		WHEN 'W_gWAMWabOfv-7BwPFR0b' THEN 'potential'::critical_service_impact
		WHEN '4XKtXAr3gHUFGizbrZLXs' THEN 'potential'::critical_service_impact
		ELSE 'none'::critical_service_impact
	END,
	public_confidence_impact = 'limited',
	confidence_level = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'medium'::confidence_level
		ELSE 'low'::confidence_level
	END,
	rationale = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'Target appears in a named campaign source, but operational impact and duration are not independently established.'
		ELSE 'Actor-only or campaign-context claim with no independent target-specific outage validation.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'NPFXT8BQ0WR3DUuM1OCRE',
	'Sugs0S-Q1gVLJoEtpjfEe',
	'-zL0pKRok8SlnFkptbC-b',
	'rjZaBwk1sNtvHcP8tVOnj',
	'W_gWAMWabOfv-7BwPFR0b',
	'4XKtXAr3gHUFGizbrZLXs',
	'kH91YDjCyblj_StzsLj3b',
	'-ub4ZgOgjFNhM4rcTwNmS'
);

UPDATE incident_attackers
SET
	attribution_confidence = CASE incident_id
		WHEN '-ub4ZgOgjFNhM4rcTwNmS' THEN 'medium'::confidence_level
		ELSE 'low'::confidence_level
	END,
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id IN (
	'NPFXT8BQ0WR3DUuM1OCRE',
	'Sugs0S-Q1gVLJoEtpjfEe',
	'-zL0pKRok8SlnFkptbC-b',
	'rjZaBwk1sNtvHcP8tVOnj',
	'W_gWAMWabOfv-7BwPFR0b',
	'4XKtXAr3gHUFGizbrZLXs',
	'kH91YDjCyblj_StzsLj3b',
	'-ub4ZgOgjFNhM4rcTwNmS'
);

-- Metro de Caracas: multiple public reports cite the transport minister's
-- statement and describe restored card top-up/service functions.
UPDATE incidents
SET
	verification_status = 'verified',
	title = 'Ministerio de Transporte denuncia ciberataque contra el sistema Metro de Caracas',
	description = 'El 11 de agosto de 2024, el ministro de Transporte Ramon Velasquez Araguayan denuncio un ciberataque atribuido a Anonymous contra el sistema Metro de Caracas y la pagina de Conviasa. Medios nacionales e internacionales reportaron que la recarga de tarjetas del Metro ya habia sido restablecida, lo que respalda impacto en un servicio digital de transporte. No hay evidencia publica de filtracion de datos.',
	updated_at = now()
WHERE id = 'Nu_y5Vb7UuC8pJM4cDnCe';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'service_disruption_claim',
	confidence_level = 'high',
	rationale = 'La denuncia del ministro de Transporte y la cobertura de varios medios respaldan afectacion a servicios digitales del Metro; no se publico vector tecnico detallado.',
	source_id = 'T6WUUKY4b4isO-OkQHYk-',
	updated_at = now()
WHERE incident_id = 'Nu_y5Vb7UuC8pJM4cDnCe'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'La denuncia publica habla de hackeo/ciberataque al sistema Metro; el vector tecnico no fue publicado.',
	confidence_level = 'unknown',
	source_id = 'T6WUUKY4b4isO-OkQHYk-',
	updated_at = now()
WHERE incident_id = 'Nu_y5Vb7UuC8pJM4cDnCe'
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
	affected_system_types = '["transport_payment_or_card_topup_system", "public_transport_digital_service"]'::jsonb,
	impact_description = 'Reportes citan al ministro de Transporte denunciando el ciberataque contra el sistema Metro y senalan que la recarga de tarjetas fue restablecida. El impacto confirmado se limita a servicios digitales de transporte; no se confirmo filtracion de datos ni dano permanente.',
	updated_at = now()
WHERE incident_id = 'Nu_y5Vb7UuC8pJM4cDnCe';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'degraded_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'multiple_users',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Afecto un servicio digital asociado a transporte publico masivo; el servicio fue reportado como restablecido y no hay datos comprometidos confirmados.',
	updated_at = now()
WHERE incident_id = 'Nu_y5Vb7UuC8pJM4cDnCe';

UPDATE incident_attackers
SET
	claim_source_id = 'T6WUUKY4b4isO-OkQHYk-',
	attribution_confidence = 'medium',
	attribution_basis = 'victim_statement',
	updated_at = now()
WHERE incident_id = 'Nu_y5Vb7UuC8pJM4cDnCe';

COMMIT;
