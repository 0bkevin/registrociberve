\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'mud-unidadvenezuela-defacement-2017-07-29') <> 1 THEN
		RAISE EXCEPTION 'batch-028 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'mud-unidadvenezuela-defacement-2017-07-29') <> 5 THEN
		RAISE EXCEPTION 'batch-028 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'mud-unidadvenezuela-defacement-2017-07-29') <> 3 THEN
		RAISE EXCEPTION 'batch-028 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'mud-unidadvenezuela-defacement-2017-07-29',
		'6524d815-e1f2-4d5a-b1f4-0492a776c118', 'bc61fb61-9b25-4326-95e6-f6fdadf65f07',
		'mud-unidadvenezuela-defacement-2017-07-29-event-1',
		'mud-unidadvenezuela-defacement-2017-07-29-event-2',
		'mud-unidadvenezuela-defacement-2017-07-29-event-3',
		'mud-unidadvenezuela-defacement-2017-07-29-source-1',
		'mud-unidadvenezuela-defacement-2017-07-29-source-2',
		'mud-unidadvenezuela-defacement-2017-07-29-source-3',
		'mud-unidadvenezuela-defacement-2017-07-29-source-4',
		'mud-unidadvenezuela-defacement-2017-07-29-source-5'
	)) <> 57 THEN
		RAISE EXCEPTION 'batch-028 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Venezuela: Freedom on the Net 2018',
	publisher_name = 'Freedom House',
	published_at = NULL,
	published_at_raw = 'Informe con periodo de cobertura 1 de junio de 2017–31 de mayo de 2018; la página no muestra una fecha exacta de publicación',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron la página completa',
	source_category = 'security_research', evidence_purpose = 'context',
	confidence_level = 'high', language = 'en',
	supported_claims = '["menciona que el sitio de la coalición opositora MUD estuvo entre los sitios atacados durante el periodo", "trata por separado la campaña de The Binary Guardians contra sitios gubernamentales"]'::jsonb,
	traceability = '["Informe anual de derechos digitales", "No identifica fecha exacta, mensaje de desfiguración, vector o autor del incidente de la MUD", "La referencia a The Binary Guardians aparece en un pasaje distinto y no atribuye este incidente al grupo"]'::jsonb,
	uncertainty_explanation = 'Aporta contexto independiente y relevancia venezolana, pero no prueba los detalles técnicos, la fecha exacta ni la autoría de esta desfiguración.',
	relevance_explanation = 'Confirma que la coalición opositora fue objetivo durante el periodo y ayuda a evitar una atribución errónea a The Binary Guardians.',
	updated_at = transaction_timestamp()
WHERE id = 'mud-unidadvenezuela-defacement-2017-07-29-source-1';

UPDATE incident_evidence_sources
SET title = '“Han hackeado la página web de la MUD”, denuncia Delsa Solórzano',
	publisher_name = 'Diario República',
	published_at = DATE '2017-07-29',
	published_at_raw = 'Fecha visible del artículo: 29 de julio de 2017; relata hechos y publicaciones de la noche del viernes 28',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron el artículo completo',
	source_category = 'media_report', evidence_purpose = 'primary',
	confidence_level = 'high', language = 'es',
	supported_claims = '["Delsa Solórzano denunció que unidadvenezuela.org había sido hackeada", "el portal mostró una imagen de Donald Trump y el mensaje político Fuera yanquis de Venezuela, no aceptamos injerencia, la Constituyente sí va", "el sitio pasó temporalmente a una página de mantenimiento"]'::jsonb,
	traceability = '["Cobertura contemporánea que reproduce publicaciones de Delsa Solórzano y Unidad Venezuela", "Los estados X exactos citados fueron recuperados y verificados por separado en navegador renderizado", "No ofrece telemetría, acceso al servidor ni identificación del atacante"]'::jsonb,
	uncertainty_explanation = 'Documenta la desfiguración visible y la indisponibilidad temporal, pero no permite determinar el método, el alcance interno o el autor.',
	relevance_explanation = 'Cobertura contemporánea detallada del primer evento de la MUD, ocurrido la noche del 28 de julio en Venezuela.',
	updated_at = transaction_timestamp()
WHERE id = 'mud-unidadvenezuela-defacement-2017-07-29-source-2';

UPDATE incident_evidence_sources
SET title = 'La MUD denuncia que su página web fue hackeada',
	publisher_name = '2001',
	published_at = DATE '2017-07-27',
	published_at_raw = 'La metadata visible indica jueves 27 de julio de 2017 a las 8:00 p. m.; el cuerpo dice viernes 28 y entra en conflicto con esa metadata',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron la página y preservaron la anomalía de fecha',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium', language = 'es',
	supported_claims = '["la MUD denunció en Twitter que su página había sido hackeada", "el texto identifica unidadvenezuela.org y sitúa la denuncia en la noche del viernes 28"]'::jsonb,
	traceability = '["Cobertura contemporánea basada en publicaciones de la víctima", "La metadata 27 de julio es incompatible con el viernes 28 descrito en el cuerpo y con las marcas UTC de los estados X"]'::jsonb,
	uncertainty_explanation = 'Corrobora la denuncia y el dominio, pero su fecha de metadata es anómala y no aporta evidencia técnica independiente.',
	relevance_explanation = 'Corroboración contemporánea de la denuncia pública de la MUD; se conserva explícitamente el conflicto de fecha.',
	updated_at = transaction_timestamp()
WHERE id = 'mud-unidadvenezuela-defacement-2017-07-29-source-3';

UPDATE incident_evidence_sources
SET title = 'Unidad Venezuela denuncia que su sitio web fue hackeado',
	publisher_name = 'La Prensa (Panamá)',
	published_at = DATE '2017-07-30',
	published_at_raw = 'Fecha visible: 30 de julio de 2017; autora: Getzalette Reyes',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: el propietario Luna inspeccionó el artículo completo en navegador T3; la raíz recibió un error del sitio y contrastó el contenido con el resto de las fuentes',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium', language = 'es',
	supported_claims = '["Unidad Venezuela denunció que unidadvenezuela.org fue hackeada", "la nota describe el mensaje La democracia no se hackea. Constituyente es fraude visible en el sitio"]'::jsonb,
	traceability = '["Cobertura contemporánea que cita a la víctima", "La fecha narrada de la noche del 29 entra en conflicto con las publicaciones directas del 28 de julio en hora venezolana", "No ofrece evidencia técnica o atribución"]'::jsonb,
	uncertainty_explanation = 'El mensaje descrito podría representar una variación posterior de la página; la cronología de la nota entra en conflicto con las publicaciones directas del 28.',
	relevance_explanation = 'Corrobora la desfiguración y conserva un segundo mensaje observado, con el conflicto cronológico documentado.',
	updated_at = transaction_timestamp()
WHERE id = 'mud-unidadvenezuela-defacement-2017-07-29-source-4';

UPDATE incident_evidence_sources
SET title = 'Libertad de expresión 2.0 vulnerada en Venezuela 2017',
	publisher_name = 'RedesAyuda',
	published_at = NULL,
	published_at_raw = 'Informe sobre 2017; el archivo se aloja bajo /2018/03/ y no muestra una fecha exacta de publicación',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron el PDF de 50 páginas y los pasajes de cronología y detalle',
	source_category = 'security_research', evidence_purpose = 'timeline',
	confidence_level = 'high', language = 'es',
	supported_claims = '["la cronología registra un hackeo de la página de la MUD el 28 de julio y otro el 6 de agosto de 2017", "el pasaje detallado del 28 de julio describe la imagen de Donald Trump, el mensaje contra la injerencia y la denuncia de Delsa Solórzano", "trata por separado la campaña de The Binary Guardians contra páginas gubernamentales"]'::jsonb,
	traceability = '["Informe retrospectivo de una organización venezolana de derechos digitales", "Reproduce una cronología y artefactos informativos, pero no proporciona acceso al servidor o análisis forense", "Distingue expresamente los dos eventos de la MUD"]'::jsonb,
	uncertainty_explanation = 'Es una fuente sólida para cronología y separación de eventos, no para establecer el vector técnico o una atribución.',
	relevance_explanation = 'Fuente retrospectiva más completa para fechar el primer evento el 28 de julio y diferenciarlo del nuevo hackeo del 6 de agosto.',
	updated_at = transaction_timestamp()
WHERE id = 'mud-unidadvenezuela-defacement-2017-07-29-source-5';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-mud-x-891102779468644352', 'mud-unidadvenezuela-defacement-2017-07-29', 6,
	'https://x.com/delsasolorzano/status/891102779468644352',
	'Delsa Solórzano denuncia el hackeo de la página de la Unidad', 'Delsa Solórzano (@delsasolorzano)', DATE '2017-07-28',
	'2017-07-29T01:07:13Z; 28 de julio de 2017, 21:07:13 VET', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz abrieron el estado exacto en navegador renderizado; cuenta, texto y datetime visibles',
	'social_media', 'primary', 'high',
	'["Ha sido hackeada la pagina web de la Unidad", "enlaza unidadvenezuela.org"]'::jsonb,
	'["Publicación directa y contemporánea de una dirigente de la organización afectada", "El estado sigue visible mediante el reproductor oficial de X"]'::jsonb,
	'Prueba la denuncia pública y el dominio, no el método, el alcance interno ni el autor.',
	'Primera publicación directa localizada, en la noche venezolana del 28 de julio.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-mud-x-891103363382865920', 'mud-unidadvenezuela-defacement-2017-07-29', 7,
	'https://x.com/fmonroy/status/891103363382865920',
	'Fran Monroy reporta la página de Unidad Venezuela hackeada', 'Fran Monroy Moret (@fmonroy)', DATE '2017-07-28',
	'2017-07-29T01:09:32Z; 28 de julio de 2017, 21:09:32 VET', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz abrieron el estado exacto en navegador renderizado; cuenta, texto y datetime visibles',
	'social_media', 'corroborating', 'medium',
	'["Hackeada la página", "enlaza unidadvenezuela.org"]'::jsonb,
	'["Observación pública contemporánea de un periodista especializado en tecnología", "El estado sigue visible mediante el reproductor oficial de X"]'::jsonb,
	'Corrobora públicamente el estado del dominio, pero no aporta telemetría ni identifica al atacante.',
	'Corroboración independiente publicada dos minutos después de la primera denuncia.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-mud-x-891105337172013057', 'mud-unidadvenezuela-defacement-2017-07-29', 8,
	'https://x.com/unidadvenezuela/status/891105337172013057',
	'Unidad Venezuela confirma que su página fue hackeada', 'Unidad Venezuela (@unidadvenezuela)', DATE '2017-07-28',
	'2017-07-29T01:17:22Z; 28 de julio de 2017, 21:17:22 VET', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz abrieron el estado exacto en navegador renderizado; cuenta, texto y datetime visibles',
	'social_media', 'primary', 'high',
	'["#ATENCION nuestra página unidadvenezuela.org ha sido hackeada", "la organización dijo que el hecho no detendría su lucha y remitió a sus redes sociales"]'::jsonb,
	'["Declaración directa y contemporánea de la organización afectada", "El estado sigue visible mediante el reproductor oficial de X"]'::jsonb,
	'Confirma la declaración de la víctima y el dominio, pero no el vector, alcance técnico o responsable.',
	'Declaración oficial más fuerte para el hecho y la fecha local del 28 de julio.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-mud-x-891109050787692547', 'mud-unidadvenezuela-defacement-2017-07-29', 9,
	'https://x.com/unidadvenezuela/status/891109050787692547',
	'Unidad Venezuela caracteriza políticamente el ataque a su página', 'Unidad Venezuela (@unidadvenezuela)', DATE '2017-07-28',
	'2017-07-29T01:32:08Z; 28 de julio de 2017, 21:32:08 VET', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz abrieron el estado exacto en navegador renderizado; cuenta, texto y datetime visibles',
	'social_media', 'context', 'high',
	'["Con este ataque a nuestra página web, el régimen demuestra una vez más que le teme a la voluntad del pueblo de Venezuela"]'::jsonb,
	'["Publicación directa de la víctima", "La referencia al régimen es retórica política de la organización, no atribución técnica", "El estado sigue visible mediante el reproductor oficial de X"]'::jsonb,
	'Apoya que la organización consideró el hecho un ataque, pero su imputación política no identifica técnicamente al operador.',
	'Contexto oficial contemporáneo; se conserva con lenguaje de reclamación, no como atribución confirmada.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-mud-x-891109447384391681', 'mud-unidadvenezuela-defacement-2017-07-29', 10,
	'https://x.com/unidadvenezuela/status/891109447384391681',
	'Unidad Venezuela publica un mensaje de continuidad tras su denuncia', 'Unidad Venezuela (@unidadvenezuela)', DATE '2017-07-28',
	'2017-07-29T01:33:42Z; 28 de julio de 2017, 21:33:42 VET', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz abrieron el estado exacto en navegador renderizado; cuenta, texto y datetime visibles',
	'social_media', 'context', 'medium',
	'["Nada detendrá nuestro compromiso de mostrar la verdad de lo que sucede en Vzla ante el mundo, hoy más que nunca seguiremos luchando"]'::jsonb,
	'["Publicación de la misma secuencia oficial", "El texto no menciona por sí solo hackeo, dominio, método o autor", "El estado sigue visible mediante el reproductor oficial de X"]'::jsonb,
	'Únicamente aporta contexto de continuidad a la secuencia; no prueba una afirmación técnica.',
	'Contexto inmediato de la secuencia oficial, conservado con su alcance probatorio limitado.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-mud-x-891119297459826688', 'mud-unidadvenezuela-defacement-2017-07-29', 11,
	'https://x.com/unidadvenezuela/status/891119297459826688',
	'Unidad Venezuela reitera el hackeo de su página web', 'Unidad Venezuela (@unidadvenezuela)', DATE '2017-07-28',
	'2017-07-29T02:12:51Z; 28 de julio de 2017, 22:12:51 VET', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz abrieron el estado exacto en navegador renderizado; cuenta, texto y datetime visibles',
	'social_media', 'corroborating', 'high',
	'["El hackeo a nuestra página web demuestra el temor de un régimen que sabe que está en una lucha en la que no podrá contra el pueblo de Vzla"]'::jsonb,
	'["Reiteración directa de la organización afectada", "La caracterización política no constituye atribución técnica", "El estado sigue visible mediante el reproductor oficial de X"]'::jsonb,
	'Reitera el hackeo, pero no demuestra el método, alcance o identidad técnica del atacante.',
	'Cierra la secuencia oficial del primer evento durante la noche local del 28 de julio.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'La página de la MUD/Unidad Venezuela fue desfigurada el 28 de julio de 2017, antes de la elección constituyente',
	description = 'La noche del 28 de julio de 2017 en Venezuela, Delsa Solórzano, el periodista Fran Monroy y la cuenta oficial de Unidad Venezuela informaron que unidadvenezuela.org, sitio de la Mesa de la Unidad Democrática (MUD), había sido hackeado. Medios contemporáneos observaron una imagen de Donald Trump y el mensaje “Fuera yanquis de Venezuela, no aceptamos injerencia, la Constituyente sí va”, seguido de una página temporal de mantenimiento. La Prensa describió el 30 de julio otro mensaje, “La democracia no se hackea. Constituyente es fraude”, y situó el hecho en la noche del 29, en conflicto con las publicaciones directas del 28. No hay evidencia pública del método de acceso, compromiso de sistemas internos, filtración de datos o identidad técnica del atacante. Las referencias políticas al “régimen” son declaraciones de la víctima, no una atribución técnica. Este evento es distinto del nuevo hackeo del 6 de agosto, que la propia cuenta oficial describió como ocurrido “nuevamente” y “de nuevo”.',
	updated_at = transaction_timestamp()
WHERE id = 'mud-unidadvenezuela-defacement-2017-07-29';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2017-07-28',
	publicly_reported_at = DATE '2017-07-28',
	attacker_claimed_at = NULL, ransom_deadline = NULL,
	official_statement_date = DATE '2017-07-28',
	primary_timeline_date = DATE '2017-07-28',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'mud-unidadvenezuela-defacement-2017-07-29';

UPDATE incident_classifications
SET category = 'information_content_security', subcategory = 'website_defacement',
	confidence_level = 'high',
	rationale = 'Publicaciones directas de la organización afectada y cobertura contemporánea documentan la modificación no autorizada del contenido visible de unidadvenezuela.org. No demuestran compromiso interno, filtración de datos ni el vector inicial.',
	source_id = 'audit-src-mud-x-891105337172013057',
	updated_at = transaction_timestamp()
WHERE id = '6524d815-e1f2-4d5a-b1f4-0492a776c118';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'La superficie afectada fue el sitio público unidadvenezuela.org; las fuentes no revelan el método de acceso inicial, vulnerabilidad, credenciales o infraestructura comprometida.',
	confidence_level = 'medium', source_id = 'mud-unidadvenezuela-defacement-2017-07-29-source-2',
	updated_at = transaction_timestamp()
WHERE id = 'bc61fb61-9b25-4326-95e6-f6fdadf65f07';

UPDATE incident_impacts
SET exfiltration_claimed = NULL, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["sitio web público unidadvenezuela.org"]'::jsonb,
	exposed_data_types = '[]'::jsonb, exposed_file_types = '[]'::jsonb,
	exposed_record_count = NULL, affected_person_count = NULL,
	impact_description = 'El contenido visible del sitio público fue sustituido por mensajes políticos y después apareció una página temporal de mantenimiento. Esto sustenta pérdida de integridad del contenido y una interrupción temporal del portal. No hay evidencia pública de acceso a sistemas internos, exposición o exfiltración de datos, personas afectadas, pérdida financiera o duración cuantificada.',
	service_disrupted = true, estimated_downtime_hours = NULL,
	financial_impact = NULL, financial_impact_currency = NULL, cve_ids = '[]'::jsonb,
	confidentiality_impacted = NULL, integrity_impacted = true,
	availability_impacted = true, data_impacted = true,
	people_impacted = NULL, systems_impacted = true,
	money_impacted = NULL, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'mud-unidadvenezuela-defacement-2017-07-29';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'minimal',
	information_impact = 'integrity_loss', recoverability = 'regular',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'La evidencia sostiene una desfiguración de un sitio político público y mantenimiento temporal, sin duración cuantificada, filtración de datos, afectación de un servicio crítico o compromiso interno demostrado.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'mud-unidadvenezuela-defacement-2017-07-29';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2017-07-28',
	event_date_raw = 'Noche del 28 de julio en Venezuela; primeras publicaciones 2017-07-29T01:07:13Z–02:12:51Z',
	event_type = 'compromise',
	description = 'El contenido visible de unidadvenezuela.org fue sustituido por una imagen de Donald Trump y un mensaje político; el método y la hora inicial exacta no se conocen.',
	updated_at = transaction_timestamp()
WHERE id = 'mud-unidadvenezuela-defacement-2017-07-29-event-1';

UPDATE incident_chronology_events
SET sequence = 2, occurred_at = DATE '2017-07-28',
	event_date_raw = 'Estados directos publicados entre 21:07 y 22:12 VET (01:07–02:12 UTC del 29 de julio)',
	event_type = 'disclosure',
	description = 'Delsa Solórzano y la cuenta oficial de Unidad Venezuela denunciaron el hackeo; Fran Monroy lo corroboró públicamente y el portal pasó temporalmente a mantenimiento.',
	updated_at = transaction_timestamp()
WHERE id = 'mud-unidadvenezuela-defacement-2017-07-29-event-2';

UPDATE incident_chronology_events
SET sequence = 3, occurred_at = DATE '2017-07-30',
	event_date_raw = 'La Prensa publicó el 30 de julio y narró la noche del 29; conflicto con los estados directos del 28 VET',
	event_type = 'publication',
	description = 'La Prensa informó otro mensaje visible —“La democracia no se hackea. Constituyente es fraude”— y situó el hecho una noche después; se conserva la discrepancia sin fusionarla con el evento separado del 6 de agosto.',
	updated_at = transaction_timestamp()
WHERE id = 'mud-unidadvenezuela-defacement-2017-07-29-event-3';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://x.com/unidadvenezuela/status/891105337172013057',
	missing_evidence_items = '["captura o archivo directo del contenido desfigurado con cadena de custodia", "registros del servidor, indicadores, vulnerabilidad o método de acceso", "alcance de infraestructura o sistemas internos", "identidad técnica del atacante", "duración exacta y confirmación de recuperación"]'::jsonb,
	conflicting_evidence_items = '["La metadata de 2001 indica 27 de julio, aunque el cuerpo dice viernes 28", "La Prensa sitúa el hecho la noche del 29 y describe un mensaje distinto; seis publicaciones directas visibles comienzan la noche del 28 VET", "las referencias de Unidad Venezuela al régimen son retórica política y no una atribución técnica", "ninguna fuente vincula de forma fiable este evento con The Binary Guardians"]'::jsonb,
	analyst_notes = '["Las cinco fuentes almacenadas fueron abiertas y evaluadas individualmente por el propietario Luna; la raíz inspeccionó directamente cuatro páginas y el PDF, y documentó su limitación puntual con La Prensa.", "Propietario y raíz verificaron en navegador renderizado los estados X 891102779468644352, 891103363382865920, 891105337172013057, 891109050787692547, 891109447384391681 y 891119297459826688; todos mostraron cuenta, texto y datetime.", "Cada uno de los seis estados del 28 de julio se conserva como evidencia individual, con el alcance probatorio del mensaje 891109447384391681 limitado a contexto.", "Propietario y raíz también verificaron los estados oficiales 894367375495229441 y 894367788168597504 del 6 de agosto; sus palabras nuevamente y de nuevo demuestran que el registro posterior es un evento distinto y esos estados no se adjuntan a este incidente.", "No se encontró un duplicado de este primer evento entre los 360 incidentes.", "No se propone eliminación ni se efectuó ninguna eliminación."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_034_mud_defacement',
	updated_at = transaction_timestamp()
WHERE incident_id = 'mud-unidadvenezuela-defacement-2017-07-29';

DELETE FROM record_translations
WHERE record_id IN (
	'mud-unidadvenezuela-defacement-2017-07-29',
	'6524d815-e1f2-4d5a-b1f4-0492a776c118', 'bc61fb61-9b25-4326-95e6-f6fdadf65f07',
	'mud-unidadvenezuela-defacement-2017-07-29-event-1',
	'mud-unidadvenezuela-defacement-2017-07-29-event-2',
	'mud-unidadvenezuela-defacement-2017-07-29-event-3',
	'mud-unidadvenezuela-defacement-2017-07-29-source-1',
	'mud-unidadvenezuela-defacement-2017-07-29-source-2',
	'mud-unidadvenezuela-defacement-2017-07-29-source-3',
	'mud-unidadvenezuela-defacement-2017-07-29-source-4',
	'mud-unidadvenezuela-defacement-2017-07-29-source-5'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-028 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='mud-unidadvenezuela-defacement-2017-07-29') <> 11 THEN RAISE EXCEPTION 'batch-028 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='mud-unidadvenezuela-defacement-2017-07-29') <> 3 THEN RAISE EXCEPTION 'batch-028 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'mud-unidadvenezuela-defacement-2017-07-29',
		'6524d815-e1f2-4d5a-b1f4-0492a776c118', 'bc61fb61-9b25-4326-95e6-f6fdadf65f07',
		'mud-unidadvenezuela-defacement-2017-07-29-event-1',
		'mud-unidadvenezuela-defacement-2017-07-29-event-2',
		'mud-unidadvenezuela-defacement-2017-07-29-event-3',
		'mud-unidadvenezuela-defacement-2017-07-29-source-1',
		'mud-unidadvenezuela-defacement-2017-07-29-source-2',
		'mud-unidadvenezuela-defacement-2017-07-29-source-3',
		'mud-unidadvenezuela-defacement-2017-07-29-source-4',
		'mud-unidadvenezuela-defacement-2017-07-29-source-5'
	)) <> 0 THEN RAISE EXCEPTION 'batch-028 stale translations remain'; END IF;
END $$;

COMMIT;
