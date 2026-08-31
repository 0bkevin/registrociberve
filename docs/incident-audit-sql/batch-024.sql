\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'correo-caroni-webattack-2017-03-10') <> 1 THEN
		RAISE EXCEPTION 'batch-024 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'correo-caroni-webattack-2017-03-10') <> 2 THEN
		RAISE EXCEPTION 'batch-024 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'correo-caroni-webattack-2017-03-10') <> 1 THEN
		RAISE EXCEPTION 'batch-024 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE id IN (
		'_2Djs1feYSkanwODjGoS1', 'BSdH3pFhBUhdg553L15ot', '94iWPrafyj8bsFy83RoST',
		'BRUPxnGsEFmtJCYPc_Rf9', 'towjAF3WnFf5RETlfwuaD', '8sP8coRnszswo5_QoqyqS',
		'iNuZNYQt729aWbCuT45Dr', 'mvFHBrrKi6SdZdc8eiPZw', 'fo5Dg_ON3gLII7MtnOkyf',
		'el9YKj1G4AQP_nlzZ-Nx-', 'vYwNR4DpqZ-AFfBQze0lc', 'VrVCY3T-QLxFdEjMPAQ4n',
		'demdU6-90iXNYlf6PDWIs', 'Yt-oudY7nkbDa2R1OKeC5', 'aUAvnqMrljaPHABRLroMp',
		'qm7hawmS88ZDOqsA4YoZv', 'OW_HWdeHuQPew95E_2rc3', 'RAHDmWEuS7N_DrEFM2cJj',
		'kRPG0WAdn1e0UxwHQlMgm', 'a_oBbgHjSR8nY3EXv9NI9'
	)) <> 20 THEN
		RAISE EXCEPTION 'batch-024 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Correo del Caroní saca su portal web tras un nuevo ataque cibernético',
	published_at = DATE '2017-03-11',
	published_at_raw = 'Metadato datePublished: 2017-03-11T19:53:16Z',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página y pasajes target-specific renderizados e inspeccionados por la raíz',
	source_category = 'media_report', evidence_purpose = 'primary',
	confidence_level = 'high', language = 'es',
	supported_claims = '["el 10 de marzo los ataques reportados contra el servidor obligaron a sacar de línea el portal", "el 11 de marzo el sitio seguía fuera de línea", "Oscar Murillo dijo que se escaneaban los archivos antes de reactivar el sitio para evitar propagar daños"]'::jsonb,
	traceability = '["Reporte contemporáneo de Efecto Cocuyo", "Atribuye información a Oscar Murillo, jefe de redacción", "No identifica DDoS, exploit, operador ni acceso a datos"]'::jsonb,
	uncertainty_explanation = 'La fuente documenta declaraciones y disponibilidad, pero no publica logs, peritaje, vector, identidad del operador, evidencia de compromiso ni hora de restauración.',
	relevance_explanation = 'Fuente contemporánea primaria-adjunta para la declaración del editor y la continuidad de la indisponibilidad.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-correo-caroni-webattack-2017-03-10-1';

UPDATE incident_evidence_sources
SET title = 'Le tocó el turno al Correo del Caroní en los ataques cibernéticos',
	published_at = DATE '2017-03-11',
	published_at_raw = 'Fecha de publicación visible: 11 de marzo de 2017; el estado incrustado rotulado por la nota como 11 de marzo renderiza 10 de marzo en X',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: el propietario Luna renderizó la nota viva; la raíz recibió la interposición Cloudflare Attention Required y verificó sus estados exactos por separado',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'es',
	supported_claims = '["el portal seguía caído tras aproximadamente 17 horas", "Correo del Caroní dijo que permanecía fuera de línea para salvaguardar la información", "la publicación primaria esperaba regresar al día siguiente"]'::jsonb,
	traceability = '["Reporte contemporáneo de El Pitazo", "Reproduce estados exactos de @CorreodelCaroni", "La duración de 17 horas es una observación periodística mínima, no la duración total"]'::jsonb,
	uncertainty_explanation = 'No demuestra el método, el operador, acceso a datos ni la hora final de restauración. Una etiqueta de fecha de la nota discrepa del timestamp renderizado del estado 840365657032122369.',
	relevance_explanation = 'Corrobora la declaración directa de la víctima y un mínimo aproximado de 17 horas de indisponibilidad.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-correo-caroni-webattack-2017-03-10-2';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-correo-caroni-x-840276614407737344',
	'correo-caroni-webattack-2017-03-10', 3,
	'https://x.com/CorreodelCaroni/status/840276614407737344',
	'@CorreodelCaroni: el sitio web fue blanco de ataques cibernéticos y quedó fuera de línea',
	'Correo del Caroní (@CorreodelCaroni)', DATE '2017-03-10',
	'Estado exacto: 10 de marzo de 2017, 3:02 p. m. VET; el embed renderiza 7:02 p. m. UTC', transaction_timestamp(),
	'2026-08-31 UTC: el propietario Luna abrió el estado exacto en T3; la raíz obtuvo una interposición de autorización directa y renderizó el embed específico con cuenta, texto, fecha e ID',
	'social_media', 'primary', 'high',
	'["Correo del Caroní dijo que su sitio web fue blanco de ataques cibernéticos", "la organización dijo que los ataques la obligaban a permanecer fuera de línea durante esas horas"]'::jsonb,
	'["Estado exacto 840276614407737344", "Cuenta organizacional de la víctima", "Texto reproducido también por cobertura contemporánea"]'::jsonb,
	'Prueba la declaración pública de la víctima y la indisponibilidad, no el método, el operador, una intrusión o un impacto sobre datos.',
	'Declaración primaria más temprana encontrada que caracteriza las dificultades como ataques cibernéticos.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-correo-caroni-x-840350307318153216',
	'correo-caroni-webattack-2017-03-10', 4,
	'https://x.com/CorreodelCaroni/status/840350307318153216',
	'@CorreodelCaroni: el portal fue atacado y se mantuvo fuera de línea para salvaguardar información',
	'Correo del Caroní (@CorreodelCaroni)', DATE '2017-03-10',
	'Estado exacto: 10 de marzo de 2017, 7:55 p. m. VET; el embed renderiza 11:55 p. m. UTC', transaction_timestamp(),
	'2026-08-31 UTC: el propietario Luna abrió el estado exacto en T3; la raíz obtuvo una interposición de autorización directa y renderizó el embed específico con cuenta, texto, fecha e ID',
	'social_media', 'primary', 'high',
	'["la víctima dijo que su portal digital fue atacado", "dijo que permanecería fuera de línea para salvaguardar la información", "anunció que esperaba regresar al día siguiente"]'::jsonb,
	'["Estado exacto 840350307318153216", "Cuenta organizacional de la víctima", "Estado incrustado y citado por El Pitazo"]'::jsonb,
	'La referencia a salvaguardar información explica la decisión preventiva; no demuestra que información hubiese sido accedida, alterada o extraída ni confirma restauración al día siguiente.',
	'Declaración primaria para la retirada preventiva del portal.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-correo-caroni-x-840325104361971714',
	'correo-caroni-webattack-2017-03-10', 5,
	'https://x.com/ipysvenezuela/status/840325104361971714',
	'@ipysvenezuela: Correo del Caroní era blanco de un ataque y estaba fuera de línea',
	'IPYS Venezuela (@ipysvenezuela)', DATE '2017-03-10',
	'Estado exacto: 10 de marzo de 2017, 6:14 p. m. VET; el embed renderiza 10:14 p. m. UTC', transaction_timestamp(),
	'2026-08-31 UTC: el propietario Luna abrió el estado exacto en T3; la raíz obtuvo una interposición de autorización directa y renderizó el embed específico con cuenta, texto, fecha e ID',
	'social_media', 'corroborating', 'high',
	'["IPYS registró contemporáneamente que Correo del Caroní era blanco de un ataque cibernético", "registró que el portal se encontraba fuera de línea"]'::jsonb,
	'["Estado exacto 840325104361971714", "Monitoreo contemporáneo de IPYS Venezuela", "Un estado posterior de IPYS reserva expresamente DDoS para El Pitazo y PROVEA, no lo demuestra para Correo"]'::jsonb,
	'Corrobora el reporte y la indisponibilidad, pero no ofrece telemetría ni confirma DDoS, intrusión, operador o daño a datos.',
	'Corroboración contemporánea independiente del medio afectado.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-correo-caroni-x-840329390814830594',
	'correo-caroni-webattack-2017-03-10', 6,
	'https://x.com/espaciopublico/status/840329390814830594',
	'@espaciopublico: el sitio de Correo del Caroní presentaba fallas luego de un hackeo reportado',
	'Espacio Público (@espaciopublico)', DATE '2017-03-10',
	'Estado exacto: 10 de marzo de 2017, 6:31 p. m. VET; el embed renderiza 10:31 p. m. UTC', transaction_timestamp(),
	'2026-08-31 UTC: el propietario Luna abrió el estado exacto en T3; la raíz obtuvo una interposición de autorización directa y renderizó el embed específico con cuenta, texto, fecha e ID',
	'social_media', 'corroborating', 'medium',
	'["Espacio Público observó fallas del sitio de Correo del Caroní", "registró el hecho como el tercer caso de un medio en tres días"]'::jsonb,
	'["Estado exacto 840329390814830594", "Monitoreo contemporáneo de libertad de expresión", "La palabra hackeo es caracterización del monitor, no evidencia forense"]'::jsonb,
	'No demuestra acceso no autorizado, técnica, identidad del operador ni daño a información.',
	'Corrobora contemporáneamente las fallas y el contexto de campaña.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-correo-caroni-webattack-2017-03-10-7',
	'correo-caroni-webattack-2017-03-10', 7,
	'https://www.elimpulso.com/2017/03/11/ataques-ciberneticos-12-paginas-web-venezolanas/',
	'Ataques cibernéticos contra 12 páginas web venezolanas',
	'El Impulso', DATE '2017-03-11',
	'Metadato datePublished: 2017-03-11T14:00:19Z', transaction_timestamp(),
	'2026-08-31 UTC: artículo renderizado y pasajes target-specific inspeccionados por la raíz',
	'media_report', 'context', 'medium',
	'["incluye a Correo del Caroní entre tres medios que salieron de la red durante varias horas", "Carlos Correa explicó que cada denuncia debía verificarse primero con el titular", "el entrevistado confirmó un aumento general de casos de denegación de servicio y señaló específicamente a El Pitazo como ataque masivo"]'::jsonb,
	'["Reporte contemporáneo con entrevista a Espacio Público", "Contexto de campaña", "No asigna técnicamente DDoS al caso de Correo del Caroní"]'::jsonb,
	'El pasaje sobre denegación de servicio es agregado y el ejemplo técnico individual es El Pitazo. No demuestra el mecanismo target-specific de Correo del Caroní.',
	'Contexto independiente que exige no generalizar la técnica de otros objetivos a este incidente.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Correo del Caroní reportó un ataque cibernético contra su portal y lo mantuvo fuera de línea',
	description = 'El 10 de marzo de 2017, Correo del Caroní informó desde @CorreodelCaroni que su portal web había sido blanco de ataques cibernéticos y que permanecería fuera de línea para salvaguardar la información. El Pitazo reportó que seguía caído tras aproximadamente 17 horas y Efecto Cocuyo registró que continuaba offline el 11 de marzo mientras el equipo escaneaba archivos. El método, el operador, la duración total y cualquier acceso, alteración o filtración de datos no fueron confirmados públicamente.',
	updated_at = transaction_timestamp()
WHERE id = 'correo-caroni-webattack-2017-03-10';

UPDATE incident_date_summaries
SET publicly_reported_at = DATE '2017-03-10',
	official_statement_date = DATE '2017-03-10',
	primary_timeline_date = DATE '2017-03-10',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'correo-caroni-webattack-2017-03-10';

UPDATE victims
SET name = 'Correo del Caroní', updated_at = transaction_timestamp()
WHERE id = 'victim-correo-del-caroni';

UPDATE incident_victims
SET name = 'Correo del Caroní', updated_at = transaction_timestamp()
WHERE incident_id = 'correo-caroni-webattack-2017-03-10'
	AND victim_id = 'victim-correo-del-caroni';

UPDATE incident_classifications
SET category = 'availability', subcategory = 'website_outage_or_take_down',
	confidence_level = 'high',
	rationale = 'La cuenta de la víctima dijo que el portal fue atacado y quedó fuera de línea; El Pitazo observó al menos aproximadamente 17 horas de indisponibilidad y Efecto Cocuyo confirmó que continuaba offline el 11 de marzo. El mecanismo y el operador no están confirmados.',
	source_id = 'audit-src-correo-caroni-x-840276614407737344',
	updated_at = transaction_timestamp()
WHERE id = '9b942ff1-1f59-43c0-9796-2e413c119e3b';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'El medio reportó ataques contra su portal y una retirada preventiva; no existe evidencia pública suficiente para determinar si fue DDoS, explotación, malware u otra técnica.',
	confidence_level = 'unknown', source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = '34a700d2-b65f-459e-8644-6837ad4a752e';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["sitio web de noticias", "servidor web"]'::jsonb,
	exposed_data_types = '[]'::jsonb, exposed_file_types = '[]'::jsonb,
	impact_description = 'El portal se mantuvo fuera de línea por al menos aproximadamente 17 horas según El Pitazo y seguía offline el 11 de marzo mientras se escaneaban archivos. La duración total se desconoce. No se informó exfiltración ni acceso a datos, pero tampoco existe evidencia forense suficiente para confirmar o descartar impacto de confidencialidad o integridad.',
	service_disrupted = true, estimated_downtime_hours = 17,
	confidentiality_impacted = NULL, integrity_impacted = NULL,
	availability_impacted = true, data_impacted = NULL,
	people_impacted = true, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'correo-caroni-webattack-2017-03-10';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'denial_non_critical',
	information_impact = 'unknown', recoverability = 'unknown',
	affected_scope = 'organization', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Indisponibilidad pública de un medio por al menos aproximadamente 17 horas, sin evidencia de interrupción crítica, pérdida financiera o exposición de datos. La duración total, el método y cualquier impacto sobre información permanecen desconocidos.',
	confidence_level = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'correo-caroni-webattack-2017-03-10';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2017-03-10',
	event_date_raw = 'Estado exacto 840193367648686080: 10 de marzo de 2017, 9:31 a. m. VET',
	event_type = 'discovery',
	description = '@CorreodelCaroni informó que presentaba dificultades técnicas con su sitio y trabajaba para solucionarlas; todavía no describió el hecho como ataque ni identificó el método.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-correo-caroni-webattack-2017-03-10-1';

INSERT INTO incident_chronology_events (
	id, incident_id, sequence, occurred_at, event_date_raw, event_type,
	description, created_at, updated_at
)
VALUES
(
	'audit-event-correo-caroni-webattack-2017-03-10-2',
	'correo-caroni-webattack-2017-03-10', 2, DATE '2017-03-10',
	'Estado exacto 840276614407737344: 10 de marzo de 2017, 3:02 p. m. VET',
	'claim',
	'Correo del Caroní informó que su sitio web había sido blanco de ataques cibernéticos que lo obligaban a permanecer fuera de línea durante esas horas.',
	transaction_timestamp(), transaction_timestamp()
),
(
	'audit-event-correo-caroni-webattack-2017-03-10-3',
	'correo-caroni-webattack-2017-03-10', 3, DATE '2017-03-10',
	'Estado exacto 840281180155060224: 10 de marzo de 2017, 3:20 p. m. VET',
	'disclosure',
	'El medio vinculó temporalmente su situación con ataques reportados contra El Pitazo y PROVEA e indicó que investigaba el origen; no atribuyó el hecho.',
	transaction_timestamp(), transaction_timestamp()
),
(
	'audit-event-correo-caroni-webattack-2017-03-10-4',
	'correo-caroni-webattack-2017-03-10', 4, DATE '2017-03-11',
	'El Pitazo y Efecto Cocuyo: 11 de marzo de 2017',
	'update',
	'El Pitazo reportó que el portal seguía caído tras aproximadamente 17 horas; Efecto Cocuyo informó que continuaba offline mientras se escaneaban archivos.',
	transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_attackers
SET incident_role = 'unknown', attribution_confidence = 'unknown',
	attribution_basis = NULL, claim_source_id = NULL,
	observed_summary = 'No se identificó públicamente al operador y no existen indicadores técnicos o un reclamo verificable de actor para este evento.',
	updated_at = transaction_timestamp()
WHERE incident_id = 'correo-caroni-webattack-2017-03-10';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://x.com/CorreodelCaroni/status/840276614407737344',
	missing_evidence_items = '["confirmación forense de la técnica y el vector", "actor o atribución confirmados", "hora exacta de restauración y duración total", "evidencia sobre acceso, alteración o filtración de datos"]'::jsonb,
	conflicting_evidence_items = '["el primer aviso de las 9:31 a. m. habló de dificultades técnicas; el estado de las 3:02 p. m. las caracterizó como ataques cibernéticos", "El Pitazo rotula como 11 de marzo una cita cuyo estado exacto 840365657032122369 renderiza 10 de marzo a las 8:56 p. m. VET", "fuentes de campaña describen DDoS contra otros objetivos, pero no publican evidencia técnica target-specific para Correo del Caroní"]'::jsonb,
	analyst_notes = '["Las dos filas almacenadas y cinco filas añadidas fueron revisadas individualmente.", "El propietario Luna abrió trece estados exactos o encontrados durante la investigación en el navegador T3 y documentó cuenta, texto y fecha; ninguno aporta telemetría o atribución.", "La raíz obtuvo una interposición de autorización en las páginas directas de X y renderizó los embeds específicos 840276614407737344, 840350307318153216, 840325104361971714 y 840329390814830594 con cuenta, texto, fecha e ID.", "La raíz renderizó Efecto Cocuyo y El Impulso; El Pitazo devolvió la interposición Cloudflare, mientras que el propietario lo había abierto y la raíz verificó por separado sus estados incrustados.", "Efecto Cocuyo y El Pitazo sostienen la retirada preventiva y al menos aproximadamente 17 horas; no sostienen DDoS, intrusión, operador o impacto sobre datos.", "No se obtuvo captura de archivo útil para las tres páginas durante la reinspección; la evidencia viva, los estados primarios y la corroboración cruzada se documentan por separado.", "No existe otro incidente de Correo del Caroní sobre este hecho; el registro de suplantación por WhatsApp de 2023 y los ataques de marzo de 2017 contra otras víctimas son eventos distintos."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_030_correo_caroni',
	updated_at = transaction_timestamp()
WHERE incident_id = 'correo-caroni-webattack-2017-03-10';

DELETE FROM record_translations
WHERE id IN (
	'_2Djs1feYSkanwODjGoS1', 'BSdH3pFhBUhdg553L15ot', '94iWPrafyj8bsFy83RoST',
	'BRUPxnGsEFmtJCYPc_Rf9', 'towjAF3WnFf5RETlfwuaD', '8sP8coRnszswo5_QoqyqS',
	'iNuZNYQt729aWbCuT45Dr', 'mvFHBrrKi6SdZdc8eiPZw', 'fo5Dg_ON3gLII7MtnOkyf',
	'el9YKj1G4AQP_nlzZ-Nx-', 'vYwNR4DpqZ-AFfBQze0lc', 'VrVCY3T-QLxFdEjMPAQ4n',
	'demdU6-90iXNYlf6PDWIs', 'Yt-oudY7nkbDa2R1OKeC5', 'aUAvnqMrljaPHABRLroMp',
	'qm7hawmS88ZDOqsA4YoZv', 'OW_HWdeHuQPew95E_2rc3', 'RAHDmWEuS7N_DrEFM2cJj',
	'kRPG0WAdn1e0UxwHQlMgm', 'a_oBbgHjSR8nY3EXv9NI9'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-024 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='correo-caroni-webattack-2017-03-10') <> 7 THEN RAISE EXCEPTION 'batch-024 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='correo-caroni-webattack-2017-03-10') <> 4 THEN RAISE EXCEPTION 'batch-024 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE id IN (
		'_2Djs1feYSkanwODjGoS1', 'BSdH3pFhBUhdg553L15ot', '94iWPrafyj8bsFy83RoST',
		'BRUPxnGsEFmtJCYPc_Rf9', 'towjAF3WnFf5RETlfwuaD', '8sP8coRnszswo5_QoqyqS',
		'iNuZNYQt729aWbCuT45Dr', 'mvFHBrrKi6SdZdc8eiPZw', 'fo5Dg_ON3gLII7MtnOkyf',
		'el9YKj1G4AQP_nlzZ-Nx-', 'vYwNR4DpqZ-AFfBQze0lc', 'VrVCY3T-QLxFdEjMPAQ4n',
		'demdU6-90iXNYlf6PDWIs', 'Yt-oudY7nkbDa2R1OKeC5', 'aUAvnqMrljaPHABRLroMp',
		'qm7hawmS88ZDOqsA4YoZv', 'OW_HWdeHuQPew95E_2rc3', 'RAHDmWEuS7N_DrEFM2cJj',
		'kRPG0WAdn1e0UxwHQlMgm', 'a_oBbgHjSR8nY3EXv9NI9'
	)) <> 0 THEN RAISE EXCEPTION 'batch-024 stale translations remain'; END IF;
END $$;

COMMIT;
