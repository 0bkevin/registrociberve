\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'XIIVYe8-bv87Iia6cIQgo') <> 1 THEN
		RAISE EXCEPTION 'batch-012 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'XIIVYe8-bv87Iia6cIQgo') <> 2 THEN
		RAISE EXCEPTION 'batch-012 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'XIIVYe8-bv87Iia6cIQgo') <> 4 THEN
		RAISE EXCEPTION 'batch-012 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'XIIVYe8-bv87Iia6cIQgo',
		'Jef0hMjxwt1ICXHxLW-cI', '-tv-2VVvaB39SeanGoTQZ',
		'cc8b4696-3319-4241-ac51-2df4c19f50a2',
		'dc095657-6f78-47fe-9be4-34fe5c729e79',
		'0gqx6VngrUWVZwQ6pasUF', 'dhb9eDA7ItcxaLE_fJHjp',
		'nJNR42j1QFuU5FSySPxoK', 'ha-waWD6jQiAZCHaXzUpI'
	)) <> 26 THEN
		RAISE EXCEPTION 'batch-012 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET published_at = DATE '2016-06-09',
	published_at_raw = 'Visible: junio 9, 2016; fuente indicada: IVSS, 08 junio 2016, en Twitter; recuperado 09/06/2016',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: página viva, fecha, cuerpo, fuente y captura enlazada inspeccionados; la imagen original se descargó y examinó visualmente',
	source_category = 'media_report', evidence_purpose = 'primary',
	confidence_level = 'high',
	supported_claims = '["reporta que la cuenta oficial del IVSS fue tomada el 8 de junio", "preserva una captura de una publicación falsa que decía que Nicolás Maduro estaba recluido y grave", "reporta otros mensajes falsos sobre coma y silla de ruedas", "reporta recuperación unos 25 minutos después y que los responsables no se identificaron"]'::jsonb,
	traceability = '["Reporte contemporáneo de Espacio Público", "Captura original enlazada y examinada", "Fuente declarada: cuenta del IVSS en Twitter el 8 junio"]'::jsonb,
	uncertainty_explanation = 'No incluye status ID, registro de Twitter, método de acceso, declaración de administrador ni evidencia sobre Carlos Rotondaro. La duración de 25 minutos es un reporte de la fuente, no telemetría de plataforma.',
	relevance_explanation = 'Fuente sustantiva contemporánea y única para la toma reportada, contenido y recuperación.',
	updated_at = transaction_timestamp()
WHERE id = 'Jef0hMjxwt1ICXHxLW-cI';

UPDATE incident_evidence_sources
SET published_at = DATE '2017-05-03',
	published_at_raw = 'Cronología anual publicada 3 mayo 2017; entrada del incidente fechada 08/06/2016 y cita la nota Espacio Público del 9 junio',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: página viva y entrada exacta del 08/06/2016 inspeccionadas; la entrada enlaza la evidencia Jef0hMjxwt1ICXHxLW-cI',
	source_category = 'public_record', evidence_purpose = 'context',
	confidence_level = 'medium',
	supported_claims = '["la cronología registra el 8 de junio la toma de la cuenta del IVSS", "repite mensajes falsos sobre un accidente, recuperación a los 25 minutos y responsables no identificados"]'::jsonb,
	traceability = '["Registro anual de Espacio Público", "Deriva de la nota dedicada del mismo editor", "No es corroboración independiente"]'::jsonb,
	uncertainty_explanation = 'Es una reproducción resumida de la fuente principal, no una segunda investigación ni evidencia técnica.',
	relevance_explanation = 'Retener como contexto cronológico y control cruzado interno del editor.',
	updated_at = transaction_timestamp()
WHERE id = '-tv-2VVvaB39SeanGoTQZ';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES (
	'audit-src-ivss-2016-screenshot', 'XIIVYe8-bv87Iia6cIQgo', 3,
	'https://espaciopublico.ong/wp-content/uploads/2016/06/WhatsApp-Image-20160608.jpg',
	'Captura preservada de la primera publicación falsa desde @ivssoficial',
	'Espacio Público / captura de @ivssoficial', DATE '2016-06-08',
	'La imagen muestra “IVSS @ivssoficial · 1 min”; sin status ID ni hora absoluta',
	transaction_timestamp(), '2026-08-30 UTC: archivo JPEG 600x499 abierto e inspeccionado visualmente; cuenta, texto y marcador relativo visibles',
	'archive', 'primary', 'medium',
	'["la captura muestra una publicación atribuida a IVSS @ivssoficial que afirmaba falsamente que Nicolás Maduro estaba recluido en el Hospital Militar y grave", "preserva el aspecto contemporáneo de una publicación no autorizada"]'::jsonb,
	'["Direct image asset linked by Espacio Público", "Visual account/text inspection", "No exact X status ID or platform metadata"]'::jsonb,
	'Una captura aislada no autentica por sí sola el estado ni el control de la cuenta; su valor depende de la publicación contemporánea y carece de ID/hora absoluta.',
	'Artefacto visual más directo del contenido no autorizado, con limitaciones de autenticación explícitas.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Cuenta oficial de X del IVSS fue usada para difundir mensajes falsos sobre la salud del presidente (junio de 2016)',
	description = 'El 8 de junio de 2016, Espacio Público reportó que terceros no identificados tomaron temporalmente la cuenta oficial de X/Twitter del Instituto Venezolano de los Seguros Sociales (@ivssoficial). La fuente preservó una captura de un mensaje que afirmaba falsamente que Nicolás Maduro estaba recluido en el Hospital Militar de Caracas y en estado grave, y describió otros mensajes sobre un supuesto coma y uso de silla de ruedas por un accidente. Espacio Público informó que la cuenta fue recuperada unos 25 minutos después. No se recuperó un status ID, declaración directa del administrador, registro de Twitter/X, método de acceso o identidad del responsable. Tampoco hay evidencia de afectación al portal, sistemas operativos, bases de datos de beneficiarios o servicios de seguridad social del IVSS.',
	updated_at = transaction_timestamp()
WHERE id = 'XIIVYe8-bv87Iia6cIQgo';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2016-06-08',
	publicly_reported_at = DATE '2016-06-08', attacker_claimed_at = NULL,
	official_statement_date = NULL, primary_timeline_date = DATE '2016-06-08',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'XIIVYe8-bv87Iia6cIQgo';

UPDATE incident_classifications
SET confidence_level = 'high',
	rationale = 'Espacio Público documentó contemporáneamente la toma temporal de la cuenta de X del IVSS, preservó una captura del contenido no autorizado y reportó recuperación. No existe evidencia pública de compromiso de otros sistemas del IVSS.',
	source_id = 'Jef0hMjxwt1ICXHxLW-cI', updated_at = transaction_timestamp()
WHERE id = 'cc8b4696-3319-4241-ac51-2df4c19f50a2';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'La evidencia respalda una toma temporal de la cuenta oficial de X, pero no identifica credenciales robadas, phishing, SIM swap, recuperación abusiva ni otro método de acceso inicial.',
	confidence_level = 'unknown', source_id = 'Jef0hMjxwt1ICXHxLW-cI',
	updated_at = transaction_timestamp()
WHERE id = 'dc095657-6f78-47fe-9be4-34fe5c729e79';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["cuenta oficial de X/Twitter @ivssoficial"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'La cuenta oficial fue usada brevemente para publicar información falsa y Espacio Público reportó recuperación tras unos 25 minutos. El impacto comprobable se limita a integridad y control temporal del canal social; no hay evidencia de exfiltración, afectación del portal, sistemas internos, bases de datos de beneficiarios o disponibilidad de servicios del IVSS.',
	service_disrupted = false, estimated_downtime_hours = NULL,
	confidentiality_impacted = NULL, integrity_impacted = true,
	availability_impacted = true, data_impacted = true,
	people_impacted = true, systems_impacted = true,
	money_impacted = false, service_availability_impacted = false,
	updated_at = transaction_timestamp()
WHERE incident_id = 'XIIVYe8-bv87Iia6cIQgo';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'minimal',
	information_impact = 'integrity_loss', recoverability = 'regular',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Uso no autorizado y breve de una cuenta oficial para desinformación, con recuperación reportada en unos 25 minutos. No se documentó compromiso del portal, datos de beneficiarios, operaciones del IVSS, disponibilidad de servicios críticos o pérdidas económicas.',
	confidence_level = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'XIIVYe8-bv87Iia6cIQgo';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-06-08',
	event_date_raw = 'Fuente: cuenta IVSS en Twitter, 8 junio 2016; sin status ID',
	event_type = 'compromise',
	description = 'Terceros no identificados tomaron temporalmente @ivssoficial y publicaron mensajes falsos sobre la salud de Nicolás Maduro; Espacio Público preservó una captura del primer mensaje.',
	updated_at = transaction_timestamp()
WHERE id = '0gqx6VngrUWVZwQ6pasUF';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-06-08',
	event_date_raw = 'Duración aproximada reportada por Espacio Público',
	event_type = 'remediation',
	description = 'Espacio Público informó que el IVSS recuperó la cuenta aproximadamente 25 minutos después de las publicaciones; no se localizó registro de plataforma o declaración directa del administrador.',
	updated_at = transaction_timestamp()
WHERE id = 'dhb9eDA7ItcxaLE_fJHjp';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-06-09',
	event_date_raw = 'Página Espacio Público: junio 9, 2016',
	event_type = 'disclosure',
	description = 'Espacio Público publicó la nota dedicada con una captura y el reporte de recuperación; su cronología anual de 2017 repitió la misma entrada.',
	updated_at = transaction_timestamp()
WHERE id = 'ha-waWD6jQiAZCHaXzUpI';

DELETE FROM incident_chronology_events
WHERE id = 'nJNR42j1QFuU5FSySPxoK';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://espaciopublico.ong/hackearon-cuenta-en-twitter-del-ivss/',
	missing_evidence_items = '["status ID o archivo de los mensajes exactos", "declaración directa del administrador del IVSS", "registro de Twitter/X y método de acceso", "hora absoluta de compromiso/recuperación", "identidad del responsable"]'::jsonb,
	conflicting_evidence_items = '[]'::jsonb,
	analyst_notes = '["Las dos fuentes almacenadas y la captura enlazada se inspeccionaron/documentaron por separado.", "La cronología anual es derivativa de la nota dedicada y no es corroboración independiente.", "La captura muestra @ivssoficial y el texto sobre hospitalización/gravedad, pero no contiene status ID ni hora absoluta.", "El perfil actual @ivssoficial se abrió en T3 y está visible, pero no se usó como prueba histórica; la búsqueda histórica está limitada sin status ID.", "No se halló respaldo para la afirmación almacenada sobre Carlos Rotondaro o un plan internacional; el evento fue eliminado.", "Los incidentes IVSS de 2017 (portal) y 2022 (cuenta X/NFT) son distintos, no duplicados."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_018_ivss_twitter',
	updated_at = transaction_timestamp()
WHERE incident_id = 'XIIVYe8-bv87Iia6cIQgo';

DELETE FROM record_translations
WHERE record_id IN (
	'XIIVYe8-bv87Iia6cIQgo',
	'Jef0hMjxwt1ICXHxLW-cI', '-tv-2VVvaB39SeanGoTQZ',
	'cc8b4696-3319-4241-ac51-2df4c19f50a2',
	'dc095657-6f78-47fe-9be4-34fe5c729e79',
	'0gqx6VngrUWVZwQ6pasUF', 'dhb9eDA7ItcxaLE_fJHjp',
	'nJNR42j1QFuU5FSySPxoK', 'ha-waWD6jQiAZCHaXzUpI'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count
	FROM (
		SELECT c.source_id FROM incident_classifications c
		LEFT JOIN incident_evidence_sources e ON e.id = c.source_id
		WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT v.source_id FROM incident_vectors v
		LEFT JOIN incident_evidence_sources e ON e.id = v.source_id
		WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT a.claim_source_id FROM incident_attackers a
		LEFT JOIN incident_evidence_sources e ON e.id = a.claim_source_id
		WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) dangling;
	IF dangling_count <> 0 THEN
		RAISE EXCEPTION 'batch-012 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
