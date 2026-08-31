\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = '2eCgRljE7emYUP6n_Jzim') <> 1 THEN
		RAISE EXCEPTION 'batch-027 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = '2eCgRljE7emYUP6n_Jzim') <> 3 THEN
		RAISE EXCEPTION 'batch-027 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = '2eCgRljE7emYUP6n_Jzim') <> 4 THEN
		RAISE EXCEPTION 'batch-027 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'2eCgRljE7emYUP6n_Jzim', '604874ad-e4c1-4f3e-8957-f33c358cb4e3',
		'DOsmnJriP3jHAKHN7N2s2', 'NhtKEVD7fTK-g3QyrftoR',
		'OOsR40JOKpSEOgn7RzSbv', 'W7RElNw6vEh1mRDyTw6eD',
		'B0rBxZub1E08NyY0KZQ40', 'H2hx0b0ZSZ59ycmnKmUBT',
		'TMZR5jczOgV_qBHqyLgF4'
	)) <> 29 THEN
		RAISE EXCEPTION 'batch-027 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Hackers develan información gubernamental y aseguran haber anulado afiliaciones al Carnet de la Patria',
	published_at = DATE '2017-05-06',
	published_at_raw = 'Fecha visible: 6 de mayo de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: el propietario Luna renderizó e inspeccionó el cuerpo completo en T3; la raíz obtuvo una respuesta vacía/timeout en Chromium y contrastó cada afirmación con la investigación de Reuters',
	source_category = 'media_report', evidence_purpose = 'primary',
	confidence_level = 'medium', language = 'es',
	supported_claims = '["La Patilla informó que cuentas asociadas con TeamHDP/#LaListaJustin reclamaron acceso al sistema del Carnet de la Patria", "la nota reprodujo alegaciones de modificación o anulación de afiliaciones", "describió capturas publicadas con campos de datos personales de usuarios y funcionarios", "repitió las cifras reclamadas de más de 450 PDF y más de mil páginas de conversaciones"]'::jsonb,
	traceability = '["Cobertura contemporánea basada en las declaraciones y publicaciones del actor", "Los cinco estados X incrustados ya no muestran el contenido", "Reuters corroboró posteriormente detalles mediante fuentes distintas", "No se conservaron ni redistribuyeron artefactos con datos personales"]'::jsonb,
	uncertainty_explanation = 'Demuestra que la reclamación y las capturas se publicaron, pero no prueba por sí sola el método, la procedencia o autenticidad de cada imagen, la alteración de registros, las cantidades reclamadas o el alcance.',
	relevance_explanation = 'Fuente contemporánea más detallada para la reclamación pública del 6 de mayo de 2017.',
	updated_at = transaction_timestamp()
WHERE id = 'H2hx0b0ZSZ59ycmnKmUBT';

UPDATE incident_evidence_sources
SET title = 'Hackean portal web del Carnet de la Patria y revelan información de funcionarios públicos',
	published_at = DATE '2017-05-06',
	published_at_raw = 'Fecha visible: 6 de mayo de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: el propietario Luna renderizó e inspeccionó el cuerpo completo en T3; la raíz recibió la interposición de Cloudflare en Chromium',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium', language = 'es',
	supported_claims = '["El Cooperante informó el mismo día la reclamación de acceso y la publicación de datos de funcionarios", "repitió la alegación de anulación de afiliaciones"]'::jsonb,
	traceability = '["Cobertura contemporánea que depende parcialmente de La Patilla y de los mismos estados incrustados", "No constituye confirmación técnica independiente", "Los estados X exactos ya no muestran su contenido"]'::jsonb,
	uncertainty_explanation = 'Corrobora la existencia y circulación contemporánea de la reclamación, no el acceso, la alteración, el alcance ni la autenticidad de los datos.',
	relevance_explanation = 'Segunda cobertura contemporánea; su dependencia de la misma cadena de publicaciones limita la independencia.',
	updated_at = transaction_timestamp()
WHERE id = 'TMZR5jczOgV_qBHqyLgF4';

UPDATE incident_evidence_sources
SET title = 'TeamHDP y el Pingüino, los hackers venezolanos que robaron información sensible del PSOE',
	published_at = DATE '2023-11-19',
	published_at_raw = 'Fecha visible: 19 de noviembre de 2023; autor: Rafa Martí',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: propietario y raíz inspeccionaron la página; la raíz verificó el pasaje retrospectivo sobre el Carnet de la Patria',
	source_category = 'media_report', evidence_purpose = 'attribution',
	confidence_level = 'medium', language = 'es',
	supported_claims = '["perfil retrospectivo de TeamHDP y su identidad declarada como colectivo de hacktivistas venezolanos", "menciona retrospectivamente el hackeo de la base del Carnet de la Patria"]'::jsonb,
	traceability = '["Entrevista/perfil publicado seis años después", "Útil para contexto del grupo, no para probar el episodio, método, alcance o autenticidad de datos de 2017"]'::jsonb,
	uncertainty_explanation = 'La mención retrospectiva no es una confirmación independiente del evento ni de sus detalles técnicos.',
	relevance_explanation = 'Se conserva para atribución reclamada y contexto histórico del grupo.',
	updated_at = transaction_timestamp()
WHERE id = 'B0rBxZub1E08NyY0KZQ40';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES (
	'audit-src-carnet-reuters-2018',
	'2eCgRljE7emYUP6n_Jzim', 5,
	'https://www.larepublica.co/globoeconomia/como-la-empresa-china-zte-ayudo-a-venezuela-a-construir-un-mecanismo-de-control-social-2793359',
	'Cómo la empresa china ZTE ayudó a Venezuela a construir un mecanismo de control social',
	'Reuters, reproducido por La República', DATE '2018-11-14',
	'Fecha y firma visibles en la reproducción: 14 de noviembre de 2018; Reuters',
	transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz inspeccionaron el artículo; la raíz verificó el pasaje sobre TeamHDP, la confirmación atribuida a un administrador de CANTV y la evaluación de las capturas por personas familiarizadas con la base',
	'media_report', 'corroborating', 'high',
	'["Reuters informó que TeamHDP irrumpió en la base del Carnet de la Patria en mayo de 2017", "un administrador de CANTV que luego ayudó a migrar la base confirmó a Reuters detalles de la violación", "Reuters recibió capturas con teléfonos, correos, domicilios, participación política y otros campos", "personas familiarizadas con la base dijeron que las capturas parecían auténticas", "Reuters informó que el actor dijo haber eliminado cuentas de funcionarios"]'::jsonb,
	'["Investigación de Reuters basada en entrevistas con el actor, un administrador no identificado de CANTV y personas familiarizadas con la base", "Reproducción íntegra por La República", "No publica registros, indicadores, hashes, peritaje o una declaración oficial", "La corroboración anónima no permite autenticar individualmente cada captura ni cuantificar el alcance"]'::jsonb,
	'Es la corroboración independiente más fuerte, pero no permite establecer el vector, autenticar cada artefacto, confirmar las cantidades reclamadas o convertir la identidad reclamada del actor en atribución técnica.',
	'Corrobora de forma independiente la existencia de una violación y la plausibilidad de capturas, con límites explícitos sobre técnica, alcance e integridad.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'TeamHDP/#LaListaJustin reclama acceso al sistema del Carnet de la Patria y divulgación de datos (6 de mayo de 2017)',
	description = 'El 6 de mayo de 2017, La Patilla y El Cooperante informaron que cuentas asociadas con TeamHDP/#LaListaJustin afirmaban haber accedido al sistema del Carnet de la Patria, modificado registros y publicado capturas de fichas de usuarios y funcionarios. Las notas describieron campos como identidad, teléfonos, correos, cuentas sociales, domicilios y participación política, y repitieron la alegación de que se anularon afiliaciones. Reuters informó en 2018 que un administrador de CANTV confirmó detalles de la violación y que personas familiarizadas con la base consideraron plausibles capturas compartidas con Reuters. No se publicaron registros técnicos ni una confirmación oficial. El método, la autenticidad y procedencia de cada captura, el alcance, la modificación de la base, la cantidad de afectados, la recuperación y las cifras alegadas de más de 450 PDF y mil páginas no están verificados. TeamHDP se conserva como actor reclamante, no como atribución técnica confirmada.',
	updated_at = transaction_timestamp()
WHERE id = '2eCgRljE7emYUP6n_Jzim';

UPDATE incident_date_summaries
SET probable_start_date = NULL,
	publicly_reported_at = DATE '2017-05-06',
	attacker_claimed_at = DATE '2017-05-06',
	official_statement_date = NULL,
	primary_timeline_date = DATE '2017-05-06',
	best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = '2eCgRljE7emYUP6n_Jzim';

UPDATE incident_classifications
SET category = 'information_content_security',
	subcategory = 'leak_of_confidential_information',
	confidence_level = 'medium',
	rationale = 'La publicación contemporánea de capturas y la investigación de Reuters sustentan una divulgación reportada de información personal; la procedencia de cada captura, el universo expuesto y la exfiltración no fueron autenticados forensemente.',
	source_id = 'audit-src-carnet-reuters-2018',
	updated_at = transaction_timestamp()
WHERE id = 'e69c62ea-c7c1-40a1-b977-14f5d7ff59b6';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'Las fuentes no publican el vector de acceso inicial; no puede determinarse si se usaron credenciales, explotación del portal u otra vía.',
	confidence_level = 'unknown', source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = '604874ad-e4c1-4f3e-8957-f33c358cb4e3';

UPDATE incident_impacts
SET exfiltration_claimed = true, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = true, contains_credentials = NULL,
	affected_system_types = '["sistema y base de datos del Carnet de la Patria"]'::jsonb,
	exposed_data_types = '["identidad", "teléfonos", "correos electrónicos", "cuentas sociales", "domicilios", "participación política y otros campos de perfil"]'::jsonb,
	exposed_file_types = '[]'::jsonb, exposed_record_count = NULL,
	affected_person_count = NULL,
	impact_description = 'Las fuentes contemporáneas observaron o reprodujeron capturas atribuidas a TeamHDP con campos personales; Reuters recibió capturas y reportó que personas familiarizadas con la base las consideraron plausibles. El actor afirmó haber accedido y modificado registros. No se autenticó públicamente cada captura, el universo afectado, la exfiltración, la alteración de cuentas ni las cantidades de archivos reclamadas.',
	service_disrupted = false, estimated_downtime_hours = NULL,
	confidentiality_impacted = true, integrity_impacted = NULL,
	availability_impacted = NULL, data_impacted = true,
	people_impacted = true, systems_impacted = true,
	money_impacted = NULL, service_availability_impacted = NULL,
	updated_at = transaction_timestamp()
WHERE incident_id = '2eCgRljE7emYUP6n_Jzim';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'none',
	information_impact = 'sensitive_personal_data', recoverability = 'unknown',
	affected_scope = 'multiple_users', critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	rationale = 'Se publicaron capturas atribuidas al sistema con campos personales y Reuters obtuvo corroboración anónima sobre la violación y plausibilidad de las imágenes. No hay alcance cuantificado, autenticación forense de cada artefacto, impacto funcional demostrado o confirmación pública del vector y la modificación alegada.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = '2eCgRljE7emYUP6n_Jzim';

UPDATE incident_chronology_events
SET sequence = sequence + 100
WHERE incident_id = '2eCgRljE7emYUP6n_Jzim';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2017-05-06',
	event_date_raw = 'Fecha de los reportes contemporáneos y de los cinco estados X incrustados; el inicio real no fue establecido',
	event_type = 'claim',
	description = 'Cuentas asociadas con TeamHDP/#LaListaJustin afirmaron haber accedido al sistema del Carnet de la Patria y modificado o anulado registros; no publicaron telemetría o un peritaje verificable.',
	updated_at = transaction_timestamp()
WHERE id = 'W7RElNw6vEh1mRDyTw6eD';

UPDATE incident_chronology_events
SET sequence = 2, occurred_at = DATE '2017-05-06',
	event_date_raw = 'La Patilla y El Cooperante describen capturas publicadas el 6 de mayo de 2017',
	event_type = 'publication',
	description = 'Las cuentas reclamantes publicaron capturas que mostraban campos personales de usuarios y funcionarios; las fuentes no permiten autenticar individualmente su procedencia ni medir el alcance.',
	updated_at = transaction_timestamp()
WHERE id = 'NhtKEVD7fTK-g3QyrftoR';

UPDATE incident_chronology_events
SET sequence = 3, occurred_at = DATE '2017-05-06',
	event_date_raw = 'Fechas visibles en las dos coberturas contemporáneas almacenadas',
	event_type = 'disclosure',
	description = 'La Patilla y El Cooperante informaron la reclamación y las capturas; El Cooperante dependió parcialmente de La Patilla y de las mismas publicaciones del actor.',
	updated_at = transaction_timestamp()
WHERE id = 'OOsR40JOKpSEOgn7RzSbv';

UPDATE incident_chronology_events
SET sequence = 4, occurred_at = DATE '2018-11-14',
	event_date_raw = 'Fecha visible y firma Reuters en la reproducción de La República',
	event_type = 'publication',
	description = 'Reuters publicó que un administrador de CANTV confirmó detalles de la violación y que personas familiarizadas con la base consideraron plausibles capturas compartidas por TeamHDP; no publicó evidencia forense ni una declaración oficial.',
	updated_at = transaction_timestamp()
WHERE id = 'DOsmnJriP3jHAKHN7N2s2';

UPDATE incident_attackers
SET incident_role = 'claimed_actor', attribution_confidence = 'medium',
	attribution_basis = 'actor_claim', claim_source_id = 'H2hx0b0ZSZ59ycmnKmUBT',
	observed_summary = 'Las cuentas asociadas con TeamHDP/#LaListaJustin reclamaron el acceso y la publicación de capturas. Reuters entrevistó al actor y obtuvo corroboración anónima de CANTV, pero no publicó una atribución técnica que vincule de forma independiente la operación con una identidad determinada.',
	updated_at = transaction_timestamp()
WHERE incident_id = '2eCgRljE7emYUP6n_Jzim';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://www.larepublica.co/globoeconomia/como-la-empresa-china-zte-ayudo-a-venezuela-a-construir-un-mecanismo-de-control-social-2793359',
	missing_evidence_items = '["vector y método técnico", "registros, indicadores, hashes o peritaje", "declaración oficial de la víctima o autoridad", "autenticación y procedencia de cada captura", "alcance y número de personas afectadas", "confirmación pública de exfiltración y modificación de registros", "verificación de las cifras de 450 PDF y mil páginas", "estado de recuperación o remediación"]'::jsonb,
	conflicting_evidence_items = '["los reportes contemporáneos presentan acceso y modificación como afirmaciones del actor; Reuters aporta corroboración anónima, pero no evidencia técnica pública", "los cinco estados X exactos incrustados devuelven Not found o cuenta suspendida y no permiten recuperar su texto, cuenta o fecha visibles", "El Cooperante depende parcialmente de La Patilla y de las mismas publicaciones, por lo que no es corroboración técnica independiente"]'::jsonb,
	analyst_notes = '["Las tres fuentes almacenadas y la investigación de Reuters añadida fueron revisadas individualmente.", "El propietario Luna renderizó los cuerpos de La Patilla y El Cooperante; la raíz documentó su propia limitación de acceso y contrastó las afirmaciones con Reuters.", "Propietario y raíz inspeccionaron El Español como contexto retrospectivo.", "La raíz inspeccionó la reproducción de Reuters y verificó la confirmación atribuida a un administrador de CANTV y la evaluación de plausibilidad de las capturas.", "Propietario y raíz abrieron en navegador renderizado los estados 860655151337615360, 860688883704528904, 860703107344236545, 860742646393966592 y 860884685559394304; ninguno mostró el contenido histórico.", "No se añadieron los estados X como evidencia porque no fue posible inspeccionar su contenido actual.", "No se descargaron, conservaron ni redistribuyeron datos personales alegadamente filtrados.", "No existe un duplicado de este evento entre los 360 incidentes; el registro de Sistema Patria de 2023 es un episodio distinto."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_033_carnet_patria_teamhdp',
	updated_at = transaction_timestamp()
WHERE incident_id = '2eCgRljE7emYUP6n_Jzim';

DELETE FROM record_translations
WHERE record_id IN (
	'2eCgRljE7emYUP6n_Jzim', '604874ad-e4c1-4f3e-8957-f33c358cb4e3',
	'DOsmnJriP3jHAKHN7N2s2', 'NhtKEVD7fTK-g3QyrftoR',
	'OOsR40JOKpSEOgn7RzSbv', 'W7RElNw6vEh1mRDyTw6eD',
	'B0rBxZub1E08NyY0KZQ40', 'H2hx0b0ZSZ59ycmnKmUBT',
	'TMZR5jczOgV_qBHqyLgF4'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-027 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='2eCgRljE7emYUP6n_Jzim') <> 4 THEN RAISE EXCEPTION 'batch-027 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='2eCgRljE7emYUP6n_Jzim') <> 4 THEN RAISE EXCEPTION 'batch-027 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'2eCgRljE7emYUP6n_Jzim', '604874ad-e4c1-4f3e-8957-f33c358cb4e3',
		'DOsmnJriP3jHAKHN7N2s2', 'NhtKEVD7fTK-g3QyrftoR',
		'OOsR40JOKpSEOgn7RzSbv', 'W7RElNw6vEh1mRDyTw6eD',
		'B0rBxZub1E08NyY0KZQ40', 'H2hx0b0ZSZ59ycmnKmUBT',
		'TMZR5jczOgV_qBHqyLgF4'
	)) <> 0 THEN RAISE EXCEPTION 'batch-027 stale translations remain'; END IF;
END $$;

COMMIT;
